local test = require("test")
local manager = require("manager_tool")
local search = require("search_tool")

local ONE_WORD, FAULTY = "app.agent_classes:one_word", "app.agent_classes:faulty"

local function by_id(agents)
    local out = {}
    for _, agent in ipairs(agents) do out[agent.id] = agent end
    return out
end

local function define_tests()
    test.describe("agents that declare one class word", function()
        test.it("are found by the class and answer it as a list", function()
            local out, err = manager._list_agents({ class = "one_word_class", limit = 100 })
            test.is_nil(err)
            local found = by_id(out.agents)
            test.not_nil(found[ONE_WORD])
            test.eq(table.concat(found[ONE_WORD].class, ","), "one_word_class")
        end)

        test.it("are listed beside an agent whose class is faulty", function()
            local out, err = manager._list_agents({ namespace = "app.agent_classes", limit = 100 })
            test.is_nil(err)
            local found = by_id(out.agents)
            test.not_nil(found[ONE_WORD])
            test.not_nil(found[FAULTY])
            test.eq(#found[FAULTY].class, 0)
        end)

        test.it("are found by the agent search", function()
            local out = search.handler({ query = "", filters = { class = "one_word_class" } })
            test.eq(#out.results, 1)
            test.eq(out.results[1].id, ONE_WORD)
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
