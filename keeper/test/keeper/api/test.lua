-- SPDX-License-Identifier: MPL-2.0
local test = require("test")
local registry = require("registry")
local json = require("json")
local http_client = require("http_client")
local sql = require("sql")
local security = require("security")
local api_test = require("api_test")

local ADMIN = "keeper-api-admin"
local MEMBER = "keeper-api-member"
local TOKENS = "app:hub_scan_tokens"

-- The MCP transport authenticates with Keeper tokens of its own.
local TOKEN_ROUTER = "keeper.mcp:router"

type Route = { id: string, method: string, path: string }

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
local function sign_in(user_id: string): string
    local store = ok(security.token_store(TOKENS))
    local scope = security.new_scope({ ok(security.policy("app.keeper_api:allow")) })
    local token = ok(store:create(security.new_actor(user_id, {}), scope, { expiration = "10m" }))
    store:close()
    return token
end

local function routes(): { Route }
    local found: { Route } = {}
    for _, entry in ipairs(ok(registry.find({ [".kind"] = "http.endpoint" }))) do
        local router_id = entry.meta and entry.meta.router
        if entry.id:sub(1, 7) == "keeper." and router_id ~= TOKEN_ROUTER then
            local router = ok(registry.get(router_id))
            local path = entry.data.path:gsub(":[%w_]+", "probe"):gsub("{[%w_]+}", "probe")
            found[#found + 1] = {
                id = entry.id, method = entry.data.method,
                path = router.data.prefix:gsub("/+$", "") .. path,
            }
        end
    end
    table.sort(found, function(a: Route, b: Route) return a.id < b.id end)
    return found
end

local function call(route: Route, token: string?)
    local headers = { ["Content-Type"] = "application/json" }
    if token then headers.Authorization = "Bearer " .. token end
    local options = { headers = headers, timeout = "10s" }
    if route.method ~= "GET" then options.body = "{}" end
    return http_client.request(route.method, api_test.endpoint(route.path), options)
end

local function unexpected(token: string?, status: integer, code: string): { string }
    local found: { string } = {}
    for _, route in ipairs(routes()) do
        local response, err = call(route, token)
        local body = response and json.decode(response.body)
        if not response or response.status_code ~= status or type(body) ~= "table" or body.code ~= code then
            found[#found + 1] = route.id .. " " .. tostring(response and response.status_code or err)
        end
    end
    return found
end

local function define_tests()
    describe("Keeper's API", function()
        test.before_all(create_accounts)

        it("has endpoints in the registry", function()
            test.is_true(#routes() >= 100, "found " .. tostring(#routes()))
        end)

        it("refuses a signed-in user who is not an administrator on every endpoint", function()
            local found = unexpected(sign_in(MEMBER), 403, "FORBIDDEN")
            test.eq(#found, 0, table.concat(found, "\n"))
        end)

        it("asks a caller without a sign-in to authenticate on every endpoint", function()
            local found = unexpected(nil, 401, "UNAUTHORIZED")
            test.eq(#found, 0, table.concat(found, "\n"))
        end)

        it("answers an administrator", function()
            local response = ok(call({ id = "", method = "GET", path = "/api/keeper/registry/namespaces" }, sign_in(ADMIN)))
            test.eq(response.status_code, 200)
            test.is_true(ok(json.decode(response.body)).success)
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
