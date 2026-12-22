local test = require("test")
local funcs = require("funcs")

local FN_ID = "keeper.develop:implement_task"

local function call_fn(args)
    return funcs.new():call(FN_ID, args or {})
end

local function define_tests()
    test.describe("keeper.develop:implement_task", function()
        test.it("errors when task is missing", function()
            local out, err = call_fn({ agent_id = "any" })
            test.is_nil(out)
            test.not_nil(err)
            test.is_true(tostring(err):find("task required") ~= nil)
        end)

        test.it("errors when task is empty string", function()
            local out, err = call_fn({ task = "", agent_id = "any" })
            test.is_nil(out)
            test.not_nil(err)
            test.is_true(tostring(err):find("task required") ~= nil)
        end)

        test.it("errors when agent_id is missing", function()
            local out, err = call_fn({ task = "do something" })
            test.is_nil(out)
            test.not_nil(err)
            test.is_true(tostring(err):find("agent_id required") ~= nil)
        end)

        test.it("errors when task_id is not set in ctx", function()
            -- Running outside a task phase — ctx.task_id is absent.
            local out, err = call_fn({
                task     = "implement x",
                agent_id = "keeper.develop.context:test_target",
            })
            test.is_nil(out)
            test.not_nil(err)
            test.is_true(
                tostring(err):find("no task_id in ctx", 1, true) ~= nil,
                "error should name the missing task_id"
            )
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
