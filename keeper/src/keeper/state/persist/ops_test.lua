local test = require("test")
local sql = require("sql")
local uuid = require("uuid")
local state_ops = require("state_ops")
local state_reader = require("state_reader")
local state_schema = require("state_schema")
local overlay_consts = require("overlay_consts")

local TEST_BRANCH = nil
local TEST_ENTRY_PREFIX = "ops_test.ns"

local function get_db()
    return sql.get(overlay_consts.DATABASE.RESOURCE_ID)
end

local function must_db()
    local db, err = get_db()
    test.is_nil(err)
    if not db then error("db unavailable") end
    return db
end

local function must_tx(db)
    local tx, err = db:begin()
    test.is_nil(err)
    if not tx then error("tx unavailable") end
    return tx
end

local function make_entry_id(suffix)
    return TEST_ENTRY_PREFIX .. ":" .. suffix
end

local function make_set_entry_cmd(entry_id, kind, definition, content, branch)
    return {
        type = state_ops.COMMAND.SET_ENTRY,
        payload = {
            id = entry_id,
            kind = kind or "function.lua",
            definition = definition or "version: \"1.0\"\nnamespace: ops_test.ns\nentries:\n  - name: test\n    kind: function.lua",
            content = content,
            branch = branch or TEST_BRANCH,
        }
    }
end

local function cleanup_test_data(branch)
    local db, err = get_db()
    if err or not db then return end

    db:execute("DELETE FROM keeper_overlay_entries WHERE branch = ?", {branch})
    db:execute("DELETE FROM keeper_overlay_chunks WHERE branch = ?", {branch})
    db:execute("DELETE FROM keeper_overlay_chunks_fts WHERE branch = ?", {branch})
    db:execute("DELETE FROM keeper_overlay_edges WHERE branch = ?", {branch})
    db:execute("DELETE FROM keeper_overlay_attributes WHERE branch = ?", {branch})
    db:release()
end

