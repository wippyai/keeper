local test = require("test")
local auth = require("mcp_auth")
local config = require("keeper_config")
local tokens = require("mcp_tokens")
local sql = require("sql")
local consts = require("mcp_consts")
local hash = require("hash")
local handler = require("mcp_handler_core")
local migration_runner = require("migration_runner")

local function with_resolver(id, body)
    local saved = config.mcp_group_resolver
    config.mcp_group_resolver = function() return id, nil end
    local ok, err = pcall(body)
    config.mcp_group_resolver = saved
    if not ok then error(err) end
end

local function define_tests()
    test.describe("MCP host groups", function()
        test.before_all(function()
            local migrated = migration_runner.setup(consts.db_id()):run_next({
                allowed_ids = { "keeper.mcp.migrations:migration_06" },
            })
            test.eq(migrated.status, "complete")
            local db, err = sql.get(consts.db_id())
            test.is_nil(err)
            local _, table_err = db:execute("CREATE TABLE IF NOT EXISTS app_users (user_id TEXT PRIMARY KEY, status TEXT NOT NULL)")
            test.is_nil(table_err)
            local _, groups_err = db:execute("CREATE TABLE IF NOT EXISTS app_user_groups (user_id TEXT NOT NULL, group_id TEXT NOT NULL, PRIMARY KEY (user_id, group_id))")
            test.is_nil(groups_err)
            local _, insert_err = sql.builder.insert("app_users"):set_map({ user_id = "member", status = "active" }):suffix("ON CONFLICT(user_id) DO NOTHING")
                :run_with(db):exec()
            test.is_nil(insert_err)
            local _, failure_err = sql.builder.insert("app_users"):set_map({ user_id = "failure", status = "active" })
                :suffix("ON CONFLICT(user_id) DO NOTHING"):run_with(db):exec()
            test.is_nil(failure_err)
            for _, owner in ipairs({ "member", "failure" }) do
                local _, grant_err = sql.builder.insert("app_user_groups"):set_map({ user_id = owner, group_id = config.admin_scope() })
                    :suffix("ON CONFLICT DO NOTHING"):run_with(db):exec()
                test.is_nil(grant_err)
            end
            db:release()
        end)
        test.after_all(function()
            local db, db_err = sql.get(consts.db_id())
            test.is_nil(db_err)
            for _, owner in ipairs({ "member", "failure" }) do
                local _, withdraw_err = sql.builder.delete("app_user_groups"):where("user_id = ?", owner):run_with(db):exec()
                test.is_nil(withdraw_err)
            end
            db:release()
        end)
        test.it("uses the host function injected through the optional requirement", function()
            local resolver, err = config.mcp_group_resolver()
            test.is_nil(err)
            test.eq(resolver, "app:mcp_group_resolver")
            local actor, actor_err = auth.admin_actor({ identity = "member" })
            test.is_nil(actor_err)
            test.eq(actor:meta().security_groups[1], "host:user")
        end)
        test.it("authenticates a bearer token with the host groups", function()
            with_resolver("app:mcp_group_resolver", function()
                local minted, mint_err = tokens.create({ identity = "member", label = "host-groups", scopes = { "app.ui" } })
                test.is_nil(mint_err)
                local session, session_err = auth.session_from_token(minted.token)
                test.is_nil(session_err)
                local actor, actor_err = auth.admin_actor(session)
                test.is_nil(actor_err)
                test.eq(actor:id(), "member")
                test.eq(#actor:meta().security_groups, 2)
                test.eq(actor:meta().security_groups[1], "host:user")
                test.eq(actor:meta().security_groups[2], "host:editors")
                local revoked, revoke_err = tokens.revoke(hash.sha256(minted.token))
                test.is_nil(revoke_err)
                test.not_nil(revoked)
            end)
        end)
        test.it("fails bearer authentication when the host directory fails", function()
            with_resolver("app:mcp_group_resolver", function()
                local minted, mint_err = tokens.create({ identity = "failure", label = "failed-host", scopes = { "app.ui" } })
                test.is_nil(mint_err)
                local session, err = auth.session_from_token(minted.token)
                local revoked, revoke_err = tokens.revoke(hash.sha256(minted.token))
                test.is_nil(revoke_err)
                test.is_true(revoked)
                test.is_nil(session)
                test.eq(err:kind(), errors.UNAVAILABLE)
            end)
        end)
        test.it("stamps the token subject's live groups on its actor", function()
            with_resolver("app:mcp_group_resolver", function()
                local actor, err = auth.admin_actor({ identity = "member", label = "member-token" })
                test.is_nil(err)
                test.not_nil(actor)
                test.eq(actor:id(), "member")
                test.eq(#actor:meta().security_groups, 2)
                test.eq(actor:meta().security_groups[1], "host:user")
                test.eq(actor:meta().security_groups[2], "host:editors")
                test.eq(actor:meta().via, "mcp")
                test.eq(actor:meta().token_label, "member-token")
            end)
        end)
        test.it("lists whether each token still authenticates", function()
            local live, live_err = tokens.create({ identity = "member", label = "listed-live", scopes = { "app.ui" } })
            test.is_nil(live_err)
            local revoked, revoked_err = tokens.create({ identity = "member", label = "listed-revoked", scopes = { "app.ui" } })
            test.is_nil(revoked_err)
            test.not_nil((tokens.revoke(hash.sha256(revoked.token))))
            local expired, expired_err = tokens.create({ identity = "member", label = "listed-expired", scopes = { "app.ui" }, expires_at = 1 })
            test.is_nil(expired_err)
            local listed, list_err = tokens.list()
            test.is_nil(list_err)
            local state = {}
            for _, entry in ipairs(listed) do state[entry.label] = entry.active end
            test.is_true(state["listed-live"])
            test.is_false(state["listed-revoked"])
            test.is_false(state["listed-expired"])
            local _, expired_session_err = auth.session_from_token(expired.token)
            test.not_nil(expired_session_err)
            local session = auth.session_from_token(live.token)
            test.not_nil(session)
            tokens.revoke(hash.sha256(live.token))
            tokens.revoke(hash.sha256(expired.token))
        end)

        test.it("keeps a scoped token valid only while its owner is an administrator", function()
            local owner = "former-admin"
            local db, db_err = sql.get(consts.db_id())
            test.is_nil(db_err)
            local function run(statement)
                local _, err = statement:run_with(db):exec()
                test.is_nil(err)
            end
            local function grant()
                run(sql.builder.insert("app_user_groups"):set_map({ user_id = owner, group_id = config.admin_scope() }))
            end
            local function withdraw()
                run(sql.builder.delete("app_user_groups"):where("user_id = ?", owner))
            end
            run(sql.builder.insert("app_users"):set_map({ user_id = owner, status = "active" }):suffix("ON CONFLICT(user_id) DO NOTHING"))
            withdraw()
            grant()
            local minted, mint_err = tokens.create({ identity = owner, label = "former-admin", scopes = { "app.ui" } })
            test.is_nil(mint_err)

            local as_admin, admin_err = auth.session_from_token(minted.token)
            withdraw()
            local as_member, member_err = auth.session_from_token(minted.token)
            grant()
            local again, again_err = auth.session_from_token(minted.token)

            withdraw()
            db:release()
            tokens.revoke(hash.sha256(minted.token))

            test.is_nil(admin_err)
            test.eq(as_admin.identity, owner)
            test.is_nil(as_member)
            test.contains(tostring(member_err), "not an active admin user")
            test.is_nil(again_err)
            test.eq(again.identity, owner)
        end)

        test.it("serializes typed resolver errors as JSON-RPC message strings", function()
            local payload
            local response = {
                set_status = function() end,
                write_json = function(_, value) payload = value end,
            }
            local req = { header = function() return nil end }
            local typed = errors.new({ message = "host directory unavailable", kind = errors.UNAVAILABLE })
            local ok = handler._bind_session(req, response, "initialize",
                { identity = "member", token_hash = "host-group-failure" }, 1, {},
                function() return nil, nil, typed end)
            test.is_false(ok)
            test.eq(type(payload.error.message), "string")
            test.eq(payload.error.message, tostring(typed))
        end)
        test.it("preserves the actor shape for an unbound host", function()
            with_resolver("", function()
                local actor, err = auth.admin_actor({ identity = "member", label = "unbound" })
                test.is_nil(err)
                test.is_nil(actor:meta().security_groups)
                test.eq(actor:meta().token_label, "unbound")
            end)
        end)
        test.it("resolves groups once within an authenticated request", function()
            local saved = config.mcp_group_resolver
            local calls = 0
            config.mcp_group_resolver = function()
                calls = calls + 1
                return "app:mcp_group_resolver", nil
            end
            local ok, err = pcall(function()
                local session = { identity = "member" }
                local actor, actor_err = auth.admin_actor(session)
                test.is_nil(actor_err)
                test.not_nil(actor)
                local allowed, denial = auth.session_allows(session, "registry.get", "keeper:definition")
                test.is_nil(denial)
                test.is_true(allowed)
                test.eq(calls, 1)
            end)
            config.mcp_group_resolver = saved
            if not ok then error(err) end
        end)
        test.it("accepts an active subject with no groups", function()
            with_resolver("app:mcp_group_resolver", function()
                local actor, err = auth.admin_actor({ identity = "empty" })
                test.is_nil(err)
                test.eq(#actor:meta().security_groups, 0)
            end)
        end)
        for _, identity in ipairs({ "failure", "malformed", "invalid-group", "sparse-groups" }) do
            test.it("fails authentication for " .. identity, function()
                with_resolver("app:mcp_group_resolver", function()
                    local actor, scope, err = auth.admin_identity({ identity = identity })
                    test.is_nil(actor)
                    test.is_nil(scope)
                    test.not_nil(err)
                    test.eq(err:kind(), errors.UNAVAILABLE)
                    test.eq(err:details().code, "KEEPER_MCP_GROUP_RESOLUTION_FAILED")
                    local allowed, denial = auth.session_allows({ identity = identity }, "registry.get", "keeper:definition")
                    test.is_false(allowed)
                    test.not_nil(denial)
                end)
            end)
        end
        test.it("denies an inactive host subject", function()
            with_resolver("app:mcp_group_resolver", function()
                local actor, err = auth.admin_actor({ identity = "inactive" })
                test.is_nil(actor)
                test.eq(err:kind(), errors.PERMISSION_DENIED)
            end)
        end)
        test.it("fails when the host resolver cannot be called", function()
            with_resolver("app:missing_resolver", function()
                local actor, err = auth.admin_actor({ identity = "member" })
                test.is_nil(actor)
                test.eq(err:kind(), errors.UNAVAILABLE)
            end)
        end)
    end)
    test.describe("MCP token without an administrator setting", function()
        local saved = consts.admin_scope_id_checked
        local minted

        test.before_all(function()
            local token, mint_err = tokens.create({ identity = "member", label = "no-admin-scope", scopes = { "app.ui" } })
            test.is_nil(mint_err)
            minted = token
            consts.admin_scope_id_checked = function()
                return nil, { code = "KEEPER_CONFIG_EMPTY", requirement = "keeper:admin_scope", message = "keeper:admin_scope is empty" }
            end
        end)
        test.after_all(function()
            consts.admin_scope_id_checked = saved
            tokens.revoke(hash.sha256(minted.token))
        end)

        test.it("names the missing setting", function()
            local session, err = auth.session_from_token(minted.token)
            test.is_nil(session)
            test.eq(err, "keeper:admin_scope is empty")
        end)
    end)
    test.describe("administrator check", function()
        for _, case in ipairs({
            { name = "the user tables are missing", db = "app:mcp_migration_db" },
            { name = "the database is unavailable", db = "app:no_such_database" },
        }) do
            test.it("answers a service failure when " .. case.name, function()
                local saved = consts.db_id
                consts.db_id = function() return case.db end
                local ok, err = auth.verify_admin_user("member")
                consts.db_id = saved
                test.is_false(ok)
                local status, payload = auth.admin_failure(err)
                test.eq(status, 503)
                test.eq(payload.code, "KEEPER_ADMIN_LOOKUP_FAILED")
                test.eq(payload.error, "Keeper could not check the administrator account")
                test.is_nil(payload.details)
            end)
        end
        test.it("answers a user outside the administrator group with a refusal", function()
            local ok, err = auth.verify_admin_user("member")
            test.is_false(ok)
            local status, payload = auth.admin_failure(err)
            test.eq(status, 403)
            test.eq(payload.code, "FORBIDDEN")
        end)
    end)
end
return { run = test.run_cases(define_tests) }
