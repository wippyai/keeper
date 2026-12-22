-- SPDX-License-Identifier: MPL-2.0
local funcs = require("funcs")
local cs_client = require("cs_client")
local changeset_scan = require("changeset_scan")
local git_client = require("git_client")
local governance = require("governance")
local push_flow = require("push_flow")

local M = {}

function M.open()
    return cs_client.create({ title = "push suite", kind = "manual", actor_id = "keeper-push" })
end

-- Opens a changeset on the branch and stages one new entry per id.
function M.stage(args)
    local patches = {}
    for _, id in ipairs(args.ids) do
        table.insert(patches, {
            target = "entry", op = "create", id = id,
            file_text = "<definition>\nname: " .. id:match(":(.+)$") .. "\nkind: registry.entry\nmeta:\n  comment: pushed\n</definition>\n",
        })
    end
    local result, err = funcs.new():call("keeper.state.tools:apply",
        { branch = args.branch, title = "push suite", patches = patches })
    if err then return nil, err end
    if result.ok ~= true then return nil, result.errors[1].message end
    return result
end

-- The changes the review surface reads for the changeset.
function M.changes(args)
    local changes, err = changeset_scan.list_changes({ changeset_id = args.changeset_id })
    if not changes then return nil, err end
    return changes
end

-- Pushes the clusters in order and names the ones marked as pushed.
function M.push(args)
    local marked = {}
    local result = push_flow.push_many(args.clusters, args.order, "push suite",
        function(id) table.insert(marked, id) end)
    return { result = result, marked = marked }
end

-- Builds the review of the changeset anew and returns its only cluster.
function M.review(args)
    local summary, err = git_client.rebuild({ mode = "manual", change_source = "changeset", changeset_id = args.changeset_id })
    if not summary then return nil, err end
    if #summary.clusters ~= 1 then return nil, #summary.clusters .. " clusters in the review" end
    return summary.clusters[1]
end

function M.decide(args)
    return git_client.set_decision(args.cluster_id, args.decision)
end

function M.push_reviewed(args)
    return git_client.push({ args.cluster_id }, "push suite")
end

function M.drop(args)
    return cs_client.drop({ changeset_id = args.changeset_id, reason = "push suite" })
end

function M.remove(args)
    local operations = {}
    for _, id in ipairs(args.ids) do
        table.insert(operations, { kind = "entry.delete", entry = { id = id, kind = "registry.entry" } })
    end
    return governance.publish(operations, { message = "push suite" })
end

local function run(args)
    return M[args.action](args)
end

return { run = run }
