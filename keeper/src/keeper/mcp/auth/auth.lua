-- Actor + scope synthesis for MCP sessions.
--
-- MCP bearer tokens carry no Wippy security context of their own, so downstream
-- calls that hit governance or the live registry need a synthesized actor plus
-- a native Wippy security scope. Tokens are stored subjects, not anonymous root
-- credentials: session.identity is always a real app user. The app-configured
-- admin scope identifies who may mint root tokens; Keeper-owned MCP security
-- groups define what those sessions can do at runtime.

local security = require("security")
local funcs = require("funcs")
local sql = require("sql")
local hash = require("hash")
local json = require("json")
local env = require("env")
local logger = require("logger")
local consts = require("mcp_consts")
local token_store = require("mcp_tokens")
local authorizer = require("mcp_authorize")
local config = require("keeper_config")

local ENABLED_ENV = "keeper.mcp:enabled"
local PUBLIC_API_URL_ENV = "PUBLIC_API_URL"
local MCP_SESSION_SCOPE = "keeper.mcp.security:session"
local MCP_ROOT_SCOPE = "keeper.mcp.security:root"
local ADMIN_LOOKUP_FAILED = "KEEPER_ADMIN_LOOKUP_FAILED"

local M = {}

M.ENABLED_ENV = ENABLED_ENV

local function admin_scope_id()
    return consts.admin_scope_id_checked()
end

local function bool_env(id, default)
    local value = env.get(id)
    if value == nil or value == "" then return default end

    value = tostring(value):lower()
    if value == "1" or value == "true" or value == "yes" or value == "on" then
        return true
    end
    if value == "0" or value == "false" or value == "no" or value == "off" then
        return false
    end

    -- Invalid operator input must not accidentally expose a transport.
    return false
end

function M.enabled()
    return bool_env(ENABLED_ENV, true)
end

local function trim_slashes(url)
    url = tostring(url or "")
    while url:sub(-1) == "/" do
        url = url:sub(1, -2)
    end
    return url
end

local function ensure_trailing_slash(url)
    url = tostring(url or "")
    if url == "" or url:sub(-1) == "/" then return url end
    return url .. "/"
end

local function normalize_route(path)
    path = tostring(path or "")
    if path == "" then path = "/keeper-mcp/" end
    if path:sub(1, 1) ~= "/" then path = "/" .. path end
    return ensure_trailing_slash(path)
end

function M.path()
    return normalize_route(config.mcp_route())
end

function M.public_url()
    local base = env.get(PUBLIC_API_URL_ENV)
    if not base or tostring(base) == "" then return "" end
    return trim_slashes(base) .. M.path()
end

function M.extract_token(req)
    local header = req:header("Authorization")
    if header and header:sub(1, 7) == "Bearer " then
        return header:sub(8)
    end
    return nil
end

-- The accounts could not be read, so nobody is known to be or not to be an administrator.
local function lookup_error(message: string)
    return errors.new({
        message = message,
        kind = errors.UNAVAILABLE,
        details = { code = ADMIN_LOOKUP_FAILED },
    })
end

-- Confirms a user_id exists in app_users and is a member of the configured
-- admin group. Returns (true, nil) on success, (false, reason)
-- otherwise. Centralized so every surface that trusts a bearer to impersonate
-- an admin routes through the same check.
function M.verify_admin_user(user_id)
    if not user_id or user_id == "" then
        return false, "admin user_id required"
    end
    local scope_id, scope_err = admin_scope_id()
    if not scope_id then return false, scope_err end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return false, lookup_error("db unavailable: " .. tostring(db_err)) end

    local rows, q_err = sql.builder.select("u.user_id")
        :from("app_users u")
        :join("app_user_groups g ON g.user_id = u.user_id")
        :where("u.user_id = ?", user_id)
        :where("u.status = 'active'")
        :where("g.group_id = ?", scope_id)
        :limit(1)
        :run_with(db)
        :query()
    db:release()

    if q_err then return false, lookup_error("admin lookup failed: " .. tostring(q_err)) end
    if not rows or #rows == 0 then
        return false, "not an active admin user: " .. tostring(user_id)
    end
    return true, nil
end

function M.verify_active_user(user_id)
    if not user_id or user_id == "" then
        return false, "user_id required"
    end
    local db, db_err = sql.get(consts.db_id())
    if db_err then return false, "db unavailable: " .. tostring(db_err) end

    local rows, q_err = sql.builder.select("user_id")
        :from("app_users")
        :where("user_id = ?", user_id)
        :where("status = 'active'")
        :limit(1)
        :run_with(db)
        :query()
    db:release()

    if q_err then return false, "user lookup failed: " .. tostring(q_err) end
    if not rows or #rows == 0 then
        return false, "not an active user: " .. tostring(user_id)
    end
    return true, nil
end

function M.session_from_token(token)
    if not token or token == "" then return nil, "missing Authorization header" end

    local session, err = token_store.get(token)
    if err then return nil, err end
    if not session then return nil, "invalid token" end

    local ok, owner_err = M.verify_admin_user(session.identity)
    if not ok then return nil, consts.config_error_message(owner_err) end
    local _, actor_err = M.admin_actor(session)
    if actor_err then return nil, actor_err end
    return session, nil
end

function M.session_from_request(req)
    local token = M.extract_token(req)
    return M.session_from_token(token)
end

