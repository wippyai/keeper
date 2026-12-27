local registry = require("registry")
local time = require("time")
local logger = require("logger")
local sql = require("sql")
local consts = require("consts")

local log = logger:named("state.service.orchestrator")

type RegistryChange = {
    kind: string?,
    id: string?,
    entry: unknown?,
}

local function check_database_empty(db)
    local check_query = "SELECT COUNT(*) as count FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"
    local result, err = db:query(check_query)
    if err then
        return nil, err
    end
    return (result[1] and result[1].count or 0) == 0
end

local function respond_to_changes(responses, result)
    for topic, from in pairs(responses) do
        process.send(from, topic, {
            success = result.success == true,
            error = result.error,
            message = result.success and "Registry changes synchronized" or "State synchronization failed",
            changes_made = result.changes_made,
            version = result.version
        })
    end
end

local function reply_to_waiter(waiter, body)
    process.send(waiter.from, waiter.respond_to, body)
end

local function synced_to(state, version, current_id)
    local synced = tonumber(state.last_sync_version)
    return state.database_ready and synced ~= nil and current_id ~= nil and synced <= current_id and synced >= version
end

local function is_idle(state)
    return state.reconcile_worker_pid == nil and state.sync_worker_pid == nil and state.pending_version == nil
end

local function fail_waiters(state, error_msg)
    for _, waiter in ipairs(state.waiters) do
        reply_to_waiter(waiter, { success = false, error = "state synchronization failed: " .. tostring(error_msg) })
    end
    state.waiters = {}
end

-- Answers the readers whose version the state reached; returns the highest version a reader still waits for.
local function release_waiters(state)
    local current_ver, ver_err = registry.current_version()
    local current_id = (not ver_err and current_ver) and tonumber(current_ver:id()) or nil
    if current_id == nil then
        fail_waiters(state, "failed to verify current registry version: " .. tostring(ver_err or "unavailable"))
        return nil
    end
    local remaining = {}
    local wanted = nil
    for _, waiter in ipairs(state.waiters) do
        if waiter.version > current_id then
            reply_to_waiter(waiter, {
                success = false,
                error = "registry version " .. tostring(waiter.version) .. " no longer exists (current: " .. tostring(current_id) .. ")",
            })
        elseif synced_to(state, waiter.version, current_id) then
            reply_to_waiter(waiter, { success = true, version = state.last_sync_version })
        else
            table.insert(remaining, waiter)
            if wanted == nil or waiter.version > wanted then wanted = waiter.version end
        end
    end
    state.waiters = remaining
    return wanted
end

local function spawn_reconciliation(state)
    if state.reconcile_worker_pid or state.sync_worker_pid then
        return
    end

    local from_version = state.database_ready and state.last_sync_version or nil
    state.database_ready = false
    log:debug("Spawning reconciliation worker", { version = state.pending_version, from_version = from_version })
    local args = from_version ~= nil and { from_version = from_version } or nil
    local pid, err = process.spawn_monitored("keeper.state.service:reconcile", consts.PROCESS_HOST, args)
    if not pid then
        log:error("Failed to spawn reconciliation worker", { error = err })
        respond_to_changes(state.pending_responses, { success = false, error = err })
        state.pending_responses = {}
        state.pending_version = nil
        fail_waiters(state, err)
        return
    end

    state.reconcile_worker_pid = pid
    state.worker_responses = state.pending_responses
    state.pending_responses = {}
    state.pending_version = nil
    state.pending_reconcile = false
    log:debug("Reconciliation worker spawned", { pid = pid })
end

local function spawn_sync_worker(state, changeset: {RegistryChange}, version, is_version_operation)
    log:debug("Spawning sync worker", {
        changeset_count = #changeset,
        version = version,
        is_version_operation = is_version_operation
    })

    local from_version = state.database_ready and state.last_sync_version or nil
    local pid, err = process.spawn_monitored(
        "keeper.state.service:sync",
        consts.PROCESS_HOST,
        {
            changeset = changeset,
            version = version,
            is_version_operation = is_version_operation,
            from_version = from_version,
        }
    )

    if not pid then
        log:error("Failed to spawn sync worker", { error = err })
        return false
    end

    state.sync_worker_pid = pid
    state.worker_responses = state.pending_responses
    state.pending_responses = {}
    state.pending_version = nil
    log:debug("Sync worker spawned", { pid = pid })
    return true
