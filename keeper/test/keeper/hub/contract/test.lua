local test = require("test")
local planner = require("planner")
local service = require("service")
local dependencies = require("dependencies")
local gov_consts = require("gov_consts")
local api_test = require("api_test")
local registry = require("registry")
local json = require("json")
local http_client = require("http_client")
local funcs = require("funcs")
local sql = require("sql")
local security = require("security")
local process = require("process")

local PARENT = "keeper/contract-parent"
local CHILD = "keeper/contract-child"
local PREFIX = "keeper.contract-child:"
local ACTOR = "hub-contract-admin"
local ROOT = "app.hub_contract:"
local SELECTED = "app:gateway"

-- Simulate the Hub's abbreviated listing while native preview and governance
-- use the actual replacement artifacts. The child's requirements are only
-- visible to the planner through the native linker.
local catalog = {
    versions = {
        list = function(component)
            local item = {version = "1.0.0", dependencies = {}}
            if component == PARENT then item.entry_kinds = {"ns.dependency"} end
            return {items = {item}, total = 1}, nil
        end,
        inspect = function(component)
            test.eq(component, PARENT)
            return {entries = {{id = "keeper.contract-parent:child", kind = "ns.dependency",
                data = {component = CHILD, version = "*"}}}}, nil
        end,
    },
    dependencies = {get = function() return {items = {}}, nil end},
}

local fixture_planner = {new = function(deps)
    deps.catalog = catalog
    return planner.new(deps)
end}

local function mcp(action, payload)
    local input = {action = action}
    for key, value in pairs(payload) do input[key] = value end
    local svc = service.new({planner = fixture_planner}) :: any
    return dependencies._handle(input, {
        actor_id = ACTOR,
        planner = {plan_install = function(args) return svc:plan_install(args) end},
        hub_service = {install = function(args, opts) return svc:install(args, opts) end},
    })
end

local function ok(result, err)
    test.is_nil(err, tostring(err))
    test.not_nil(result)
    return result
end

local function bindings()
    return {
        {name = PREFIX .. "server", value = SELECTED},
        {name = PREFIX .. "settings", value = json.decode("{}")},
        {name = PREFIX .. "items", value = json.decode("[]")},
        {name = PREFIX .. "text", value = ""},
    }
end

local function item(component)
    local name = component == CHILD and "child" or "parent"
    return {component = component, id = ROOT .. name, version = "*", migration_policy = "none",
        meta = {title = "Reviewed " .. name}}
end

local function row_at(plan, name)
    for _, row in ipairs(plan.requirements) do
        if row.parameter_name == PREFIX .. name then return row end
    end
    return nil
end

local function assert_equal(a, b, message)
    test.is_true(planner.parameter_values_equal(a, b), message)
end

local function assert_commit(plan, transitive)
    local resolved = ok(registry.get(PREFIX .. "resolved"))
    for _, row in ipairs(plan.requirements) do
        test.eq(row.transitive, transitive)
        assert_equal(resolved.data[row.short_name], row.value, row.parameter_name)
        test.eq(json.encode(resolved.data[row.short_name]), json.encode(row.value), row.parameter_name)
    end
    local roots = ok(registry.find({kind = "ns.dependency"}))
    for _, root in ipairs(roots) do
        if root.data.component == CHILD and root.id ~= "keeper.contract-parent:child" then
            for _, p in ipairs(root.data.parameters or {}) do
                test.is_true(p.name ~= PREFIX .. "mode", "package default is implicit")
            end
            return
        end
    end
    error("no child binding entry was committed")
end

local function assert_replay(request, plan, transport)
    assert_equal(ok(transport("plan", request)).install_payload, plan.install_payload, "repeat intent")
    assert_equal(ok(transport("plan", plan.install_payload)).install_payload, plan.install_payload, "repeat payload")
end

