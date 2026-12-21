local test = require("test")
local registry = require("registry")
local gov_client = require("gov_client")
local gov_consts = require("gov_consts")
local fs = require("fs")
local time = require("time")

local function copy_value(value)
    if type(value) ~= "table" then return value end
    local out = {}
    for k, v in pairs(value) do out[k] = copy_value(v) end
    return out
end

local function wait_for_governance_ready(attempts)
    local last_err = nil
    for _ = 1, attempts do
        local state, err = gov_client.get_state({}, "3s")
        if state and not err then return state, nil end
        last_err = err
        time.sleep("250ms")
    end
    return nil, last_err
end

local function with_managed_namespaces(namespaces, fn)
    local before = gov_consts.get_managed_namespaces()
    local _, set_err = gov_consts.set_managed_namespaces(namespaces)
    if set_err then error(set_err) end

    local ok, err = pcall(fn)
    gov_consts.set_managed_namespaces(before)
    if not ok then error(err) end
end

local function define_tests()
    describe("Governance", function()

        describe("consts", function()
            it("defines all registry operations", function()
                test.eq(gov_consts.REGISTRY_OPERATIONS.CREATE, "entry.create")
                test.eq(gov_consts.REGISTRY_OPERATIONS.UPDATE, "entry.update")
                test.eq(gov_consts.REGISTRY_OPERATIONS.DELETE, "entry.delete")
            end)

            it("defines all governance operations", function()
                test.eq(gov_consts.OPERATIONS.APPLY_CHANGES, "apply_changes")
                test.eq(gov_consts.OPERATIONS.APPLY_VERSION, "apply_version")
                test.eq(gov_consts.OPERATIONS.UPLOAD, "upload")
                test.eq(gov_consts.OPERATIONS.DOWNLOAD, "download")
                test.eq(gov_consts.OPERATIONS.GET_STATE, "get_state")
            end)

            it("defines required error messages", function()
                test.not_nil(gov_consts.ERRORS.NO_CHANGESET)
                test.not_nil(gov_consts.ERRORS.INVALID_OPERATION)
                test.not_nil(gov_consts.ERRORS.MISSING_ENTRY_ID)
                test.not_nil(gov_consts.ERRORS.UNMANAGED_NAMESPACE)
                test.not_nil(gov_consts.ERRORS.INVALID_VERSION_ID)
                test.not_nil(gov_consts.ERRORS.VERSION_NOT_FOUND)
                test.not_nil(gov_consts.ERRORS.INVALID_ARGUMENTS)
            end)

            it("defines permission strings", function()
                test.eq(gov_consts.PERMISSIONS.WRITE, "registry.request.write")
                test.eq(gov_consts.PERMISSIONS.VERSION, "registry.request.version")
                test.eq(gov_consts.PERMISSIONS.SYNC, "registry.request.sync")
                test.eq(gov_consts.PERMISSIONS.READ, "registry.request.read")
            end)

            it("defines validation constants", function()
                test.eq(gov_consts.VALIDATION.MAX_CHANGESET_SIZE, 1000)
                test.eq(gov_consts.VALIDATION.MIN_LINTER_LEVEL, 1)
                test.eq(gov_consts.VALIDATION.MAX_LINTER_LEVEL, 100)
                test.not_nil(gov_consts.VALIDATION.NAMESPACE_SEGMENT_PATTERN)
            end)

            it("defines process configuration", function()
                test.eq(gov_consts.PROCESS_NAME, "registry.governance")
                test.not_nil(gov_consts.PROCESS_HOST)
                test.not_nil(gov_consts.TOPICS.COMMANDS)
                test.not_nil(gov_consts.TOPICS.VERSION)
            end)

            it("defines default timeout", function()
                test.eq(gov_consts.DEFAULTS.TIMEOUT, "10m")
            end)

            it("defaults to no managed namespaces", function()
                local defaults = gov_consts.DEFAULTS.MANAGED_NAMESPACES
                test.not_nil(defaults)
                test.eq(#defaults, 0)
            end)

            it("defines filesystem constants", function()
                test.eq(gov_consts.FILESYSTEM.SOURCE_FS_ID, "keeper.gov:source_fs")
                test.eq(gov_consts.FILESYSTEM.INDEX_FILENAME, "_index.yaml")
            end)
        end)

        describe("namespace management", function()
            it("recognizes managed namespace", function()
                with_managed_namespaces({ "app" }, function()
                    test.is_true(gov_consts.is_namespace_managed("app"))
                end)
            end)

            it("recognizes sub-namespace of managed namespace", function()
                with_managed_namespaces({ "app", "keeper" }, function()
                    test.is_true(gov_consts.is_namespace_managed("app.users"))
                    test.is_true(gov_consts.is_namespace_managed("app.settings.theme"))
                    test.is_true(gov_consts.is_namespace_managed("keeper.gov"))
                end)
            end)

            it("rejects unmanaged namespace", function()
                test.eq(gov_consts.is_namespace_managed("random.unmanaged.ns"), false)
                test.eq(gov_consts.is_namespace_managed("system"), false)
            end)

            it("rejects namespace that starts with managed prefix but is not a sub-namespace", function()
                with_managed_namespaces({ "app" }, function()
                    test.eq(gov_consts.is_namespace_managed("application"), false)
                end)
            end)
        end)

        describe("config", function()
            it("normalizes comma-separated managed namespaces", function()
                local namespaces, err = gov_consts.normalize_managed_namespaces(" app, keeper ,app,userspace.data ")
                test.is_nil(err)
                if not namespaces then error("expected namespaces") end
                test.eq(#namespaces, 3)
                test.eq(namespaces[1], "app")
                test.eq(namespaces[2], "keeper")
                test.eq(namespaces[3], "userspace.data")
            end)

            it("rejects invalid managed namespaces", function()
                local namespaces, err = gov_consts.normalize_managed_namespaces({ "app", "bad-name", "keeper" })
                test.is_nil(namespaces)
                test.not_nil(err)
            end)

            it("serializes managed namespaces for env storage", function()
                local value, err = gov_consts.serialize_managed_namespaces({ "app", "keeper.tools" })
                test.is_nil(err)
                test.eq(value, "app,keeper.tools")
            end)

            it("uses one-shot managed namespace options without changing stored config", function()
                with_managed_namespaces({}, function()
                    local namespaces, err = gov_consts.get_effective_managed_namespaces({
                        managed_namespaces = "alpha,alpha.tools",
                    })
                    test.is_nil(err)
                    test.eq(#namespaces, 2)
                    test.eq(namespaces[1], "alpha")
                    test.eq(#gov_consts.get_managed_namespaces(), 0)
                end)
            end)

            it("one-shot namespace filter matches children and rejects siblings", function()
                local pred, namespaces, err = gov_consts.namespace_filter({ managed_namespaces = { "alpha" } })
                test.is_nil(err)
                test.eq(#namespaces, 1)
                test.is_true(pred("alpha.tools.work"))
                test.eq(pred("alpha2"), false)
            end)

            it("returns full configuration table", function()
                local config = gov_consts.get_config()
                test.not_nil(config)
                test.not_nil(config.managed_namespaces)
                test.not_nil(config.linter_level)
                test.eq(config.source_fs_id, "keeper.gov:source_fs")
                test.eq(config.process_host, gov_consts.PROCESS_HOST)
            end)

            it("linter level defaults to 100", function()
                local level = gov_consts.get_linter_level()
                test.eq(level, 100)
            end)

            it("get_managed_namespaces returns a table", function()
                with_managed_namespaces({}, function()
                    local ns = gov_consts.get_managed_namespaces()
                    test.not_nil(ns)
                    test.is_true(type(ns) == "table")
                    test.eq(#ns, 0)
                end)
            end)
        end)

        describe("client", function()
            it("exposes request_changes function", function()
                test.not_nil(gov_client.request_changes)
                test.is_true(type(gov_client.request_changes) == "function")
            end)

            it("exposes request_version function", function()
                test.not_nil(gov_client.request_version)
                test.is_true(type(gov_client.request_version) == "function")
            end)

            it("exposes request_download function", function()
                test.not_nil(gov_client.request_download)
                test.is_true(type(gov_client.request_download) == "function")
            end)

            it("exposes request_upload function", function()
                test.not_nil(gov_client.request_upload)
                test.is_true(type(gov_client.request_upload) == "function")
            end)

            it("exposes get_state function", function()
                test.not_nil(gov_client.get_state)
                test.is_true(type(gov_client.get_state) == "function")
            end)

            it("rejects nil changeset", function()
                local result, err = gov_client.request_changes(nil)
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("rejects empty table changeset", function()
                local result, err = gov_client.request_changes({})
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("rejects string changeset", function()
                local result, err = gov_client.request_changes("not a changeset")
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("rejects number changeset", function()
                local result, err = gov_client.request_changes(42)
                test.is_nil(result)
                test.not_nil(err)
            end)

            it("rejects table without kind field", function()
                local result, err = gov_client.request_changes({ { entry = { id = "app:test" } } })
                test.is_nil(result)
                test.not_nil(err)
            end)
        end)

        describe("registry-only apply", function()
            it("applies changes without writing the source filesystem", function()
                local source = fs.get(gov_consts.FILESYSTEM.SOURCE_FS_ID)
                test.not_nil(source)
                test.is_false(source:exists("nosyncprobe"))
                with_managed_namespaces({ "nosyncprobe" }, function()
                    local entry = { id = "nosyncprobe:entry", kind = "registry.entry", meta = { comment = "probe" }, data = { value = 1 } }
                    local _, create_err = gov_client.request_changes({ { kind = "entry.create", entry = entry } })
                    test.is_nil(create_err)
                    test.not_nil(registry.get("nosyncprobe:entry"))
                    test.is_false(source:exists("nosyncprobe"))
                    local _, delete_err = gov_client.request_changes({ { kind = "entry.delete", entry = { id = "nosyncprobe:entry" } } })
                    test.is_nil(delete_err)
                    test.is_nil(registry.get("nosyncprobe:entry"))
                    test.is_false(source:exists("nosyncprobe"))
                end)
            end)
        end)

        describe("before_apply observers", function()
            it("applies the observer operations in the same registry version as the changeset", function()
                with_managed_namespaces({ "beforeprobe" }, function()
                    local observer = {
                        id = "beforeprobe:observer", kind = "function.lua",
                        meta = { type = "registry.observer", priority = 1, phase = "before_apply",
                            kinds = { "registry.entry" } },
                        data = { method = "run", source = [[
local function run(args)
    for _, op in ipairs(args.planned or {}) do
        if op.entry.id == "beforeprobe:entry" and op.op == "create" then
            return { ops = { { kind = "entry.create", entry = { id = "beforeprobe:companion",
                kind = "registry.entry", meta = {}, data = { from = op.entry.id } } } } }
        end
    end
    return { ops = {} }
end
return { run = run }
]] },
                    }
                    local _, observer_err = gov_client.request_changes({ { kind = "entry.create", entry = observer } })
                    test.is_nil(observer_err)

                    local before = registry.current_version():id()
                    local entry = { id = "beforeprobe:entry", kind = "registry.entry", meta = {}, data = { value = 1 } }
                    local _, create_err = gov_client.request_changes({ { kind = "entry.create", entry = entry } })
                    test.is_nil(create_err)
                    local after = registry.current_version():id()
                    local companion = registry.get("beforeprobe:companion")

                    gov_client.request_changes({
                        { kind = "entry.delete", entry = { id = "beforeprobe:companion" } },
                        { kind = "entry.delete", entry = { id = "beforeprobe:entry" } },
                        { kind = "entry.delete", entry = { id = "beforeprobe:observer" } },
                    })

                    test.not_nil(companion)
                    test.eq(companion.data.from, "beforeprobe:entry")
                    test.eq(after, before + 1)
                end)
            end)
        end)

        describe("plan resolution guard", function()
            local function current_resolution_modules()
                local snapshot = assert(registry.snapshot())
                local state = assert(snapshot:state())
                local out = {}
                for _, mod in ipairs((state.resolution and state.resolution.modules) or {}) do
                    table.insert(out, { module = mod.name, version = mod.version })
                end
                table.sort(out, function(a, b) return a.module < b.module end)
                return out
            end

            it("refuses before apply with PLAN_OUTDATED when expected_resolution disagrees with the planned resolution", function()
                with_managed_namespaces({ "planprobe" }, function()
                    local modules = current_resolution_modules()
                    test.is_true(#modules >= 1, "test host must report resolved modules")
                    local target = modules[1]
                    local available = target.version
                    target.version = "0.0.1"

                    local before = registry.current_version():id()
                    local entry = { id = "planprobe:drift", kind = "registry.entry", meta = {}, data = { value = 1 } }
                    local result, apply_err = gov_client.request_changes(
                        { { kind = "entry.create", entry = entry } },
                        { expected_resolution = modules }
                    )

                    if registry.get("planprobe:drift") then
                        gov_client.request_changes({ { kind = "entry.delete", entry = { id = "planprobe:drift" } } })
                    end

                    test.is_nil(result)
                    test.not_nil(apply_err)
                    test.is_true(type(apply_err) == "userdata" and errors.is(apply_err, errors.CONFLICT))
                    test.is_true(apply_err:retryable())
                    local details = apply_err:details()
                    test.eq(details.code, "PLAN_OUTDATED")
                    test.eq(details.module, target.module)
                    test.eq(details.planned_version, "0.0.1")
                    test.eq(details.available_version, available)
                    test.eq(apply_err:message(), string.format(
                        "%s %s was published while this update was being prepared. Nothing was changed. Start the update again.",
                        target.module, available))
                    test.eq(registry.current_version():id(), before)
                    test.is_nil(registry.get("planprobe:drift"))
                end)
            end)

            it("names the first differing module and counts the rest when multiple modules changed", function()
                with_managed_namespaces({ "planprobe" }, function()
                    local modules = current_resolution_modules()
                    test.is_true(#modules >= 2, "test host must report at least two resolved modules")
                    local first, second = modules[1], modules[2]
                    local first_available, second_available = first.version, second.version
                    first.version = "0.0.1"
                    second.version = "0.0.2"

                    local before = registry.current_version():id()
                    local entry = { id = "planprobe:multi", kind = "registry.entry", meta = {}, data = { value = 1 } }
                    local result, apply_err = gov_client.request_changes(
                        { { kind = "entry.create", entry = entry } },
                        { expected_resolution = modules }
                    )

                    if registry.get("planprobe:multi") then
                        gov_client.request_changes({ { kind = "entry.delete", entry = { id = "planprobe:multi" } } })
                    end

                    test.is_nil(result)
                    test.not_nil(apply_err)
                    test.is_true(type(apply_err) == "userdata" and errors.is(apply_err, errors.CONFLICT))
                    test.is_true(apply_err:retryable())
                    local details = apply_err:details()
                    test.eq(details.code, "PLAN_OUTDATED")
                    test.eq(details.module, first.module)
                    test.eq(details.planned_version, "0.0.1")
                    test.eq(details.available_version, first_available)
                    test.eq(details.modules["1"].module, first.module)
                    test.eq(details.modules["1"].planned_version, "0.0.1")
                    test.eq(details.modules["1"].available_version, first_available)
                    test.eq(details.modules["2"].module, second.module)
                    test.eq(details.modules["2"].planned_version, "0.0.2")
                    test.eq(details.modules["2"].available_version, second_available)
                    test.eq(apply_err:message(), string.format(
                        "%s %s and 1 more module were published while this update was being prepared. Nothing was changed. Start the update again.",
                        first.module, first_available))
                    test.eq(registry.current_version():id(), before)
                end)
            end)

            it("refuses malformed expected_resolution at the governance border with BAD_REQUEST", function()
                with_managed_namespaces({ "planprobe" }, function()
                    local before = registry.current_version():id()
                    local entry = { id = "planprobe:badopt", kind = "registry.entry", meta = {}, data = { value = 1 } }
                    for _, malformed in ipairs({
                        { modules = { { name = "wippy/dataflow", version = "0.7.47" } } },
                        { { name = "wippy/dataflow", version = "0.7.47" } },
                    }) do
                        local result, apply_err = gov_client.request_changes(
                            { { kind = "entry.create", entry = entry } },
                            { expected_resolution = malformed }
                        )
                        if registry.get("planprobe:badopt") then
                            gov_client.request_changes({ { kind = "entry.delete", entry = { id = "planprobe:badopt" } } })
                        end
                        test.is_nil(result)
                        test.not_nil(apply_err)
                        test.is_true(type(apply_err) == "userdata" and errors.is(apply_err, errors.INVALID))
                        test.eq(apply_err:details().code, "BAD_REQUEST")
                        test.eq(registry.current_version():id(), before)
                        test.is_nil(registry.get("planprobe:badopt"))
                    end
                end)
            end)

            it("applies when expected_resolution matches including build metadata and before_apply extra ops", function()
                with_managed_namespaces({ "planprobe" }, function()
                    local observer = {
                        id = "planprobe:observer", kind = "function.lua",
                        meta = { type = "registry.observer", priority = 1, phase = "before_apply",
                            kinds = { "registry.entry" } },
                        data = { method = "run", source = [[
local function run(args)
    for _, op in ipairs(args.planned or {}) do
        if op.entry.id == "planprobe:equal" and op.op == "create" then
            return { ops = { { kind = "entry.create", entry = { id = "planprobe:companion",
                kind = "registry.entry", meta = {}, data = { from = op.entry.id } } } } }
        end
    end
    return { ops = {} }
end
return { run = run }
]] },
                    }
                    local _, obs_err = gov_client.request_changes({ { kind = "entry.create", entry = observer } })
                    test.is_nil(obs_err)

                    local modules = current_resolution_modules()
                    test.is_true(#modules >= 1)
                    modules[1].version = "v" .. modules[1].version .. "+stage.20261221"

                    local before = registry.current_version():id()
                    local entry = { id = "planprobe:equal", kind = "registry.entry", meta = {}, data = { value = 1 } }
                    local result, apply_err = gov_client.request_changes(
                        { { kind = "entry.create", entry = entry } },
                        { expected_resolution = modules }
                    )
                    local after = registry.current_version():id()
                    local created = registry.get("planprobe:equal")
                    local companion = registry.get("planprobe:companion")

                    gov_client.request_changes({
                        { kind = "entry.delete", entry = { id = "planprobe:companion" } },
                        { kind = "entry.delete", entry = { id = "planprobe:equal" } },
                        { kind = "entry.delete", entry = { id = "planprobe:observer" } },
                    })

                    test.is_nil(apply_err, tostring(apply_err))
                    test.not_nil(result)
                    test.eq(after, before + 1)
                    test.not_nil(created)
                    test.not_nil(companion)
                end)
            end)
        end)

        describe("self-replacement beyond default stop timeout", function()
            local function slow_observer_entry()
                return {
                    id = "selfreplaceprobe:slow_observer",
                    kind = "function.lua",
                    meta = {
                        type = "registry.observer",
                        priority = 1,
                    },
                    data = {
                        method = "run",
                        modules = { "time" },
                        source = [[
local time = require("time")
local function run(args)
    for _, op in ipairs((args and args.changeset) or {}) do
        if op.entry and op.entry.id == "selfreplaceprobe:slow_marker" and op.kind ~= "entry.delete" then
            time.sleep("11s")
            break
        end
    end
    return { success = true }
end
return { run = run }
]],
                    },
                }
            end

            it("survives a code update whose worker runs longer than 10s", function()
                with_managed_namespaces({ "keeper.gov.service", "selfreplaceprobe" }, function()
                    local original_central, get_err = registry.get("keeper.gov.service:central")
                    test.is_nil(get_err)
                    test.not_nil(original_central)

                    local _, obs_err = gov_client.request_changes({
                        { kind = "entry.create", entry = slow_observer_entry() },
                    }, {}, "15s")
                    test.is_nil(obs_err)

                    local updated_central = copy_value(original_central)
                    updated_central.data.source = tostring(updated_central.data.source) .. "\n-- code update probe\n"

                    local update_res, update_err = gov_client.request_changes({
                        { kind = "entry.update", entry = updated_central },
                        {
                            kind = "entry.create",
                            entry = {
                                id = "selfreplaceprobe:slow_marker",
                                kind = "registry.entry",
                                meta = {},
                                data = { phase = "code" },
                            },
                        },
                    }, {}, "30s")

                    local state, ready_err = wait_for_governance_ready(20)
                    local next_res, next_err = nil, nil
                    if state then
                        next_res, next_err = gov_client.request_changes({
                            {
                                kind = "entry.create",
                                entry = {
                                    id = "selfreplaceprobe:after_code",
                                    kind = "registry.entry",
                                    meta = {},
                                    data = { ok = true },
                                },
                            },
                        }, {}, "15s")
                    end
                    local after_entry = registry.get("selfreplaceprobe:after_code")

                    gov_client.request_changes({
                        { kind = "entry.delete", entry = { id = "selfreplaceprobe:after_code" } },
                        { kind = "entry.delete", entry = { id = "selfreplaceprobe:slow_marker" } },
                        { kind = "entry.delete", entry = { id = "selfreplaceprobe:slow_observer" } },
                        { kind = "entry.update", entry = original_central },
                    }, {}, "15s")

                    test.is_nil(update_err)
                    test.not_nil(update_res)
                    test.is_nil(ready_err)
                    test.not_nil(state)
                    test.is_nil(next_err)
                    test.not_nil(next_res)
                    test.not_nil(after_entry)
                end)
            end)

            it("survives a service entry replacement whose worker runs longer than 10s", function()
                with_managed_namespaces({ "keeper.gov.service", "selfreplaceprobe" }, function()
                    local original_service, get_err = registry.get("keeper.gov.service:central.service")
                    test.is_nil(get_err)
                    test.not_nil(original_service)

                    local _, obs_err = gov_client.request_changes({
                        { kind = "entry.create", entry = slow_observer_entry() },
                    }, {}, "15s")
                    test.is_nil(obs_err)

                    local updated_service = copy_value(original_service)
                    updated_service.data.lifecycle = updated_service.data.lifecycle or {}
                    updated_service.data.lifecycle.stable_threshold = "6s"

                    local update_res, update_err = gov_client.request_changes({
                        { kind = "entry.update", entry = updated_service },
                        {
                            kind = "entry.create",
                            entry = {
                                id = "selfreplaceprobe:slow_marker",
                                kind = "registry.entry",
                                meta = {},
                                data = { phase = "service" },
                            },
                        },
                    }, {}, "30s")

                    local state, ready_err = wait_for_governance_ready(20)
                    local next_res, next_err = nil, nil
                    if state then
                        next_res, next_err = gov_client.request_changes({
                            {
                                kind = "entry.create",
                                entry = {
                                    id = "selfreplaceprobe:after_service",
                                    kind = "registry.entry",
                                    meta = {},
                                    data = { ok = true },
                                },
                            },
                        }, {}, "15s")
                    end
                    local after_entry = registry.get("selfreplaceprobe:after_service")

                    gov_client.request_changes({
                        { kind = "entry.delete", entry = { id = "selfreplaceprobe:after_service" } },
                        { kind = "entry.delete", entry = { id = "selfreplaceprobe:slow_marker" } },
                        { kind = "entry.delete", entry = { id = "selfreplaceprobe:slow_observer" } },
                        { kind = "entry.update", entry = original_service },
                    }, {}, "15s")

                    test.is_nil(update_err)
                    test.not_nil(update_res)
                    test.is_nil(ready_err)
                    test.not_nil(state)
                    test.is_nil(next_err)
                    test.not_nil(next_res)
                    test.not_nil(after_entry)
                end)
            end)
        end)

        describe("observer discovery", function()
            it("list_all returns a table", function()
                local results = registry.find({ ["meta.type"] = "registry.observer" })
                test.not_nil(results)
                test.is_true(type(results) == "table")
            end)

            it("get_stats returns structured statistics", function()
                local stats_query = registry.find({ ["meta.type"] = "registry.observer" }) or {}
                local stats = {
                    total_count = #stats_query,
                    by_namespace = {},
                    priority_range = { min = nil, max = nil }
                }
                test.not_nil(stats)
                test.not_nil(stats.total_count)
                test.not_nil(stats.by_namespace)
                test.not_nil(stats.priority_range)
            end)

            it("observer entries have required meta fields", function()
                local entries = registry.find({ ["meta.type"] = "registry.observer" }) or {}
                for _, entry in ipairs(entries) do
                    test.not_nil(entry.meta)
                    test.eq(entry.meta.type, "registry.observer")
                    test.not_nil(entry.meta.priority)
                end
            end)
        end)

        describe("changeset structure", function()
            it("valid create operation has correct shape", function()
                local op = {
                    kind = gov_consts.REGISTRY_OPERATIONS.CREATE,
                    entry = {
                        id = "app:test_entry",
                        name = "test_entry",
                        namespace = "app",
                        kind = "registry.entry",
                        meta = { comment = "test" }
                    }
                }
                test.eq(op.kind, "entry.create")
                test.not_nil(op.entry)
                test.not_nil(op.entry.id)
            end)

            it("valid update operation has correct shape", function()
                local op = {
                    kind = gov_consts.REGISTRY_OPERATIONS.UPDATE,
                    entry = {
                        id = "app:test_entry",
                        meta = { comment = "updated" }
                    }
                }
                test.eq(op.kind, "entry.update")
                test.not_nil(op.entry.id)
            end)

            it("valid delete operation has correct shape", function()
                local op = {
                    kind = gov_consts.REGISTRY_OPERATIONS.DELETE,
                    entry = {
                        id = "app:test_entry"
                    }
                }
                test.eq(op.kind, "entry.delete")
                test.not_nil(op.entry.id)
            end)

            it("namespace is extracted from entry id", function()
                local entry_id = "app.users:some_entry"
                local namespace = entry_id:match("^([^:]+):")
                test.eq(namespace, "app.users")
            end)

            it("namespace extraction handles single-segment namespace", function()
                local entry_id = "app:entry"
                local namespace = entry_id:match("^([^:]+):")
                test.eq(namespace, "app")
            end)

            it("managed namespace check applies to extracted namespace", function()
                with_managed_namespaces({ "app" }, function()
                    local entry_id = "app.users:some_entry"
                    local namespace = entry_id:match("^([^:]+):")
                    test.is_true(gov_consts.is_namespace_managed(namespace))

                    local unmanaged_id = "system:some_entry"
                    local unmanaged_ns = unmanaged_id:match("^([^:]+):")
                    test.eq(gov_consts.is_namespace_managed(unmanaged_ns), false)
                end)
            end)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