end

local function handle_worker_exit(state, event)
    local is_reconciliation = event.from == state.reconcile_worker_pid
    if not is_reconciliation and event.from ~= state.sync_worker_pid then
        return
    end
    local result = event.result and event.result.value
        or { success = false, error = event.result and event.result.error or "Unknown error" }

    if is_reconciliation then
        state.reconcile_worker_pid = nil
    else
        state.sync_worker_pid = nil
    end

    respond_to_changes(state.worker_responses, result)
    state.worker_responses = {}

    if result.success then
        state.database_ready = true
        state.last_sync_version = result.version
        state.last_sync_time = time.now():format("RFC3339Nano")
        log:debug("Registry state synchronized", {
            version = result.version,
            changes_made = result.changes_made
        })
        local wanted = release_waiters(state)
        local pending_num = tonumber(state.pending_version)
        if wanted ~= nil and (pending_num == nil or wanted > pending_num) then
            state.pending_version = wanted
        end
        if state.pending_reconcile or (state.pending_version ~= nil and state.pending_version ~= result.version) then
            if not state.upgrade_pending then
                spawn_reconciliation(state)
            end
        else
            respond_to_changes(state.pending_responses, result)
            state.pending_responses = {}
            state.pending_version = nil
            state.pending_reconcile = false
        end
    else
        local error_msg = tostring(result.error or "Unknown error")
        state.database_ready = false
        log:error("State synchronization failed", { error = error_msg })
        if is_reconciliation then
            if error_msg:find("no such table") then
                respond_to_changes(state.pending_responses, result)
                state.pending_responses = {}
                state.pending_version = nil
                state.pending_reconcile = false
                fail_waiters(state, error_msg)
                error("Tables not ready: " .. error_msg)
            end
            if state.pending_reconcile or state.pending_version ~= nil then
                state.pending_reconcile = false
                if not state.upgrade_pending then
                    log:info("Reconciliation failed with newer pending changes - retrying reconciliation")
                    spawn_reconciliation(state)
                end
            else
                respond_to_changes(state.pending_responses, result)
                state.pending_responses = {}
                state.pending_version = nil
                state.pending_reconcile = false
                fail_waiters(state, error_msg)
            end
        else
            log:info("Sync failure - triggering reconciliation")
            if not state.upgrade_pending then
                spawn_reconciliation(state)
            end
        end
    end
end

local function handle_get_state(state, from, request_id, respond_to)
    local current_version, err = registry.current_version()
    if err then
        log:error("Failed to get current registry version", { error = err })
        process.send(from, respond_to or consts.TOPICS.RESPONSE, {
            success = false,
            error = err,
            request_id = request_id
        })
        return
    end

    process.send(from, respond_to or consts.TOPICS.RESPONSE, {
        success = true,
        state = {
            registry = {
                current_version = current_version:id(),
                timestamp = time.now():format("RFC3339Nano")
            },
            state_system = {
                status = "running",
                pid = process.pid(),
                operation_in_progress = state.reconcile_worker_pid ~= nil or state.sync_worker_pid ~= nil,
                current_operation = state.reconcile_worker_pid and "reconciliation" or state.sync_worker_pid and "sync" or
                    nil,
                last_sync_version = state.last_sync_version,
                last_sync_time = state.last_sync_time,
                database_ready = state.database_ready,
                reconcile_worker_pid = state.reconcile_worker_pid,
                sync_worker_pid = state.sync_worker_pid
            }
        },
        request_id = request_id,
        timestamp = time.now():format("RFC3339Nano")
    })
end

