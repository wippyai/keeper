-- MCP JSON-RPC 2.0 HTTP transport.
--
-- Responsibilities:
--   * Parse the incoming JSON-RPC envelope and route the method.
--   * Authenticate the bearer token against env or the token store.
--   * Dispatch tools/call to the meta-tool handler layer, or to the
--     registered registry tool via funcs + synthesized MCP actor/scope.
--
-- All tool catalog composition lives in keeper.mcp.surface:surface. All
-- meta-tool behavior lives in keeper.mcp.surface:meta. This file is
-- transport only.

local http = require("http")
local json = require("json")
local logger = require("logger")

local auth = require("mcp_auth")
local authorize = require("mcp_authorize")
local consts = require("mcp_consts")
local sessions = require("mcp_sessions")
local dispatch = require("mcp_dispatch")
local mcp_traits = require("mcp_traits")
local mcp_tokens = require("mcp_tokens")
local surface = require("mcp_surface")
local meta = require("mcp_meta")
local validate = require("mcp_validate")

local log = logger:named("keeper.mcp.transport")

local META_SCHEMAS = {}
for _, m in ipairs(surface.META_TOOLS) do
    META_SCHEMAS[m.name] = m.inputSchema
end

-- Meta-tools whose success must invalidate the client's tools/list cache.
-- Derived from META_TOOLS.mutates_surface so adding a new trait/tool
-- mutation flag wires up the notification automatically.
local NOTIFY_TOOLS_CHANGED = surface.MUTATES_SURFACE

local function publish_notification(session, method, params)
    if not session or not session.mcp_session_id then return end
    local broker_pid = sessions.lookup(session, session.mcp_session_id)
    if not broker_pid then return end
    local envelope = { jsonrpc = "2.0", method = method }
    if params ~= nil then envelope.params = params end
    process.send(broker_pid, consts.MCP_NOTIFY_TOPIC, envelope)
end

-- JSON-RPC helpers

local function jsonrpc_response(id, result)
    return { jsonrpc = "2.0", id = id, result = result }
end

local function jsonrpc_error(id, code, message)
    return { jsonrpc = "2.0", id = id, error = { code = code, message = tostring(message) } }
end

local function write_disabled(res, message)
    res:set_status(http.STATUS.NOT_FOUND)
    res:set_content_type("application/json")
    res:write_json(jsonrpc_error(nil, -32000, message))
end

local function transport_enabled(res)
    if not auth.enabled() then
        write_disabled(res, "MCP disabled")
        return false
    end
    return true
end

local function tool_error(msg_id, err)
    return jsonrpc_response(msg_id, dispatch.tool_error(err))
end

-- MCP method handlers

local function handle_initialize(msg)
    return jsonrpc_response(msg.id, {
        protocolVersion = consts.PROTOCOL_VERSION,
        capabilities = consts.CAPABILITIES,
        serverInfo = consts.SERVER_INFO,
        instructions = consts.INSTRUCTIONS,
    })
end

local function handle_tools_list(msg, session)
    local tool_list, _, resolve_err = surface.build(session)
    if resolve_err then
        return jsonrpc_error(msg.id, -32000, "trait resolution failed: " .. tostring(resolve_err))
    end
    return jsonrpc_response(msg.id, { tools = tool_list })
end

