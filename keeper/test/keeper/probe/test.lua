-- SPDX-License-Identifier: MPL-2.0
local test = require("test")
local funcs = require("funcs")
local security = require("security")

local SEEN = "/api/keeper-probe/seen"

local function probe(path)
    local policy, policy_err = security.policy("app.keeper_probe:allow")
    test.is_nil(policy_err)
    return funcs.new()
        :with_actor(security.new_actor("keeper-probe", {}))
        :with_scope(security.new_scope({ policy }))
        :call("keeper.agents.tools:test_endpoint", { method = "GET", path = path })
end

local function define_tests()
    test.describe("endpoint test tool", function()
        test.it("calls a path with one leading slash and its query", function()
            local result, err = probe(SEEN .. "?q=a%2Fb")
            test.is_nil(err, tostring(err))
            test.contains(result, "-> 200")
            test.contains(result, '"token":true')
            test.contains(result, '"query":"a/b"')
        end)

        test.it("names the expected form for a path without exactly one leading slash", function()
            for _, path in ipairs({
                "api/keeper-probe/seen",
                "@127.0.0.1:19097" .. SEEN,
                ".example.test" .. SEEN,
                "/" .. SEEN,
                "",
            }) do
                local result, err = probe(path)
                test.is_nil(result, path .. ": " .. tostring(result))
                test.contains(tostring(err), 'path must start with one "/"')
            end
        end)

        test.it("takes a backslash after the leading slash as part of the path", function()
            local result, err = probe("/\\example.test" .. SEEN)
            test.is_nil(err, tostring(err))
            test.contains(result, "-> 404")
        end)

        test.it("follows a redirect", function()
            local result, err = probe("/api/keeper-probe/away")
            test.is_nil(err, tostring(err))
            test.contains(result, "-> 200")
            test.contains(result, '"token":false')
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