local function handle_wait_synced(state, from, payload)
    local respond_to = payload.respond_to or consts.TOPICS.RESPONSE
    local version = tonumber(payload.version)
    if not version then
        process.send(from, respond_to, { success = false, error = "version parameter required" })
        return
    end
    local current, err = registry.current_version()
    if err or not current then
        process.send(from, respond_to, { success = false, error = "Failed to get current registry version: " .. tostring(err) })
        return
    end
    local current_id = tonumber(current:id())
    if not current_id or version > current_id then
        process.send(from, respond_to, { success = false, error = "registry version " .. tostring(version) .. " does not exist" })
        return
    end

    local waiter = { from = from, respond_to = respond_to, version = version }
    if synced_to(state, version, current_id) then
        reply_to_waiter(waiter, { success = true, version = state.last_sync_version })
        return
    end
    table.insert(state.waiters, waiter)
    -- Nobody notified the orchestrator of this version (or the last rebuild failed): rebuild up to the registry.
    if is_idle(state) then
        state.pending_version = version
        spawn_reconciliation(state)
    end
end

local function handle_sync_branch(state, from, payload)
    if not payload.branch or payload.branch == "" then
        local respond_to = payload.respond_to or consts.TOPICS.RESPONSE
        process.send(from, respond_to, {
            success = false,
            error = "Branch parameter required"
        })
        return
    end

    if not payload.entry_ids or type(payload.entry_ids) ~= "table" or #payload.entry_ids == 0 then
        local respond_to = payload.respond_to or consts.TOPICS.RESPONSE
        process.send(from, respond_to, {
            success = false,
            error = "entry_ids parameter required (non-empty array)"
        })
        return
    end

    log:debug("Spawning sync_branch worker", {
        branch = payload.branch,
        entry_count = #payload.entry_ids
    })

    local worker_pid, err = process.spawn(
        "keeper.state.service:sync_branch",
        consts.PROCESS_HOST,
        { branch = payload.branch, entry_ids = payload.entry_ids }
    )

    if not worker_pid then
        log:error("Failed to spawn sync_branch worker", { error = err })
        local respond_to = payload.respond_to or consts.TOPICS.RESPONSE
        process.send(from, respond_to, {
            success = false,
            error = "Failed to spawn worker: " .. err
        })
        return
    end

    local respond_to = payload.respond_to or consts.TOPICS.RESPONSE
    process.send(from, respond_to, {
        success = true,
        message = "Branch sync initiated",
        worker_pid = worker_pid,
        branch = payload.branch,
        timestamp = time.now():format("RFC3339Nano")
    })
end

local function handle_registry_change(state, from, payload)
    local version = tonumber(payload.version) or payload.version
    local changeset: table = payload.changeset or {}
    local is_version_operation = payload.is_version_operation or false

    log:debug("Registry change notification", {
        version = version,
        changeset_count = #changeset,
        is_version_operation = is_version_operation
    })

    if is_version_operation then
        state.pending_version = version
        state.pending_reconcile = true
    else
        local pending_num = tonumber(state.pending_version)
        local incoming_num = tonumber(version)
        if state.pending_version == nil or incoming_num == nil or pending_num == nil or incoming_num > pending_num then
            state.pending_version = version
        end
    end
    if payload.respond_to then
        state.pending_responses[payload.respond_to] = from
    end

    if state.reconcile_worker_pid or state.sync_worker_pid then
        return
    end

    local last_synced = tonumber(state.last_sync_version)
    local incoming_version = tonumber(version)
    local is_nonconsecutive = last_synced ~= nil and incoming_version ~= nil and incoming_version ~= last_synced + 1

    if not state.database_ready or is_version_operation or is_nonconsecutive then
        spawn_reconciliation(state)
    elseif #changeset == 0 then
        state.last_sync_version = version
        state.last_sync_time = time.now():format("RFC3339Nano")
        release_waiters(state)
        respond_to_changes(state.pending_responses, { success = true, changes_made = false, version = version })
        state.pending_responses = {}
        state.pending_version = nil
    elseif not spawn_sync_worker(state, changeset :: {RegistryChange}, version, is_version_operation) then
        spawn_reconciliation(state)
    end
end