local function handle_tools_call(msg, session)
    local params = msg.params or {}
    local tool_name = params.name
    if type(tool_name) ~= "string" or tool_name == "" then
        return jsonrpc_error(msg.id, -32602, "missing tool name")
    end

    local arguments = params.arguments or {}

    -- Meta-tool short-circuit. Trait-management tools require any/traits mode;
    -- tools flagged always_visible (session_info) work in every mode.
    local meta_fn = rawget(meta.HANDLERS, tool_name)
    if meta_fn then
        local meta_allowed, meta_err = surface.meta_allowed(session, tool_name)
        if not meta_allowed then
            return tool_error(msg.id, meta_err or ("tool not allowed: " .. tool_name))
        end
    end
    if meta_fn and not (surface.ALWAYS_VISIBLE[tool_name] or surface.supports_traits(session)) then
        return tool_error(msg.id, "tool not available in access_mode=" .. tostring(session.access_mode))
    end
    if meta_fn then
        local schema_err = validate.check(arguments, META_SCHEMAS[tool_name])
        if schema_err then return tool_error(msg.id, schema_err) end
        local ok, result_or_err, err = pcall(meta_fn, arguments, session)
        if not ok then
            return tool_error(msg.id, "meta-tool error: " .. tostring(result_or_err))
        end
        if err then
            return tool_error(msg.id, err)
        end
        if NOTIFY_TOOLS_CHANGED[tool_name] then
            publish_notification(session, consts.NOTIFICATIONS.TOOLS_LIST_CHANGED)
        end
        return jsonrpc_response(msg.id, {
            content = { { type = "text", text = type(result_or_err) == "table" and json.encode(result_or_err) or tostring(result_or_err or "{}") } },
        })
    end

    -- Dynamic tool: look up registry id from the session's materialized surface.
    local _, lookup, resolve_err = surface.build(session)
    if resolve_err then
        return tool_error(msg.id, "trait resolution failed: " .. tostring(resolve_err))
    end
    local registry_id = lookup.registry and lookup.registry[tool_name]
    if not registry_id then
        local hint
        if surface.supports_traits(session) then
            hint = "unknown tool: " .. tool_name ..
                ". Call session_info to see available tools, or list_traits to find a trait that provides this tool."
        else
            hint = "unknown tool: " .. tool_name .. ". Call session_info to see the current tool surface."
        end
        return tool_error(msg.id, hint)
    end

    local dyn_schema = lookup.schema and lookup.schema[tool_name]
    local schema_err = validate.check(arguments, dyn_schema)
    if schema_err then return tool_error(msg.id, schema_err) end

    local call_allowed, call_err = authorize.tool_call(session, registry_id, nil, arguments)
    if not call_allowed then
        return tool_error(msg.id, call_err or ("tool not allowed by MCP scopes: " .. registry_id))
    end

    local result, dispatch_err = dispatch.call(session, registry_id, arguments,
        lookup.context[tool_name] or {}, "mcp")
    if dispatch_err then return tool_error(msg.id, dispatch_err) end

    if type(result) == "table" and type(result._mcp_content) == "table" then
        return jsonrpc_response(msg.id, {
            content = result._mcp_content,
            isError = result._mcp_is_error == true,
        })
    end

    local text
    if type(result) == "table" then
        text = json.encode(result)
    elseif result ~= nil then
        text = tostring(result)
    else
        text = "{}"
    end

    return jsonrpc_response(msg.id, {
        content = { { type = "text", text = text } },
    })
end