local function authenticate()
    local db = ok(sql.get("app:db"))
    local statements = {
        "CREATE TABLE IF NOT EXISTS app_users (user_id TEXT PRIMARY KEY, status TEXT NOT NULL)",
        "CREATE TABLE IF NOT EXISTS app_user_groups (user_id TEXT NOT NULL, group_id TEXT NOT NULL, PRIMARY KEY (user_id, group_id))",
        "INSERT INTO app_users (user_id, status) VALUES ('hub-contract-admin', 'active') ON CONFLICT DO NOTHING",
        "INSERT INTO app_user_groups (user_id, group_id) VALUES ('hub-contract-admin', 'app.security:admin') ON CONFLICT DO NOTHING",
    }
    for _, statement in ipairs(statements) do
        local _, err = db:execute(statement)
        test.is_nil(err, tostring(err))
    end
    db:release()
    local token_store = ok(security.token_store(ROOT .. "tokens"))
    local policy = ok(security.policy(ROOT .. "allow"))
    local actor = security.new_actor(ACTOR, {})
    local scope = security.new_scope({policy})
    return ok(token_store:create(actor, scope, {expiration = "5m"})), actor, scope
end

local function http(token, action, payload)
    local res = ok(http_client.post(api_test.endpoint("/hub-contract/" .. action), {
        headers = {["Content-Type"] = "application/json", Authorization = "Bearer " .. token},
        body = type(payload) == "string" and payload or json.encode(payload),
        timeout = "10s",
    }))
    test.eq(res.status_code, 200, res.body)
    return json.decode(res.body)
end

