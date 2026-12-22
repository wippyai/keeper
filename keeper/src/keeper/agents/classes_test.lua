local test = require("test")
local classes = require("classes")

local function define_tests()
    test.describe("classes of an entry", function()
        test.it("reads one word and a list alike", function()
            for _, case in ipairs({
                { meta = { class = "public" }, words = { "public" } },
                { meta = { class = { "public", "keeper" } }, words = { "public", "keeper" } },
                { meta = {}, words = {} },
                { words = {} },
            }) do
                local words, fault = classes.list(case.meta)
                test.is_nil(fault)
                test.eq(table.concat(words, ","), table.concat(case.words, ","))
            end
        end)

        test.it("names the fault of any other declaration and keeps the words", function()
            local words, fault = classes.list({ class = 7 })
            test.eq(#words, 0)
            test.eq(fault, "class is one word or a list of words, got number")

            words, fault = classes.list({ class = { "public", 7 } })
            test.eq(table.concat(words, ","), "public")
            test.eq(fault, "class is one word or a list of words")

            words, fault = classes.list({ class = { name = "public" } })
            test.eq(#words, 0)
            test.eq(fault, "class is one word or a list of words")
        end)

        test.it("finds whole words only", function()
            test.is_true(classes.has({ class = "public" }, "public"))
            test.is_true(classes.has({ class = { "keeper", "public" } }, "public"))
            test.is_true(classes.has({ class = { "public", "keeper" } }, "keeper"))
            test.is_false(classes.has({ class = { "public", "keeper" } }, "internal"))
            test.is_false(classes.has({ class = "public_beta" }, "public"))
            test.is_false(classes.has(nil, "public"))
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