-- Prompt exposure: surface each active trait's prompt as a separate MCP
-- prompt resource. Clients that implement prompts/* get per-trait behavioral
-- context they can inject alongside the tool surface.

local function handle_prompts_list(msg, session)
    if not surface.supports_traits(session) then
        return jsonrpc_response(msg.id, { prompts = {} })
    end

    local active = mcp_traits.get_active(session) or {}
    local prompts = {}
    for _, tid in ipairs(active) do
        local def = mcp_traits.describe(tid, session)
        if def and def.prompt and def.prompt ~= "" then
            table.insert(prompts, {
                name = def.id,
                description = def.description or def.name,
            })
        end
    end
    return jsonrpc_response(msg.id, { prompts = prompts })
end

local function handle_prompts_get(msg, session)
    if not surface.supports_traits(session) then
        return jsonrpc_error(msg.id, -32601, "prompts not supported in access_mode=" .. tostring(session.access_mode))
    end

    local params = msg.params or {}
    local name = params.name
    if not name then return jsonrpc_error(msg.id, -32602, "missing prompt name") end

    local def, err = mcp_traits.describe(name, session)
    if err or not def then
        return jsonrpc_error(msg.id, -32602, "prompt not found: " .. tostring(name))
    end

    return jsonrpc_response(msg.id, {
        description = def.description or def.name,
        messages = {
            { role = "user", content = { type = "text", text = def.prompt or "" } },
        },
    })
end

local MCP_METHODS = {
    ["initialize"] = function(msg, _) return handle_initialize(msg) end,
    ["initialized"] = function(_, _) return nil end,
    ["notifications/initialized"] = function(_, _) return nil end,
    ["tools/list"] = handle_tools_list,
    ["tools/call"] = handle_tools_call,
    ["prompts/list"] = handle_prompts_list,
    ["prompts/get"] = handle_prompts_get,
    ["ping"] = function(msg, _) return jsonrpc_response(msg.id, { status = "ok" }) end,
}

local function requires_session(_method)
    -- The app gateway mount can be externally reachable, so authenticate the
    -- whole JSON-RPC surface, including initialize/ping.
    return true
end

-- HTTP handler

local function bind_session(req, res, method, session, msg_id, runtime, identity, host, channel_api, time_api)
    local session_id = req:header("Mcp-Session-Id")
    if method == "initialize" then
        if session_id and session_id ~= "" then
            res:set_status(http.STATUS.BAD_REQUEST)
            res:write_json(jsonrpc_error(msg_id, -32600, "initialize must not carry Mcp-Session-Id"))
            return false
        end
        local created_id, broker_pid_or_err, create_err = sessions.create(
            session, runtime, identity, host, channel_api, time_api)
        create_err = create_err or broker_pid_or_err
        if not created_id then
            local over_limit = create_err == "MCP_SESSION_LIMIT"
            res:set_status(over_limit and 429 or http.STATUS.INTERNAL_SERVER_ERROR)
            res:write_json(jsonrpc_error(msg_id, -32000, over_limit and
                "Maximum active MCP sessions per token reached" or
                create_err or "MCP session creation failed"))
            return false
        end
        session.mcp_session_id = created_id
        res:set_header("Mcp-Session-Id", created_id)
        return true
    end

    if not session_id or session_id == "" then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:write_json(jsonrpc_error(msg_id, -32000, "Mcp-Session-Id required"))
        return false
    end
    local broker_pid = sessions.lookup(session, session_id, runtime)
    if not broker_pid then
        res:set_status(http.STATUS.NOT_FOUND)
        res:write_json(jsonrpc_error(msg_id, -32000, "MCP session not found"))
        return false
    end
    local touched = sessions.touch(broker_pid, runtime)
    if not touched then
        res:set_status(http.STATUS.NOT_FOUND)
        res:write_json(jsonrpc_error(msg_id, -32000, "MCP session not found"))
        return false
    end
    if session and session.token and session.token ~= "" then
        local _, state_touch_err = mcp_tokens.touch_session_state(session.token, session_id)
        if state_touch_err then
            log:warn("failed to touch MCP session state", {
                session_id = session_id,
                error = tostring(state_touch_err),
            })
        end
    end
    session.mcp_session_id = session_id
    return true
end

local function handle()
    local res = http.response()
    if not transport_enabled(res) then return end

    local req = http.request()

    local body = req:body()
    if not body or body == "" then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:write_json(jsonrpc_error(nil, -32700, "empty request body"))
        return
    end

    local msg, decode_err = json.decode(body)
    if decode_err or not msg then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:write_json(jsonrpc_error(nil, -32700, "parse error"))
        return
    end

    local method = msg.method
    if not method then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:write_json(jsonrpc_error(msg.id, -32600, "missing method"))
        return
    end

    local session
    if requires_session(method) then
        local auth_err
        session, auth_err = auth.session_from_request(req)
        if not session then
            res:set_status(http.STATUS.UNAUTHORIZED)
            res:write_json(jsonrpc_error(msg.id, -32000, auth_err or "unauthorized"))
            return
        end
    end

    if not bind_session(req, res, method, session, msg.id, process) then return end

    local method_fn = MCP_METHODS[method]
    if not method_fn then
        res:write_json(jsonrpc_error(msg.id, -32601, "method not found: " .. method))
        return
    end

    local result = method_fn(msg, session)
    if result then
        res:set_content_type("application/json")
        res:write_json(result)
    else
        res:set_status(202)
    end
end

local function terminate_session(req, res, session, runtime)
    local session_id = req:header("Mcp-Session-Id")
    if not session_id or session_id == "" then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:write_json(jsonrpc_error(nil, -32000, "Mcp-Session-Id required"))
        return
    end
    local broker_pid = sessions.lookup(session, session_id, runtime)
    if not broker_pid then
        res:set_status(http.STATUS.NOT_FOUND)
        res:write_json(jsonrpc_error(nil, -32000, "MCP session not found"))
        return
    end
    if session and session.token and session.token ~= "" then
        local _, cleanup_err = mcp_tokens.delete_session_state(session.token, session_id)
        if cleanup_err then
            log:warn("failed to delete MCP session state on terminate", {
                session_id = session_id,
                error = tostring(cleanup_err),
            })
            res:set_status(http.STATUS.INTERNAL_SERVER_ERROR)
            res:write_json(jsonrpc_error(nil, -32000, "failed to clean up MCP session state"))
            return
        end
    end
    if not sessions.terminate(session, session_id, runtime) then
        res:set_status(http.STATUS.NOT_FOUND)
        res:write_json(jsonrpc_error(nil, -32000, "MCP session not found"))
        return
    end
    -- Second sweep after broker teardown removes any state written by a request
    -- that was already in flight between the pre-teardown delete and unregister.
    if session and session.token and session.token ~= "" then
        local _, post_err = mcp_tokens.delete_session_state(session.token, session_id)
        if post_err then
            log:warn("failed post-terminate MCP session state sweep", {
                session_id = session_id,
                error = tostring(post_err),
            })
        end
    end
    res:set_status(204)
end

local function handle_delete()
    local res = http.response()
    if not transport_enabled(res) then return end

    local req = http.request()
    local session, auth_err = auth.session_from_request(req)
    if not session then
        res:set_status(http.STATUS.UNAUTHORIZED)
        res:write_json(jsonrpc_error(nil, -32000, auth_err or "unauthorized"))
        return
    end
    terminate_session(req, res, session, process)
end

return {
    handle = handle,
    handle_delete = handle_delete,
    _requires_session = requires_session,
    _bind_session = bind_session,
    _terminate_session = terminate_session,
}
