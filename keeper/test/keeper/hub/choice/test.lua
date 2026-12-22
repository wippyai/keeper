-- SPDX-License-Identifier: MPL-2.0
local planner = require("planner")
local registry = require("registry")
local test = require("test")

local KIND = "process.host"
local HOST = "app:processes"
local CONVERTER = "acme/converter"

local function plan(parameters, default)
    local service = planner.new() :: any
    local result, err = service:plan_requirements({ {
        module = "acme/choice", namespace = "acme.choice", version = "*", depth = 0, path = {}, direct = true,
        requirements = { { name = "host", default = default, meta = { value_kind = KIND }, targets = {} } },
    } }, parameters or {})
    test.is_nil(err, tostring(err))
    return result, result.requirements[1]
end

local function converter(versions)
    local items = {}
    for _, version in ipairs(versions) do items[#items + 1] = { version = version } end
    return planner.new({
        ownership = { new = function()
            return { selection_of = function() return nil, nil end }
        end },
        catalog = { versions = { list = function()
            return { items = items, total = #items, page_size = 100 }, nil
        end } },
    }) :: any
end

local function define_tests()
    test.describe("requirement choice from the registry", function()
        test.it("offers exactly the entries of the required kind and leaves the choice open", function()
            local expected = {}
            for _, entry in ipairs(assert(registry.find({ [".kind"] = KIND }))) do expected[entry.id] = true end
            test.is_true(expected[HOST])

            local result, row = plan()

            test.eq(row.value, "")
            test.is_true(row.missing)
            test.eq(#result.parameters, 0)
            test.is_true(#row.suggestions > 1)
            for _, suggestion in ipairs(row.suggestions) do
                test.is_true(expected[suggestion.value], tostring(suggestion.value))
                expected[suggestion.value] = nil
            end
            test.is_nil(next(expected))
        end)

        test.it("takes the declared default", function()
            local _, row = plan(nil, HOST)
            test.eq(row.value, HOST)
            test.eq(row.value_source, "default")
        end)

        test.it("takes the value the caller names", function()
            local _, row = plan({ { name = "acme.choice:host", value = HOST } })
            test.eq(row.value, HOST)
            test.eq(row.value_source, "provided")
        end)

        test.it("rejects an unknown entry and an entry of another kind", function()
            test.not_nil(registry.get("app:gateway"))
            for _, value in ipairs({ "app:absent", "app:gateway" }) do
                local result, row = plan({ { name = "acme.choice:host", value = value } })
                test.is_true(row.invalid)
                test.eq(#result.missing, 1)
                test.eq(#result.parameters, 0)
            end
        end)
    end)

    test.describe("version choice for an installed module", function()
        local constraints = { { constraint = ">=0.8.28", required_by = "acme/uploads" } }

        test.it("replaces an installed version below the required floor", function()
            local selected, err = converter({ "0.8.10", "0.8.11", "0.9.0" }):select_version_for_constraints(
                CONVERTER, constraints, nil, false, "0.8.10")
            test.is_nil(err, tostring(err))
            test.eq(selected.version, "0.9.0")
        end)

        test.it("accepts an installed version inside the required range", function()
            local selected, err = converter({ "0.8.10", "0.8.11", "0.9.0" }):select_version_for_constraints(
                CONVERTER, constraints, nil, false, "0.9.0")
            test.is_nil(err, tostring(err))
            test.eq(selected.version, "0.9.0")
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