local function define_tests()
    describe("install contract with native preview and governance", function()
        local original, namespaces
        test.before_each(function()
            original = ok(registry.current_version())
            namespaces = gov_consts.get_managed_namespaces()
            ok(gov_consts.set_managed_namespaces({"app"}))
        end)
        test.after_each(function()
            local _, err = registry.apply_version(original)
            test.is_nil(err, tostring(err))
            ok(gov_consts.set_managed_namespaces(namespaces))
        end)

        for _, transitive in ipairs({false, true}) do
            for _, batch in ipairs({false, true}) do
                it("replays and commits " .. (transitive and "transitive" or "direct")
                    .. (batch and " batch" or " single") .. " bindings through the dependency tool", function()
                    local input = item(transitive and PARENT or CHILD)
                    local request = batch and {dependencies = {input}} or input
                    local missing = ok(mcp("plan", request))
                    test.is_false(missing.applicable)
                    test.is_true(row_at(batch and missing.plans[1] or missing, "server").missing)
                    local unreviewed, unreviewed_err = mcp("install", request)
                    test.is_nil(unreviewed)
                    test.not_nil(unreviewed_err)
                    input.requirement_bindings = bindings()
                    local plan = ok(mcp("plan", request))
                    test.is_true(plan.applicable)
                    local root = batch and plan.plans[1] or plan
                    test.eq(row_at(root, "mode").value_source, "default")
                    test.eq(row_at(root, "text").value, "")
                    test.is_true(row_at(root, "settings").required)
                    test.is_true(row_at(root, "items").required)
                    test.eq(json.encode(row_at(root, "settings").value), "{}")
                    test.eq(json.encode(row_at(root, "items").value), "[]")
                    test.eq(root.install_payload.meta.title, input.meta.title)
                    assert_replay(request, plan, mcp)
                    ok(mcp("install", plan.install_payload))
                    assert_commit(root, transitive)
                    test.eq(ok(registry.get(input.id)).meta.title, input.meta.title)
                end)
            end
        end

        it("offers live and planned references by short name without binding them", function()
            local request = item(PARENT)
            request.requirement_bindings = bindings()
            table.remove(request.requirement_bindings, 1)
            local missing = ok(mcp("plan", request))
            test.is_false(missing.applicable)
            local server = row_at(missing, "server")
            test.is_true(server.missing)
            test.eq(server.suggestions[1].value, SELECTED)
            test.eq(server.suggestions[1].source, "existing_short")
            test.eq(server.suggestions[1].dependency_id, ROOT .. "profile")
            local result, err = mcp("install", request)
            test.is_nil(result)
            test.not_nil(err)
            local uninstalled = registry.get(PREFIX .. "resolved")
            test.is_nil(uninstalled)
            table.insert(request.requirement_bindings, {name = server.parameter_name, value = server.suggestions[1].value})
            local plan = ok(mcp("plan", request))
            test.is_true(plan.applicable)
            local suggested = {
                control_router = "app:api", future = PREFIX .. "resolved", scope = "app.security:admin",
            }
            for name, value in pairs(suggested) do
                local row = row_at(plan, name)
                test.eq(row.suggestions[1].source, "existing_short", name)
                test.eq(row.suggestions[1].value, value)
                test.eq(row.value, "", name .. " stays unbound")
            end
            for _, name in ipairs({"wrong", "literal", "secret", "source_secret"}) do
                for _, suggestion in ipairs(row_at(plan, name).suggestions) do
                    test.is_true(suggestion.source ~= "existing_short", name)
                end
            end
            ok(mcp("install", plan.install_payload))
            assert_commit(plan, true)
        end)

        for _, parent_first in ipairs({true, false}) do
            it("gives the explicit child precedence " .. (parent_first and "after" or "before") .. " the parent", function()
                local parent, child = item(PARENT), item(CHILD)
                parent.requirement_bindings = {{name = PREFIX .. "server", value = "losing-parent-value"}}
                child.parameters = bindings()
                local request = {dependencies = parent_first and {parent, child} or {child, parent}}
                local plan = ok(mcp("plan", request))
                test.is_true(plan.applicable)
                local parent_plan, child_plan = plan.plans[1], plan.plans[2]
                if not parent_first then parent_plan, child_plan = child_plan, parent_plan end
                test.is_nil(row_at(parent_plan, "server"))
                test.eq(row_at(child_plan, "server").value, SELECTED)
                assert_replay(request, plan, mcp)
                ok(mcp("install", plan.install_payload))
                assert_commit(child_plan, false)
            end)
        end

        for _, batch in ipairs({false, true}) do
            it("posts the reviewed " .. (batch and "batch" or "single") .. " payload through the HTTP handlers", function()
                -- Load the local replacement. The real HTTP planner then reads
                -- that installed version and its declarations without a Hub account.
                local input = item(CHILD)
                input.parameters = bindings()
                ok(mcp("install", input))
                local token, actor, scope = authenticate()
                local function request(action, payload) return http(token, action, payload) end
                local update = item(CHILD)
                update.parameters = bindings()
                update.parameters[1].value = "app:api"
                local intent
                if batch then
                    update.parameters[2].value = {enabled = false, limits = {1, 2}}
                    update.parameters[3].value = {"first", {name = "second"}}
                    intent = {dependencies = {update}}
                else
                    update.parameters[2].value = "fixture-empty-object"
                    update.meta = "fixture-empty-object"
                    intent = (json.encode(update):gsub('"fixture%-empty%-object"', '{}'))
                end
                local plan = ok(request("plan", intent))
                test.is_true(plan.applicable)
                assert_replay(intent, plan, request)
                local root = batch and plan.plans[1] or plan
                if not batch then
                    test.eq(json.encode(root.install_payload.meta), "{}")
                    test.eq(json.encode(row_at(root, "settings").value), "{}")
                    test.eq(json.encode(row_at(root, "items").value), "[]")
                end
                ok(request("install", plan.install_payload))
                assert_commit(root, false)

                local tool = funcs.new():with_actor(actor):with_scope(scope)
                local tool_args = {action = "plan"}
                for key, value in pairs(plan.install_payload) do tool_args[key] = value end
                local replay = ok(tool:call("keeper.hub.tools:dependencies", tool_args))
                assert_equal(replay.install_payload, plan.install_payload, "MCP and HTTP return the same reviewed payload")
            end)
        end

        it("refuses the HTTP uninstall while another change holds the install lock", function()
            local token = authenticate()
            ok(process.registry.register("keeper.hub.install"))
            local res, err = http_client.post(api_test.endpoint("/hub-contract/uninstall"), {
                headers = {["Content-Type"] = "application/json", Authorization = "Bearer " .. token},
                body = json.encode({id = ROOT .. "not_installed"}),
                timeout = "10s",
            })
            process.registry.unregister("keeper.hub.install")
            test.is_nil(err)
            test.eq(res.status_code, 409, res.body)
            test.eq(json.decode(res.body).error, "another Hub install is still running")
        end)
    end)
end

return {define_tests = test.run_cases(define_tests)}
