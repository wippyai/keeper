-- SPDX-License-Identifier: MPL-2.0
local time = require("time")
local security_scan = require("security_scan")

local function run(request)
    local entries = {}
    for index = 1, 8 do
        entries[index] = { id = "acme.big:entry_" .. tostring(index), kind = "function.lua", source = string.rep("x", 32000) }
    end
    local calls = 0
    local scanner = security_scan.new({
        content_limit = 60000,
        planner = {
            plan_install = function() return { graph = { { module = "acme/big", version = "1.0.0" } } }, nil end,
            inspect_artifact = function() return { entries = entries }, nil end,
        },
        llm = {
            resolve_model = function() return true end,
            structured_output = function()
                calls = calls + 1
                if request.raise_chunk == calls then error("reviewer crashed") end
                time.sleep(tostring(request.delay_ms) .. "ms")
                return { result = { status = "warnings", summary = "ok", findings = {
                    { severity = "warning", title = "Finding " .. tostring(calls) },
                } } }, nil
            end,
        },
        time_budget_ms = request.time_budget_ms,
    }) :: any
    return scanner:scan({})
end

return { run = run }
