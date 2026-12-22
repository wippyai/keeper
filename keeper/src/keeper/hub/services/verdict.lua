local M = {}

type ServiceState = { id: string, status: string, details: string? }
type Before = { running: { string }, automatic: { string } }
type After = { states: { ServiceState }, automatic: { string }, declared: { [string]: boolean } }

local function set_of(ids: { string }): { [string]: boolean }
    local set = {}
    for _, id in ipairs(ids) do set[id] = true end
    return set
end

-- A service that is starting has its own retry policy and is on its way. One
-- that exited without details completed its work.
local function is_down(state: ServiceState?): boolean
    if not state then return true end
    if state.status == "running" or state.status == "starting" then return false end
    return not (state.status == "exited" and state.details == nil)
end

-- The services the change left down, sorted: those that ran before it and are
-- still declared, and those it added that start automatically.
function M.stopped(before: Before, after: After): { string }
    local states: { [string]: ServiceState } = {}
    for _, state in ipairs(after.states) do states[state.id] = state end

    local expected = {}
    for _, id in ipairs(before.running) do
        if after.declared[id] then expected[id] = true end
    end
    local known = set_of(before.automatic)
    for _, id in ipairs(after.automatic) do
        if not known[id] then expected[id] = true end
    end

    local stopped = {}
    for id in pairs(expected) do
        if is_down(states[id]) then stopped[#stopped + 1] = id end
    end
    table.sort(stopped)
    return stopped
end

return M
