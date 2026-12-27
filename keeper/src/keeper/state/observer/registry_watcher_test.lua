local test = require("test")
local watcher = require("registry_watcher")
local consts = require("consts")

local mocked = {}
local function mock(path, replacement)
    test.mock(path, replacement)
    mocked[#mocked + 1] = path
end

local function restore()
    for i = #mocked, 1, -1 do test.restore_mock(mocked[i]) end
    mocked = {}
end

local function define_tests()
    describe("Registry watcher", function()
        test.after_each(restore)

        it("hands the change to the state orchestrator and returns without waiting for the rebuild", function()
            local sent = {}
            mock("process.send", function(to, topic, body)
                sent[#sent + 1] = { to = to, topic = topic, body = body }
                return true
            end)
            mock("channel.select", function()
                error("the observer waited for the state orchestrator")
            end)

            local changeset = { { kind = "entry.create", entry = { id = "test:entry", kind = "ns.dependency" } } }
            local result = watcher.run({
                changeset = changeset,
                result = { success = true, version = 7 },
                request_id = "request-1",
                user_id = "user-1",
            })

            test.is_true(result.success)
            test.eq(#sent, 1)
            test.eq(sent[1].to, consts.PROCESS_NAMES.ORCHESTRATOR)
            test.eq(sent[1].topic, consts.TOPICS.REGISTRY_CHANGE)
            test.eq(sent[1].body.version, 7)
            test.eq(sent[1].body.changeset, changeset)
            test.eq(sent[1].body.request_id, "request-1")
            test.eq(sent[1].body.is_version_operation, false)
            test.is_nil(sent[1].body.respond_to)
        end)

        it("marks a change without a changeset as a version operation", function()
            local sent = {}
            mock("process.send", function(_, _, body)
                sent[#sent + 1] = body
                return true
            end)

            local result = watcher.run({ result = { success = true, version = 9 } })

            test.is_true(result.success)
            test.eq(#sent, 1)
            test.is_true(sent[1].is_version_operation)
        end)

        it("retries briefly when the orchestrator is restarting across an upgrade", function()
            local attempts = 0
            mock("process.send", function()
                attempts = attempts + 1
                return attempts >= 3
            end)

            local result = watcher.run({
                changeset = {},
                result = { success = true, version = 5 },
                _retry_delays = { "1ms", "1ms", "1ms" },
            })

            test.is_true(result.success)
            test.eq(attempts, 3)
        end)

        it("fails when the orchestrator cannot be reached", function()
            mock("process.send", function() return false end)

            local result = watcher.run({
                changeset = {},
                result = { success = true, version = 3 },
                _retry_delays = {},
            })

            test.is_false(result.success)
        end)

        it("sends nothing for an operation that failed", function()
            local sends = 0
            mock("process.send", function()
                sends = sends + 1
                return true
            end)

            local result = watcher.run({ changeset = {}, result = { success = false, error = "rejected" } })

            test.is_true(result.success)
            test.eq(sends, 0)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
