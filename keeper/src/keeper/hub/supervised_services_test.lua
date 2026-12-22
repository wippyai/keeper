local channel = require("channel")
local supervised_services = require("supervised_services")
local test = require("test")
local time = require("time")

local function service(id, stop_timeout)
    return { id = id, kind = "process.service", data = { lifecycle = { auto_start = true, stop_timeout = stop_timeout } } }
end

-- An application whose supervisor shows one reading after the other; the event
-- of a reading names the service that changed.
local function application(options)
    local app = { entries = options.entries, readings = options.readings, reading = 1, closed = 0 } :: any
    local updates = channel.new(16)
    app.deps = {
        registry = { find = function() return app.entries, nil end },
        system = { supervisor = { states = function()
            local states = {}
            for id, state in pairs(app.readings[app.reading]) do
                states[#states + 1] = type(state) == "table" and { id = id, status = state[1], details = state[2] }
                    or { id = id, status = state }
            end
            return states, nil
        end } },
        events = { subscribe = function(system, kind)
            app.subscribed = system .. " " .. kind
            return { channel = function() return updates end, close = function() app.closed = app.closed + 1 end }, nil
        end },
        time = {
            parse_duration = time.parse_duration,
            after = function(limit)
                app.limit = limit:milliseconds()
                local expired = channel.new(1)
                coroutine.spawn(function()
                    for _, path in ipairs(options.events or {}) do
                        app.reading = app.reading + 1
                        updates:send({ path = path })
                        time.sleep("5ms")
                    end
                    if options.expires then expired:send(true) end
                end)
                return expired
            end,
        },
    }
    return app
end

local BEFORE = { running = { ["app:db"] = true }, automatic = { ["app:db"] = true } }

local function stopped(app, earlier)
    local ids, err = supervised_services.stopped_since(earlier or BEFORE, app.deps)
    test.is_nil(err)
    return table.concat(ids, ",")
end

local function define_tests()
    test.describe("services a registry change left down", function()
        test.it("names a service that ran before and has failed, exited or stopped, from one reading", function()
            for _, state in ipairs({ { "failed", "store is closed" }, { "exited", "too many restarts" }, { "stopped" } }) do
                local app = application({ entries = { service("app:db") }, readings = { { ["app:db"] = state } } })
                test.eq(stopped(app), "app:db")
                test.is_nil(app.subscribed)
            end
        end)

        test.it("counts running, starting, waiting and completed services as up", function()
            for _, state in ipairs({ { "running" }, { "starting", "attempt 3" }, { "unknown" }, { "exited" } }) do
                local app = application({ entries = { service("app:db") }, readings = { { ["app:db"] = state } } })
                test.eq(stopped(app), "")
                test.is_nil(app.subscribed)
            end
        end)

        test.it("leaves out services that were down before, that the change removed, or that start on demand", function()
            local app = application({
                entries = { service("app:mail"), { id = "app:tool", kind = "process.service", data = { lifecycle = {} } } },
                readings = { { ["app:mail"] = "failed", ["app:tool"] = "stopped" } },
            })
            test.eq(stopped(app, { running = { ["app:old"] = true }, automatic = { ["app:mail"] = true, ["app:old"] = true } }), "")
        end)

        test.it("names a new service that failed and one that ran before and starts on demand now", function()
            local app = application({
                entries = { service("app:new"), { id = "app:db", kind = "process.service", data = {} } },
                readings = { { ["app:new"] = "failed", ["app:db"] = "failed" } },
            })
            test.eq(stopped(app), "app:db,app:new")
        end)

        test.it("waits for a service that is stopping until it runs again", function()
            local app = application({ entries = { service("app:db", "20s") }, events = { "app:other", "app:db", "app:db" },
                readings = { { ["app:db"] = "stopping" }, { ["app:db"] = "stopping" }, { ["app:db"] = "stopped" }, { ["app:db"] = "running" } } })
            test.eq(stopped(app), "")
            test.eq(app.subscribed, "supervisor service.update")
            test.eq(app.limit, 20000)
            test.eq(app.closed, 1)
        end)

        test.it("names a stopping service as soon as it has failed", function()
            local app = application({ entries = { service("app:db") }, events = { "app:db" },
                readings = { { ["app:db"] = "stopping" }, { ["app:db"] = { "failed", "store is closed" } } } })
            test.eq(stopped(app), "app:db")
            test.eq(app.closed, 1)
        end)

        test.it("names a service that is not back within its stop limit", function()
            local app = application({ entries = { service("app:db") }, expires = true, readings = { { ["app:db"] = "stopping" } } })
            test.eq(stopped(app), "app:db")
            test.eq(app.limit, 10000)
        end)

        test.it("leaves out a new entry whose kind the supervisor does not hold", function()
            local app = application({ entries = { service("app:db"), { id = "app:env", kind = "env.storage.memory",
                data = { lifecycle = { auto_start = true } } } }, readings = { { ["app:db"] = "running" } } })
            test.eq(stopped(app), "")
            test.is_nil(app.subscribed)
        end)

        test.it("names a service that ran before and is not registered again", function()
            local app = application({ entries = { service("app:db") }, expires = true, readings = { {} } })
            test.eq(stopped(app), "app:db")
        end)
    end)

    test.describe("services of the running application", function()
        test.it("finds every automatic service with the supervisor and none that is down", function()
            local earlier, running_err = supervised_services.running()
            test.is_nil(running_err)
            test.is_true(earlier.running["keeper.gov.service:central.service"])
            for _, since in ipairs({ earlier, { running = {}, automatic = {} } }) do
                local ids, err = supervised_services.stopped_since(since)
                test.is_nil(err)
                test.eq(table.concat(ids, ","), "")
            end
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
