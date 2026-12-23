local test = require("test")
local uuid = require("uuid")
local engine = require("engine")
local consts = require("patch_consts")
local cs_client = require("cs_client")
local cs_consts = require("cs_consts")
local fs_view = require("fs_view")
local state_reader = require("state_reader")

local ERR = consts.ERR

local function define_tests()
    test.describe("engine.apply_one — validation passthrough", function()
        test.it("rejects malformed patch with validator code", function()
            local r, e = engine.apply_one("not a table")
            test.is_nil(r)
            test.not_nil(e)
            test.eq(e.code, ERR.INVALID_PATCH)
        end)

        test.it("rejects entry id without colon", function()
            local r, e = engine.apply_one({ target = "entry", id = "noColon", op = "view" })
            test.is_nil(r)
            test.eq(e.code, ERR.INVALID_TARGET)
        end)

        test.it("rejects unknown op for target", function()
            local r, e = engine.apply_one({ target = "fs", path = "frontend/x", op = "bogus" })
            test.is_nil(r)
            test.eq(e.code, ERR.INVALID_OP)
        end)
    end)

    test.describe("engine.apply_one — view (no changeset needed)", function()
        test.it("views existing main entry and formats with line numbers", function()
            local r, e = engine.apply_one({
                target = "entry",
                id = "keeper.state.patch:engine",
                op = "view",
            })
            test.is_nil(e)
            test.not_nil(r)
            if not r then error("view result missing") end
            test.eq(type(r.content), "string")
            test.not_nil(r.content:find("1: "), "expects line-numbered output")
        end)

        test.it("returns NOT_FOUND for missing entry", function()
            local r, e = engine.apply_one({
                target = "entry",
                id = "nonexistent.ns:missing_entry_xyz",
                op = "view",
            })
            test.is_nil(r)
            test.eq(e.code, ERR.NOT_FOUND)
        end)

        test.it("views local-module frontend files without a changeset", function()
            local r, e = engine.apply_one({
                target = "fs",
                path = "plugins/git/frontend/applications/git/package.json",
                op = "view",
            })
            test.is_nil(e)
            test.not_nil(r)
            if not r then error("view result missing") end
            test.not_nil(r.content:find("@wippy/app-keeper-git", 1, true))
        end)
    end)

    test.describe("engine.apply_one — branch guard", function()
        test.it("blocks mutation when no active branch (or main)", function()
            local r, e = engine.apply_one({
                target = "entry",
                id = "app.scratch:probe_engine",
                op = "delete",
            }, { branch = "main" })
            test.is_nil(r)
            test.eq(e.code, ERR.NO_BRANCH)
        end)
    end)

    test.describe("engine.apply_one — str_replace literal percent and pattern handling", function()
        local workspace = nil

        test.before_each(function()
            local ws, open_err = cs_client.create({
                title = "str_replace percent test",
                kind = cs_consts.KINDS.MANUAL,
            })
            test.is_nil(open_err)
            test.not_nil(ws)
            workspace = ws
        end)

        test.after_each(function()
            if workspace then
                local _, drop_err = cs_client.drop({ changeset_id = workspace.changeset_id })
                test.is_nil(drop_err)
                workspace = nil
            end
        end)

        test.it("replaces fs text containing percent signs and capture sequences literally", function()
            local opts = { branch = workspace.state_branch, changeset_id = workspace.changeset_id }
            local rel_path = "frontend/__test_str_replace_" .. uuid.v4():gsub("-", "") .. ".txt"
            local initial = table.concat({
                "tier_a = 'Less than 1.99%'",
                "tier_b = 'Prime + X%'",
                "fmt = '%1 %s %% (a+b)*[c]^$'",
            }, "\n")

            local created, cerr = engine.apply_one({
                target = "fs",
                path = rel_path,
                op = "create",
                content = initial,
            }, opts)
            test.is_nil(cerr)
            test.not_nil(created)

            local replaced, rerr = engine.apply_one({
                target = "fs",
                path = rel_path,
                op = "str_replace",
                old_str = "tier_a = 'Less than 1.99%'",
                new_str = "tier_a = 'Less than 0.99% (%1 %s %%)'",
            }, opts)
            test.is_nil(rerr)
            test.not_nil(replaced)

            local replaced2, rerr2 = engine.apply_one({
                target = "fs",
                path = rel_path,
                op = "str_replace",
                old_str = "fmt = '%1 %s %% (a+b)*[c]^$'",
                new_str = "fmt = 'Prime + X% (%0 %1 %%)'",
            }, opts)
            test.is_nil(rerr2)
            test.not_nil(replaced2)

            local view, verr = fs_view.open(workspace.changeset_id)
            test.is_nil(verr)
            local updated, read_err = view:read(rel_path)
            test.is_nil(read_err)
            test.not_nil(updated)
            test.not_nil((updated :: string):find("tier_a = 'Less than 0.99% (%1 %s %%)'", 1, true))
            test.not_nil((updated :: string):find("fmt = 'Prime + X% (%0 %1 %%)'", 1, true))
        end)

        test.it("reports duplicate and missing fs matches with percent signs without crashing", function()
            local opts = { branch = workspace.state_branch, changeset_id = workspace.changeset_id }
            local rel_path = "frontend/__test_str_replace_dup_" .. uuid.v4():gsub("-", "") .. ".txt"
            local initial = "rate = Less than 1.99%\nbackup = Less than 1.99%\nother = %1 %s %%\n"

            local _, cerr = engine.apply_one({
                target = "fs",
                path = rel_path,
                op = "create",
                content = initial,
            }, opts)
            test.is_nil(cerr)

            local dup_res, dup_err = engine.apply_one({
                target = "fs",
                path = rel_path,
                op = "str_replace",
                old_str = "Less than 1.99%",
                new_str = "Prime + X% (%1 %s %%)",
            }, opts)
            test.is_nil(dup_res)
            test.not_nil(dup_err)
            test.eq(dup_err.code, ERR.REPLACE_FAILED)
            test.not_nil(dup_err.message:find("Found 2 matches", 1, true))

            local miss_res, miss_err = engine.apply_one({
                target = "fs",
                path = rel_path,
                op = "str_replace",
                old_str = "Nonexistent 9.99% %s",
                new_str = "Prime + X% (%1 %s %%)",
            }, opts)
            test.is_nil(miss_res)
            test.not_nil(miss_err)
            test.eq(miss_err.code, ERR.REPLACE_FAILED)
            test.not_nil(miss_err.message:find("No match found", 1, true))
        end)

        test.it("replaces entry source and handles duplicate percent matches without crashing", function()
            local opts = { branch = workspace.state_branch, changeset_id = workspace.changeset_id }
            local entry_name = "pct_" .. uuid.v4():gsub("-", "")
            local entry_id = "test.patch_pct:" .. entry_name
            local def_yaml = table.concat({
                'version: "1.0"',
                "namespace: test.patch_pct",
                "entries:",
                "  # " .. entry_id,
                "  - name: " .. entry_name,
                "    kind: library.lua",
                "    meta:",
                "      comment: Rate less than 1.99% or Prime + X%",
                "    source: file://" .. entry_name .. ".lua",
            }, "\n")
            local src_lua = table.concat({
                "local M = {}",
                'M.rate = "Less than 1.99%"',
                'M.dup_a = "Prime + X% (%1 %s %%)"',
                'M.dup_b = "Prime + X% (%1 %s %%)"',
                "return M",
            }, "\n")

            local seeded, serr = engine.apply_one({
                target = "entry",
                id = entry_id,
                op = "set",
                kind = "library.lua",
                definition = def_yaml,
                content = src_lua,
            }, opts)
            test.is_nil(serr)
            test.not_nil(seeded)

            local rep_src, rep_src_err = engine.apply_one({
                target = "entry",
                id = entry_id,
                op = "str_replace",
                replace = {
                    {
                        old = 'M.rate = "Less than 1.99%"',
                        new = 'M.rate = "Less than 0.99% (%1 %s %%)"',
                    },
                },
            }, opts)
            test.is_nil(rep_src_err)
            test.not_nil(rep_src)

            local rep_def, rep_def_err = engine.apply_one({
                target = "entry",
                id = entry_id,
                op = "str_replace",
                replace = {
                    {
                        old = "comment: Rate less than 1.99% or Prime + X%",
                        new = "comment: Rate 0.99% (%1 %s %%)",
                    },
                },
            }, opts)
            test.is_nil(rep_def_err)
            test.not_nil(rep_def)

            local dup_entry, dup_entry_err = engine.apply_one({
                target = "entry",
                id = entry_id,
                op = "str_replace",
                replace = {
                    {
                        old = 'Prime + X% (%1 %s %%)',
                        new = 'Replaced 100% %s',
                    },
                },
            }, opts)
            test.is_nil(dup_entry)
            test.not_nil(dup_entry_err)
            test.eq(dup_entry_err.code, ERR.REPLACE_FAILED)
            test.not_nil(dup_entry_err.message:find("Found 2 matches", 1, true))

            local reader, rerr = state_reader.for_branch(workspace.state_branch, "main")
            test.is_nil(rerr)
            local entries, lerr = reader:with_entries(entry_id):include_chunks():all()
            test.is_nil(lerr)
            test.eq(#entries, 1)
            local def_chunk, src_chunk
            for _, chunk in ipairs(entries[1].chunks or {}) do
                if chunk.type == "definition" then def_chunk = chunk.content
                elseif chunk.type == "content" then src_chunk = chunk.content end
            end
            test.not_nil(def_chunk)
            test.not_nil(src_chunk)
            test.not_nil((src_chunk :: string):find('M.rate = "Less than 0.99% (%1 %s %%)"', 1, true))
            test.not_nil((def_chunk :: string):find("comment: Rate 0.99% (%1 %s %%)", 1, true))
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