function M.admin_actor(session, via)
    local identity = session and session.identity
    if type(identity) ~= "string" or identity == "" then
        error("admin_actor: session.identity missing — refuse to synthesize an anonymous actor")
    end
    local meta = {
        via = via or "mcp",
        token_label = session and session.label or "env",
    }
    -- Token reads create a new request session; checks reuse this live snapshot.
    if session._host_groups_resolved then
        meta.security_groups = session._host_security_groups
        return security.new_actor(identity, meta)
    end
    local resolver, config_err = config.mcp_group_resolver()
    local function resolution_error(message, kind)
        return errors.new({
            message = "MCP host group resolution failed: " .. tostring(message),
            kind = kind or errors.UNAVAILABLE,
            details = { code = "KEEPER_MCP_GROUP_RESOLUTION_FAILED" },
        })
    end
    if config_err then return nil, resolution_error(config.error_message(config_err)) end
    if resolver ~= "" then
        local result, err = funcs.call(resolver, { id = identity })
        if err then return nil, resolution_error(err) end
        if type(result) ~= "table" or type(result.active) ~= "boolean" or type(result.groups) ~= "table" then
            return nil, resolution_error("resolver must return {active, groups}")
        end
        if not result.active then
            return nil, resolution_error("subject is inactive", errors.PERMISSION_DENIED)
        end
        local count = 0
        for key, group in pairs(result.groups) do
            if type(key) ~= "number" or key < 1 or key ~= math.floor(key)
                or type(group) ~= "string" or group == "" then
                return nil, resolution_error("groups must be an array of non-empty strings")
            end
            count = count + 1
        end
        for index = 1, count do
            if result.groups[index] == nil then
                return nil, resolution_error("groups must be a contiguous array")
            end
        end
        meta.security_groups = result.groups
    end
    session._host_security_groups = meta.security_groups
    session._host_groups_resolved = true
    return security.new_actor(identity, meta)
end

function M.admin_scope()
    local scope_id, config_err = admin_scope_id()
    if not scope_id then return nil, consts.config_error_message(config_err) end

    local scope, err = security.named_scope(scope_id)
    if err then return nil, "named_scope failed: " .. tostring(err) end
    return scope, nil
end

function M.session_scope(session)
    local scope_id = MCP_SESSION_SCOPE
    if authorizer.is_root(session) then
        scope_id = MCP_ROOT_SCOPE
    end

    local scope, err = security.named_scope(scope_id)
    if err then return nil, "named_scope failed: " .. tostring(err) end
    return scope, nil
end

function M.admin_failure(err)
    if type(err) == "table" and type(err.code) == "string" and
        err.code:find("KEEPER_CONFIG_", 1, true) == 1 then
        return 503, {
            success = false,
            code = err.code,
            error = "Keeper configuration incomplete",
            details = err,
        }
    end
    if errors.is(err, errors.UNAVAILABLE) then
        -- Named here: a logger named while the library loads writes nothing from an endpoint.
        logger:named("keeper.mcp.auth"):error("administrator check failed", { error = tostring(err) })
        return 503, {
            success = false,
            code = ADMIN_LOOKUP_FAILED,
            error = "Keeper could not check the administrator account",
        }
    end
    return 403, {
        success = false,
        code = "FORBIDDEN",
        error = "Admin required",
        details = err,
    }
end

function M.admin_identity(session, via)
    local actor, actor_err = M.admin_actor(session, via)
    if actor_err then return nil, nil, actor_err end
    local scope, err = M.session_scope(session)
    if err then return nil, nil, err end
    return actor, scope, nil
end

function M.session_allows(session, action, resource)
    if type(action) ~= "string" or action == "" then
        return false, "security action required"
    end
    if type(session) ~= "table" or type(session.identity) ~= "string" or session.identity == "" then
        return false, "MCP session identity required"
    end
    local ok, actor_or_err, actor_err = pcall(M.admin_actor, session, "mcp.security")
    if not ok then return false, actor_or_err end
    if actor_err then return false, actor_err end
    local actor = actor_or_err
    if not actor then return false, actor_err end
    local scope, err = M.session_scope(session)
    if err then return false, err end
    local result = scope:evaluate(actor, action, resource or "")
    if result == "allow" then return true end
    return false, "native security denied " .. action .. " on " .. tostring(resource or "")
end

-- admin_call builds an executor bound to the synthesized session actor/scope
-- and invokes a registry function. Centralizes the funcs.new +
-- with_actor/with_scope/with_context chain used by handler.lua and meta.lua.
function M.admin_call(session, via, fn_id, args, context)
    if type(fn_id) ~= "string" or fn_id == "" then
        return nil, "function id is required"
    end

    local actor, scope, ident_err = M.admin_identity(session, via)
    if ident_err then return nil, ident_err end

    local executor, err = funcs.new()
    if err then return nil, "funcs.new failed: " .. tostring(err) end

    -- Only the UI tool receives this opaque binding. Include the live host
    -- groups and effective MCP authority so changes invalidate browser reuse.
    if fn_id == "keeper.components.tools:ui" and type(args) == "table" and
        (args.action == "goto" or args.action == "goto_url" or args.action == "open") then
        context = context or {}
        context.keeper_ui_binding = nil
        if session.mcp_session_id and session.token then
            local meta = actor:meta()
            local material, encode_err = json.encode({
                "keeper.ui.v1", session.token, session.mcp_session_id, actor:id(),
                meta.via, meta.token_label, meta.security_groups or {}, session.scopes or {},
                authorizer.is_root(session), config.auth_token_store(),
            })
            if not material then return nil, encode_err end
            local binding, hash_err = hash.sha256(material)
            if not binding then return nil, hash_err end
            context.keeper_ui_binding = binding
        end
    end
    local bound = executor:with_actor(actor):with_scope(scope)
    if context and next(context) then
        bound = bound:with_context(context)
    end

    local result, call_err = bound:call(fn_id, args or {})
    if call_err then return nil, call_err end
    return result, nil
end

return M
