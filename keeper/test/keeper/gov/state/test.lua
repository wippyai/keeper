-- SPDX-License-Identifier: MPL-2.0
local test = require("test")
local registry = require("registry")
local json = require("json")
local http_client = require("http_client")
local sql = require("sql")
local security = require("security")
local api_test = require("api_test")

local ROOT = "app.gov_state:"
local ADMIN = "gov-state-admin"
local MEMBER = "gov-state-member"

local function ok(value, err)
    test.is_nil(err, tostring(err))
    test.not_nil(value)
    return value
end

local function create_accounts()
    local db = ok(sql.get("app:db"))
    for _, statement in ipairs({
        "CREATE TABLE IF NOT EXISTS app_users (user_id TEXT PRIMARY KEY, status TEXT NOT NULL)",
        "CREATE TABLE IF NOT EXISTS app_user_groups (user_id TEXT NOT NULL, group_id TEXT NOT NULL, PRIMARY KEY (user_id, group_id))",
        "INSERT INTO app_users (user_id, status) VALUES ('" .. ADMIN .. "', 'active') ON CONFLICT DO NOTHING",
        "INSERT INTO app_users (user_id, status) VALUES ('" .. MEMBER .. "', 'active') ON CONFLICT DO NOTHING",
        "INSERT INTO app_user_groups (user_id, group_id) VALUES ('" .. ADMIN .. "', 'app.security:admin') ON CONFLICT DO NOTHING",
        "INSERT INTO app_user_groups (user_id, group_id) VALUES ('" .. MEMBER .. "', 'app.security:user') ON CONFLICT DO NOTHING",
    }) do
        local _, err = db:execute(statement)
        test.is_nil(err, tostring(err))
    end
    db:release()
end

-- Both accounts carry the widest runtime scope, so only the account's role separates them.
local function sign_in(user_id)
    local store = ok(security.token_store(ROOT .. "tokens"))
    local scope = security.new_scope({ ok(security.policy(ROOT .. "allow")) })
    local token = ok(store:create(security.new_actor(user_id, {}), scope, { expiration = "5m" }))
    store:close()
    return token
end

local function read_state(path, token)
    local headers = {}
    if token then headers.Authorization = "Bearer " .. token end
    local response = ok(http_client.get(api_test.endpoint(path), { headers = headers, timeout = "10s" }))
    return response.status_code, ok(json.decode(response.body))
end

local function expect_refusal(body, message)
    test.is_false(body.success)
    test.eq(body.error, message)
    test.is_nil(body.registry)
    test.is_nil(body.syncer)
end

local function define_tests()
    describe("GET /keeper/sync/state", function()
        test.before_all(create_accounts)

        it("refuses a signed-in user who is not an administrator", function()
            local status, body = read_state("/gov-state/state", sign_in(MEMBER))
            test.eq(status, 403)
            expect_refusal(body, "Admin required")
        end)

        it("asks a caller without a sign-in to authenticate", function()
            local status, body = read_state("/gov-state-open/state")
            test.eq(status, 401)
            expect_refusal(body, "Authentication required")
        end)

        it("answers an administrator with the registry version and the syncer status", function()
            local status, body = read_state("/gov-state/state", sign_in(ADMIN))
            test.eq(status, 200)
            test.is_true(body.success)
            test.eq(body.registry.current_version, ok(registry.current_version()):id())
            test.eq(type(body.registry.timestamp), "number")
            test.eq(type(body.registry.has_changes), "boolean")
            test.eq(body.syncer.status, "running")
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
