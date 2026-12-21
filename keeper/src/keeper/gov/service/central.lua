local registry = require("registry")
local time = require("time")
local channel = require("channel")
local logger = require("logger")
local consts = require("consts")
local notify = require("notify")
local events_consts = require("events_consts")
local process = process

local log = logger:named("gov.service.central")

local PROCESS_NAME: string = tostring(consts.PROCESS_NAME)
local PROCESS_HOST: string = tostring(consts.PROCESS_HOST)
local TOPIC_RESPONSE: string = tostring(consts.TOPICS.RESPONSE)


local function response_topic(payload)
    if type(payload) == "table" and type(payload.respond_to) == "string" and payload.respond_to ~= "" then
        return payload.respond_to
    end
    return TOPIC_RESPONSE
end

local function propagate_version_change(old_version, new_version)
    notify.publish(events_consts.TOPICS.VERSION, {
        old_version = old_version,
        new_version = new_version,
        timestamp = time.now():unix()
    })

    log:debug("Propagated version change", {
        old_version = old_version,
        new_version = new_version
    })
end

local function init_state()
    return {
        current_version = nil,
        last_updated = nil,
        operation_in_progress = false,
        current_operation = nil,
        operation_start_time = nil,
        registry_changes_pending = false,
        filesystem_changes_pending = false,
        pending_operations = {},
        queue = {},
        draining = false,
        upgrade_pending = false,
        last_operation_type = nil,
        last_download_version = nil
    }
end

local function reply_to(payload, from, body)
    process.send(from, response_topic(payload), body)
end

local function handle_get_state(state, payload, from)
    log:debug("Handling get_state request", { requester = from, request_id = payload.id })

    local current_version, err = registry.current_version()
    if err then
        log:error("Failed to get current registry version", { error = err })
        reply_to(payload, from, {
            success = false,
            message = "Failed to get current registry version",
            error = err,
            request_id = payload.id,
        })
        return
    end

    reply_to(payload, from, {
        success = true,
        state = {
            registry = {
                current_version = current_version:id(),
                timestamp = time.now():unix(),
            },
            governance = {
                status = "running",
                pid = process.pid(),
                operation_in_progress = state.operation_in_progress,
                current_operation = state.current_operation,
                last_operation_type = state.last_operation_type,
                last_updated = state.last_updated,
            },
            changes = {
                filesystem_changes_pending = state.filesystem_changes_pending,
                registry_changes_pending = state.registry_changes_pending,
            },
        },
        request_id = payload.id,
        timestamp = time.now():unix(),
    })
end

local start_next

local function finalize_operation(state, worker_pid, operation, response)
    if operation.from and operation.respond_to then
        process.send(tostring(operation.from), tostring(operation.respond_to), response)
    end
    state.operation_in_progress = false
    state.current_operation = nil
    state.pending_operations[worker_pid] = nil
    start_next(state)
end

local function maybe_propagate_version(state, new_version)
    if not new_version or new_version == state.current_version then return end
    local old_version = state.current_version
    state.current_version = new_version
    propagate_version_change(old_version, new_version)
end

local function reject_busy(state, payload, from)
    local blocking = state.current_operation or payload.operation
    log:warn("Rejecting request - operation already in progress", {
        current_operation = blocking,
        requested = payload.operation,
        requester = from,
    })
    reply_to(payload, from, {
        success = false,
        message = consts.ERRORS.OPERATION_IN_PROGRESS .. ": " .. tostring(blocking),
        error = "Please try again later",
        request_id = payload.id,
    })
end

-- Spec describes one async governance operation. Fields:
--   operation      (consts.OPERATIONS.*)
--   worker_id      registry id of the worker process to spawn
--   worker_label   short label for log messages ("uploader", "changeset worker", ...)
--   spawn_payload  function(payload) -> table passed to process.spawn_monitored
--   extra_log      optional function(payload) -> table of extra "Starting" log fields
--   stage          optional stage tag stored on pending_operations (e.g. "upload")
local function start_operation(state, payload, from, spec)
    state.operation_in_progress  = true
    state.current_operation      = spec.operation
    state.operation_start_time   = time.now():unix()

    local start_fields = {
        requester  = from,
        request_id = payload.id,
        user_id    = payload.user_id,
    }
    if spec.extra_log then
        for k, v in pairs(spec.extra_log(payload)) do start_fields[k] = v end
    end
    log:info("Starting " .. spec.operation .. " operation", start_fields)

    local worker_pid, err = process.spawn_monitored(
        spec.worker_id,
        PROCESS_HOST,
        spec.spawn_payload(payload)
    )
    if err then
        log:error("Failed to spawn " .. spec.worker_label, { error = err, requester = from })
        state.operation_in_progress = false
        state.current_operation     = nil
        reply_to(payload, from, {
            success = false,
            message = consts.ERRORS.WORKER_SPAWN_FAILED,
            error = err,
            request_id = payload.id,
        })
        return
    end

    local pending = {
        from         = from,
        request_id   = payload.id,
        operation    = spec.operation,
        start_time   = state.operation_start_time,
        respond_to   = payload.respond_to or consts.TOPICS.RESPONSE,
        user_id      = payload.user_id,
        options      = payload.options or {},
    }
    if spec.stage then pending.stage = spec.stage end
    state.pending_operations[worker_pid] = pending

    log:debug("Started " .. spec.worker_label, {
        worker_pid = worker_pid,
        host       = consts.PROCESS_HOST,
    })
