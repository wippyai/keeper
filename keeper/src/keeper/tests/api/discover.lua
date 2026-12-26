local http = require("http")
local registry = require("registry")
local time = require("time")
local logger = require("logger")
local admin_http = require("admin_http")
local log = logger:named("keeper.tests.api.discover")

local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then
        return nil, "Failed to create HTTP context"
    end
    if not admin_http.require_admin(res) then return end

    local options = { ["meta.type"] = "test" }

    local group = req:query("group")
    if group and group ~= "" then
        options.group = group
    end

    local tests, err = registry.find(options)
    if err then
        log:error("failed to discover tests", { error = tostring(err) })
        res:set_status(500)
        res:set_content_type("application/json")
        res:write_json({ success = false, error = "Failed to discover tests" })
        return
    end

    local suites = {}
    local suite_set = {}
    for _, t in ipairs(tests or {}) do
        local suite = t.meta and t.meta.suite or "default"
        if not suite_set[suite] then
            suite_set[suite] = true
            table.insert(suites, suite)
        end
    end
    table.sort(suites)

    res:set_content_type("application/json")
    res:write_json({
        success = true,
        tests = tests or {},
        suites = suites,
        count = #(tests or {}),
        timestamp = time.now():unix()
    })
end

return { handler = handler }
