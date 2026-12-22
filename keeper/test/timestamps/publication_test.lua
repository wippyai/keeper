local api_test = require("api_test")
local funcs = require("funcs")
local gov_consts = require("gov_consts")
local http_client = require("http_client")
local json = require("json")
local registry = require("registry")
local security = require("security")
local sql = require("sql")
local test = require("test")
local time = require("time")
local uuid = require("uuid")

local OPERATOR = "timestamps-operator"

local function ok(value, err)
    test.is_nil(err, tostring(err))
    test.not_nil(value)
    return value
end

local function create_account()
    local db = ok(sql.get("app:db"))
    for _, statement in ipairs({
        "CREATE TABLE IF NOT EXISTS app_users (user_id TEXT PRIMARY KEY, status TEXT NOT NULL)",
        "CREATE TABLE IF NOT EXISTS app_user_groups (user_id TEXT NOT NULL, group_id TEXT NOT NULL, PRIMARY KEY (user_id, group_id))",
        "INSERT INTO app_users (user_id, status) VALUES ('" .. OPERATOR .. "', 'active') ON CONFLICT DO NOTHING",
        "INSERT INTO app_user_groups (user_id, group_id) VALUES ('" .. OPERATOR .. "', 'app.security:admin') ON CONFLICT DO NOTHING",
    }) do
        local _, err = db:execute(statement)
        test.is_nil(err, tostring(err))
    end
    db:release()
end

local function identity()
    return security.new_actor(OPERATOR, {}), security.new_scope({ ok(security.policy("keeper.timestamps:allow")) })
end

local function tool(name, arguments, context)
    local actor, scope = identity()
    return ok(funcs.new():with_actor(actor):with_scope(scope):with_context(context or {})
        :call("keeper.state.tools:" .. name, arguments))
end

local function published_entries(entry_id)
    local actor, scope = identity()
    local store = ok(security.token_store("app:hub_scan_tokens"))
    local token = ok(store:create(actor, scope, { expiration = "5m" }))
    store:close()
    local response = ok(http_client.get(api_test.endpoint("/api/keeper/changelog/list?entry_id=" .. entry_id), {
        headers = { Authorization = "Bearer " .. token }, timeout = "10s",
    }))
    test.eq(response.status_code, 200)
    return ok(json.decode(response.body)).entries
end

local function define_tests()
    test.describe("Publication time", function()
        local namespaces

        test.before_each(function()
            create_account()
            namespaces = gov_consts.get_managed_namespaces()
        end)

        test.after_each(function()
            local _, err = gov_consts.set_managed_namespaces(namespaces)
            test.is_nil(err)
        end)

        test.it("lists a pushed entry once, with the UTC instant of its publication", function()
            local suffix = uuid.v7():sub(-12)
            local namespace, branch = "publication" .. suffix, "publication-time-" .. suffix
            local entry_id = namespace .. ":record"
            ok(gov_consts.set_managed_namespaces({ namespace }))
            local opened = tool("branch", { action = "set", branch = branch })
            test.eq(opened.branch, branch)
            local context = { overlay_branch = branch, changeset_id = opened.changeset_id }
            tool("edit", { command = "create", path = entry_id,
                file_text = "<definition>\nname: record\nkind: registry.entry\ndata:\n  marker: publication\n</definition>\n" }, context)

            local before = time.now():unix()
            tool("push", { branch = branch, message = "Publish the timestamp fixture" }, context)
            local after = time.now():unix()

            test.not_nil(registry.get(entry_id))
            local rows = published_entries(entry_id)
            test.eq(#rows, 1)
            for _, field in ipairs({ "timestamp", "created_at" }) do
                local value = rows[1][field]
                test.eq(value:sub(-1), "Z", field)
                local instant = ok(time.parse(time.RFC3339, value))
                test.is_true(instant:unix() >= before and instant:unix() <= after, field .. " " .. value)
            end
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