end

-- An operation that arrives while another runs waits for its turn, in arrival order. A caller that stopped
-- waiting (its deadline passed) is answered instead of run, and a draining coordinator turns the request away.
local function dispatch_operation(state, payload, from, spec)
    if not state.operation_in_progress then
        start_operation(state, payload, from, spec)
        return
    end
    if state.draining then
        reject_busy(state, payload, from)
        return
    end
    state.queue[#state.queue + 1] = { payload = payload, from = from, spec = spec }
    log:info("Operation queued behind the running one", {
        current_operation = state.current_operation,
        requested = payload.operation,
        request_id = payload.id,
        queued = #state.queue,
    })
end

start_next = function(state)
    while not state.operation_in_progress and not state.draining and not state.upgrade_pending and state.queue and #state.queue > 0 do
        local queue = state.queue
        local entry = table.remove(queue, 1)
        local deadline = tonumber(entry.payload.deadline)
        if deadline and deadline <= time.now():unix() then
            reject_busy(state, entry.payload, entry.from)
        else
            start_operation(state, entry.payload, entry.from, entry.spec)
        end
    end
end

local function handover_queue(state)
    local waiting = state.queue
    state.queue = {}
    local queued = {}
    for _, entry in ipairs(waiting) do
        queued[#queued + 1] = { from = entry.from, payload = entry.payload }
    end
    return queued
end

local function reject_queued(state)
    local waiting = state.queue
    state.queue = {}
    for _, entry in ipairs(waiting) do reject_busy(state, entry.payload, entry.from) end
end

local function worker_payload(payload, extra)
    local out = {
        options    = payload.options or {},
        user_id    = payload.user_id,
        request_id = payload.id,
    }
    if extra then
        for k, v in pairs(extra) do out[k] = v end
    end
    return out
end

local function handle_upload(state, payload, from)
    dispatch_operation(state, payload, from, {
        operation     = consts.OPERATIONS.UPLOAD,
        worker_id     = "keeper.gov.service:upload",
        worker_label  = "uploader process",
        stage         = "upload",
        spawn_payload = function(p) return worker_payload(p) end,
    })
end

local function handle_download(state, payload, from)
    dispatch_operation(state, payload, from, {
        operation     = consts.OPERATIONS.DOWNLOAD,
        worker_id     = "keeper.gov.service:download",
        worker_label  = "downloader process",
        spawn_payload = function(p) return worker_payload(p) end,
    })
end

local function handle_apply_changes(state, payload, from)
    dispatch_operation(state, payload, from, {
        operation     = consts.OPERATIONS.APPLY_CHANGES,
        worker_id     = "keeper.gov.service:changeset",
        worker_label  = "changeset worker",
        spawn_payload = function(p) return worker_payload(p, { changeset = p.changeset }) end,
        extra_log     = function(p) return { changeset_count = #(p.changeset or {}) } end,
    })
end

local function handle_apply_version(state, payload, from)
    dispatch_operation(state, payload, from, {
        operation     = consts.OPERATIONS.APPLY_VERSION,
        worker_id     = "keeper.gov.service:changeset",
        worker_label  = "changeset worker",
        spawn_payload = function(p) return worker_payload(p, { version_id = p.version_id }) end,
        extra_log     = function(p) return { version_id = p.version_id } end,
    })
end

local function handle_command(state, payload, topic, from)
    local req_log = log:with({
        operation = payload.operation,
        request_id = payload.id,
        user_id = payload.user_id,
        from = from
    })

    req_log:debug("Received command")

    if payload.operation == consts.OPERATIONS.APPLY_CHANGES then
        handle_apply_changes(state, payload, from)
    elseif payload.operation == consts.OPERATIONS.APPLY_VERSION then
        handle_apply_version(state, payload, from)
    elseif payload.operation == consts.OPERATIONS.DOWNLOAD then
        handle_download(state, payload, from)
    elseif payload.operation == consts.OPERATIONS.UPLOAD then
        handle_upload(state, payload, from)
    elseif payload.operation == consts.OPERATIONS.GET_STATE then
        handle_get_state(state, payload, from)
    else
        req_log:warn("Unknown command operation")
        process.send(from, response_topic(payload), {
            success = false,
            error = consts.ERRORS.UNKNOWN_OPERATION .. ": " .. tostring(payload.operation),
            request_id = payload.id
        })
    end
end

local handlers = {
    __init = function(state)
        log:info("Initializing Registry Governance Service")

        local current_version, err = registry.current_version()
        if err then
            log:error("Failed to get current registry version", {
                error = err
            })
            return
        end

        state.current_version = current_version:id()
        state.last_updated = time.now():unix()
        state.last_download_version = current_version:id()

        log:info("Initial registry version", {
            version = state.current_version,
            timestamp = state.last_updated,
            process_host = consts.PROCESS_HOST
        })
    end,

    [consts.TOPICS.COMMANDS] = handle_command,

    __on_event = function(state, event)
        if event.kind == process.event.EXIT then
            local worker_pid = event.from
            local operation = state.pending_operations[worker_pid]

            if not operation then
                return
            end

            local now = time.now()
            local op_log = log:with({
                worker_pid = worker_pid,
                operation = operation.operation,
                request_id = operation.request_id,
                user_id = operation.user_id,
                duration_ms = now and (now:unix() - (tonumber(operation.start_time) or 0)) * 1000 or 0
            })

            op_log:debug("Worker completed")

            local result = nil
            local error_message = nil

            if event.result and event.result.value then
                result = event.result.value
            elseif event.result and event.result.error then
                error_message = event.result.error
                op_log:error("Worker failed", {
                    error = tostring(error_message)
                })
            end

            if result and result.error then
                result.message = result.error
            end

            -- Handle upload + changeset workflow
            if operation.stage == "upload" and result and result.success then
                -- Check if there are any changes to apply
                if result.changeset and #result.changeset > 0 then
                    op_log:info("Uploader process completed successfully, spawning changeset worker")

                    local changeset_worker_pid, err = process.spawn_monitored(
                        "keeper.gov.service:changeset",
                        PROCESS_HOST,
                        {
                            changeset = result.changeset,
                            options = operation.options or {},
                            user_id = operation.user_id,
                            request_id = operation.request_id
                        }
                    )

                    if err then
                        op_log:error("Failed to spawn changeset worker", { error = err })
                        finalize_operation(state, worker_pid, operation, {
                            success = false,
                            message = "Failed to apply changes: " .. err,
                            error = err,
                            request_id = operation.request_id,
                        })
                        return
                    end

                    state.pending_operations[changeset_worker_pid] = {
                        from = operation.from,
                        request_id = operation.request_id,
                        operation = operation.operation,
                        start_time = operation.start_time,
                        respond_to = operation.respond_to,
                        stage = "changeset",
                        upload_result = result,
                        user_id = operation.user_id,
                        options = operation.options
                    }

                    state.pending_operations[worker_pid] = nil
                    return
                else
                    -- No changes to apply, respond directly
                    op_log:info("Upload completed with no changes, responding directly")
                    finalize_operation(state, worker_pid, operation, {
                        success = true,
                        message = result.message or "No changes needed, filesystem and registry are in sync",
                        request_id = operation.request_id,
                        timestamp = now and now:unix() or 0,
                        stats = result.stats,
                        changeset = result.changeset or {},
                        details = result.details or {},
                    })
                    return
                end
            end

            -- Handle changeset completion (direct or from upload)
            if operation.stage == "changeset" then
                op_log:debug("Changeset worker completed")

                local upload_result = operation.upload_result or {}
                local response = {
                    success = result and result.success or false,
                    message = result and result.message or "Operation failed",
                    error = result and result.error or error_message or "Unknown error",
                    request_id = operation.request_id,
                    timestamp = now and now:unix() or 0,
                    changeset = result and result.changeset,
                    details = result and result.details,
                    warnings = result and result.warnings,
                }

                if result and result.success then
                    response.version = result.version
                    if upload_result.stats then response.stats = upload_result.stats end
                    if not response.details and upload_result.details then
                        response.details = upload_result.details
                    end

                    state.filesystem_changes_pending = false
                    state.registry_changes_pending   = true
                    state.last_operation_type        = "upload"

                    maybe_propagate_version(state, result.version)
                end

                finalize_operation(state, worker_pid, operation, response)
                return
            end

            -- Handle direct operations (changeset, download)
            local response = {
                success = result and result.success or false,
                message = result and result.message or "Operation failed",
                request_id = operation.request_id,
                timestamp = now and now:unix() or 0,
                changeset = result and result.changeset,
                details = result and result.details,
                warnings = result and result.warnings,
            }

            if result and result.success then
                if operation.operation == consts.OPERATIONS.APPLY_CHANGES then
                    response.version = result.version
                    state.registry_changes_pending = true
                    maybe_propagate_version(state, result.version)
                elseif operation.operation == consts.OPERATIONS.APPLY_VERSION then
                    response.version = result.version
                    maybe_propagate_version(state, result.version)
                elseif operation.operation == consts.OPERATIONS.DOWNLOAD then
                    response.stats    = result.stats
                    response.version  = result.version
                    response.file_ops = result.file_ops
                    state.registry_changes_pending = false
                    state.last_download_version    = state.current_version
                    state.last_operation_type      = "download"
                end
            end

            op_log:debug("Sending response", {
                success    = response.success,
                respond_to = operation.respond_to,
            })
            finalize_operation(state, worker_pid, operation, response)
        end
    end,

}

local function replay_handover(state, handover)
    if type(handover) ~= "table" or type(handover.queue) ~= "table" then return end
    for _, entry in ipairs(handover.queue) do
        if type(entry) == "table" and type(entry.payload) == "table" and entry.from ~= nil then
            local deadline = tonumber(entry.payload.deadline)
            if deadline and deadline <= time.now():unix() then
                reject_busy(state, entry.payload, entry.from)
            else
                handle_command(state, entry.payload, consts.TOPICS.COMMANDS, entry.from)
            end
        end
    end
end

local function run_loop(handover)
    log:info("Starting Registry Governance Service")
    local opted, opt_err = process.set_options({ upgradable = true })
    if opt_err or not opted then
        log:error("Failed to enable upgradable process option", { error = opt_err })
        return nil, opt_err or "failed to enable upgradable process option"
    end
    process.registry.register(PROCESS_NAME)

    local state = init_state()

    -- Initialize
    handlers.__init(state)
    replay_handover(state, handover)

    local inbox = process.inbox()
    local events = process.events()

    while true do
        local result = channel.select({
            inbox:case_receive(),
            events:case_receive()
        })

        if not result.ok then
            break
        end

        if result.channel == inbox then
            local msg = result.value
            local topic = msg:topic()
            local payload = msg:payload():data()
            local from = msg:from()

            local handler = handlers[topic]
            if handler then
                handler(state, payload, topic, from)
            else
                log:warn("Unhandled topic", { topic = topic })
            end

        elseif result.channel == events then
            local event = result.value
            if event.kind == process.event.CANCEL then
                if not state.draining then
                    state.draining = true
                    reject_queued(state)
                    if next(state.pending_operations) then
                        log:info("Cancellation requested; draining active governance operation", {
                            pending_operations = 1,
                        })
                    end
                end
            elseif event.kind == process.event.OUTDATED then
                if not state.upgrade_pending then
                    state.upgrade_pending = true
                    if next(state.pending_operations) then
                        log:info("Code update received; draining active governance operation before upgrade", {
                            pending_operations = 1,
                        })
                    end
                end
            end
            handlers.__on_event(state, event)
        end

        -- Keep the response owner alive until its monitored worker exits so
        -- the caller receives the single normal completion response.
        if state.draining and not next(state.pending_operations) then
            log:info("Received cancellation request, shutting down...")
            log:info("Registry governance shutting down", {
                last_version = state.current_version
            })
            break
        elseif state.upgrade_pending and not next(state.pending_operations) then
            local queued = handover_queue(state)
            log:info("Upgrading registry governance coordinator", {
                last_version = state.current_version,
                queued = #queued,
            })
            if #queued > 0 then
                return process.upgrade(nil, { queue = queued })
            end
            return process.upgrade()
        end
    end

    return {
        status = "completed",
        last_version = state.current_version
    }
end

local function run_with(overrides)
    if not overrides then return run_loop() end

    local saved = {
        registry = registry,
        time = time,
        channel = channel,
        process = process,
    }
    registry = overrides.registry or registry
    time = overrides.time or time
    channel = overrides.channel or channel
    process = overrides.process or process

    local ok, result, err = pcall(run_loop, overrides.handover)
    registry = saved.registry
    time = saved.time
    channel = saved.channel
    process = saved.process
    if not ok then error(result) end
    return result, err
end

return {
    run = function(handover) return run_loop(handover) end,
    _run_with = run_with,
}
