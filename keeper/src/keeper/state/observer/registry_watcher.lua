local registry = require("registry")
local json = require("json")
local time = require("time")
local logger = require("logger")
local consts = require("consts")

local log = logger:named("state.observer.registry")

local function run(args)
    log:debug("Registry watcher received notification")

    if not args or not args.result then
        log:warn("Invalid arguments provided to registry watcher")
        return {success = false, message = "Invalid arguments"}
    end

    local changeset = args.changeset or {}
    local result = args.result
    local request_id = args.request_id or "unknown"
    local user_id = args.user_id

    if not result.success then
        log:debug("Skipping processing for failed operation", {
            request_id = request_id,
            user_id = user_id,
            error = result.error or "Unknown error"
        })
        return {success = true}
    end

    local is_version_operation = (#changeset == 0) or (result.is_version_operation == true)

    log:debug("Processing registry changes", {
        changeset_count = #changeset,
        version = result.version,
        request_id = request_id,
        user_id = user_id,
        is_version_operation = is_version_operation
    })

    local message = {
        changeset = changeset,
        version = result.version,
        timestamp = time.now():format("RFC3339Nano"),
        request_id = request_id,
        user_id = user_id,
        is_version_operation = is_version_operation
    }

    -- Retry briefly when the state orchestrator is restarting across a Keeper update.
    local retry_delays = type(args._retry_delays) == "table" and args._retry_delays
        or { "50ms", "100ms", "150ms", "200ms", "250ms", "250ms" }
    local ok = process.send(consts.PROCESS_NAMES.ORCHESTRATOR, consts.TOPICS.REGISTRY_CHANGE, message)
    if not ok and type(time.sleep) == "function" then
        for _, delay in ipairs(retry_delays) do
            time.sleep(delay)
            ok = process.send(consts.PROCESS_NAMES.ORCHESTRATOR, consts.TOPICS.REGISTRY_CHANGE, message)
            if ok then break end
        end
    end
    if not ok then
        log:error("Failed to send registry change to orchestrator", {
            request_id = request_id
        })
        return {
            success = false,
            message = "Failed to send registry change to orchestrator"
        }
    end

    log:debug("Registry changes handed to state orchestrator", {
        changeset_count = #changeset,
        version = result.version,
        request_id = request_id,
        is_version_operation = is_version_operation
    })

    return {success = true}
end

return {run = run}
