local test = require("test")
local state_client = require("state_client")
local consts = require("state_consts")

local mocked = {}
local function mock(path, replacement)
    test.mock(path, replacement)
    mocked[#mocked + 1] = path
end

local function restore()
    for i = #mocked, 1, -1 do test.restore_mock(mocked[i]) end
    mocked = {}
end

-- The mocks stand only for the call under test; the test runner uses the same channels.
local function wait_synced(...)
    local version, err = state_client.wait_synced(...)
    restore()
    return version, err
end

local function define_tests()
    describe("State client wait_synced", function()
        test.after_each(restore)

        it("returns the version the state reached", function()
            local sent
            mock("process.send", function(_, _, body)
                sent = body
                return true
            end)
            mock("channel.select", function() return { channel = "orchestrator", value = { success = true, version = 12 } } end)

            local version, err = wait_synced(12)

            test.is_nil(err)
            test.eq(version, 12)
            test.eq(sent.operation, consts.OPERATIONS.WAIT_SYNCED)
            test.eq(sent.version, 12)
        end)

        it("says the state view is still catching up when the reader's wait ends", function()
            mock("process.send", function() return true end)

            local version, err = wait_synced(12, "50ms")

            test.is_nil(version)
            test.is_true(err:find("still catching up", 1, true) ~= nil)
            test.is_true(err:find("12", 1, true) ~= nil)
        end)

        it("reports the orchestrator's reason when the state cannot be rebuilt", function()
            mock("process.send", function() return true end)
            mock("channel.select", function()
                return { channel = "orchestrator", value = { success = false, error = "state synchronization failed: write failed" } }
            end)

            local version, err = wait_synced(12)

            test.is_nil(version)
            test.eq(err, "state synchronization failed: write failed")
        end)

        it("requires a version", function()
            local version, err = wait_synced(nil)
            test.is_nil(version)
            test.not_nil(err)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