local function define_tests()
    describe("State Ops", function()
        before_all(function()
            TEST_BRANCH = "ops-test-" .. uuid.v4():sub(1, 8)
        end)

        after_all(function()
            cleanup_test_data(TEST_BRANCH)
        end)

        describe("execute validation", function()
            it("returns error when tx is nil", function()
                local result, err = state_ops.execute(nil, {})
                test.is_nil(result)
                test.eq(err, overlay_consts.ERRORS.TRANSACTION_REQUIRED)
            end)

            it("returns error when commands is nil", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, nil)
                test.is_nil(result)
                test.eq(err, overlay_consts.ERRORS.COMMANDS_REQUIRED)

                tx:rollback()
                db:release()
            end)

            it("returns error when commands is empty", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, {})
                test.is_nil(result)
                test.eq(err, overlay_consts.ERRORS.COMMANDS_EMPTY)

                tx:rollback()
                db:release()
            end)

            it("returns error for unknown command type", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    { type = "nonexistent_command", payload = {} }
                })
                test.is_nil(result)
                test.not_nil(err)
                test.is_true(err:find("Unknown command type") ~= nil)

                tx:rollback()
                db:release()
            end)

            it("returns error for command missing type", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    { payload = { id = "test:entry" } }
                })
                test.is_nil(result)
                test.not_nil(err)

                tx:rollback()
                db:release()
            end)
        end)

        describe("set_entry", function()
            it("creates an entry with definition", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("set_basic_" .. uuid.v4():sub(1, 8))
                local result, err = state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "function.lua", "version: 1.0\ntest definition", nil, TEST_BRANCH)
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)
                test.eq(#result.results, 1)
                test.eq(result.results[1].entry_id, entry_id)
                test.eq(result.results[1].branch, TEST_BRANCH)

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH)
                local entries, read_err = reader:with_entries(entry_id):include_chunks():all()
                test.is_nil(read_err)
                test.eq(#entries, 1)
                test.eq(entries[1].id, entry_id)
                test.eq(entries[1].kind, "function.lua")

                local has_definition = false
                for _, chunk in ipairs(entries[1].chunks) do
                    if chunk.type == "definition" then
                        has_definition = true
                        test.eq(chunk.content, "version: 1.0\ntest definition")
                    end
                end
                test.is_true(has_definition)
            end)

            it("creates an entry with definition and content", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("set_content_" .. uuid.v4():sub(1, 8))
                local result, err = state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "function.lua", "definition yaml", "local x = 1\nreturn x", TEST_BRANCH)
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH)
                local entries, read_err = reader:with_entries(entry_id):include_chunks():all()
                test.is_nil(read_err)
                test.eq(#entries, 1)

                local has_definition = false
                local has_content = false
                for _, chunk in ipairs(entries[1].chunks) do
                    if chunk.type == "definition" then
                        has_definition = true
                    elseif chunk.type == "content" then
                        has_content = true
                        test.eq(chunk.content, "local x = 1\nreturn x")
                    end
                end
                test.is_true(has_definition)
                test.is_true(has_content)
            end)

            it("creates an entry with attributes", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("set_attrs_" .. uuid.v4():sub(1, 8))
                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_ENTRY,
                        payload = {
                            id = entry_id,
                            kind = "function.lua",
                            definition = "test def",
                            branch = TEST_BRANCH,
                            attributes = {
                                ["meta.type"] = "tool",
                                ["status"] = "active"
                            }
                        }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH)
                local entries, read_err = reader:with_entries(entry_id):include_attributes():all()
                test.is_nil(read_err)
                test.eq(#entries, 1)
                test.eq(entries[1].attributes["meta.type"], "tool")
                test.eq(entries[1].attributes["status"], "active")
            end)

            it("replaces entry on re-set", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("set_replace_" .. uuid.v4():sub(1, 8))

                state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "function.lua", "original definition", "original content", TEST_BRANCH)
                })
                tx:commit()
                db:release()

                db = must_db()
                tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "library.lua", "updated definition", "updated content", TEST_BRANCH)
                })
                test.is_nil(err)
                test.not_nil(result)

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH)
                local entries, read_err = reader:with_entries(entry_id):include_chunks():all()
                test.is_nil(read_err)
                test.eq(#entries, 1)
                test.eq(entries[1].kind, "library.lua")

                for _, chunk in ipairs(entries[1].chunks) do
                    if chunk.type == "definition" then
                        test.eq(chunk.content, "updated definition")
                    elseif chunk.type == "content" then
                        test.eq(chunk.content, "updated content")
                    end
                end
            end)

            it("rejects entry missing required fields", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    { type = state_ops.COMMAND.SET_ENTRY, payload = { id = "test:x" } }
                })
                test.is_nil(result)
                test.not_nil(err)

                tx:rollback()
                db:release()
            end)
        end)

        describe("search rows", function()
            local function search_rows_of(db, entry_id)
                local rows, err = db:query([[
                    SELECT f.rowid AS rowid, c.chunk_id AS chunk_id, f.content AS content
                    FROM keeper_overlay_chunks_fts f
                    LEFT JOIN keeper_overlay_chunks c ON c.chunk_id = f.rowid
                        AND c.entry_id = f.entry_id AND c.branch = f.branch
                    WHERE f.entry_id = ? AND f.branch = ?
                    ORDER BY f.rowid
                ]], {entry_id, TEST_BRANCH})
                test.is_nil(err)
                return rows
            end

            local function chunk_count(db, entry_id)
                local rows, err = db:query(
                    "SELECT COUNT(*) AS n FROM keeper_overlay_chunks WHERE entry_id = ? AND branch = ?",
                    {entry_id, TEST_BRANCH})
                test.is_nil(err)
                return rows[1].n
            end

            local function set_entry(entry_id, definition, content)
                local db = must_db()
                local tx = must_tx(db)
                local _, err = state_ops.execute(tx, {make_set_entry_cmd(entry_id, "function.lua", definition, content, TEST_BRANCH)})
                test.is_nil(err)
                tx:commit()
                return db
            end

            it("keys the search row of each chunk by the chunk's chunk_id", function()
                local entry_id = make_entry_id("search_keyed_" .. uuid.v4():sub(1, 8))
                local db = set_entry(entry_id, "definition text", "content text")
                local rows = search_rows_of(db, entry_id)
                test.eq(#rows, 2)
                test.eq(chunk_count(db, entry_id), 2)
                for _, row in ipairs(rows) do
                    test.eq(row.rowid, row.chunk_id)
                end
                db:release()
            end)

            it("leaves one search row per chunk when an entry is set again", function()
                local entry_id = make_entry_id("search_reset_" .. uuid.v4():sub(1, 8))
                set_entry(entry_id, "first definition", "first content"):release()
                local db = set_entry(entry_id, "second definition", "second content")
                local rows = search_rows_of(db, entry_id)
                test.eq(#rows, 2)
                for _, row in ipairs(rows) do
                    test.not_nil(row.chunk_id)
                    test.is_true(row.content:find("second", 1, true) ~= nil)
                end
                db:release()
            end)

            it("finds the search rows of an entry without scanning the search table", function()
                local db = must_db()
                local plan, err = db:query("EXPLAIN QUERY PLAN " .. state_ops.SQL.DELETE_ENTRY_SEARCH_ROWS,
                    {"entry", TEST_BRANCH})
                test.is_nil(err)
                for _, row in ipairs(plan) do
                    test.is_false(row.detail:find("keeper_overlay_chunks_fts", 1, true) ~= nil
                        and row.detail:find("INDEX 0:$") ~= nil, row.detail)
                end
                db:release()
            end)

            it("rebuilds search rows written without a chunk key", function()
                local entry_id = make_entry_id("search_legacy_" .. uuid.v4():sub(1, 8))
                local db = set_entry(entry_id, "legacy definition", "legacy content")
                test.is_nil(select(2, db:execute("DELETE FROM keeper_overlay_chunks_fts WHERE entry_id = ? AND branch = ?",
                    {entry_id, TEST_BRANCH})))
                test.is_nil(select(2, db:execute(
                    "INSERT INTO keeper_overlay_chunks_fts (rowid, entry_id, branch, content) VALUES (?, ?, ?, ?)",
                    {987654321, entry_id, TEST_BRANCH, "legacy definition"})))

                local ok, err = state_schema.reindex_search(db)
                test.is_nil(err)
                test.is_true(ok)

                local rows = search_rows_of(db, entry_id)
                test.eq(#rows, 2)
                for _, row in ipairs(rows) do
                    test.eq(row.rowid, row.chunk_id)
                end
                local counts = db:query([[
                    SELECT (SELECT COUNT(*) FROM keeper_overlay_chunks_fts) AS fts,
                           (SELECT COUNT(*) FROM keeper_overlay_chunks) AS chunks
                ]])
                test.eq(counts[1].fts, counts[1].chunks)
                db:release()
            end)

            it("indexes only the chunks of the entry it is asked for", function()
                local first = make_entry_id("search_scope_a_" .. uuid.v4():sub(1, 8))
                local second = make_entry_id("search_scope_b_" .. uuid.v4():sub(1, 8))
                set_entry(first, "alpha definition", nil):release()
                local db = set_entry(second, "beta definition", nil)
                set_entry(first, "alpha again", nil):release()
                test.eq(#search_rows_of(db, second), 1)
                test.eq(#search_rows_of(db, first), 1)
                db:release()
            end)
        end)

        describe("delete_entry", function()
            it("marks an existing entry as deleted", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("del_" .. uuid.v4():sub(1, 8))
                state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "function.lua", "def", nil, TEST_BRANCH)
                })
                tx:commit()
                db:release()

                db = must_db()
                tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.DELETE_ENTRY,
                        payload = { id = entry_id, branch = TEST_BRANCH }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH):with_entries(entry_id)
                local entries, read_err = reader:all()
                test.is_nil(read_err)
                test.eq(#entries, 0)

                local deleted_reader = state_reader.for_branch(TEST_BRANCH):with_entries(entry_id):include_deleted()
                local deleted_entries, del_err = deleted_reader:all()
                test.is_nil(del_err)
                test.eq(#deleted_entries, 1)
                test.eq(deleted_entries[1].deleted, 1)
            end)

            it("returns error for nonexistent entry", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.DELETE_ENTRY,
                        payload = { id = "nonexistent.ns:missing_" .. uuid.v4():sub(1, 8), branch = TEST_BRANCH }
                    }
                })
                test.is_nil(result)
                test.not_nil(err)

                tx:rollback()
                db:release()
            end)
        end)

        describe("set_edge", function()
            it("creates an edge between entries", function()
                local db = must_db()
                local tx = must_tx(db)

                local source_id = make_entry_id("edge_src_" .. uuid.v4():sub(1, 8))
                local target_id = make_entry_id("edge_tgt_" .. uuid.v4():sub(1, 8))

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_EDGE,
                        payload = {
                            source_id = source_id,
                            target_id = target_id,
                            edge_type = "imports",
                            branch = TEST_BRANCH
                        }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)
                test.eq(result.results[1].source_id, source_id)
                test.eq(result.results[1].target_id, target_id)
                test.eq(result.results[1].edge_type, "imports")

                tx:commit()
                db:release()

                local reader = state_reader.for_edges(TEST_BRANCH)
                local edges, read_err = reader:with_sources(source_id):all()
                test.is_nil(read_err)
                test.eq(#edges, 1)
                test.eq(edges[1].source_id, source_id)
                test.eq(edges[1].target_id, target_id)
                test.eq(edges[1].edge_type, "imports")
            end)

            it("creates an edge with metadata", function()
                local db = must_db()
                local tx = must_tx(db)

                local source_id = make_entry_id("emeta_src_" .. uuid.v4():sub(1, 8))
                local target_id = make_entry_id("emeta_tgt_" .. uuid.v4():sub(1, 8))

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_EDGE,
                        payload = {
                            source_id = source_id,
                            target_id = target_id,
                            edge_type = "references",
                            branch = TEST_BRANCH,
                            metadata = { weight = 1, label = "test" }
                        }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)

                tx:commit()
                db:release()

                local reader = state_reader.for_edges(TEST_BRANCH)
                local edges, read_err = reader:with_sources(source_id):all()
                test.is_nil(read_err)
                test.eq(#edges, 1)
                test.eq(edges[1].metadata.label, "test")
            end)

            it("derives absent edges from a reset in the same transaction", function()
                local query_count = 0
                local tx = {
                    query = function()
                        query_count = query_count + 1
                        return {{ metadata = "{}" }}, nil
                    end,
                    execute = function()
                        return true, nil
                    end,
                }
                local source_id = "ops_test.ns:reset_source"
                local edge = {
                    type = state_ops.COMMAND.SET_EDGE,
                    payload = {
                        source_id = source_id, target_id = "ops_test.ns:target",
                        edge_type = "imports", branch = TEST_BRANCH,
                    },
                }
                local result, err = state_ops.execute(tx, {
                    make_set_entry_cmd(source_id, "function.lua", "definition", nil, TEST_BRANCH),
                    edge,
                    edge,
                })
                test.is_nil(err)
                -- The first edge follows the successful reset. The duplicate
                -- must still use the normal lookup and report unchanged.
                test.eq(query_count, 1)
                test.is_true(result.changes_made)
                test.is_true(result.results[2].changes_made)
                test.is_false(result.results[3].changes_made)
            end)

            it("does not trust a caller absence hint across transactions", function()
                local queried = false
                local tx = {
                    query = function()
                        queried = true
                        return {{ metadata = "{}" }}, nil
                    end,
                    execute = function()
                        return true, nil
                    end,
                }
                local source_id = "ops_test.ns:boundary_source"
                local reset_result, reset_err = state_ops.execute({
                    query = function() error("set_entry must not query") end,
                    execute = function() return true, nil end,
                }, { make_set_entry_cmd(source_id, "function.lua", "definition", nil, TEST_BRANCH) })
                test.is_nil(reset_err)
                test.not_nil(reset_result)

                local result, err = state_ops.execute(tx, {{
                    type = state_ops.COMMAND.SET_EDGE,
                    payload = {
                        source_id = source_id, target_id = "ops_test.ns:target",
                        edge_type = "imports", branch = TEST_BRANCH, known_absent = true,
                    },
                }})
                test.is_nil(err)
                test.is_true(queried)
                test.is_false(result.changes_made)
            end)

            it("rejects edge missing required fields", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_EDGE,
                        payload = { source_id = "a:b", branch = TEST_BRANCH }
                    }
                })
                test.is_nil(result)
                test.not_nil(err)

                tx:rollback()
                db:release()
            end)
        end)

        describe("delete_edge", function()
            it("removes an existing edge", function()
                local db = must_db()
                local tx = must_tx(db)

                local source_id = make_entry_id("dedge_src_" .. uuid.v4():sub(1, 8))
                local target_id = make_entry_id("dedge_tgt_" .. uuid.v4():sub(1, 8))

                state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_EDGE,
                        payload = {
                            source_id = source_id,
                            target_id = target_id,
                            edge_type = "calls",
                            branch = TEST_BRANCH
                        }
                    }
                })
                tx:commit()
                db:release()

                db = must_db()
                tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.DELETE_EDGE,
                        payload = {
                            source_id = source_id,
                            target_id = target_id,
                            edge_type = "calls",
                            branch = TEST_BRANCH
                        }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)

                tx:commit()
                db:release()

                local reader = state_reader.for_edges(TEST_BRANCH)
                local edges, read_err = reader:with_sources(source_id):with_edge_types("calls"):all()
                test.is_nil(read_err)
                test.eq(#edges, 0)
            end)
        end)

        describe("set_attribute", function()
            it("sets an attribute on an entry", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("attr_set_" .. uuid.v4():sub(1, 8))

                state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "function.lua", "def", nil, TEST_BRANCH)
                })

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_ATTRIBUTE,
                        payload = {
                            entry_id = entry_id,
                            attr_key = "status",
                            attr_value = "published",
                            branch = TEST_BRANCH
                        }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)
                test.eq(result.results[1].attr_key, "status")

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH)
                local entries, read_err = reader:with_entries(entry_id):include_attributes():all()
                test.is_nil(read_err)
                test.eq(#entries, 1)
                test.eq(entries[1].attributes["status"], "published")
            end)

            it("rejects attribute missing required fields", function()
                local db = must_db()
                local tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_ATTRIBUTE,
                        payload = { entry_id = "a:b", branch = TEST_BRANCH }
                    }
                })
                test.is_nil(result)
                test.not_nil(err)

                tx:rollback()
                db:release()
            end)
        end)

        describe("delete_attribute", function()
            it("removes an attribute from an entry", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("attr_del_" .. uuid.v4():sub(1, 8))

                state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "function.lua", "def", nil, TEST_BRANCH)
                })
                state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.SET_ATTRIBUTE,
                        payload = {
                            entry_id = entry_id,
                            attr_key = "temp_flag",
                            attr_value = "true",
                            branch = TEST_BRANCH
                        }
                    }
                })
                tx:commit()
                db:release()

                db = must_db()
                tx = must_tx(db)

                local result, err = state_ops.execute(tx, {
                    {
                        type = state_ops.COMMAND.DELETE_ATTRIBUTE,
                        payload = {
                            entry_id = entry_id,
                            attr_key = "temp_flag",
                            branch = TEST_BRANCH
                        }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH)
                local entries, read_err = reader:with_entries(entry_id):include_attributes():all()
                test.is_nil(read_err)
                test.eq(#entries, 1)
                test.is_nil(entries[1].attributes["temp_flag"])
            end)
        end)

        describe("multiple commands", function()
            it("executes multiple commands in a single batch", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id_1 = make_entry_id("batch1_" .. uuid.v4():sub(1, 8))
                local entry_id_2 = make_entry_id("batch2_" .. uuid.v4():sub(1, 8))

                local result, err = state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id_1, "function.lua", "def1", "content1", TEST_BRANCH),
                    make_set_entry_cmd(entry_id_2, "library.lua", "def2", "content2", TEST_BRANCH),
                    {
                        type = state_ops.COMMAND.SET_EDGE,
                        payload = {
                            source_id = entry_id_1,
                            target_id = entry_id_2,
                            edge_type = "imports",
                            branch = TEST_BRANCH
                        }
                    }
                })
                test.is_nil(err)
                test.not_nil(result)
                test.eq(#result.results, 3)
                test.is_true(result.changes_made)

                tx:commit()
                db:release()

                local reader = state_reader.for_branch(TEST_BRANCH)
                local entries, read_err = reader:with_entries(entry_id_1, entry_id_2):all()
                test.is_nil(read_err)
                test.eq(#entries, 2)

                local edge_reader = state_reader.for_edges(TEST_BRANCH)
                local edges, edge_err = edge_reader:with_sources(entry_id_1):with_edge_types("imports"):all()
                test.is_nil(edge_err)
                test.eq(#edges, 1)
            end)

            it("rolls back all commands when one fails", function()
                local db = must_db()
                local tx = must_tx(db)

                local entry_id = make_entry_id("rollback_" .. uuid.v4():sub(1, 8))

                local result, err = state_ops.execute(tx, {
                    make_set_entry_cmd(entry_id, "function.lua", "def", nil, TEST_BRANCH),
                    { type = state_ops.COMMAND.SET_ENTRY, payload = { id = "test:x" } }
                })
                test.is_nil(result)
                test.not_nil(err)

                tx:rollback()
                db:release()
            end)
        end)

        describe("apply_commands", function()
            it("opens tx, executes, commits, releases on success", function()
                local entry_id = make_entry_id("apply_ok_" .. uuid.v4():sub(1, 8))
                local result, err = state_ops.apply_commands({
                    make_set_entry_cmd(entry_id, "function.lua", "def", nil, TEST_BRANCH),
                })
                test.is_nil(err)
                test.not_nil(result)
                test.is_true(result.changes_made)

                local reader = state_reader.for_branch(TEST_BRANCH)
                local rows, read_err = reader:with_entries(entry_id):all()
                test.is_nil(read_err)
                test.eq(#rows, 1)
            end)

            it("rolls back on execute failure", function()
                local entry_id = make_entry_id("apply_rb_" .. uuid.v4():sub(1, 8))
                local result, err = state_ops.apply_commands({
                    make_set_entry_cmd(entry_id, "function.lua", "def", nil, TEST_BRANCH),
                    { type = state_ops.COMMAND.SET_ENTRY, payload = { id = "test:x" } }
                })
                test.is_nil(result)
                test.not_nil(err)

                local reader = state_reader.for_branch(TEST_BRANCH)
                local rows, read_err = reader:with_entries(entry_id):all()
                test.is_nil(read_err)
                test.eq(#rows, 0)
            end)

            it("surfaces empty-commands error", function()
                local result, err = state_ops.apply_commands({})
                test.is_nil(result)
                test.not_nil(err)
                test.is_true(err:find("Command execution failed", 1, true) ~= nil)
            end)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
