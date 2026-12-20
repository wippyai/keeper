local test = require("test")
local time = require("time")
local registry = require("registry")
local hub = require("hub_service")

local function stats(samples)
    table.sort(samples)
    local n = #samples
    return string.format("median=%.2fms worst=%.2fms best=%.2fms", samples[math.floor(n / 2) + 1], samples[n], samples[1])
end

local function measure(runs, fn)
    local samples = {}
    for i = 1, runs do
        local started = time.now():unix_nano()
        fn()
        samples[i] = (time.now():unix_nano() - started) / 1e6
    end
    return stats(samples)
end

local function define_tests()
    describe("bench", function()
        it("list_dependencies cost", function()
            local last
            local all = measure(50, function()
                local out, err = hub.list_dependencies({})
                test.is_nil(err)
                last = out
            end)
            local version = measure(50, function() registry.current_version() end)
            local snap = measure(50, function() registry.snapshot():state() end)
            local entries = #registry.snapshot():state().entries
            error(string.format("BENCH list_dependencies %s | current_version %s | snapshot_state %s | registry_entries=%d modules=%d deps=%d",
                all, version, snap, entries, last.module_count, last.count))
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
