local test = require("test")
local materialize = require("materialize")

local function define_tests()
    describe("State Materialize", function()
        -- Factory functions: materialize.entry() mutates its input (replaces
        -- inline source with file:// reference), so each test needs a fresh copy.
        local function simple_entry()
            return {
                id = "test.ns:my_func",
                kind = "function.lua",
                meta = { type = "handler", comment = "Test function" },
                data = {
                    source = "print('hello')",
                    method = "run",
                    modules = { "json" },
                    imports = {
                        helper = "test.ns:helper_lib",
                    },
                },
            }
        end

        local function bare_entry()
            return {
                id = "test.ns:bare",
                kind = "library.lua",
                meta = {},
                data = {
                    source = "return {}",
                },
            }
        end

        local function legacy_jet_page()
            return {
                id = "test.legacy.views:approval",
                kind = "template.jet",
                meta = {
                    type = "view.page",
                    name = "approval",
                    title = "Approval",
                    secure = true,
                },
                data = {
                    source = "<main>{{ title }}</main>",
                    set = "test.legacy.views:templates",
                    data_func = "test.legacy.views:approval.data",
                },
            }
        end

        describe("entry", function()
            it("produces valid state entry with required fields", function()
                local result, err = materialize.entry(simple_entry())
                test.is_nil(err)
                test.not_nil(result)
                test.eq(result.id, "test.ns:my_func")
                test.eq(result.kind, "function.lua")
                test.not_nil(result.definition)
                test.not_nil(result.definition_hash)
            end)

            it("extracts inline source as content", function()
                local result, err = materialize.entry(simple_entry())
                test.is_nil(err)
                test.not_nil(result)
                test.not_nil(result.content)
                test.eq(result.content, "print('hello')")
                test.not_nil(result.content_hash)
            end)

            it("populates attributes from meta", function()
                local result, err = materialize.entry(simple_entry())
                test.is_nil(err)
                test.not_nil(result)
                test.not_nil(result.attributes)
                test.eq(result.attributes["meta.type"], "handler")
                test.eq(result.attributes["meta.comment"], "Test function")
            end)

            it("handles entry with empty meta", function()
                local entry = {
                    id = "test.ns:no_meta",
                    kind = "library.lua",
                    meta = {},
                    data = { source = "return {}" },
                }
                local result, err = materialize.entry(entry)
                test.is_nil(err)
                test.not_nil(result)
                test.not_nil(result.definition)
            end)

            it("returns error for nil entry", function()
                local result, err = materialize.entry(nil)
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("returns error for entry missing id", function()
                local result, err = materialize.entry({ kind = "library.lua" })
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("returns error for invalid id format", function()
                local result, err = materialize.entry({ id = "nocolon", kind = "library.lua" })
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("does not extract content when source is file:// reference", function()
                local entry = {
                    id = "test.ns:file_ref",
                    kind = "function.lua",
                    data = { source = "file://file_ref.lua" },
                }
                local result, err = materialize.entry(entry)
                test.is_nil(err)
                test.not_nil(result)
                test.is_nil(result.content)
                test.is_nil(result.content_hash)
            end)

            it("materializes legacy template.jet pages as .jet source entries", function()
                local result, err = materialize.entry(legacy_jet_page())
                test.is_nil(err)
                test.not_nil(result)
                test.eq(result.id, "test.legacy.views:approval")
                test.eq(result.kind, "template.jet")
                test.eq(result.content, "<main>{{ title }}</main>")
                test.not_nil(result.content_hash)
                test.is_true(result.definition:find("kind: template.jet", 1, true) ~= nil)
                test.is_true(result.definition:find("source: file://approval.jet", 1, true) ~= nil)
                test.is_true(result.definition:find("set: test.legacy.views:templates", 1, true) ~= nil)
                test.is_true(result.definition:find("data_func: test.legacy.views:approval.data", 1, true) ~= nil)
                test.eq(result.attributes["meta.type"], "view.page")
            end)

            it("materializes template.set without inventing a content chunk", function()
                local result, err = materialize.entry({
                    id = "test.legacy.views:templates",
                    kind = "template.set",
                    meta = { description = "Legacy Jet template set" },
                    data = { engine = { development_mode = true } },
                })
                test.is_nil(err)
                test.not_nil(result)
                test.eq(result.kind, "template.set")
                test.is_nil(result.content)
                test.is_nil(result.content_hash)
                test.is_true(result.definition:find("kind: template.set", 1, true) ~= nil)
                test.is_true(result.definition:find("development_mode: true", 1, true) ~= nil)
            end)

            it("bounds header_cache across ephemeral namespace churn", function()
                materialize.clear_header_cache()
                test.eq(materialize.header_cache_size(), 0)

                local limit = materialize.HEADER_CACHE_MAX
                test.is_true(limit > 0)

                for i = 1, limit + 50 do
                    local ns = "test.ephemeral.ns_" .. tostring(i)
                    local result, err = materialize.entry({
                        id = ns .. ":item",
                        kind = "registry.entry",
                        data = { v = i },
                    })
                    test.is_nil(err)
                    test.not_nil(result)
                    test.is_true(result.definition:find("namespace: " .. ns, 1, true) ~= nil)
                    test.is_true(materialize.header_cache_size() <= limit)
                end

                test.eq(materialize.header_cache_size(), 50)
                materialize.clear_header_cache()
            end)
        end)

        describe("has_content", function()
            it("returns true for entries with inline source or prompt content", function()
                test.is_true(materialize.has_content(simple_entry()))
                test.is_true(materialize.has_content(legacy_jet_page()))
                test.is_true(materialize.has_content({
                    id = "test.ns:agent",
                    kind = "registry.entry",
                    meta = { type = "agent.gen1" },
                    data = { prompt = "You are helpful." },
                }))
            end)

            it("returns false for file:// refs, empty sources, and non-content kinds", function()
                test.is_false(materialize.has_content({
                    id = "test.ns:file_ref",
                    kind = "function.lua",
                    data = { source = "file://file_ref.lua" },
                }))
                test.is_false(materialize.has_content({
                    id = "test.ns:empty_src",
                    kind = "function.lua",
                    data = { source = "" },
                }))
                test.is_false(materialize.has_content({
                    id = "test.ns:templates",
                    kind = "template.set",
                    data = { engine = { development_mode = true } },
                }))
                test.is_false(materialize.has_content({
                    id = "test.ns:ep",
                    kind = "http.endpoint",
                    data = { method = "GET", path = "/ok" },
                }))
                test.is_false(materialize.has_content(nil))
            end)
        end)

        describe("extract_edges", function()
            it("extracts imports edges", function()
                local edges = materialize.extract_edges(simple_entry())
                test.not_nil(edges)

                local found_import = false
                for _, edge in ipairs(edges) do
                    if edge.edge_type == "imports" and edge.target_id == "test.ns:helper_lib" then
                        found_import = true
                        test.eq(edge.source_id, "test.ns:my_func")
                    end
                end
                test.is_true(found_import)
            end)

            it("extracts uses edges for modules", function()
                local edges = materialize.extract_edges(simple_entry())
                test.not_nil(edges)

                local found_module = false
                for _, edge in ipairs(edges) do
                    if edge.edge_type == "uses" and edge.target_id == "json" then
                        found_module = true
                    end
                end
                test.is_true(found_module)
            end)

            it("returns empty for entry with no dependencies", function()
                local entry = {
                    id = "test.ns:lonely",
                    kind = "library.lua",
                    meta = {},
                    data = {},
                }
                local edges = materialize.extract_edges(entry)
                test.not_nil(edges)
                test.eq(#edges, 0)
            end)

            it("returns empty for nil entry", function()
                local edges = materialize.extract_edges(nil)
                test.not_nil(edges)
                test.eq(#edges, 0)
            end)

            it("resolves local imports to full namespace", function()
                local entry = {
                    id = "myapp.core:service",
                    kind = "function.lua",
                    data = {
                        imports = {
                            util = "myapp.core:util",
                            remote = "other.ns:lib",
                        },
                    },
                }
                local edges = materialize.extract_edges(entry)
                local targets = {}
                for _, edge in ipairs(edges) do
                    if edge.edge_type == "imports" then
                        targets[edge.target_id] = true
                    end
                end
                test.is_true(targets["myapp.core:util"])
                test.is_true(targets["other.ns:lib"])
            end)
        end)

        describe("edges_to_commands", function()
            it("produces set_edge commands", function()
                local edges = {
                    {
                        source_id = "a:b",
                        target_id = "c:d",
                        edge_type = "imports",
                        metadata = {},
                    },
                }
                local cmds = materialize.edges_to_commands(edges, "main")
                test.not_nil(cmds)
                test.eq(#cmds, 1)
                test.eq(cmds[1].type, "set_edge")
                test.eq(cmds[1].payload.source_id, "a:b")
                test.eq(cmds[1].payload.target_id, "c:d")
                test.eq(cmds[1].payload.edge_type, "imports")
                test.eq(cmds[1].payload.branch, "main")
            end)

            it("skips edges with empty fields", function()
                local edges = {
                    { source_id = "", target_id = "c:d", edge_type = "imports", metadata = {} },
                    { source_id = "a:b", target_id = "", edge_type = "imports", metadata = {} },
                    { source_id = "a:b", target_id = "c:d", edge_type = "", metadata = {} },
                }
                local cmds = materialize.edges_to_commands(edges, "main")
                test.not_nil(cmds)
                test.eq(#cmds, 0)
            end)

            it("returns empty for empty edges list", function()
                local cmds = materialize.edges_to_commands({}, "main")
                test.not_nil(cmds)
                test.eq(#cmds, 0)
            end)

            it("extracts nested security and lifecycle edges alongside wildcard imports", function()
                local entry = {
                    id = "app.svc:worker",
                    kind = "process.lua",
                    meta = { parent = "root_parent", groups = { "admins" } },
                    data = {
                        imports = { helper = "local_helper", ext = "other:mod" },
                        modules = { "http", "sql" },
                        security = { policies = { "pol_a" }, token_store = "tok_store" },
                        lifecycle = { depends_on = { "db_res" }, security = { groups = { "svc_grp" } } },
                    },
                }
                local edges = materialize.extract_edges(entry)
                local seen = {}
                for _, e in ipairs(edges) do
                    seen[e.edge_type .. ":" .. e.target_id] = true
                end
                test.is_true(seen["imports:app.svc:local_helper"])
                test.is_true(seen["imports:other:mod"])
                test.is_true(seen["uses:http"])
                test.is_true(seen["uses:sql"])
                test.is_true(seen["uses:app.svc:admins"])
                test.is_true(seen["uses:app.svc:pol_a"])
                test.is_true(seen["uses:app.svc:svc_grp"])
                test.is_true(seen["references:app.svc:root_parent"])
                test.is_true(seen["references:app.svc:tok_store"])
                test.is_true(seen["references:app.svc:db_res"])
            end)
        end)

        describe("format_entry_structured", function()
            it("returns a string for entry with chunks", function()
                local entry = {
                    id = "test.ns:formatted",
                    kind = "function.lua",
                    chunks = {
                        {
                            type = "definition",
                            content = "version: \"1.0\"\nnamespace: test.ns\n\nentries:\n  # test.ns:formatted\n  - name: formatted\n    kind: function.lua\n    source: file://formatted.lua",
                        },
                        {
                            type = "content",
                            content = "return 42",
                        },
                    },
                }
                local result = materialize.format_entry_structured(entry, true)
                test.not_nil(result)
                test.eq(type(result), "string")
                test.is_true(result:find("definition") ~= nil)
                test.is_true(result:find("source") ~= nil)
                test.is_true(result:find("return 42") ~= nil)
            end)

            it("renders block scalar content verbatim, including # lines and blank lines", function()
                local entry = {
                    id = "test.docs:glossary",
                    kind = "registry.entry",
                    chunks = {
                        {
                            type = "definition",
                            content = "version: \"1.0\"\nnamespace: test.docs\n\nentries:\n  # test.docs:glossary\n  - name: glossary\n    kind: registry.entry\n    meta:\n      type: wippy.documentation.page\n    content: |\n      # Glossary\n\n      Terms used in the handbook.\n\n      ## Registry\n      LONGLINE\n",
                        },
                    },
                }
                entry.chunks[1].content = entry.chunks[1].content:gsub("LONGLINE", string.rep("x", 600))
                local result = materialize.format_entry_structured(entry, false)
                test.not_nil(result)
                test.is_true(result:find("\ncontent: |\n  # Glossary\n\n  Terms used in the handbook.\n\n  ## Registry\n  " .. string.rep("x", 600) .. "\n", 1, true) ~= nil,
                    "page content must keep headings, blank lines and long values")
                test.is_true(result:find("<definition>\nname: glossary\n", 1, true) ~= nil, "entry renders dedented from its list marker")
                test.is_nil(result:find("# test.docs:glossary", 1, true), "entry-level header comment stays outside the entry")
            end)

            it("returns nil for nil entry", function()
                local result = materialize.format_entry_structured(nil)
                test.is_nil(result)
            end)

            it("returns nil for entry without id", function()
                local result = materialize.format_entry_structured({ kind = "library.lua" })
                test.is_nil(result)
            end)
        end)

        describe("state_entry_to_registry", function()
            it("round-trips basic fields", function()
                local state, err = materialize.entry(bare_entry())
                test.is_nil(err)
                test.not_nil(state)

                local state_with_chunks = {
                    id = state.id,
                    kind = state.kind,
                    chunks = {
                        { type = "definition", content = state.definition },
                    },
                }
                if state.content then
                    table.insert(state_with_chunks.chunks, {
                        type = "content",
                        content = state.content,
                    })
                end

                local registry_entry, rt_err = materialize.state_entry_to_registry(state_with_chunks)
                test.is_nil(rt_err)
                test.not_nil(registry_entry)
                test.eq(registry_entry.id, "test.ns:bare")
                test.eq(registry_entry.kind, "library.lua")
            end)

            it("restores source content from chunks", function()
                local state, err = materialize.entry(simple_entry())
                test.is_nil(err)
                test.not_nil(state)

                local state_with_chunks = {
                    id = state.id,
                    kind = state.kind,
                    chunks = {
                        { type = "definition", content = state.definition },
                        { type = "content", content = state.content },
                    },
                }

                local registry_entry, rt_err = materialize.state_entry_to_registry(state_with_chunks)
                test.is_nil(rt_err)
                test.not_nil(registry_entry)
                test.eq((registry_entry :: any).data.source, state.content)
            end)

            it("puts non-meta YAML fields under entry.data", function()
                local registry_entry, rt_err = materialize.state_entry_to_registry({
                    id = "test.ns:probe.endpoint",
                    kind = "http.endpoint",
                    chunks = {
                        { type = "definition", content = [[
version: "1.0"
namespace: test.ns
entries:
  - name: probe.endpoint
    kind: http.endpoint
    meta:
      router: app:api
    method: POST
    path: /probe
    func: probe
]] },
                    },
                })
                test.is_nil(rt_err)
                test.not_nil(registry_entry)
                test.eq((registry_entry :: any).meta.router, "app:api")
                test.eq((registry_entry :: any).data.method, "POST")
                test.eq((registry_entry :: any).data.path, "/probe")
                test.eq((registry_entry :: any).data.func, "probe")
                test.is_nil((registry_entry :: any).method)
                test.is_nil((registry_entry :: any).path)
            end)

            it("returns error for nil state entry", function()
                local result, err = materialize.state_entry_to_registry(nil)
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("returns error for state entry without definition chunk", function()
                local result, err = materialize.state_entry_to_registry({
                    id = "x:y",
                    kind = "library.lua",
                    chunks = {},
                })
                test.is_nil(result)
                test.not_nil(err)
            end)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
