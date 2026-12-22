-- SPDX-License-Identifier: MPL-2.0
local test = require("test")
local funcs = require("funcs")
local registry = require("registry")
local security = require("security")
local uuid = require("uuid")
local cs_repo = require("cs_repo")
local gov_consts = require("gov_consts")

local function run(action, args)
    local policy, policy_err = security.policy("app.keeper_push:allow")
    test.is_nil(policy_err)
    args.action = action
    local result, err = funcs.new()
        :with_actor(security.new_actor("keeper-push", {}))
        :with_scope(security.new_scope({ policy }))
        :call("app.keeper_push:run", args)
    test.is_nil(err, action .. ": " .. tostring(err))
    test.not_nil(result)
    return result
end

local function new_names()
    local suffix = uuid.v4():sub(1, 8)
    return "push-" .. suffix, "app.keeper_push.live:first_" .. suffix, "app.keeper_push.live:second_" .. suffix
end

local function cluster(id, changeset_id, changes)
    return {
        id = id, title = id, decision = "approved", source = "changeset",
        primary_changeset_id = changeset_id, changeset_ids = { changeset_id }, changes = changes,
    }
end

local function live(id)
    return registry.get(id) ~= nil
end

local function define_tests()
    describe("push of a changeset", function()
        local managed

        before_all(function()
            managed = gov_consts.get_managed_namespaces()
            local _, err = gov_consts.set_managed_namespaces({ "app" })
            test.is_nil(err)
        end)

        after_all(function()
            local _, err = gov_consts.set_managed_namespaces(managed)
            test.is_nil(err)
        end)

        it("publishes the changes of a branch with a name of its own", function()
            local branch, first = new_names()
            local staged = run("stage", { branch = branch, ids = { first } })
            local changes = run("changes", { changeset_id = staged.changeset_id })
            test.eq(#changes, 1)
            test.is_false(live(first))

            local pushed = run("push", { clusters = { a = cluster("a", staged.changeset_id, changes) }, order = { "a" } })
            test.is_true(pushed.result.ok, tostring(pushed.result.results[1].error))
            test.eq(pushed.result.results[1].branch, branch)
            test.eq(pushed.result.results[1].added, 1)
            test.eq(#pushed.marked, 1)
            test.is_true(live(first))
            run("remove", { ids = { first } })
        end)

        it("counts every cluster of one changeset as pushed", function()
            local branch, first, second = new_names()
            local staged = run("stage", { branch = branch, ids = { first, second } })
            local changes = run("changes", { changeset_id = staged.changeset_id })
            test.eq(#changes, 2)

            local pushed = run("push", {
                clusters = {
                    a = cluster("a", staged.changeset_id, { changes[1] }),
                    b = cluster("b", staged.changeset_id, { changes[2] }),
                },
                order = { "a", "b" },
            })
            test.is_true(pushed.result.ok)
            test.eq(#pushed.marked, 2)
            test.is_true(live(first))
            test.is_true(live(second))
            run("remove", { ids = { first, second } })
        end)

        it("marks nothing as pushed when the changes of the changeset are not published", function()
            local branch, first = new_names()
            local staged = run("stage", { branch = branch, ids = { first } })
            local changes = run("changes", { changeset_id = staged.changeset_id })
            run("drop", { changeset_id = staged.changeset_id })

            local pushed = run("push", { clusters = { a = cluster("a", staged.changeset_id, changes) }, order = { "a" } })
            test.is_false(pushed.result.ok)
            test.eq(pushed.result.failed, 1)
            test.contains(tostring(pushed.result.results[1].error), "no changes")
            test.eq(#pushed.marked, 0)
            test.is_false(live(first))
        end)

        it("publishes an open changeset whose cluster is marked as pushed after a new review", function()
            local branch, first = new_names()
            local staged = run("stage", { branch = branch, ids = { first } })
            local marked = run("review", { changeset_id = staged.changeset_id })
            run("decide", { cluster_id = marked.id, decision = "pushed" })
            test.is_false(live(first))

            local again = run("review", { changeset_id = staged.changeset_id })
            test.eq(again.decision, "pending")
            run("decide", { cluster_id = again.id, decision = "approved" })
            local pushed = run("push_reviewed", { cluster_id = again.id })
            test.is_true(pushed.ok, tostring(pushed.results[1].error))
            test.is_true(live(first))
            run("remove", { ids = { first } })
        end)

        it("refuses a changeset nobody has edited and leaves it open", function()
            local staged = run("open", {})
            local pushed = run("push", { clusters = { a = cluster("a", staged.changeset_id, {}) }, order = { "a" } })
            test.is_false(pushed.result.ok)
            test.contains(tostring(pushed.result.results[1].error), "workspace has no edits")
            test.eq(#pushed.marked, 0)
            local changeset, err = cs_repo.get_changeset(staged.changeset_id)
            test.is_nil(err)
            test.eq(changeset.state, "open")
            run("drop", { changeset_id = staged.changeset_id })
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
