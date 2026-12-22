local json = require("json")
local logger = require("logger")
local process = require("process")
local api_http = require("api_http")
local keeper_config = require("keeper_config")

local log = logger:named("keeper.hub.install")

local M = {}

M.WORKER = "keeper.hub.api:install_worker"

-- Held for the life of the worker and released by its exit, so a change that
-- arrives while another one is still finishing is rejected rather than interleaved.
M.LOCK_NAME = "keeper.hub.install"

-- Runs one change of the Hub dependencies in its own process and returns its
-- encoded response. A caller that goes away ends this function; the worker has
-- its own lifetime and finishes the change.
local function run_worker(operation, raw_body, opts, worker_id)
    local events = process.events()
    local worker, spawn_err = process.spawn_monitored(
        worker_id or M.WORKER, keeper_config.process_host(), operation, raw_body, opts)
    if not worker then
        return api_http.encoded_response(nil,
            { code = "INTERNAL", message = operation .. " worker: " .. tostring(spawn_err) })
    end

    while true do
        local event = events:receive()
        if event and event.kind == process.event.EXIT and event.from == worker then
            local response = event.result and event.result.value
            if response then return response end
            local reason = event.result and event.result.error or "no result"
            return api_http.encoded_response(nil,
                { code = "INTERNAL", message = operation .. " worker: " .. tostring(reason) })
        end
    end
end

-- Runs the change an HTTP request asks for and writes its response.
function M.respond(res, operation, raw_body, opts, worker_id)
    api_http.write_encoded_response(res, run_worker(operation, raw_body, opts, worker_id))
end

local function call(operation, args, opts, worker_id)
    local raw_body, encode_err = json.encode(args)
    if not raw_body then return nil, { code = "BAD_REQUEST", message = tostring(encode_err) } end
    return api_http.decoded_response(run_worker(operation, raw_body, opts, worker_id))
end

-- The same change for a caller in Lua, with the answers of the Hub service.
function M.install(args, opts, worker_id)
    return call("install", args, opts, worker_id)
end

function M.uninstall(args, opts, worker_id)
    return call("uninstall", args, opts, worker_id)
end

-- Runs in the worker. The returned response is the worker's exit result.
function M.serve(service, operation, raw_body, opts)
    local args, body_err = api_http.decode_json_body(raw_body)
    if not args then
        return api_http.encoded_response(nil, { code = "BAD_REQUEST", message = body_err })
    end

    if args.dry_run ~= true then
        local locked, lock_err = process.registry.register(M.LOCK_NAME)
        if not locked then
            if errors.is(lock_err, errors.ALREADY_EXISTS) then
                return api_http.encoded_response(nil, {
                    code = "CONFLICT",
                    message = "another Hub install is still running",
                })
            end
            return api_http.encoded_response(nil, {
                code = "INTERNAL",
                message = "install lock: " .. tostring(lock_err),
            })
        end
    end

    local result, service_err = service[operation](args, opts)
    if not result then
        log:error("Hub " .. operation .. " failed", { error = tostring(service_err), actor_id = opts.actor_id })
    end
    return api_http.encoded_response(result, service_err)
end

return M
