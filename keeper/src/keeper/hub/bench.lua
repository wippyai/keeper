local test = require("test")
local time = require("time")
local hub = require("hub_service")

local function define_tests()
    describe("bench", function()
        it("list_dependencies cost", function()
            local runs = 50
            local samples = {}
            local last
            for i = 1, runs do
                local started = time.now():unix_nano()
                local out, err = hub.list_dependencies({})
                samples[i] = (time.now():unix_nano() - started) / 1e6
                test.is_nil(err)
                last = out
            end
            table.sort(samples)
            print(string.format("BENCH list_dependencies runs=%d median=%.1fms worst=%.1fms best=%.1fms modules=%d deps=%d",
                runs, samples[math.floor(runs / 2) + 1], samples[runs], samples[1], last.module_count, last.count))
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
