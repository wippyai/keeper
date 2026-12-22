local channel = require("channel")
local events = require("events")
local registry = require("registry")
local system = require("system")
local time = require("time")
local verdict = require("verdict")

local TURN = "keeper.hub.services:turn.service"

-- The supervisor bounds every start and stop itself; this limit only ends the
-- wait for a supervisor that answers no more.
local TURN_LIMIT = "5m"

local function declarations()
    local snapshot, snapshot_err = registry.snapshot()
    if not snapshot then return nil, snapshot_err end
    local entries, entries_err = snapshot:entries()
    if not entries then return nil, entries_err end
    local declared, automatic = {}, {}
    for _, entry in ipairs(entries) do
        local id = tostring(entry.id)
        local lifecycle = type(entry.data) == "table" and entry.data.lifecycle
        declared[id] = true
        if type(lifecycle) == "table" and lifecycle.auto_start == true then automatic[#automatic + 1] = id end
    end
    return { declared = declared, automatic = automatic }, nil
end

local function before()
    local found, found_err = declarations()
    if not found then return nil, found_err end
    local states, states_err = system.supervisor.states()
    if not states then return nil, states_err end
    local running = {}
    for _, state in ipairs(states) do
        if state.status == "running" then running[#running + 1] = state.id end
    end
    return { running = running, automatic = found.automatic }, nil
end

-- The supervisor takes registry changes and start requests from one queue. The
-- turn service has run once its request is reached, which is after the
-- supervisor has finished the change before it, accepted or rejected.
local function await_supervisor()
    local state, state_err = system.supervisor.state(TURN)
    if not state then return nil, state_err end
    local previous = state.last_update

    local updates, subscribe_err = events.subscribe("supervisor", "service.update")
    if not updates then return nil, subscribe_err end
    local sent, send_err = events.send("supervisor", "service.start", TURN)
    if not sent then
        updates:close()
        return nil, send_err
    end

    local received, limit = updates:channel(), time.after(TURN_LIMIT)
    while true do
        local result = channel.select({ received:case_receive(), limit:case_receive() })
        if result.channel == limit or not result.ok then
            updates:close()
            return nil, errors.new({ kind = errors.TIMEOUT, retryable = false,
                message = "the supervisor has not finished the change" })
        end
        if result.value.path == TURN then
            state, state_err = system.supervisor.state(TURN)
            if not state then
                updates:close()
                return nil, state_err
            end
            if state.status == "exited" and state.last_update ~= previous then
                updates:close()
                return true, nil
            end
        end
    end
end

local function stopped(earlier)
    local reached, reach_err = await_supervisor()
    if not reached then return nil, reach_err end
    local found, found_err = declarations()
    if not found then return nil, found_err end
    local states, states_err = system.supervisor.states()
    if not states then return nil, states_err end
    return verdict.stopped(earlier, {
        states = states, automatic = found.automatic, declared = found.declared,
    }), nil
end

-- run() returns what runs now; run(earlier) returns the ids of the services
-- that the changes since then left down.
local function run(earlier)
    if earlier == nil then return before() end
    return stopped(earlier)
end

return { run = run }
