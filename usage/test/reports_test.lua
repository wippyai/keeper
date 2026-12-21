-- SPDX-License-Identifier: MPL-2.0
local sql = require("sql")
local test = require("test")
local time = require("time")
local time_utils = require("time_utils")
local token_usage_repo = require("token_usage_repo")
local uuid = require("uuid")

-- A range that holds only the records of this test.
local START = 1760000400
local HOUR = 3600

local function range(hours: integer)
    local finish = START + hours * HOUR
    return {
        start_unix = START,
        end_unix = finish,
        start_iso = time.unix(START, 0):utc():format_rfc3339(),
        end_iso = time.unix(finish, 0):utc():format_rfc3339(),
    }
end

local function define_tests()
    test.describe("Keeper usage reports", function()
        local user = "usage-report-" .. uuid.v7()
        local ids = {}

        local function record(at: integer, model: string, prompt: integer, completion: integer, options: any?)
            options = options or {}
            options.timestamp = at
            local row, err = token_usage_repo.create(user, model, prompt, completion, options)
            test.is_nil(err)
            ids[#ids + 1] = row.usage_id
        end

        test.before_all(function()
            record(START + 60, "model-a", 500, 200, { thinking_tokens = 100, cache_read_tokens = 50 })
            record(START + 120, "model-b", 300, 150)
            record(START + 2 * HOUR + 60, "model-a", 40, 10)
        end)

        test.after_all(function()
            local db = assert(sql.get("app:db"))
            for _, id in ipairs(ids) do
                assert(db:execute("DELETE FROM token_usage WHERE usage_id = $1", { id }))
            end
            db:release()
        end)

        test.it("reports the tokens of each hour", function()
            local rows, err = time_utils.query_by_time(range(3), "hour")
            test.is_nil(err)
            local busy = {}
            for _, row in ipairs(rows) do
                test.eq(type(row.time_period), "string")
                if row.request_count > 0 then busy[#busy + 1] = row end
            end
            test.eq(#busy, 2)
            test.eq(busy[1].prompt_tokens, 800)
            test.eq(busy[1].completion_tokens, 350)
            test.eq(busy[1].total_tokens, 1150)
            test.eq(busy[1].request_count, 2)
            test.eq(busy[2].total_tokens, 50)
        end)

        test.it("reports the tokens of each day", function()
            local rows, err = time_utils.query_by_time(range(3), "day")
            test.is_nil(err)
            local total = 0
            for _, row in ipairs(rows) do total = total + row.total_tokens end
            test.eq(total, 1200)
        end)

        test.it("reports the summary, the models and the users of the same range", function()
            local summary, summary_err = time_utils.query_summary(range(3))
            test.is_nil(summary_err)
            test.eq(tonumber(summary.total_tokens), 1200)
            test.eq(tonumber(summary.request_count), 3)

            local models, models_err = time_utils.query_by_model(range(3))
            test.is_nil(models_err)
            test.eq(models[1].model_id, "model-a")
            test.eq(tonumber(models[1].total_tokens), 750)
            test.eq(tonumber(models[2].total_tokens), 450)

            local users, users_err = time_utils.query_by_user(range(3))
            test.is_nil(users_err)
            test.eq(users[1].user_id, user)
            test.eq(tonumber(users[1].total_tokens), 1200)
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
