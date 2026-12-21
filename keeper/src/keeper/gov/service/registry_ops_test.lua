local test = require("test")
local registry_ops = require("registry_ops")
local gov_consts = require("gov_consts")

local function define_tests()
    describe("gov.service.registry_ops pure helpers", function()
        describe("deep_copy", function()
            it("returns non-tables unchanged", function()
                test.eq(registry_ops.deep_copy(42), 42)
                test.eq(registry_ops.deep_copy("x"), "x")
                test.eq(registry_ops.deep_copy(nil), nil)
                test.eq(registry_ops.deep_copy(true), true)
            end)

            it("duplicates a flat table so mutations do not leak", function()
                local src = { a = 1, b = 2 }
                local dst = registry_ops.deep_copy(src)
                dst.a = 99
                test.eq(src.a, 1)
                test.eq(dst.a, 99)
            end)

            it("recursively copies nested tables", function()
                local src = { inner = { v = { 1, 2, 3 } } }
                local dst = registry_ops.deep_copy(src)
                dst.inner.v[1] = 99
                test.eq(src.inner.v[1], 1)
            end)
        end)

        describe("is_empty_table", function()
            it("is true for {}", function()
                test.is_true(registry_ops.is_empty_table({}))
            end)

            it("is false for any populated table", function()
                test.is_false(registry_ops.is_empty_table({ 1 }))
                test.is_false(registry_ops.is_empty_table({ a = 1 }))
            end)

            it("is false for non-table inputs", function()
                test.is_false(registry_ops.is_empty_table(nil))
                test.is_false(registry_ops.is_empty_table("x"))
                test.is_false(registry_ops.is_empty_table(0))
            end)
        end)

        describe("is_json_array", function()
            it("recognizes a contiguous 1-based list", function()
                test.is_true(registry_ops.is_json_array({ "a", "b", "c" }))
            end)

            it("rejects empty tables", function()
                test.is_false(registry_ops.is_json_array({}))
            end)

            it("rejects maps", function()
                test.is_false(registry_ops.is_json_array({ a = 1 }))
            end)

            it("rejects mixed array+map", function()
                test.is_false(registry_ops.is_json_array({ "a", "b", extra = 1 }))
            end)

            it("rejects non-table input", function()
                test.is_false(registry_ops.is_json_array(nil))
                test.is_false(registry_ops.is_json_array("x"))
            end)
        end)

        describe("merge_explicit", function()
            it("copies scalar overrides into the result", function()
                local out = registry_ops.merge_explicit({ a = 1 }, { a = 2, b = 3 })
                test.eq(out.a, 2)
                test.eq(out.b, 3)
            end)

            it("deletes a key when override value is an empty table", function()
                local out = registry_ops.merge_explicit({ a = 1, b = 2 }, { a = {} })
                test.is_nil(out.a)
                test.eq(out.b, 2)
            end)

            it("replaces arrays rather than merging them", function()
                local out = registry_ops.merge_explicit({ tags = { "x", "y" } }, { tags = { "z" } })
                if type(out.tags) ~= "table" then error("tags missing") end
                local tags = out.tags :: string[]
                test.eq(#tags, 1)
                test.eq(tags[1], "z")
            end)

            it("recurses into nested maps", function()
                local out = registry_ops.merge_explicit(
                    { meta = { a = 1, b = 2 } },
                    { meta = { b = 99, c = 3 } }
                )
                test.eq(out.meta.a, 1)
                test.eq(out.meta.b, 99)
                test.eq(out.meta.c, 3)
            end)

            it("does not mutate the target", function()
                local target = { a = 1, nested = { v = 10 } }
                registry_ops.merge_explicit(target, { a = 2, nested = { v = 20 } })
                test.eq(target.a, 1)
                test.eq(target.nested.v, 10)
            end)
        end)

        describe("apply_updates", function()
            local base = { id = "ns:e", kind = "function.lua",
                meta = { title = "old", tags = { "x" } },
                data = { source = "s0" } }

            it("flags updates_made=false when payload has no recognized fields", function()
                local _, updates_made = registry_ops.apply_updates(base, {}, true)
                test.is_false(updates_made)
            end)

            it("applies kind override verbatim and flags updates_made", function()
                local out, updates_made = registry_ops.apply_updates(base, { kind = "library.lua" }, true)
                test.is_true(updates_made)
                test.eq(out.kind, "library.lua")
                test.eq(out.id, "ns:e")
            end)

            it("merges meta when should_merge is true", function()
                local out = registry_ops.apply_updates(base, { meta = { title = "new" } }, true)
                local meta = out.meta
                if not meta then error("expected meta") end
                local tags = meta.tags :: any
                if not tags then error("expected merged tags") end
                test.eq(meta.title, "new")
                test.eq(tags[1], "x")
            end)

            it("replaces meta wholesale when should_merge is false", function()
                local out = registry_ops.apply_updates(base, { meta = { title = "new" } }, false)
                test.eq(out.meta.title, "new")
                test.is_nil(out.meta.tags)
            end)

            it("merges data when should_merge is true", function()
                local out = registry_ops.apply_updates(base, { data = { extra = 1 } }, true)
                test.eq(out.data.source, "s0")
                test.eq(out.data.extra, 1)
            end)

            it("replaces data wholesale when should_merge is false", function()
                local out = registry_ops.apply_updates(base, { data = { extra = 1 } }, false)
                test.eq(out.data.extra, 1)
                test.is_nil(out.data.source)
            end)

            it("deep-copies meta/data from the source entry so the result is independent", function()
                local entry = { id = "x", kind = "k", meta = { nested = { v = 1 } }, data = {} }
                local out = registry_ops.apply_updates(entry, { kind = "k2" }, true)
                out.meta.nested.v = 99
                test.eq(entry.meta.nested.v, 1)
            end)
        end)

        describe("update_changeset", function()
            it("uses governance registry update operations with runtime registry data", function()
                local source = "local function handler() return { ok = true } end\nreturn { handler = handler }"
                local entry = {
                    id = "app:test",
                    kind = "function.lua",
                    meta = { comment = "probe" },
                    data = {
                        method = "handler",
                        source = source,
                    },
                }
                local changeset, err = registry_ops.update_changeset(entry)
                test.is_nil(err)
                test.eq(#changeset, 1)
                local change = changeset[1]
                if not change then error("expected changeset entry") end
                local changed_entry = change.entry :: any
                test.eq(change.kind, gov_consts.REGISTRY_OPERATIONS.UPDATE)
                test.eq(changed_entry.id, "app:test")
                test.eq(changed_entry.kind, "function.lua")
                test.eq(changed_entry.meta.comment, "probe")
                test.eq(changed_entry.data.method, "handler")
                test.eq(changed_entry.data.source, source)
                test.eq(entry.data.source, source)
                test.is_nil(changed_entry.definition)
                test.is_nil(changed_entry.content)
            end)

            it("rejects invalid entries before governance publish", function()
                local changeset, err = registry_ops.update_changeset({ id = "bad", kind = "function.lua", data = {} })
                test.is_nil(changeset)
                test.not_nil(err)
            end)
        end)

        describe("entry_matches_query", function()
            local entry = {
                id = "app.web:public",
                kind = "http.router",
                meta = {
                    type = "http.router",
                    title = "Public Web Router",
                    comment = "Receives public API traffic",
                },
            }

            it("matches id, kind, and metadata text case-insensitively", function()
                test.is_true(registry_ops.entry_matches_query(entry, "APP.WEB"))
                test.is_true(registry_ops.entry_matches_query(entry, "router"))
                test.is_true(registry_ops.entry_matches_query(entry, "public api"))
            end)

            it("rejects unrelated text", function()
                test.is_false(registry_ops.entry_matches_query(entry, "sqlite"))
            end)

            it("treats empty query as a match", function()
                test.is_true(registry_ops.entry_matches_query(entry, ""))
                test.is_true(registry_ops.entry_matches_query(entry, nil))
            end)
        end)

        describe("list_entries", function()
            local function with_registry(stub, fn)
                registry_ops._registry = stub
                local ok, res = pcall(fn)
                registry_ops._registry = nil
                if not ok then error(res) end
                return res
            end

            it("returns live registry pages in ascending id order", function()
                local first, err1 = registry_ops.list_entries({ limit = 25, offset = 0 })
                test.is_nil(err1)
                test.is_true(first.total > 25, "expected more than 25 entries in test registry")
                test.eq(#first.entries, 25)
                for i = 2, #first.entries do
                    test.is_true(first.entries[i - 1].id < first.entries[i].id,
                        "entries out of ascending id order: " .. tostring(first.entries[i - 1].id)
                            .. " >= " .. tostring(first.entries[i].id))
                end

                local second, err2 = registry_ops.list_entries({ limit = 25, offset = 25 })
                test.is_nil(err2)
                test.is_true(#second.entries > 0)
                test.is_true(first.entries[#first.entries].id < second.entries[1].id,
                    "page boundary out of ascending id order")
            end)

            it("covers every entry once in ascending id order when registry.find order changes between pages", function()
                local e1 = { id = "app.deps:alpha", kind = "ns.dependency", meta = {} }
                local e2 = { id = "app.deps:beta", kind = "ns.dependency", meta = {} }
                local e3 = { id = "app.deps:gamma", kind = "ns.dependency", meta = {} }
                local e4 = { id = "app.deps:delta", kind = "ns.dependency", meta = {} }
                local e5 = { id = "app.deps:epsilon", kind = "ns.dependency", meta = {} }

                local orders = {
                    { e3, e1, e5, e2, e4 },
                    { e5, e4, e3, e2, e1 },
                    { e2, e5, e1, e4, e3 },
                }
                local calls = 0

                with_registry({
                    find = function()
                        calls = calls + 1
                        return orders[calls]
                    end,
                }, function()
                    local seen = {}
                    local offset = 0
                    local has_more = true
                    while has_more do
                        local page, err = registry_ops.list_entries({
                            kind = "ns.dependency",
                            limit = 2,
                            offset = offset,
                        })
                        test.is_nil(err)
                        test.eq(page.total, 5)
                        for _, item in ipairs(page.entries) do
                            table.insert(seen, item.id)
                        end
                        has_more = page.has_more
                        offset = offset + page.limit
                    end

                    test.eq(calls, 3)
                    test.eq(#seen, 5)
                    test.eq(seen[1], "app.deps:alpha")
                    test.eq(seen[2], "app.deps:beta")
                    test.eq(seen[3], "app.deps:delta")
                    test.eq(seen[4], "app.deps:epsilon")
                    test.eq(seen[5], "app.deps:gamma")
                end)
            end)

            it("covers every entry once in ascending id order when snapshot:entries order changes and never mutates shared slices", function()
                local e1 = { id = "ns:a", kind = "function.lua", meta = { title = "match" } }
                local e2 = { id = "ns:b", kind = "function.lua", meta = { title = "other" } }
                local e3 = { id = "ns:c", kind = "function.lua", meta = { title = "match" } }
                local e4 = { id = "ns:d", kind = "function.lua", meta = { title = "match" } }
                local e5 = { id = "ns:e", kind = "function.lua", meta = { title = "match" } }

                local shared_orders = {
                    { e5, e3, e1, e4, e2 },
                    { e4, e2, e5, e1, e3 },
                    { e2, e1, e4, e3, e5 },
                }
                local calls = 0

                with_registry({
                    snapshot = function()
                        calls = calls + 1
                        local backing = shared_orders[calls]
                        return {
                            entries = function() return backing end,
                        }
                    end,
                }, function()
                    local seen = {}
                    local offset = 0
                    local has_more = true
                    while has_more do
                        local page, err = registry_ops.list_entries({ limit = 2, offset = offset })
                        test.is_nil(err)
                        test.eq(page.total, 5)
                        for _, item in ipairs(page.entries) do
                            table.insert(seen, item.id)
                        end
                        has_more = page.has_more
                        offset = offset + page.limit
                    end

                    test.eq(calls, 3)
                    test.eq(#seen, 5)
                    test.eq(seen[1], "ns:a")
                    test.eq(seen[2], "ns:b")
                    test.eq(seen[3], "ns:c")
                    test.eq(seen[4], "ns:d")
                    test.eq(seen[5], "ns:e")

                    -- Shared backing tables remain in their original order.
                    test.eq(shared_orders[1][1].id, "ns:e")
                    test.eq(shared_orders[1][2].id, "ns:c")
                    test.eq(shared_orders[2][1].id, "ns:d")
                    test.eq(shared_orders[3][1].id, "ns:b")
                end)

                -- Query filtering also computes total and pages in ascending id order.
                calls = 0
                with_registry({
                    snapshot = function()
                        calls = calls + 1
                        local backing = shared_orders[calls]
                        return {
                            entries = function() return backing end,
                        }
                    end,
                }, function()
                    local seen = {}
                    local offset = 0
                    local has_more = true
                    while has_more do
                        local page, err = registry_ops.list_entries({ query = "match", limit = 2, offset = offset })
                        test.is_nil(err)
                        test.eq(page.total, 4)
                        for _, item in ipairs(page.entries) do
                            table.insert(seen, item.id)
                        end
                        has_more = page.has_more
                        offset = offset + page.limit
                    end

                    test.eq(calls, 2)
                    test.eq(#seen, 4)
                    test.eq(seen[1], "ns:a")
                    test.eq(seen[2], "ns:c")
                    test.eq(seen[3], "ns:d")
                    test.eq(seen[4], "ns:e")
                end)
            end)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