local function run(handover)
    log:info("Starting State System Orchestrator")

    if type(process.set_options) == "function" then
        local opted, opt_err = process.set_options({ upgradable = true })
        if opt_err or not opted then
            log:warn("Failed to enable upgradable option on state orchestrator", { error = opt_err })
        end
    end

    local pid, err = process.pid()
    if err then
        return nil, err
    end
    process.registry.register(consts.PROCESS_NAMES.ORCHESTRATOR, pid)

    local state = {
        database_ready = false,
        reconcile_worker_pid = nil,
        sync_worker_pid = nil,
        last_sync_version = nil,
        last_sync_time = nil,
        pending_version = nil,
        pending_reconcile = false,
        pending_responses = (type(handover) == "table" and type(handover.pending_responses) == "table") and handover.pending_responses or {},
        worker_responses = {},
        waiters = (type(handover) == "table" and type(handover.waiters) == "table") and handover.waiters or {},
        upgrade_pending = false,
    }

    local db, err = sql.get(consts.DATABASE.RESOURCE_ID)
    if err then
        log:error("Failed to connect to database", { error = err })
        return nil, "Failed to connect to database"
    end

    local is_empty, err = check_database_empty(db)
    db:release()

    if err then
        log:error("Failed to check database state", { error = err })
        return nil, "Failed to check database state"
    end

    local current_version, err = registry.current_version()
    if err then
        log:error("Failed to get current registry version", { error = err })
        return nil, "Failed to get current registry version"
    end

    state.pending_version = current_version:id()

    spawn_reconciliation(state)

    log:debug("Orchestrator initialized", {
        registry_version = current_version:id(),
        database_ready = state.database_ready
    })

    local inbox = process.inbox()
    local events = process.events()

    while true do
        local result = channel.select({
            inbox:case_receive(),
            events:case_receive()
        })

        if result.channel == inbox then
            local msg = result.value
            local topic = msg:topic()
            local payload = msg:payload():data()
            local from = msg:from()

            if topic == consts.TOPICS.COMMANDS then
                if payload.operation == consts.OPERATIONS.GET_STATE then
                    handle_get_state(state, from, payload.id, payload.respond_to)
                elseif payload.operation == consts.OPERATIONS.SYNC_BRANCH then
                    handle_sync_branch(state, from, payload)
                elseif payload.operation == consts.OPERATIONS.WAIT_SYNCED then
                    handle_wait_synced(state, from, payload)
                else
                    log:warn("Unknown operation", { operation = payload.operation, from = from })
                    process.send(from, payload.respond_to or consts.TOPICS.RESPONSE, {
                        success = false,
                        error = consts.ERRORS.UNKNOWN_OPERATION .. ": " .. tostring(payload.operation),
                        request_id = payload.id
                    })
                end
            elseif topic == consts.TOPICS.REGISTRY_CHANGE then
                handle_registry_change(state, from, payload)
            end
        elseif result.channel == events then
            local event = result.value

            if event.kind == process.event.EXIT then
                handle_worker_exit(state, event)
            elseif event.kind == process.event.OUTDATED then
                state.upgrade_pending = true
                if state.reconcile_worker_pid or state.sync_worker_pid then
                    log:debug("Code update received; draining active state worker before upgrade")
                end
            elseif event.kind == process.event.CANCEL then
                log:debug("Cancellation requested, shutting down")

                if state.reconcile_worker_pid then
                    process.terminate(state.reconcile_worker_pid)
                end
                if state.sync_worker_pid then
                    process.terminate(state.sync_worker_pid)
                end

                return {
                    status = "completed",
                    last_sync_version = state.last_sync_version
                }
            end
        end

        if state.upgrade_pending and not state.reconcile_worker_pid and not state.sync_worker_pid then
            log:info("Upgrading State System Orchestrator", {
                last_sync_version = state.last_sync_version,
                waiters = #state.waiters,
            })
            if #state.waiters > 0 or next(state.pending_responses) ~= nil then
                return process.upgrade(nil, {
                    waiters = state.waiters,
                    pending_responses = state.pending_responses,
                })
            end
            return process.upgrade()
        end
    end
end

return { run = run }
