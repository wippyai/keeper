local test = require("test")
local verdict = require("verdict")

local function declared(...)
    local set = {}
    for _, id in ipairs({ ... }) do set[id] = true end
    return set
end

local function stopped(before, after)
    return table.concat(verdict.stopped(before, after), ",")
end

local function define_tests()
    test.describe("services an update left down", function()
        test.it("names a service that ran before in every state that is not running", function()
            for _, status in ipairs({ "failed", "stopped", "stopping", "unknown" }) do
                test.eq(stopped({ running = { "app:db" }, automatic = { "app:db" } }, {
                    states = { { id = "app:db", status = status } },
                    automatic = { "app:db" }, declared = declared("app:db"),
                }), "app:db", status)
            end
        end)

        test.it("names a service that ran before and is unknown to the supervisor", function()
            test.eq(stopped({ running = { "app:db" }, automatic = {} }, {
                states = {}, automatic = {}, declared = declared("app:db"),
            }), "app:db")
        end)

        test.it("names a new automatic service that never started, in order of the ids", function()
            test.eq(stopped({ running = { "app:db" }, automatic = { "app:db" } }, {
                states = { { id = "app:db", status = "failed", details = "store closed" } },
                automatic = { "app:db", "app:audit" }, declared = declared("app:db", "app:audit"),
            }), "app:audit,app:db")
        end)

        test.it("counts running and starting services as up", function()
            test.eq(stopped({ running = { "app:db", "app:web" }, automatic = { "app:db", "app:web" } }, {
                states = { { id = "app:db", status = "running" }, { id = "app:web", status = "starting", details = "attempt 2" } },
                automatic = { "app:db", "app:web" }, declared = declared("app:db", "app:web"),
            }), "")
        end)

        test.it("counts a completed service as up and one that gave up as down", function()
            test.eq(stopped({ running = {}, automatic = {} }, {
                states = { { id = "app:setup", status = "exited" }, { id = "app:worker", status = "exited", details = "restart intensity exceeded" } },
                automatic = { "app:setup", "app:worker" }, declared = declared("app:setup", "app:worker"),
            }), "app:worker")
        end)

        test.it("leaves out services that were down before the update", function()
            test.eq(stopped({ running = {}, automatic = { "app:mail" } }, {
                states = { { id = "app:mail", status = "failed" } },
                automatic = { "app:mail" }, declared = declared("app:mail"),
            }), "")
        end)

        test.it("leaves out services the update removed and new ones that start on demand", function()
            test.eq(stopped({ running = { "app:old" }, automatic = { "app:old" } }, {
                states = { { id = "app:tool", status = "stopped" } },
                automatic = {}, declared = declared("app:tool"),
            }), "")
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
