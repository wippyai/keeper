-- Per-cluster push helper, shared between the in-process service handler and
-- the MCP-callable tool. Takes a cluster object (already loaded from the
-- snapshot), validates its push-readiness, and routes through existing
-- keeper.state.tools:push.

local funcs = require("funcs")
local logger = require("logger")
local consts = require("git_consts")
local push_policy = require("push_policy")
local cs_consts = require("cs_consts")
local cs_repo = require("cs_repo")

local log = logger:named("keeper.git.flows.push")

local M = {}

local function cluster_stats(cluster)
    local stats = cluster.stats or {}
    return {
        changes    = #(cluster.changes or {}),
        files      = stats.files or #(cluster.changes or {}),
        namespaces = stats.namespaces or {},
        added      = stats.added or 0,
        removed    = stats.removed or 0,
    }
end

function M.push_blockers(cluster)
    return push_policy.blockers(cluster)
end

-- Build a non-mutating publish plan for a single cluster. This is the shape UI
-- and MCP should use for review/confirmation before calling push_cluster.
function M.plan_cluster(cluster, message)
    if not cluster then
        return {
            ok = false,
            pushable = false,
            error = "cluster missing",
            blockers = { "cluster missing" },
        }
    end

    local blockers = M.push_blockers(cluster)
    local primary = cluster.primary_changeset_id
    local changeset, cs_err
    if primary then
        changeset, cs_err = cs_repo.get_changeset(primary)
        if not changeset then table.insert(blockers, "changeset " .. primary .. ": " .. cs_err) end
    end
    local approved = cluster.decision == consts.DECISIONS.APPROVED
    local decision_blockers = {}
    if not approved then
        table.insert(decision_blockers, "cluster is not approved (decision=" .. tostring(cluster.decision) .. ")")
    end
    for _, b in ipairs(blockers) do table.insert(decision_blockers, b) end

    return {
        ok                   = approved and #blockers == 0,
        cluster_id           = cluster.id,
        title                = cluster.title,
        decision             = cluster.decision,
        verdict              = cluster.verdict,
        source               = cluster.source,
        changeset_ids        = cluster.changeset_ids or {},
        primary_changeset_id = primary,
        branch               = changeset and changeset.state_branch or nil,
        message              = message,
        stats                = cluster_stats(cluster),
        pushable             = #blockers == 0,
        approved             = approved,
        blockers             = decision_blockers,
    }
end

-- True when the push changed neither the registry nor the filesystem.
local function published_nothing(result)
    local fs = result.fs or {}
    return (result.added or 0) + (result.modified or 0) + (result.deleted or 0)
        + (fs.written or 0) + (fs.deleted or 0) == 0
end

-- Push a single cluster. Returns (push_result, nil) on success or (nil, err).
-- A push without changes succeeds when the changeset is merged: its changes,
-- if it has any, are live.
function M.push_cluster(cluster, message)
    if not cluster then return nil, "cluster missing" end
    if cluster.decision ~= consts.DECISIONS.APPROVED then
        return nil, "cluster is not approved (decision=" .. tostring(cluster.decision) .. ")"
    end

    local blockers = M.push_blockers(cluster)
    if #blockers > 0 then
        return nil, table.concat(blockers, "; ")
    end

    local changeset, cs_err = cs_repo.get_changeset(cluster.primary_changeset_id)
    if not changeset then return nil, cs_err end

    local f = funcs.new()
    local result, err = f:call("keeper.state.tools:push", {
        branch  = changeset.state_branch,
        message = message,
    })
    if err then return nil, err end
    if type(result) == "table" and result.success == false then
        return nil, result.error or "push failed"
    end

    if published_nothing(result) then
        local after, after_err = cs_repo.get_changeset(changeset.changeset_id)
        if not after then return nil, after_err end
        if after.state ~= cs_consts.STATES.MERGED then
            return nil, "the push found no changes on branch '" .. changeset.state_branch ..
                "' and the changeset is " .. after.state
        end
    end
    return result, nil
end

-- Push a list of clusters in order. Snapshot mutator is a callback (cluster_id, decision)
-- so this library doesn't need to know about service internals.
function M.push_many(clusters_by_id, cluster_ids, message, mark_pushed_fn, opts)
    opts = opts or {}
    local results, pushed, failed = {}, 0, 0
    for _, cid in ipairs(cluster_ids or {}) do
        local cluster = clusters_by_id[cid]
        if not cluster then
            failed = failed + 1
            table.insert(results, { cluster_id = cid, branch = nil, ok = false, error = "unknown cluster_id" })
        else
            local plan = M.plan_cluster(cluster, message)
            if opts.dry_run then
                if not plan.ok then failed = failed + 1 end
                table.insert(results, plan)
            else
                local res, err = M.push_cluster(cluster, message)
                if err then
                    failed = failed + 1
                    table.insert(results, { cluster_id = cid, branch = plan.branch, ok = false, error = err })
                    log:warn("cluster push failed", { cluster_id = cid, error = err })
                else
                    pushed = pushed + 1
                    table.insert(results, {
                        cluster_id = cid,
                        branch = plan.branch,
                        ok = true,
                        version  = res and res.version,
                        added    = res and res.added,
                        modified = res and res.modified,
                        deleted  = res and res.deleted,
                    })
                    if mark_pushed_fn then mark_pushed_fn(cid) end
                end
            end
        end
    end
    return {
        ok      = failed == 0,
        dry_run = opts.dry_run == true,
        results = results,
        pushed  = pushed,
        failed  = failed,
    }
end

return M
