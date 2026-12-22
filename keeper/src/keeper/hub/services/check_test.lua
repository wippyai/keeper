local services = require("services")
local system = require("system")
local test = require("test")

local function listed(ids, wanted)
    for _, id in ipairs(ids) do
        if id == wanted then return true end
    end
    return false
end

local function define_tests()
    test.describe("the service check in a running application", function()
        test.it("finds the running services and no stopped one when nothing changed, again and again", function()
            for _ = 1, 3 do
                local earlier, running_err = services.running()
                test.is_nil(running_err)
                test.is_true(listed(earlier.running, "keeper.gov.service:central.service"))
                local stopped, stopped_err = services.stopped_since(earlier)
                test.is_nil(stopped_err)
                test.eq(table.concat(stopped, ","), "")
            end
        end)

        test.it("knows every service that starts automatically from the supervisor", function()
            local earlier, running_err = services.running()
            test.is_nil(running_err)
            local stopped, stopped_err = services.stopped_since({ running = {}, automatic = {} })
            test.is_nil(stopped_err)
            test.eq(table.concat(stopped, ","), "")
            test.is_true(#earlier.automatic > 0)
        end)

        test.it("starts no service but its own", function()
            local host, host_err = system.supervisor.state("keeper.hub.services:turn_host")
            test.is_nil(host_err)
            local earlier, running_err = services.running()
            test.is_nil(running_err)
            test.eq(host.status, "running")
            local _, stopped_err = services.stopped_since(earlier)
            test.is_nil(stopped_err)
            local again, again_err = system.supervisor.state("keeper.hub.services:turn_host")
            test.is_nil(again_err)
            test.eq(again.started_at, host.started_at)
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
