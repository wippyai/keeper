local channel = require("channel")
local events = require("events")
local registry = require("registry")
local system = require("system")
local time = require("time")

local M = {}

local DEFAULT_STOP_LIMIT = "10s"

type Deps = { registry: any?, system: any?, events: any?, time: any? }

local function automatic(deps: any)
    local entries, find_err = deps.registry.find({})
    if not entries then return nil, find_err end
    local declared, ids = {}, {}
    for _, entry in ipairs(entries) do
        local lifecycle = type(entry.data) == "table" and entry.data.lifecycle or nil
        declared[entry.id] = type(lifecycle) == "table" and lifecycle or {}
        if type(lifecycle) == "table" and lifecycle.auto_start == true then ids[entry.id] = true end
    end
    return { declared = declared, ids = ids }, nil
end

local function with_defaults(deps: Deps?)
    local given: any = deps or {}
    return {
        registry = given.registry or registry, system = given.system or system,
        events = given.events or events, time = given.time or time,
    }
end

-- The services that run now and those that start automatically, to be given to
-- stopped_since after a registry change.
function M.running(given: Deps?)
    local deps = with_defaults(given)
    local found, find_err = automatic(deps)
    if not found then return nil, find_err end
    local states, states_err = deps.system.supervisor.states()
    if not states then return nil, states_err end
    local running = {}
    for _, state in ipairs(states) do
        if state.status == "running" then running[state.id] = true end
    end
    return { running = running, automatic = found.ids }, nil
end

-- A starting service is on its way under its own retry policy, an unknown one
-- waits for a dependency, and one that exited without details has completed.
local function is_up(state: any): boolean
    return state.status == "running" or state.status == "starting" or state.status == "unknown"
        or (state.status == "exited" and state.details == nil)
end

-- The expected services that are not up, by id, and whether the supervisor is
-- still at work on one of them: it is stopping, or not registered again yet. A
-- new entry counts once the supervisor holds it: not every kind that declares a
-- lifecycle is a service.
local function read(deps: any, expected: any)
    local states, states_err = deps.system.supervisor.states()
    if not states then return nil, false, states_err end
    local by_id = {}
    for _, state in ipairs(states) do by_id[state.id] = state end
    local down, moving = {}, false
    for id, ran in pairs(expected) do
        local state = by_id[id]
        if (state or ran) and not (state and is_up(state)) then
            down[id] = state and state.status or "missing"
            if down[id] == "missing" or down[id] == "stopping" then moving = true end
        end
    end
    return down, moving, nil
end

local function longest_stop_limit(deps: any, declared: any, down: any)
    local longest = assert(deps.time.parse_duration(DEFAULT_STOP_LIMIT))
    for id in pairs(down) do
        local limit = declared[id].stop_timeout
        local parsed = limit ~= nil and deps.time.parse_duration(limit) or nil
        if parsed and parsed:nanoseconds() > longest:nanoseconds() then longest = parsed end
    end
    return longest
end

-- Follows the state events of the services that are down until each of them is
-- up or has failed, at most for the longest stop limit they declare.
local function settle(deps: any, expected: any, declared: any)
    local updates, subscribe_err = deps.events.subscribe("supervisor", "service.update")
    if not updates then return nil, subscribe_err end
    local received = updates:channel()
    local down, _, read_err = read(deps, expected)
    local limit = down and deps.time.after(longest_stop_limit(deps, declared, down))
    while down do
        local open = false
        for _, status in pairs(down) do
            if status ~= "failed" and status ~= "exited" then open = true end
        end
        if not open then break end
        local result = channel.select({ received:case_receive(), limit:case_receive() })
        if result.channel == limit or not result.ok then break end
        if down[result.value.path] then down, _, read_err = read(deps, expected) end
    end
    updates:close()
    return down, read_err
end

-- The sorted ids of the services that the changes since then left down: those
-- that ran before and are still declared, and new ones that start automatically.
function M.stopped_since(earlier: any, given: Deps?)
    local deps = with_defaults(given)
    local found, find_err = automatic(deps)
    if not found then return nil, find_err end
    local expected = {}
    for id in pairs(earlier.running) do
        if found.declared[id] then expected[id] = true end
    end
    for id in pairs(found.ids) do
        if not earlier.automatic[id] and not expected[id] then expected[id] = false end
    end
    local down, moving, read_err = read(deps, expected)
    if down and moving then down, read_err = settle(deps, expected, found.declared) end
    if not down then return nil, read_err end
    local stopped = {}
    for id in pairs(down) do stopped[#stopped + 1] = id end
    table.sort(stopped)
    return stopped, nil
end

return M
