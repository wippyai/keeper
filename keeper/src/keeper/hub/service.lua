local registry = require("registry")
local json = require("json")
local materialize = require("materialize")
local funcs = require("funcs")
local sql = require("sql")
local sql_dialect = require("sql_dialect")
local uuid = require("uuid")
local process = require("process")
local system = require("system")
local planner = require("planner")
local governance = require("governance")
local gov_consts = require("gov_consts")
local step_runner = require("step_runner")
local ownership = require("ownership")
local bootloader = require("bootloader")
local bootloader_registry = require("bootloader_registry")
local consumer_uses = require("consumer_uses")
local plan_cache = require("plan_cache")
local plan_guard = require("plan_guard")
local supervised_services = require("supervised_services")

local M = {}

local Service = {}
Service.__index = Service

type ServiceDeps = {
    registry: unknown?,
    materialize: unknown?,
    funcs: unknown?,
    sql: unknown?,
    uuid: unknown?,
    process: unknown?,
    system: unknown?,
    planner: unknown?,
    ownership: unknown?,
    governance: unknown?,
    gov_consts: unknown?,
    bootloader: unknown?,
    bootloader_registry: unknown?,
    services: unknown?,
    plan_cache: unknown?,
}

type HubService = {
    registry: unknown,
    materialize: unknown,
    funcs: unknown,
    sql: unknown,
    uuid: unknown,
    process: unknown,
    system: unknown,
    planner: unknown,
    ownership: unknown,
    governance: unknown,
    gov_consts: unknown,
    bootloader: unknown,
    bootloader_registry: unknown,
    services: unknown,
    plan_cache: unknown?,
    list_dependencies: (HubService, unknown) -> (unknown, unknown?),
    list_migrations: (HubService, unknown) -> (unknown, unknown?),
    plan_install: (HubService, unknown) -> (unknown, unknown?, unknown?),
    install: (HubService, unknown, unknown?) -> (unknown, unknown?),
    uninstall: (HubService, unknown, unknown?) -> (unknown, unknown?),
    migration_rows: (HubService, unknown) -> (unknown, unknown?),
    run_migrations: (HubService, unknown, unknown?) -> (unknown, unknown?),
}

M.DEFAULT_DEP_NAMESPACE = planner.DEFAULT_DEP_NAMESPACE
M.DEFAULT_VERSION = planner.DEFAULT_VERSION
M.MIGRATION_HANDLER_FN = "keeper.develop.integrate.handlers:migration_handler"
M.USER_HUB_PREFIX = "user."
M.EVENT_TOPIC = "keeper.hub"
M.EVENTS = {
    INSTALL_STARTED = "hub.install.started",
    INSTALL_STEP = "hub.install.step",
    INSTALL_FINISHED = "hub.install.finished",
    INSTALL_FAILED = "hub.install.failed",
    UNINSTALL_STARTED = "hub.uninstall.started",
    UNINSTALL_FINISHED = "hub.uninstall.finished",
    UNINSTALL_FAILED = "hub.uninstall.failed",
    MIGRATIONS_STARTED = "hub.migrations.started",
    MIGRATIONS_FINISHED = "hub.migrations.finished",
    MIGRATIONS_FAILED = "hub.migrations.failed",
}

local function trim(value: unknown): string
    return string.match(tostring(value or ""), "^%s*(.-)%s*$") or ""
end

local function shallow_copy(src)
    local out = {}
    for k, v in pairs(src or {}) do out[k] = v end
    return out
end

local function string_set(values)
    local out = {}
    for _, value in ipairs(values or {}) do
        out[tostring(value)] = true
    end
    return out
end

local function entry_namespace(entry)
    return entry and tostring(entry.id or ""):match("^([^:]+):") or nil
end

local function namespace_is_managed_by(gov, namespace)
    namespace = trim(namespace)
    if namespace == "" then return false end

    local checker = type(gov) == "table" and gov.is_namespace_managed or nil
    if type(checker) == "function" then
        local ok, managed = pcall(checker, namespace)
        if ok and managed == true then return true end
    end

    local getter = type(gov) == "table" and gov.get_managed_namespaces or nil
    if type(getter) ~= "function" then return false end
    local ok, roots = pcall(getter)
    if not ok or type(roots) ~= "table" then return false end
    for _, root in ipairs(roots) do
        root = trim(root)
        if root ~= "" and (namespace == root or namespace:sub(1, #root + 1) == root .. ".") then
            return true
        end
    end
    return false
end

local function is_managed_dependency_root(gov, entry)
    return entry and entry.kind == "ns.dependency"
        and namespace_is_managed_by(gov, entry_namespace(entry))
end

local ERROR_KIND_BY_CODE = {
    BAD_REQUEST = errors.INVALID,
    NOT_FOUND = errors.NOT_FOUND,
    CONFLICT = errors.CONFLICT,
    REQUIREMENTS_MISSING = errors.CONFLICT,
    PRE_APPLY_VALIDATION_FAILED = errors.CONFLICT,
    MIGRATIONS_APPLIED = errors.CONFLICT,
    DEPENDENCY_GRAPH_FAILED = errors.CONFLICT,
    DEPENDENCY_REQUIRED = errors.CONFLICT,
    MIGRATION_SELECTION_STALE = errors.CONFLICT,
    PLAN_OUTDATED = errors.CONFLICT,
    UNAVAILABLE = errors.UNAVAILABLE,
}

local function err(code, message, details)
    local d = {}
    if type(details) == "table" then
        for k, v in pairs(details) do d[k] = v end
    elseif details ~= nil then
        d.value = details
    end
    d.code = code
    return errors.new({
        kind = ERROR_KIND_BY_CODE[code] or errors.INTERNAL,
        message = tostring(message or "unknown error"),
        details = d,
    })
end

local function validate_resolved_graph(graph)
    local seen = {}
    for _, row in ipairs(graph or {}) do
        local name = trim(row.module or row.name)
        if name ~= "" then
            local version = trim(row.version)
            local digest = trim(row.digest or row.hash)
            local prior = seen[name]
            if prior and (prior.version ~= version or prior.digest ~= digest) then
                return nil, err("INTERNAL", "resolved module graph contains conflicting entries for " .. name)
            end
            seen[name] = { version = version, digest = digest }
        end
    end
    return true, nil
end

local function err_code_of(e: unknown)
    if e == nil then return nil end
    local ok, details = pcall(function() return (e :: any):details() end)
    if ok and type(details) == "table" then return (details :: any).code end
    return nil
end

local function error_summary(e: unknown)
    if e == nil then return nil end
    local ok_details, details = pcall(function() return (e :: any):details() end)
    if not ok_details then details = nil end
    local ok_kind, kind = pcall(function() return (e :: any):kind() end)
    if not ok_kind then kind = nil end
    local ok_message, message = pcall(function() return (e :: any):message() end)
    if not ok_message then message = nil end
    local details_table = type(details) == "table" and (details :: any) or nil
    local code = details_table and details_table.code or nil
    local out = { message = tostring(message or e) }
    if code then out.code = code end
    if kind then out.kind = kind end
    return out
end

local function is_array(t)
    if type(t) ~= "table" then return false end
    local n = 0
    for k in pairs(t) do
        if type(k) ~= "number" or k < 1 or k % 1 ~= 0 then return false end
        if k > n then n = k end
    end
    for i = 1, n do
        if t[i] == nil then return false end
    end
    return true
end

-- Dependency identity, parameter normalization and entry construction live in
-- the planner: the plan and the published entry must name, declare and
-- serialize a dependency the same way, structured parameter values included.
M.parse_component = planner.parse_component
M.sanitize_dependency_name = planner.sanitize_dependency_name
M.validate_namespace = planner.validate_namespace
M.resolve_dependency_id = planner.resolve_dependency_id
M.normalize_parameters = planner.normalize_parameters
M.build_dependency_entry = planner.build_dependency_entry
M.dependency_summary = planner.dependency_summary

function M.entry_to_set_patch(entry)
    local materialized, mat_err = materialize.entry(entry)
    if not materialized then
        return nil, err("INTERNAL", "failed to materialize dependency entry: " .. tostring(mat_err))
    end
    return {
        target = "entry",
        id = materialized.id,
        op = "set",
        kind = materialized.kind,
        definition = materialized.definition,
        content = materialized.content,
    }, nil
end

-- Ownership (module, module_version) is supplied by the caller from registry
-- registry ownership; the entry itself carries only descriptive metadata.
local function entry_summary(entry, owner_module, owner_version)
    return {
        id = entry.id,
        kind = entry.kind,
        type = entry.meta and entry.meta.type or nil,
        module = owner_module ~= "" and owner_module or nil,
        module_version = owner_version ~= "" and owner_version or nil,
        title = entry.meta and entry.meta.title or nil,
        comment = entry.meta and entry.meta.comment or nil,
    }
end

function M.new(deps: ServiceDeps?)
    deps = deps or {}
    return setmetatable({
        registry = deps.registry or registry,
        materialize = deps.materialize or materialize,
        funcs = deps.funcs or funcs,
        sql = deps.sql or sql,
        uuid = deps.uuid or uuid,
        process = deps.process or process,
        system = deps.system or system,
        planner = deps.planner or planner,
        ownership = deps.ownership or ownership,
        governance = deps.governance or governance,
        gov_consts = deps.gov_consts or gov_consts,
        bootloader = deps.bootloader or bootloader,
        bootloader_registry = deps.bootloader_registry or bootloader_registry,
        services = deps.services or supervised_services,
        -- Use the live store-backed plan cache only with the default live registry
        -- (or an explicitly injected cache), preventing cross-test bleed in mocked suites.
        plan_cache = deps.plan_cache or (deps.registry == nil and plan_cache or nil),
    }, Service) :: HubService
end

function Service:new_operation_id()
    local id = self.uuid.v7 and self.uuid.v7() or self.uuid.v4()
    return tostring(id)
end

function Service:emit_user_event(actor_id, event, data)
    if not actor_id or actor_id == "" then return false, "actor_id required" end
    if not self.process or not self.process.registry or not self.process.registry.lookup then
        return false, "process registry unavailable"
    end

    local lookup_ok, pid, lookup_err = pcall(function()
        return self.process.registry.lookup(M.USER_HUB_PREFIX .. tostring(actor_id))
    end)
    if not lookup_ok then return false, tostring(pid) end
    if not pid then return false, lookup_err or "user hub not active" end

    local payload = {
        event = event,
        actor_id = actor_id,
        data = data or {},
    }
    local ok, send_result, send_err = pcall(function()
        return self.process.send(pid, M.EVENT_TOPIC, payload)
    end)
    if not ok then return false, tostring(send_result) end
    if send_err then return false, tostring(send_err) end
    if send_result == false then return false, "process.send returned false" end
    return true, nil
end

function Service:emit_operation(actor_id, event, operation_id, data)
    data = data or {}
    data.operation_id = operation_id
    return self:emit_user_event(actor_id, event, data)
end

-- One ownership index per service instance: a single registry scan answers
-- every ownership question for the request that built it. The index holds
-- the snapshot it captured, so a registry mutation the service commits drops
-- it and the next read captures the committed state.
function Service:ownership_index()
    if not self.__ownership_index then
        self.__ownership_index = self.ownership.new(self.registry)
    end
    return self.__ownership_index
end

function Service:invalidate_ownership_index()
    self.__ownership_index = nil
end

function Service:find_entries(criteria)
    local rows, find_err = self.registry.find(criteria or {})
    if find_err then
        return nil, err("INTERNAL", "registry.find failed: " .. tostring(find_err))
    end
    return rows or {}, nil
end

local function is_not_found_error(e)
    if e == nil then return false end
    local ok, kind = pcall(function() return (e :: any):kind() end)
    if ok and (kind == errors.NOT_FOUND or tostring(kind) == tostring(errors.NOT_FOUND)) then
        return true
    end
    return string.find(string.lower(tostring(e)), "not found", 1, true) ~= nil
end

function Service:get_entry(id)
    local entry, get_err = self.registry.get(id)
    if get_err then
        if is_not_found_error(get_err) then
            return nil, err("NOT_FOUND", "entry not found: " .. tostring(id))
        end
        return nil, err("INTERNAL", "registry.get failed for " .. tostring(id) .. ": " .. tostring(get_err))
    end
    if not entry then
        return nil, err("NOT_FOUND", "entry not found: " .. tostring(id))
    end
    return entry, nil
end

function Service:dependency_entries()
    local rows, rows_err = self:find_entries({ [".kind"] = "ns.dependency" })
    if not rows then return nil, rows_err end
    local deploy_deps = {}
    local index = self:ownership_index()
    for _, entry in ipairs(rows) do
        -- Registry ownership is the root authority. Managed namespaces remain the
        -- governance boundary for entries Keeper is allowed to operate on.
        local is_root, root_err = index:root_of(entry.id)
        if root_err then return nil, err("INTERNAL", tostring(root_err)) end
        if is_root and is_managed_dependency_root(self.gov_consts, entry) then
            table.insert(deploy_deps, entry)
        end
    end
    rows = deploy_deps
    table.sort(rows, function(a, b) return tostring(a.id) < tostring(b.id) end)
    return rows, nil
end

function Service:find_dependency(args)
    args = args or {}
    if args.id and trim(args.id) ~= "" then
        local entry, get_err = self:get_entry(trim(args.id))
        if not entry then return nil, get_err end
        if entry.kind ~= "ns.dependency" then
            return nil, err("BAD_REQUEST", "entry is not an ns.dependency: " .. entry.id)
        end
        if not is_managed_dependency_root(self.gov_consts, entry) then
            return nil, err("BAD_REQUEST", "entry is outside the governance-managed dependency namespaces: " .. entry.id)
        end
        local is_root, root_err = self:ownership_index():root_of(entry.id)
        if root_err then return nil, err("INTERNAL", tostring(root_err)) end
        if not is_root then
            return nil, err("BAD_REQUEST", "entry is not a deployment dependency root: " .. entry.id)
        end
        return entry, nil
    end

    local parsed, comp_err = M.parse_component(args.component)
    if not parsed then return nil, comp_err end

    local deps, deps_err = self:dependency_entries()
    if not deps then return nil, deps_err end
    local matches = {}
    for _, entry in ipairs(deps) do
        if entry.data and entry.data.component == parsed.component then
            table.insert(matches, entry)
        end
    end
    if #matches == 1 then return matches[1], nil end
    if #matches > 1 then
        local ids = {}
        for i, entry in ipairs(matches) do ids[tostring(i)] = tostring(entry.id) end
        return nil, err("CONFLICT",
            "multiple application dependency roots declare " .. parsed.component
                .. "; specify the exact root id",
            { component = parsed.component, dependency_ids = ids })
    end
    return nil, err("NOT_FOUND", "dependency not found for component: " .. parsed.component)
end

function Service:module_entries(component)
    local rows, rows_err = self:ownership_index():entries_for(component)
    if not rows then return nil, err("INTERNAL", tostring(rows_err)) end
    return rows, nil
end

function Service:migration_status(entry)
    local target_db = entry.meta and entry.meta.target_db
    if not target_db or target_db == "" then
        return "unknown", "migration missing meta.target_db"
    end

    local db, db_err = self.sql.get(target_db)
    if db_err or not db then
        return "unknown", "db unavailable: " .. tostring(db_err or "nil db")
    end

    local rows, query_err = sql_dialect.query(db,
        "SELECT id FROM _migrations WHERE id = ? LIMIT 1", { entry.id })
    db:release()
    if query_err then
        local msg = tostring(query_err)
        local missing_sqlite_table = string.match(msg, "no such table: ([%w_]+)")
        local missing_pg_table = string.match(msg, '^relation "([^"]+)" does not exist')
            or string.match(msg, ': relation "([^"]+)" does not exist')
        if missing_sqlite_table == "_migrations"
            or missing_pg_table == "_migrations" then
            return "pending", nil
        end
        return "unknown", msg
    end
    if rows and #rows > 0 then return "applied", nil end
    return "pending", nil
end

function Service:migration_rows(args)
    args = args or {}
    local entries = {}

    if type(args.entry_ids) == "table" then
        for _, id in ipairs(args.entry_ids) do
            local entry, get_err = self:get_entry(id)
            if not entry then return nil, get_err end
            if not entry.meta or entry.meta.type ~= "migration" then
                return nil, err("BAD_REQUEST", "entry is not a migration: " .. tostring(id))
            end
            table.insert(entries, entry)
        end
    elseif args.component and trim(args.component) ~= "" then
        local parsed, comp_err = M.parse_component(args.component)
        if not parsed then return nil, comp_err end
        local rows, rows_err = self:module_entries(parsed.component)
        if not rows then return nil, rows_err end
        for _, entry in ipairs(rows) do
            if entry.meta and entry.meta.type == "migration" then
                table.insert(entries, entry)
            end
        end
    else
        local rows, rows_err = self:find_entries({ ["meta.type"] = "migration" })
        if not rows then return nil, rows_err end
        local index = self:ownership_index()
        for _, entry in ipairs(rows) do
            local owner, _, owner_err = index:owner_of(entry.id)
            if owner_err then return nil, err("INTERNAL", tostring(owner_err)) end
            if owner ~= "" then
                table.insert(entries, entry)
            end
        end
    end

    table.sort(entries, function(a, b)
        local at = a.meta and a.meta.timestamp or ""
        local bt = b.meta and b.meta.timestamp or ""
        if at == bt then return tostring(a.id) < tostring(b.id) end
        return tostring(at) < tostring(bt)
    end)

    local out = {}
    local index = self:ownership_index()
    for _, entry in ipairs(entries) do
        local status, status_err = self:migration_status(entry)
        local owner, owner_version, owner_err = index:owner_of(entry.id)
        if owner_err then return nil, err("INTERNAL", tostring(owner_err)) end
        table.insert(out, {
            id = entry.id,
            target_db = entry.meta and entry.meta.target_db or nil,
            module = owner ~= "" and owner or nil,
            module_version = owner_version ~= "" and owner_version or nil,
            timestamp = entry.meta and entry.meta.timestamp or nil,
            status = status,
            status_error = status_err,
        })
    end
    return out, nil
end

-- Builds the full installed-module inventory (roots plus every transitive
-- reached through installed edges). Each entry carries roots-vs-transitive
-- ownership and used_by: the deployment roots whose dependency closure includes
-- the module. used_by is the shared indicator -- a module needed by more than one
-- root is reused, not exclusive. Both membership and resolved versions come
-- from committed registry state; the application lock is a build-time artifact.
function Service:installed_module_inventory(deps)
    local module_versions, versions_err = self:ownership_index():module_versions()
    if not module_versions then
        return nil, nil, err("INTERNAL", tostring(versions_err))
    end

    local by_name = {}
    local order = {}
    local function ensure(name)
        local m = by_name[name]
        if not m then
            local selection, selection_err = self:ownership_index():selection_of(name)
            if selection_err then return nil, err("INTERNAL", tostring(selection_err)) end
            m = {
                name = name,
                version = module_versions[name] or "",
                is_root = false,
                transitive = true,
                source = selection and selection.source,
                used_by = {},
                used_by_count = 0,
                __seen = {},
            }
            by_name[name] = m
            table.insert(order, name)
        end
        return m
    end

    local snapshot, snapshot_err = self:ownership_index():capture()
    if not snapshot then return nil, nil, err("INTERNAL", tostring(snapshot_err)) end
    local resolution = snapshot.resolution
    local deployment = type(resolution) == "table" and resolution.lock or nil
    local component = type(deployment) == "table" and trim(deployment.root_module) or ""
    if component ~= "" then
        local root, root_err = ensure(component)
        if not root then return nil, nil, root_err end
        root.is_root = true
        root.transitive = false
    end

    local instance
    if type(self.planner) == "table" and self.planner.new then
        instance = self.planner.new({ registry = self.registry })
    end

    local index = self:ownership_index()
    for _, dep in ipairs(deps or {}) do
        -- When lock.root_module is unset (for example when workspace
        -- replacements disable lock deployment tracking or the lock omits
        -- root: true), the deployment root module still owns its root
        -- ns.dependency entries in registry ownership.
        local dep_owner, _, owner_err = index:owner_of(dep.id)
        if owner_err then return nil, nil, err("INTERNAL", tostring(owner_err)) end
        if dep_owner ~= "" then
            local owner_root, owner_root_err = ensure(dep_owner)
            if not owner_root then return nil, nil, owner_root_err end
            owner_root.is_root = true
            owner_root.transitive = false
        end

        local comp = trim(dep.data and dep.data.component)
        if comp ~= "" then
            local root, root_err = ensure(comp)
            if not root then return nil, nil, root_err end
            root.is_root = true
            root.transitive = false
            local keep
            if instance then
                keep = instance:resolve_dependency_closure({ roots = { dep }, mode = "installed" })
            else
                keep = self:resolve_dependency_closure({ dep })
            end
            for member in pairs(keep or {}) do
                if member ~= comp then
                    local m, member_err = ensure(member)
                    if not m then return nil, nil, member_err end
                    if not m.__seen[comp] then
                        m.__seen[comp] = true
                        table.insert(m.used_by, comp)
                    end
                end
            end
        end
    end

    -- Include any remaining modules present in the committed resolution that
    -- were not already reached through lock.root_module or managed
    -- ns.dependency roots (e.g., standalone deployment roots with no managed
    -- ns.dependency entries when resolution.lock is absent or root_module is
    -- empty). Modules not targeted by any installed ns.dependency are roots;
    -- modules targeted by another installed module remain transitive.
    if type(resolution) == "table" and type(resolution.modules) == "table" then
        local referenced = nil
        for _, resolved in ipairs(resolution.modules) do
            local name = trim(resolved and resolved.name)
            if name ~= "" and not by_name[name] then
                if referenced == nil then
                    referenced = {}
                    for _, entry in ipairs(snapshot.entries or {}) do
                        if entry.kind == "ns.dependency" then
                            local target = trim(entry.data and entry.data.component)
                            if target ~= "" then referenced[target] = true end
                        end
                    end
                end
                local m, mod_err = ensure(name)
                if not m then return nil, nil, mod_err end
                if not referenced[name] then
                    m.is_root = true
                    m.transitive = false
                end
            end
        end
    end

    table.sort(order)
    local modules = {}
    for _, name in ipairs(order) do
        local m = by_name[name]
        if not m then
            error("installed module inventory lost row for " .. tostring(name))
        end
        table.sort(m.used_by)
        m.used_by_count = #m.used_by
        m.__seen = nil
        table.insert(modules, m)
    end
    return modules, by_name, nil
end

-- The registry answers every read of one version with the same state, so what
-- is derived from it is computed once per version and served until the
-- version changes. The key is the version the registry reports before the
-- computation starts; a computation sees that version or a newer one, and a
-- newer registry never reports the older version again. A registry that
-- reports no version is read on every call.
local derived_by_registry = setmetatable({}, { __mode = "k" })

function Service:at_registry_version(key, compute)
    local reader = self.registry.current_version
    if type(reader) ~= "function" then return compute() end
    local version, version_err = reader()
    if version_err or not version then
        return nil, err("INTERNAL", "registry.current_version failed: " .. tostring(version_err or "nil version"))
    end
    local id = tostring(version:id())
    local slot = derived_by_registry[self.registry]
    if not slot or slot.version ~= id then
        slot = { version = id, values = {} }
        derived_by_registry[self.registry] = slot
    end
    local value = slot.values[key]
    if value ~= nil then return value, nil end
    local computed, compute_err = compute()
    if computed == nil then return nil, compute_err end
    slot.values[key] = computed
    return computed, nil
end

local function copy_row(row)
    local out = {}
    for k, v in pairs(row) do out[k] = v end
    return out
end

local function copy_list(list)
    local out = {}
    for i, v in ipairs(list) do out[i] = v end
    return out
end

-- Every dependency root with the entries and migrations its module owns, and
-- the installed-module inventory, as the registry holds them at one version.
-- Migration status is not registry state; list_dependencies reads it per call.
-- The entry summaries are shared between calls and are read-only.
function Service:installed_view()
    return self:at_registry_version("installed_view", function()
        local deps, deps_err = self:dependency_entries()
        if not deps then return nil, deps_err end

        local roots = {}
        for _, dep in ipairs(deps) do
            local summary = M.dependency_summary(dep)
            local selection, selection_err = self:ownership_index():selection_of(summary.component)
            if selection_err then return nil, err("INTERNAL", tostring(selection_err)) end
            summary.source = selection and selection.source
            local entries = {}
            local migrations = {}
            if summary.component and summary.component ~= "" then
                local module_entries, module_err = self:module_entries(summary.component)
                if not module_entries then return nil, module_err end
                local owner_version, version_err = self:ownership_index():version_of(summary.component)
                if not owner_version then return nil, err("INTERNAL", tostring(version_err)) end
                if owner_version ~= "" then summary.installed_version = owner_version end
                for _, entry in ipairs(module_entries) do
                    table.insert(entries, entry_summary(entry, summary.component, owner_version))
                    if entry.meta and entry.meta.type == "migration" then
                        table.insert(migrations, {
                            id = entry.id,
                            target_db = entry.meta.target_db,
                            module = summary.component,
                            module_version = owner_version ~= "" and owner_version or nil,
                            timestamp = entry.meta.timestamp,
                        })
                    end
                end
            end
            summary.installed_entries_count = #entries
            summary.installed = #entries > 0
            summary.is_root = true
            table.insert(roots, { summary = summary, entries = entries, migrations = migrations })
        end

        -- Full roots-plus-transitive inventory so the UI can render dependency trees.
        local modules, by_name, inventory_err = self:installed_module_inventory(deps)
        if not modules or not by_name then return nil, inventory_err end
        for _, root in ipairs(roots) do
            local m = by_name[root.summary.component]
            root.used_by = m and m.used_by or {}
            root.used_by_count = m and m.used_by_count or 0
        end
        return { roots = roots, modules = modules }, nil
    end)
end

function Service:list_dependencies(args)
    args = args or {}

    local component_filter
    if args.component and trim(args.component) ~= "" then
        local parsed, comp_err = M.parse_component(args.component)
        if not parsed then return nil, comp_err end
        component_filter = parsed.component
    end

    local view, view_err = self:installed_view()
    if not view then return nil, view_err end

    local include_modules = args.include_modules ~= false
    local out = {}
    for _, root in ipairs(view.roots) do
        if not component_filter or root.summary.component == component_filter then
            local summary = copy_row(root.summary)
            if args.include_entries ~= false then summary.entries = root.entries end
            if args.include_migrations ~= false then
                local migrations = {}
                for _, migration in ipairs(root.migrations) do
                    local row = copy_row(migration)
                    row.status, row.status_error = self:migration_status({
                        id = migration.id,
                        meta = { target_db = migration.target_db },
                    })
                    table.insert(migrations, row)
                end
                summary.migrations = migrations
            end
            if include_modules then
                summary.used_by = copy_list(root.used_by)
                summary.used_by_count = root.used_by_count
            end
            table.insert(out, summary)
        end
    end

    local modules = {}
    if include_modules then
        for _, m in ipairs(view.modules) do
            local row = copy_row(m)
            row.used_by = copy_list(m.used_by)
            table.insert(modules, row)
        end
    end

    return { dependencies = out, count = #out, modules = modules, module_count = #modules }, nil
end

function Service:call_func(id, params)
    local executor, new_err = self.funcs.new()
    if not executor then
        return nil, err("INTERNAL", "func executor unavailable: " .. tostring(new_err))
    end
    local result, call_err = executor:call(id, params or {})
    if call_err then
        return nil, err("INTERNAL", tostring(call_err))
    end
    return result, nil
end

function Service:current_registry_version()
    if not self.governance or not self.governance.current_version then
        return nil, err("INTERNAL", "governance.current_version unavailable")
    end
    local version, version_err = self.governance.current_version()
    if version_err or version == nil then
        return nil, err("INTERNAL", "failed to snapshot registry version: " .. tostring(version_err or "nil version"))
    end
    return version, nil
end

function Service:dependency_create_or_update_op(entry, create_only)
    if not self.registry or not self.registry.get then
        return nil, err("INTERNAL", "registry.get unavailable")
    end
    if not is_managed_dependency_root(self.gov_consts, entry) then
        return nil, err("BAD_REQUEST", "dependency destination is outside the governance-managed dependency namespaces: "
            .. tostring(entry and entry.id))
    end
    local requested_component = trim(entry.data and entry.data.component)
    if requested_component ~= "" then
        local deps, deps_err = self:dependency_entries()
        if not deps then return nil, deps_err end
        local matches = {}
        for _, dep in ipairs(deps) do
            if trim(dep.data and dep.data.component) == requested_component then
                table.insert(matches, dep)
            end
        end
        if #matches > 1 or (#matches == 1 and tostring(matches[1].id) ~= tostring(entry.id)) then
            local ids = {}
            for i, dep in ipairs(matches) do ids[tostring(i)] = tostring(dep.id) end
            return nil, err("CONFLICT", requested_component .. " already has an application dependency root at "
                .. tostring(matches[1] and matches[1].id or "another destination")
                .. "; update or remove the existing root instead of creating " .. tostring(entry.id),
                {
                    component = requested_component,
                    existing_dependency_id = matches[1] and tostring(matches[1].id) or nil,
                    requested_dependency_id = tostring(entry.id),
                    dependency_ids = ids,
                })
        end
    end
    local existing, get_err = self.registry.get(entry.id)
    if get_err and not is_not_found_error(get_err) then
        return nil, err("INTERNAL", "failed to inspect dependency entry " .. tostring(entry.id) .. ": " .. tostring(get_err))
    end
    if existing and create_only then
        return nil, err("CONFLICT", "dependency binding appeared after planning: " .. tostring(entry.id)
            .. "; re-plan to preserve its configuration")
    end
    if existing then
        if existing.kind ~= "ns.dependency" then
            return nil, err("CONFLICT", "dependency destination is already occupied by "
                .. tostring(existing.kind) .. ": " .. tostring(entry.id))
        end
        if not is_managed_dependency_root(self.gov_consts, existing) then
            return nil, err("BAD_REQUEST", "dependency destination is outside the governance-managed dependency namespaces: "
                .. tostring(entry.id))
        end
        local existing_component = trim(existing.data and existing.data.component)
        if existing_component ~= "" and requested_component ~= "" and existing_component ~= requested_component then
            return nil, err("CONFLICT", "dependency destination " .. tostring(entry.id)
                .. " already belongs to " .. existing_component,
                {
                    id = entry.id,
                    existing_component = existing_component,
                    component = requested_component,
                })
        end
    end
    local registry_ops = self.gov_consts and self.gov_consts.REGISTRY_OPERATIONS
    if not registry_ops then
        return nil, err("INTERNAL", "governance registry operation constants unavailable")
    end
    local op = existing and registry_ops.UPDATE or registry_ops.CREATE
    return { kind = op, entry = entry }, nil
end

function Service:publish_dependency_changeset(args)
    args = args or {}
    if not self.governance or not self.governance.publish then
        return nil, err("INTERNAL", "governance.publish unavailable")
    end

    local changeset = {}
    local entry_ids = {}
    if args.action == "install" then
        local entries = args.entries
        if entries == nil then
            if type(args.entry) ~= "table" then
                return nil, err("BAD_REQUEST", "install dependency entry is required")
            end
            entries = { args.entry }
        elseif not is_array(entries) or #entries == 0 then
            return nil, err("BAD_REQUEST", "install dependency entries must be a non-empty array")
        end

        local seen_components = {}
        local seen_ids = {}
        for _, entry in ipairs(entries) do
            if type(entry) ~= "table" then
                return nil, err("BAD_REQUEST", "install dependency entries must contain objects")
            end
            local component = trim(entry.data and entry.data.component)
            local id = trim(entry.id)
            if component ~= "" and seen_components[component] then
                return nil, err("CONFLICT", "duplicate dependency component: " .. component, {
                    component = component,
                    first_entry_id = seen_components[component],
                    entry_id = id,
                })
            end
            if id ~= "" and seen_ids[id] then
                return nil, err("CONFLICT", "duplicate dependency id: " .. id, {
                    id = id,
                    first_entry_id = seen_ids[id],
                    entry_id = id,
                })
            end
            if component ~= "" then seen_components[component] = id end
            if id ~= "" then seen_ids[id] = id end
        end

        for _, entry in ipairs(entries) do
            local op, op_err = self:dependency_create_or_update_op(entry, args.create_only and args.create_only[entry.id])
            if not op then return nil, op_err end
            table.insert(changeset, op)
            table.insert(entry_ids, entry.id)
        end
    elseif args.action == "uninstall" then
        local id = trim(args.id)
        if id == "" then return nil, err("BAD_REQUEST", "uninstall dependency id is required") end
        local registry_ops = self.gov_consts and self.gov_consts.REGISTRY_OPERATIONS
        if not registry_ops then
            return nil, err("INTERNAL", "governance registry operation constants unavailable")
        end
        changeset = { { kind = registry_ops.DELETE, entry = { id = id, kind = "ns.dependency" } } }
        entry_ids = { id }
    else
        return nil, err("BAD_REQUEST", "dependency publish action must be install or uninstall")
    end

    local publish_options: { [string]: any } = {
        user_id = args.actor_id,
        message = args.message,
        source = "keeper.hub",
        request_hil = true,
        validate_consumer_uses = args.action == "install",
    }
    if args.expected_resolution ~= nil then
        publish_options.expected_resolution = args.expected_resolution
    end
    if args.expected_version ~= nil then
        publish_options.expected_version = args.expected_version
    end
    local result, publish_err = self.governance.publish(changeset, publish_options)
    if publish_err then
        local code = err_code_of(publish_err)
        if code == consumer_uses.CODE or code == plan_guard.CODE then return nil, publish_err end
        return nil, err("CONFLICT", "registry publish failed: " .. tostring(publish_err), {
            action = args.action,
            entry_ids = entry_ids,
        })
    end
    self:invalidate_ownership_index()

    return {
        ok = true,
        stage = "governance",
        action = args.action,
        version = result and result.version or nil,
        message = result and result.message or nil,
        result = result,
        warnings = result and result.warnings or {},
        entry_ids = entry_ids,
        changeset_count = #changeset,
    }, nil
end

local function batch_item_error(index, service_err)
    local summary = error_summary(service_err)
    local details = type(summary) == "table" and summary or {}
    details.item = index
    local code = details.code or "BAD_REQUEST"
    local message = details.message or tostring(service_err)
    return err(code, "dependencies[" .. tostring(index) .. "]: " .. message, details)
end

-- The modules an install runs migrations for -- the installed component and
-- every module its plan resolved -- and the version the plan resolved for each.
local function install_migration_components(plan: any, component: string)
    local components, seen = { component }, { [component] = true }
    local planned = {}
    for _, node in ipairs(plan.graph or {}) do
        if node.module and not seen[node.module] then
            seen[node.module] = true
            table.insert(components, node.module)
        end
        if node.module and trim(node.version) ~= "" then
            table.insert(planned, { module = tostring(node.module), version = trim(node.version) })
        end
    end
    return components, planned
end

local release_of = plan_guard.release_of

local function expected_resolution_for(confirmed, native_plan)
    local planned
    if native_plan then
        local res_err
        planned, res_err = plan_guard.from_resolution(native_plan.resolution)
        if not planned then return nil, res_err end
    end
    if confirmed and planned then
        local drift_err = plan_guard.compare(confirmed, planned)
        if drift_err then return nil, drift_err end
    end
    return confirmed or planned, nil
end

local function format_option_value(value)
    if type(value) ~= "table" then return tostring(value) end
    local encoded, encode_err = json.encode(value)
    if encoded and not encode_err then return encoded end
    return tostring(value)
end

local function format_missing_requirement(requirement)
    local id = requirement.parameter_name or requirement.full_id
    local expected = requirement.expected_kind or requirement.expected_type or "literal"
    local parts = { tostring(expected) }
    if requirement.invalid == true and type(requirement.invalid_reason) == "string" and requirement.invalid_reason ~= "" then
        table.insert(parts, requirement.invalid_reason)
    elseif requirement.value_source == "conflict" then
        table.insert(parts, "conflicting existing values")
    end
    local options = {}
    local seen = {}
    for _, suggestion in ipairs(requirement.suggestions or {}) do
        local value = type(suggestion) == "table" and suggestion.value or suggestion
        if value ~= nil then
            local text = format_option_value(value)
            if text ~= "" and not seen[text] then
                seen[text] = true
                table.insert(options, text)
            end
        end
    end
    if #options > 0 then
        table.insert(parts, "options: " .. table.concat(options, ", "))
    end
    return tostring(id) .. " (" .. table.concat(parts, "; ") .. ")"
end

function Service:prepare_install(args, reviewed_plan)
    local plan, plan_err = reviewed_plan, nil
    if not plan then plan, plan_err = self:plan_install(args) end
    if not plan then return nil, plan_err end
    local graph_ok, graph_err = validate_resolved_graph(plan.graph)
    if not graph_ok then return nil, graph_err end
    local missing_ids = string_set(plan.missing_requirements)
    for _, requirement in ipairs(plan.requirements or {}) do
        if requirement.invalid then missing_ids[requirement.parameter_name or requirement.full_id] = true end
    end
    if next(missing_ids) then
        local missing = {}
        for _, requirement in ipairs(plan.requirements or {}) do
            local id = requirement.parameter_name or requirement.full_id
            if missing_ids[id] then
                table.insert(missing, format_missing_requirement(requirement))
            end
        end
        table.sort(missing)
        return nil, err("REQUIREMENTS_MISSING", "Configure required bindings: " .. table.concat(missing, ", "), {
            dependency = plan.dependency,
            requirements = plan.requirements,
            missing_requirements_by_id = missing_ids,
            missing_requirements_count = #missing,
        })
    end

    local planned = shallow_copy(args)
    local install_payload = plan.install_payload or {}
    planned.id = install_payload.id or planned.id
    planned.component = install_payload.component or planned.component
    planned.version = install_payload.version or planned.version
    planned.meta = install_payload.meta or planned.meta
    planned.parameters = install_payload.parameters or planned.parameters
    planned.migration_policy = install_payload.migration_policy or planned.migration_policy

    local entry, entry_err = M.build_dependency_entry(planned)
    if not entry then return nil, entry_err end
    local patch, patch_err = M.entry_to_set_patch(entry)
    if not patch then return nil, patch_err end
    local entries, patches, create_only = { entry }, { patch }, {}
    for _, binding in ipairs(plan.binding_dependencies or {}) do
        local child, child_err = M.build_dependency_entry(binding)
        if not child then return nil, child_err end
        local child_patch, child_patch_err = M.entry_to_set_patch(child)
        if not child_patch then return nil, child_patch_err end
        table.insert(entries, child)
        table.insert(patches, child_patch)
        create_only[child.id] = true
    end
    return {
        args = planned,
        plan = plan,
        entry = entry,
        patch = patch,
        entries = entries,
        patches = patches,
        create_only = create_only,
        policy = planned.migration_policy,
    }, nil
end

function Service:install_batch(args, opts, confirmed_resolution)
    local dependencies = args.dependencies
    if not is_array(dependencies) or #dependencies == 0 then
        return nil, err("BAD_REQUEST", "dependencies must be a non-empty array")
    end

    local batch, batch_err, _, cached_version = self:plan_for_install(args)
    if not batch then return nil, batch_err end
    return self:apply_install_batch(args, opts, batch, nil, confirmed_resolution, cached_version)
end

function Service:apply_install_batch(args, opts, batch, single_plan, confirmed_resolution, expected_version)
    local _, policy_err = planner.validate_migration_policy(args)
    if policy_err then return nil, policy_err end
    local expected_resolution, expected_err = expected_resolution_for(confirmed_resolution, batch.native_plan)
    if expected_err then return nil, expected_err end
    -- A deployment-root update can carry forward configured child roots.
    -- Apply the complete plan, including those roots, in the same transaction.
    local dependencies = batch.install_payload and batch.install_payload.dependencies or args.dependencies
    local prepared = {}
    local planned_entries = {}
    for index, item in ipairs(dependencies) do
        if type(item) ~= "table" then
            return nil, err("BAD_REQUEST", "dependencies[" .. tostring(index) .. "] must be an object", {
                item = index,
            })
        end
        local item_args = shallow_copy(item)
        if item_args.migration_policy == nil and args.migration_policy ~= nil then
            item_args.migration_policy = args.migration_policy
        end
        local item_prepared, item_err = self:prepare_install(item_args, batch.plans[index])
        if not item_prepared then return nil, batch_item_error(index, item_err) end

        table.insert(prepared, item_prepared)
        for _, entry in ipairs(item_prepared.plan.planned_entries or item_prepared.plan.entries or {}) do
            table.insert(planned_entries, entry)
        end
    end

    -- Per-item plans carry the child entries selected by the batch planner.
    local create_only = {}
    local explicit_count = #prepared
    for index = 1, explicit_count do
        local item = prepared[index]
        for child_index = 2, #item.entries do
            local child = item.entries[child_index]
            table.insert(prepared, {
                entry = child, patch = item.patches[child_index], plan = {}, policy = item.policy,
            })
            create_only[child.id] = true
        end
    end

    local changeset = {}
    for index, item in ipairs(prepared) do
        local op, op_err = self:dependency_create_or_update_op(item.entry, create_only[item.entry.id])
        if not op then return nil, batch_item_error(index, op_err) end
        table.insert(changeset, op)
    end

    local payload = {
        dependencies = {},
        patches = {},
        plans = {},
        migration_policy = {},
    }
    local entries = {}
    local migration_components = {}
    local planned_versions = batch.migration_selection or {}
    for _, row in ipairs(planned_versions) do
        table.insert(migration_components, row.module)
    end
    for _, item in ipairs(prepared) do
        table.insert(payload.dependencies, M.dependency_summary(item.entry))
        table.insert(payload.patches, item.patch)
        table.insert(payload.plans, item.plan)
        table.insert(payload.migration_policy, item.policy)
        table.insert(entries, item.entry)
        if item.policy == "up" and not batch.migration_selection then
            local components, planned = install_migration_components(item.plan, tostring(item.entry.data.component))
            for _, component in ipairs(components) do
                table.insert(migration_components, component)
            end
            for _, row in ipairs(planned) do table.insert(planned_versions, row) end
        end
    end

    if single_plan then
        payload.dependency, payload.plan = payload.dependencies[1], single_plan
        payload.migration_policy = payload.migration_policy[1]
        payload.dependencies, payload.plans = nil, nil
    end

    local function install_steps(baseline_version, bootloader_data)
        local steps = {
            {
                op = "pre_apply_validate", label = "validation",
                data = { changeset = changeset, planned_entries = planned_entries },
            },
            {
                op = "governance_apply", label = "governance",
                data = {
                    action = "install",
                    entries = entries,
                    create_only = create_only,
                    expected_resolution = expected_resolution,
                    expected_version = expected_version,
                    message = "hub install " .. tostring(#entries) .. " dependencies",
                    baseline_version = baseline_version,
                },
            },
        }
        if #migration_components > 0 then
            table.insert(steps, {
                op = "migrations_up", label = "migrations",
                data = { components = migration_components, planned = planned_versions },
            })
        end
        table.insert(steps, { op = "bootloaders_run", label = "bootloaders", data = bootloader_data })
        table.insert(steps, { op = "services_check", label = "services" })
        return steps
    end

    if args.dry_run == true then
        payload.dry_run = true
        payload.execution = M.planned_execution(install_steps(nil, nil))
        return payload, nil
    end

    local baseline_version, version_err = self:current_registry_version()
    if not baseline_version then return nil, version_err end
    payload.baseline_version = baseline_version
    local bootloader_data, bootloader_data_err = self:bootloader_step_data(entries)
    if not bootloader_data then return nil, bootloader_data_err end

    local operation_id = self:new_operation_id()
    payload.operation_id = operation_id
    local steps = install_steps(baseline_version, bootloader_data)
    self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_STARTED, operation_id, {
        dependency = payload.dependency,
        dependencies = payload.dependencies,
        migration_policy = payload.migration_policy,
        total_steps = #steps,
    })

    local ledger = step_runner.run(steps, {
        execute = self:install_step_dispatch(opts, {
            operation_id = operation_id,
            total = #steps,
            dependency = payload.dependency,
            dependencies = payload.dependencies,
        }),
    })
    if not ledger.success then
        return self:install_failure(ledger, payload, {
            operation_id = operation_id,
            baseline_version = baseline_version,
        }, opts)
    end

    local apply_result, migration_result
    for _, row in ipairs(ledger.execution.handlers) do
        if row.op == "governance_apply" then apply_result = row.result
        elseif row.op == "migrations_up" then migration_result = row.result end
    end
    payload.apply = apply_result
    payload.warnings = apply_result and apply_result.warnings or {}
    payload.migrations = migration_result
    payload.bootloaders = self:ledger_result(ledger, "bootloaders_run")
    payload.execution = self:project_ledger(ledger, nil)
    self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_FINISHED, operation_id, {
        dependency = payload.dependency,
        dependencies = payload.dependencies,
        apply = apply_result,
        migrations = migration_result,
        bootloaders = payload.bootloaders,
        execution = payload.execution,
    })
    return payload, nil
end

function Service:run_migrations_for_components(components, opts)
    local entry_ids = {}
    local seen = {}
    for _, component in ipairs(components or {}) do
        local rows, rows_err = self:migration_rows({ component = component })
        if not rows then return nil, rows_err end
        for _, row in ipairs(rows) do
            if row.status ~= "applied" and not seen[row.id] then
                seen[row.id] = true
                table.insert(entry_ids, row.id)
            end
        end
    end
    return self:run_migrations({ entry_ids = entry_ids, operation = "up" }, opts)
end

-- Migrations are selected from the registry the governance apply produced.
-- The ownership index is captured anew and must belong to the applied
-- registry version or a later one, and every module the plan resolved must be
-- installed there at the planned version. Selecting from any other snapshot
-- would run the migrations of modules the apply did not install -- or none of
-- the ones it did -- so a mismatch fails the install instead.
function Service:applied_ownership_index(applied_version, planned)
    self:invalidate_ownership_index()
    local index = self:ownership_index()
    local snapshot_version, version_err = index:version_id()
    if not snapshot_version then return nil, err("INTERNAL", tostring(version_err)) end
    local required = tonumber(applied_version)
    if not required then
        return nil, err("INTERNAL", "migration selection has no applied registry version: " .. tostring(applied_version))
    end
    if snapshot_version < required then
        return nil, err("MIGRATION_SELECTION_STALE",
            "migration selection read registry version " .. tostring(snapshot_version)
                .. ", which predates the applied version " .. tostring(required), {
                snapshot_version = snapshot_version,
                applied_version = required,
            })
    end

    local stale = {}
    for _, row in ipairs(planned or {}) do
        local resolved, resolved_err = index:version_of(row.module)
        if resolved == nil then return nil, err("INTERNAL", tostring(resolved_err)) end
        if release_of(resolved) ~= release_of(row.version) then
            table.insert(stale, {
                module = row.module,
                planned_version = row.version,
                installed_version = resolved,
            })
        end
    end
    if #stale > 0 then
        local summaries = {}
        for _, row in ipairs(stale) do
            local installed = row.installed_version ~= "" and row.installed_version or "nothing"
            table.insert(summaries, row.module .. " planned " .. row.planned_version .. ", registry holds " .. installed)
        end
        return nil, err("MIGRATION_SELECTION_STALE",
            "registry version " .. tostring(snapshot_version) .. " does not hold the planned modules: "
                .. table.concat(summaries, "; "), {
                snapshot_version = snapshot_version,
                applied_version = required,
                modules = planner.position_keyed(stale),
            })
    end
    return index, nil
end

-- Components whose dependency root an install creates or re-parameterizes. The
-- runtime re-materializes such a module with the new values even when its
-- resolved version stays the same.
function Service:reconfigured_components(entries)
    local out = {}
    for _, entry in ipairs(entries or {}) do
        local existing, get_err = self:get_entry(entry.id)
        if not existing and err_code_of(get_err) ~= "NOT_FOUND" then return nil, get_err end
        if not existing or not planner.same_binding_parameters(
            existing.data and existing.data.parameters, entry.data and entry.data.parameters) then
            table.insert(out, tostring(entry.data.component))
        end
    end
    return out, nil
end

-- The data the bootloader step needs from before the apply: the resolved module
-- versions the registry holds now and the components the apply reconfigures.
function Service:bootloader_step_data(entries)
    local versions, versions_err = self:ownership_index():module_versions()
    if not versions then return nil, err("INTERNAL", tostring(versions_err)) end
    local reconfigured, reconfigured_err = self:reconfigured_components(entries)
    if not reconfigured then return nil, reconfigured_err end
    return { baseline_modules = versions, reconfigured = reconfigured }, nil
end

-- Runs the bootloaders of the modules an apply brought online, the way boot runs
-- them: framework discovery and order, then the framework chain runner with the
-- same dependency checks and stop-on-error. A module is in scope when its
-- resolved version differs from the baseline (a new module has none) or its root
-- was reconfigured. Every other bootloader completed when this runtime booted,
-- so it satisfies a meta.requires without running again.
function Service:run_installed_bootloaders(baseline_modules, reconfigured)
    local index = self:ownership_index()
    local current, current_err = index:module_versions()
    if not current then return nil, err("INTERNAL", tostring(current_err)) end

    local scope = {}
    for name, version in pairs(current) do
        if (baseline_modules or {})[name] ~= version then scope[name] = true end
    end
    for _, component in ipairs(reconfigured or {}) do
        if current[component] ~= nil then scope[component] = true end
    end
    local modules = {}
    for name in pairs(scope) do table.insert(modules, name) end
    table.sort(modules)

    local result = { modules = modules, entry_ids = {}, count = 0 }
    if #modules == 0 then return result, nil end

    local discovered, find_err = self.bootloader_registry.find()
    if find_err then
        return nil, err("INTERNAL", "bootloader discovery failed: " .. tostring(find_err))
    end
    local chain, satisfied = {}, {}
    for _, entry in ipairs(discovered or {}) do
        local owner, _, owner_err = index:owner_of(entry.id)
        if owner_err then return nil, err("INTERNAL", tostring(owner_err)) end
        if scope[owner] then
            table.insert(chain, entry)
            table.insert(result.entry_ids, tostring(entry.id))
        else
            table.insert(satisfied, tostring(entry.id))
        end
    end
    result.count = #chain
    if #chain == 0 then return result, nil end

    local ok, stats = self.bootloader.run_chain(chain, {}, satisfied)
    result.stats = stats
    if ok then return result, nil end

    local rows = type(stats) == "table" and (stats :: any).bootloaders or {}
    local failed = {}
    for _, row in ipairs(rows) do
        if row.status == "error" then failed = row end
    end
    return nil, err("BOOTLOADERS_FAILED",
        "bootloader " .. tostring(failed.id) .. " failed: " .. tostring(failed.message),
        {
            bootloader = failed.id,
            bootloader_message = failed.message,
            bootloaders = planner.position_keyed(rows),
        })
end

local function entry_data(entry)
    if type(entry) ~= "table" then return {} end
    return type(entry.data) == "table" and entry.data or {}
end

local function add_entry_refs(out, value)
    if type(value) == "string" and trim(value) ~= "" then
        table.insert(out, value)
    end
end

local function binding_contract_refs(entry)
    local refs = {}
    local data = entry_data(entry)
    add_entry_refs(refs, data.contract)
    if type(data.contracts) == "table" then
        for _, row in ipairs(data.contracts) do
            if type(row) == "table" then add_entry_refs(refs, row.contract) end
        end
    end
    return refs
end

local function requirement_target_refs(entry)
    local refs = {}
    local data = entry_data(entry)
    if type(data.targets) == "table" then
        for _, target in ipairs(data.targets) do
            if type(target) == "table" then
                add_entry_refs(refs, target.entry)
                add_entry_refs(refs, target.entry_id)
                add_entry_refs(refs, target.target)
            end
        end
    end
    return refs
end

function Service:registry_entries_by_id()
    if not self.registry or not self.registry.find then
        return nil, err("INTERNAL", "registry.find unavailable")
    end
    local entries, find_err = self.registry.find({})
    if not entries then
        return nil, err("INTERNAL", "failed to load registry snapshot: " .. tostring(find_err))
    end
    local by_id = {}
    for _, entry in ipairs(entries or {}) do
        if type(entry) == "table" and type(entry.id) == "string" then
            by_id[entry.id] = entry
        end
    end
    return by_id, nil
end

function Service:validate_planned_entries(changeset, planned_entries)
    local by_id, load_err = self:registry_entries_by_id()
    if not by_id then return nil, load_err end

    local candidates = {}
    for _, entry in ipairs(planned_entries or {}) do
        if type(entry) == "table" and type(entry.id) == "string" then
            by_id[entry.id] = entry
            table.insert(candidates, entry)
        end
    end
    for _, op in ipairs(changeset or {}) do
        local entry = type(op.entry) == "table" and op.entry or nil
        if entry and type(entry.id) == "string" then
            if op.kind == self.gov_consts.REGISTRY_OPERATIONS.DELETE then
                by_id[entry.id] = nil
            else
                by_id[entry.id] = entry
                table.insert(candidates, entry)
            end
        end
    end

    local issues = {}
    for _, entry in ipairs(candidates) do
        if entry.kind == "contract.binding" then
            for _, ref in ipairs(binding_contract_refs(entry)) do
                if not by_id[ref] then
                    table.insert(issues, {
                        entry_id = entry.id,
                        kind = entry.kind,
                        field = "contract",
                        reference = ref,
                        message = "binding references undefined contract: " .. ref,
                    })
                end
            end
        elseif entry.kind == "ns.requirement" then
            for _, ref in ipairs(requirement_target_refs(entry)) do
                if not by_id[ref] then
                    table.insert(issues, {
                        entry_id = entry.id,
                        kind = entry.kind,
                        field = "targets.entry",
                        reference = ref,
                        message = "requirement target does not resolve: " .. ref,
                    })
                end
            end
        end
    end

    if #issues > 0 then
        local issues_by_entry = {}
        for _, issue in ipairs(issues) do
            issues_by_entry[tostring(issue.entry_id or "unknown")] = issue
        end
        return nil, err("PRE_APPLY_VALIDATION_FAILED",
            "Hub install planned entries failed pre-apply validation", {
                issue_count = #issues,
                issues = issues,
                issues_by_entry = issues_by_entry,
            })
    end

    return { ok = true, issue_count = 0 }, nil
end

function Service:restore_registry_version(version, reason)
    if not self.governance or not self.governance.restore_version then
        return nil, err("INTERNAL", "governance.restore_version unavailable")
    end
    local result, restore_err = self.governance.restore_version(version, reason)
    if restore_err then
        return nil, err("INTERNAL", "failed to restore registry version " .. tostring(version) .. ": " .. tostring(restore_err))
    end
    self:invalidate_ownership_index()
    return result or { version = version }, nil
end

function Service:live_registry_version()
    local reader = type(self.registry) == "table" and self.registry.current_version or nil
    if type(reader) ~= "function" then
        return nil, err("UNAVAILABLE", "registry.current_version unavailable")
    end
    local ver, ver_err = reader()
    if ver_err or not ver then
        return nil, err("UNAVAILABLE", "failed to read current registry version: " .. tostring(ver_err or "unavailable"))
    end
    local raw = (type(ver) == "table" or type(ver) == "userdata") and type(ver.id) == "function" and ver:id() or ver
    local id = tonumber(raw)
    if not id then
        return nil, err("INTERNAL", "registry.current_version returned a non-numeric version")
    end
    return id, nil
end

function Service:plan_install(args)
    local cache = self.plan_cache
    local before_version, before_err = self:live_registry_version()
    if before_err then return nil, before_err end
    local p = self.planner
    local result, plan_err, deployment
    if type(p) == "table" and p.new then
        local instance = p.new({ registry = self.registry })
        result, plan_err, deployment = instance:plan_install(args)
    elseif type(p) == "table" and p.plan_install then
        result, plan_err, deployment = p.plan_install(args)
    else
        return nil, err("INTERNAL", "hub install planner unavailable")
    end
    if not result then return nil, plan_err end
    local after_version, after_err = self:live_registry_version()
    if after_err then return nil, after_err end
    local planned_version = nil
    if before_version ~= nil or after_version ~= nil then
        if before_version == nil or after_version == nil or after_version ~= before_version then
            return nil, err("PLAN_OUTDATED",
                "registry version moved from " .. tostring(before_version)
                    .. " to " .. tostring(after_version) .. " while planning", {
                    expected_version = before_version,
                    current_version = after_version,
                })
        end
        planned_version = before_version
        if cache then
            local has_id = type(result.install_payload) == "table" and type(result.install_payload.plan_id) == "string"
            if not has_id then
                cache.put(before_version, result, deployment)
            end
        end
    end
    return result, nil, deployment, planned_version
end

function Service:plan_for_install(args)
    local cache = self.plan_cache
    if cache then
        local version, ver_err = self:live_registry_version()
        if ver_err then return nil, ver_err end
        if version ~= nil then
            local cached_plan, cached_batch = cache.get(version, args)
            if cached_plan then
                return cached_plan, nil, cached_batch, version
            end
        end
    end
    return self:plan_install(args)
end

-- Resolves the dependency closure of every deployment root except dep from
-- committed registry entries. This is used for uninstall validation and preview;
-- the runtime dependency directive owns the actual module transition.
function Service:plan_uninstall_closure(dep)
    local deps, deps_err = self:dependency_entries()
    if not deps then return nil, nil, deps_err end

    local remaining = {}
    for _, other in ipairs(deps) do
        if other.id ~= dep.id then table.insert(remaining, other) end
    end

    return self:resolve_dependency_closure(remaining)
end

function Service:resolve_dependency_closure(remaining)
    local p = self.planner
    local closure_args = { roots = remaining, mode = "installed" }
    if type(p) == "table" and p.new then
        local instance = p.new({ registry = self.registry })
        return instance:resolve_dependency_closure(closure_args)
    end
    if type(p) == "table" and p.resolve_dependency_closure then
        return p:resolve_dependency_closure(closure_args)
    end
    return nil, nil, err("INTERNAL", "hub uninstall closure resolver unavailable")
end

-- Step/ledger helpers shared by install and uninstall. The install/uninstall
-- flows build an explicit ordered step list, run it through step_runner, and on
-- failure reverse the successful prefix through step_runner.reverse. Each step's
-- inverse implementation is the corresponding restore_* method, invoked by a
-- service-bound rollback dispatcher so the atomic governance commit is honoured.

function Service:ledger_result(ledger, op)
    for _, row in ipairs(ledger.execution.handlers or {}) do
        if row.op == op then return row.result end
    end
    return nil
end

function Service:find_rollback_row(rollback_ledger, op)
    for _, row in ipairs(rollback_ledger.execution.handlers or {}) do
        if row.op == op then return row end
    end
    return nil
end

-- Ordered operator-facing step trace: each forward step is ok or failed, and a
-- forward step whose inverse ran during rollback is marked rolled_back with the
-- inverse operation that undid it. An inverse that itself failed marks the step
-- rollback_failed — the step still stands; a skipped inverse leaves the step ok.
function Service:project_ledger(ledger, rollback_ledger)
    local undone = {}
    if rollback_ledger then
        for _, row in ipairs(rollback_ledger.execution.handlers or {}) do
            if row.forward_label and row.skipped ~= true then
                undone[row.forward_label] = { op = row.op, failed = row.error ~= nil }
            end
        end
    end
    local out = {}
    for _, row in ipairs(ledger.execution.handlers or {}) do
        local label = row.label or row.op
        local inverse = undone[label]
        local status
        if row.error ~= nil then
            status = "failed"
        elseif inverse and inverse.failed then
            status = "rollback_failed"
        elseif inverse then
            status = "rolled_back"
        else
            status = "ok"
        end
        local item = { step = label, status = status }
        if status == "rolled_back" or status == "rollback_failed" then
            item.inverse = inverse.op
        end
        table.insert(out, item)
    end
    return out
end

-- The steps an install would run, as the execution rows a dry-run reports:
-- the same labels a finished install's ledger carries, each "planned".
function M.planned_execution(steps)
    local out = {}
    for _, step in ipairs(steps) do
        table.insert(out, { step = step.label or step.op, status = "planned" })
    end
    return out
end

-- Error details travel through a string-keyed conversion that keeps only
-- string table keys, so the projected ledger is attached keyed by its 1-based
-- position rendered as a string; rows keep the shape events carry and the
-- order is recoverable from the numeric keys.
local function execution_details(execution)
    return planner.position_keyed(execution)
end

-- Hub compensation ordering: the registry restore is the critical invariant, so
-- rows whose inverse restores a registry version run first during rollback; the
-- remaining inverses keep the generic LIFO order. step_runner.reverse stays a
-- plain reverse walk — the ordering lives here by moving registry-restoring
-- rows to the tail of the list it walks.
local function registry_restore_first(execution)
    local ordered = {}
    local registry_rows = {}
    for _, row in ipairs(execution.handlers or {}) do
        local inv = row.inverse
        if type(inv) == "table" and inv.op == "restore_registry_version" then
            table.insert(registry_rows, row)
        else
            table.insert(ordered, row)
        end
    end
    for _, row in ipairs(registry_rows) do table.insert(ordered, row) end
    return ordered
end

function Service:install_step_dispatch(opts, progress_ctx)
    local svc = self
    -- The registry version the governance apply committed; migrations select
    -- from a snapshot at or after it. A publish that changed nothing commits no
    -- version and leaves the baseline current.
    local applied_version
    -- The services that ran before the apply; the last step compares with them.
    local services_before
    local step_index = 0

    local function emit_step(step, index, status)
        if not progress_ctx then return end
        svc:emit_operation(opts.actor_id, M.EVENTS.INSTALL_STEP, progress_ctx.operation_id, {
            phase = "forward",
            step = step.op,
            label = step.label,
            index = index,
            total = progress_ctx.total,
            status = status,
            dependency = progress_ctx.dependency,
            dependencies = progress_ctx.dependencies,
        })
    end

    local function execute_step(step)
        local op = step.op
        if op == "pre_apply_validate" then
            local result, validation_err = svc:validate_planned_entries(
                step.data.changeset or {}, step.data.planned_entries or {})
            if not result then
                return { op = op, label = step.label, error = validation_err }
            end
            return { op = op, label = step.label, result = result }
        elseif op == "governance_apply" then
            local running, running_err = svc.services.running()
            if not running then
                return { op = op, label = step.label, error = running_err }
            end
            services_before = running
            local apply_result, apply_err = svc:publish_dependency_changeset({
                action = step.data.action,
                entry = step.data.entry,
                entries = step.data.entries,
                create_only = step.data.create_only,
                expected_resolution = step.data.expected_resolution,
                expected_version = step.data.expected_version,
                actor_id = opts.actor_id,
                message = step.data.message,
            })
            if not apply_result then
                return { op = op, label = step.label, error = apply_err }
            end
            applied_version = apply_result.version or step.data.baseline_version
            return {
                op = op, label = step.label, result = apply_result,
                inverse = { op = "restore_registry_version", data = {
                    version = step.data.baseline_version,
                    reason = "hub install rollback for " .. tostring(
                        step.data.entry and step.data.entry.data.component or
                        (#(step.data.entries or {}) .. " dependencies")),
                } },
            }
        elseif op == "migrations_up" then
            local index, index_err = svc:applied_ownership_index(applied_version, step.data.planned)
            if not index then
                return { op = op, label = step.label, error = index_err }
            end
            local migration_result, migration_err = svc:run_migrations_for_components(
                step.data.components, opts)
            if not migration_result then
                return { op = op, label = step.label, error = migration_err }
            end
            return {
                op = op, label = step.label, result = migration_result,
                inverse = { op = "migrations_down", data = { entry_ids = migration_result.entry_ids or {} } },
            }
        elseif op == "bootloaders_run" then
            local boot_result, boot_err = svc:run_installed_bootloaders(
                step.data.baseline_modules, step.data.reconfigured)
            if not boot_result then
                return { op = op, label = step.label, error = boot_err }
            end
            return { op = op, label = step.label, result = boot_result }
        elseif op == "services_check" then
            local stopped, stopped_err = svc.services.stopped_since(services_before)
            if not stopped then
                return { op = op, label = step.label, error = err("SERVICES_UNCONFIRMED",
                    "The update is installed, but it could not be confirmed that all services run. "
                        .. "Restart the application to complete it.",
                    { service_error = error_summary(stopped_err) }) }
            end
            if #stopped > 0 then
                return { op = op, label = step.label, error = err("SERVICES_STOPPED",
                    "The update is installed, but these services are not running: " .. table.concat(stopped, ", ")
                        .. ". Restart the application to complete it.",
                    { services = stopped }) }
            end
            return { op = op, label = step.label, result = { stopped = stopped } }
        end
        return { op = op, label = step.label, error = err("INTERNAL", "unknown install step: " .. tostring(op)) }
    end

    return function(step)
        step_index = step_index + 1
        emit_step(step, step_index, "running")
        local outcome = execute_step(step)
        emit_step(step, step_index, outcome.error ~= nil and "failed" or "ok")
        return outcome
    end
end

-- Install rollback restores the registry snapshot after a post-publish failure.
function Service:install_rollback_dispatch()
    local svc = self
    return function(row)
        local inv = row.inverse
        if type(inv) ~= "table" then return nil end
        local wrapped = { op = inv.op, forward_label = row.label }
        if inv.op == "restore_registry_version" then
            local r, e = svc:restore_registry_version(inv.data.version, inv.data.reason)
            wrapped.result, wrapped.error = r, e
        else
            return nil
        end
        return wrapped
    end
end

function Service:install(args, opts)
    args = args or {}
    opts = opts or {}

    local confirmed_resolution, confirmed_err = plan_guard.parse_option(args.planned_resolution)
    if confirmed_err then return nil, confirmed_err end

    local _, policy_err = planner.validate_migration_policy(args)
    if policy_err then return nil, policy_err end

    if args.dependencies ~= nil then
        return self:install_batch(args, opts, confirmed_resolution)
    end

    local plan, plan_err, deployment, cached_version = self:plan_for_install(args)
    if not plan then return nil, plan_err end
    if deployment then return self:apply_install_batch(args, opts, deployment, plan, confirmed_resolution, cached_version) end
    local expected_resolution, expected_err = expected_resolution_for(confirmed_resolution, plan.native_plan)
    if expected_err then return nil, expected_err end
    local prepared, prepare_err = self:prepare_install(args, plan)
    if not prepared then return nil, prepare_err end
    local planned = prepared.args
    local entry = prepared.entry

    local planned_changeset = {}
    for _, dependency in ipairs(prepared.entries) do
        local op, op_err = self:dependency_create_or_update_op(dependency, prepared.create_only[dependency.id])
        if not op then return nil, op_err end
        table.insert(planned_changeset, op)
    end

    local policy = planned.migration_policy or planner.migration_policy_for(args)
    local payload = {
        dependency = M.dependency_summary(entry),
        patches = prepared.patches,
        migration_policy = policy,
        plan = plan,
    }

    -- The ordered install steps. governance_apply is the one atomic publish;
    -- migrations_up appears only when it has work to do; the changed modules'
    -- bootloaders run last, as they do after migrations at boot.
    local function install_steps(baseline_version, bootloader_data)
        local steps = {
            {
                op = "pre_apply_validate", label = "validation",
                data = {
                    changeset = planned_changeset,
                    planned_entries = plan.planned_entries or plan.entries or {},
                },
            },
            {
                op = "governance_apply", label = "governance",
                data = {
                    action = "install",
                    entries = prepared.entries,
                    create_only = prepared.create_only,
                    expected_resolution = expected_resolution,
                    expected_version = cached_version,
                    message = "hub install " .. entry.id .. " " .. entry.data.component .. " " .. entry.data.version,
                    baseline_version = baseline_version,
                },
            },
        }
        if policy == "up" then
            local components, planned_versions = install_migration_components(plan, entry.data.component)
            table.insert(steps, {
                op = "migrations_up", label = "migrations",
                data = { components = components, planned = planned_versions },
            })
        end
        table.insert(steps, { op = "bootloaders_run", label = "bootloaders", data = bootloader_data })
        table.insert(steps, { op = "services_check", label = "services" })
        return steps
    end

    -- Plan and guards are complete. The dry-run short-circuit is the hard
    -- boundary before any step runs: it reports the steps it would run.
    if args.dry_run == true then
        payload.dry_run = true
        payload.execution = M.planned_execution(install_steps(nil, nil))
        return payload, nil
    end

    local baseline_version, version_err = self:current_registry_version()
    if not baseline_version then return nil, version_err end
    payload.baseline_version = baseline_version
    local bootloader_data, bootloader_data_err = self:bootloader_step_data(prepared.entries)
    if not bootloader_data then return nil, bootloader_data_err end

    local operation_id = self:new_operation_id()
    payload.operation_id = operation_id
    local steps = install_steps(baseline_version, bootloader_data)
    self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_STARTED, operation_id, {
        dependency = payload.dependency,
        migration_policy = payload.migration_policy,
        total_steps = #steps,
    })

    local ledger = step_runner.run(steps, {
        execute = self:install_step_dispatch(opts, {
            operation_id = operation_id,
            total = #steps,
            dependency = payload.dependency,
        }),
    })

    if not ledger.success then
        return self:install_failure(ledger, payload, {
            operation_id = operation_id,
            baseline_version = baseline_version,
        }, opts)
    end

    -- Lift the step results into the payload for API back-compat.
    local apply_result, migration_result
    for _, row in ipairs(ledger.execution.handlers) do
        if row.op == "governance_apply" then apply_result = row.result
        elseif row.op == "migrations_up" then migration_result = row.result end
    end
    payload.apply = apply_result
    payload.warnings = apply_result and apply_result.warnings or {}
    payload.migrations = migration_result
    payload.bootloaders = self:ledger_result(ledger, "bootloaders_run")
    payload.execution = self:project_ledger(ledger, nil)

    self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_FINISHED, operation_id, {
        dependency = payload.dependency,
        apply = apply_result,
        migrations = migration_result,
        bootloaders = payload.bootloaders,
        execution = payload.execution,
    })

    return payload, nil
end

-- Steps that fail after the registry apply: the install restores the baseline
-- registry version and reports the step's own error under its detail key.
type PostApplyFailure = { code: string, what: string, detail: string }

local POST_APPLY_FAILURES: { [string]: PostApplyFailure } = {
    migrations_up = { code = "MIGRATIONS_FAILED", what = "migrations", detail = "migration_error" },
    bootloaders_run = { code = "BOOTLOADERS_FAILED", what = "bootloaders", detail = "bootloader_error" },
}

-- Post-apply step errors whose own code names the failure more precisely than
-- the step's generic one, and so becomes the install's error code.
local POST_APPLY_OWN_CODES = {
    MIGRATION_SELECTION_STALE = true,
}

function Service:install_failure(ledger, payload, ctx, opts)
    local rows = ledger.execution.handlers
    local failed = rows[#rows]
    local failed_op = failed and failed.op
    local failed_err = failed and failed.error

    -- The publish itself failing needs no compensation: nothing was applied.
    if failed_op == "governance_apply" then
        payload.execution = self:project_ledger(ledger, nil)
        self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_FAILED, ctx.operation_id, {
            dependency = payload.dependency,
            dependencies = payload.dependencies,
            error = error_summary(failed_err),
            execution = payload.execution,
        })
        return nil, failed_err
    end

    -- Every change of the install is in force when the services are checked. A
    -- restart completes it, so the registry keeps the installed version.
    if failed_op == "services_check" then
        payload.execution = self:project_ledger(ledger, nil)
        local details = { execution = execution_details(payload.execution), installed = true }
        for key, value in pairs(failed_err:details()) do
            if key ~= "code" then details[key] = value end
        end
        local services_err = err(err_code_of(failed_err), failed_err:message(), details)
        self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_FAILED, ctx.operation_id, {
            dependency = payload.dependency,
            dependencies = payload.dependencies,
            error = error_summary(services_err),
            execution = payload.execution,
        })
        return nil, services_err
    end

    local rollback_candidates = registry_restore_first(ledger.execution)
    local has_rollback = false
    for _, row in ipairs(rollback_candidates) do
        if type(row.inverse) == "table" and row.inverse.op == "restore_registry_version" then
            has_rollback = true
            break
        end
    end
    if has_rollback then
        self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_STEP, ctx.operation_id, {
            phase = "rollback",
            scope = "registry",
            step = "restore_registry_version",
            label = "rollback",
            status = "running",
            dependency = payload.dependency,
            dependencies = payload.dependencies,
        })
    end

    local rollback_ledger = step_runner.reverse(rollback_candidates,
        { execute = self:install_rollback_dispatch() })
    local restore = self:find_rollback_row(rollback_ledger, "restore_registry_version")
    payload.rollback = restore and restore.result or nil
    payload.rollback_error = restore and error_summary(restore.error) or nil
    payload.execution = self:project_ledger(ledger, rollback_ledger)

    local restore_ok = restore ~= nil and restore.result ~= nil and restore.error == nil
    if has_rollback then
        self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_STEP, ctx.operation_id, {
            phase = "rollback",
            scope = "registry",
            step = "restore_registry_version",
            label = "rollback",
            status = restore_ok and "ok" or "failed",
            dependency = payload.dependency,
            dependencies = payload.dependencies,
        })
    end
    local apply_result = self:ledger_result(ledger, "governance_apply")
    local post_apply = POST_APPLY_FAILURES[tostring(failed_op)] :: PostApplyFailure?
    local failure_err
    if post_apply then
        local summary = error_summary(failed_err)
        local details = {
            baseline_version = ctx.baseline_version,
            apply = apply_result,
            execution = execution_details(payload.execution),
        }
        details[post_apply.detail] = summary
        local step_code = err_code_of(failed_err)
        local code = POST_APPLY_OWN_CODES[tostring(step_code)] and tostring(step_code) or post_apply.code
        if restore_ok then
            details.rollback = payload.rollback
            failure_err = err(code,
                post_apply.what .. " failed after dependency install; registry restored to baseline: "
                    .. tostring(summary and summary.message),
                details)
        else
            details.rollback_error = payload.rollback_error
            failure_err = err("ROLLBACK_FAILED",
                post_apply.what .. " failed after dependency install and registry rollback failed: "
                    .. tostring(summary and summary.message),
                details)
        end
    else
        failure_err = failed_err or err("INTERNAL", "hub install failed")
    end

    self:emit_operation(opts.actor_id, M.EVENTS.INSTALL_FAILED, ctx.operation_id, {
        dependency = payload.dependency,
        dependencies = payload.dependencies,
        error = error_summary(failure_err),
        rollback = payload.rollback,
        rollback_error = payload.rollback_error,
        execution = payload.execution,
    })
    return nil, failure_err
end

function Service:plan_uninstall(args)
    args = args or {}
    local dep, dep_err = self:find_dependency(args)
    if not dep then return nil, dep_err end

    local summary = M.dependency_summary(dep)

    -- Resolve the remaining installed roots before any mutation. Besides
    -- determining what an ordinary uninstall can remove, this identifies a
    -- managed root that is still part of another managed root's closure.
    local keep_modules, unresolved_modules, keep_err = self:plan_uninstall_closure(dep)
    if not keep_modules then
        return nil, err("DEPENDENCY_GRAPH_FAILED",
            "failed to resolve installed dependency graph for uninstall; refusing to update registry",
            {
                dependency = summary,
                graph_error = error_summary(keep_err),
            })
    end
    local module_remains_installed = keep_modules[summary.component] == true

    local all_deps, all_err = self:dependency_entries()
    if not all_deps then return nil, all_err end
    local _, inventory_by_name, inventory_err = self:installed_module_inventory(all_deps)
    if not inventory_by_name then return nil, inventory_err end
    local target_inventory = inventory_by_name and inventory_by_name[summary.component]
    local required_by = {}
    for _, root in ipairs(target_inventory and target_inventory.used_by or {}) do
        table.insert(required_by, root)
    end
    table.sort(required_by)

    -- A managed root is an explicit application choice, not merely a duplicate
    -- reference to a transitive module. Removing it while another managed root
    -- still requires the module asks governance to apply an invalid intermediate
    -- graph: the remaining root's package edge is not a replacement deployment
    -- root. Refuse at the planning boundary, before migration inspection,
    -- registry publication, or lock/state mutation. The refusal is the plan:
    -- a preview reports it and the uninstall refuses with it.
    if #required_by > 0 then
        return {
            dependency = summary,
            target_module = summary.component,
            required_by = required_by,
            refusal = {
                code = "DEPENDENCY_REQUIRED",
                message = "cannot uninstall " .. tostring(summary.component)
                    .. "; still required by " .. table.concat(required_by, ", "),
                required_by = required_by,
            },
        }, nil
    end

    local module_entries, module_err = self:module_entries(summary.component)
    if not module_entries then return nil, module_err end

    local entries = {}
    local migrations = {}
    local applied = {}
    local owner_version, version_err = self:ownership_index():version_of(summary.component)
    if not owner_version then return nil, err("INTERNAL", tostring(version_err)) end
    for _, entry in ipairs(module_entries) do
        table.insert(entries, entry_summary(entry, summary.component, owner_version))
        if entry.meta and entry.meta.type == "migration" then
            local status, status_err = self:migration_status(entry)
            local row = {
                id = entry.id,
                target_db = entry.meta.target_db,
                module = summary.component,
                module_version = owner_version ~= "" and owner_version or nil,
                timestamp = entry.meta.timestamp,
                status = status,
                status_error = status_err,
            }
            table.insert(migrations, row)
            if status == "applied" then table.insert(applied, row) end
        end
    end

    local target_modules, target_unresolved, target_err = self:resolve_dependency_closure({ dep })
    if not target_modules then
        return nil, err("DEPENDENCY_GRAPH_FAILED",
            "failed to resolve target dependency graph for uninstall; refusing to update registry",
            {
                dependency = summary,
                graph_error = error_summary(target_err),
            })
    end

    return {
        dependency = summary,
        entries = entries,
        entries_count = #entries,
        migrations = migrations,
        applied_migrations = module_remains_installed and {} or applied,
        applied_migrations_count = module_remains_installed and 0 or #applied,
        retained_applied_migrations = module_remains_installed and applied or {},
        retained_applied_migrations_count = module_remains_installed and #applied or 0,
        keep_modules = keep_modules,
        unresolved_modules = unresolved_modules,
        target_modules = target_modules,
        target_unresolved_modules = target_unresolved,
        target_module = summary.component,
        module_remains_installed = module_remains_installed,
        required_by = required_by,
        patch = { target = "entry", id = dep.id, op = "delete" },
    }, nil
end

-- Projects live registry closures into a UI-ready uninstall preview.
function Service:build_uninstall_preview(plan)
    local target = trim(plan.target_module)

    local deps = self:dependency_entries() or {}
    local _, inventory, inventory_err = self:installed_module_inventory(deps)
    if not inventory then return nil, inventory_err end
    local function project(names)
        local out = {}
        table.sort(names)
        for _, name in ipairs(names) do
            local row = inventory and inventory[name]
            table.insert(out, {
                name = name,
                version = row and row.version or "",
                used_by = row and row.used_by or {},
                used_by_count = row and row.used_by_count or 0,
            })
        end
        return out
    end

    local removed_names = {}
    local kept_names = {}
    local keep_modules = plan.keep_modules or {}
    for name in pairs(plan.target_modules or { [target] = true }) do
        if keep_modules[name] then
            table.insert(kept_names, name)
        else
            table.insert(removed_names, name)
        end
    end

    local warnings = {}
    local unresolved = {}
    for name in pairs(plan.unresolved_modules or {}) do table.insert(unresolved, name) end
    if #unresolved > 0 then
        table.sort(unresolved)
        table.insert(warnings,
            "installed registry state does not expose dependency edges for: " .. table.concat(unresolved, ", "))
    end
    if plan.module_remains_installed then
        table.insert(warnings, target .. " will remain installed as a transitive dependency"
            .. (#(plan.required_by or {}) > 0 and " of " .. table.concat(plan.required_by, ", ") or ""))
    end

    return {
        removed = project(removed_names),
        kept = project(kept_names),
        kept_under_uncertainty = {},
        warnings = warnings,
    }
end

-- Uninstall step dispatcher. migrations_down runs before the registry delete so
-- the down migration can be restored if a later step fails.
function Service:uninstall_step_dispatch(opts)
    local svc = self
    return function(step)
        local op = step.op
        if op == "migrations_down" then
            local migration_result, migration_err = svc:run_migrations({
                entry_ids = step.data.entry_ids,
                operation = "down",
            }, opts)
            if not migration_result then
                return { op = op, label = step.label, error = migration_err }
            end
            return {
                op = op, label = step.label, result = migration_result,
                inverse = { op = "migrations_up_restore", data = { entry_ids = step.data.entry_ids } },
            }
        elseif op == "governance_apply" then
            local apply_result, apply_err = svc:publish_dependency_changeset({
                action = "uninstall",
                id = step.data.id,
                actor_id = opts.actor_id,
                message = step.data.message,
            })
            if not apply_result then
                return { op = op, label = step.label, error = apply_err }
            end
            return {
                op = op, label = step.label, result = apply_result,
                inverse = { op = "restore_registry_version", data = {
                    version = step.data.baseline_version,
                    reason = "hub uninstall rollback for " .. tostring(step.data.id),
                } },
            }
        end
        return { op = op, label = step.label, error = err("INTERNAL", "unknown uninstall step: " .. tostring(op)) }
    end
end

-- Uninstall rollback dispatcher. Unlike install, the down-migration re-apply is
-- only attempted when the registry restore succeeded — the original conservative
-- ordering. That policy lives here (hub domain knowledge); step_runner.reverse
-- stays a generic reverse walk. migration restore outcomes are stitched onto the
-- payload so the failure mapper can report them.
function Service:uninstall_rollback_dispatch(opts, payload)
    local svc = self
    local registry_restored = true
    return function(row)
        local inv = row.inverse
        if type(inv) ~= "table" then return nil end
        local wrapped = { op = inv.op, forward_label = row.label }
        if inv.op == "restore_registry_version" then
            local r, e = svc:restore_registry_version(inv.data.version, inv.data.reason)
            registry_restored = (r ~= nil and e == nil)
            wrapped.result, wrapped.error = r, e
        elseif inv.op == "migrations_up_restore" then
            if not registry_restored then
                wrapped.skipped = true
                return wrapped
            end
            local r, e = svc:run_migrations({
                entry_ids = inv.data.entry_ids,
                operation = "up",
                only_pending = false,
            }, opts)
            payload.migration_restore = r
            payload.migration_restore_error = error_summary(e)
            wrapped.result, wrapped.error = r, e
        else
            return nil
        end
        return wrapped
    end
end

function Service:uninstall(args, opts)
    args = args or {}
    opts = opts or {}

    local plan, plan_err = self:plan_uninstall(args)
    if not plan then return nil, plan_err end

    local policy = args.migration_policy or "block"
    if policy ~= "block" and policy ~= "leave" and policy ~= "down" then
        return nil, err("BAD_REQUEST", "migration_policy must be block, leave, or down")
    end

    -- Every refusal of the uninstall is the answer of its preview: the preview
    -- reports it as a blocked plan, the uninstall itself refuses with it.
    if plan.refusal then
        local refusal = plan.refusal
        if args.dry_run ~= true then
            return nil, err(refusal.code, refusal.message, {
                dependency = plan.dependency,
                required_by = planner.position_keyed(refusal.required_by),
                required_by_text = table.concat(refusal.required_by, ", "),
            })
        end
        return {
            dependency = plan.dependency,
            plan = plan,
            migration_policy = policy,
            dry_run = true,
            applicable = false,
            blocked = refusal,
        }, nil
    end

    local blocked = nil
    if plan.applied_migrations_count > 0 and policy == "block" then
        blocked = {
            code = "MIGRATIONS_APPLIED",
            message = "dependency has applied migrations; choose migration_policy=down or migration_policy=leave",
            choices = { "leave", "down" },
        }
        if args.dry_run ~= true then
            return nil, err(blocked.code, blocked.message, plan)
        end
    end

    local payload = {
        dependency = plan.dependency,
        plan = plan,
        migration_policy = policy,
        patches = { plan.patch },
    }

    local preview = self:build_uninstall_preview(plan)
    if plan.applied_migrations_count > 0 and policy == "leave" then
        table.insert(preview.warnings, "applied migrations will remain in the database after uninstall")
    end
    if plan.module_remains_installed and plan.retained_applied_migrations_count > 0 then
        table.insert(preview.warnings, "migrations remain applied because the module remains installed")
    end
    payload.preview = preview

    if args.dry_run == true then
        payload.dry_run = true
        payload.applicable = blocked == nil
        payload.blocked = blocked
        if plan.applied_migrations_count > 0 and policy == "leave" then
            payload.warning = "applied migrations will remain in the database after uninstall"
        end
        return payload, nil
    end

    local operation_id = self:new_operation_id()
    payload.operation_id = operation_id
    self:emit_operation(opts.actor_id, M.EVENTS.UNINSTALL_STARTED, operation_id, {
        dependency = payload.dependency,
        migration_policy = policy,
        applied_migrations_count = plan.applied_migrations_count,
    })

    local baseline_version, version_err = self:current_registry_version()
    if not baseline_version then return nil, version_err end
    payload.baseline_version = baseline_version

    -- Build the ordered uninstall steps. The down migration (policy=down) runs
    -- before the registry delete.
    local steps = {}
    if plan.applied_migrations_count > 0 and policy == "down" then
        local ids = {}
        for _, row in ipairs(plan.applied_migrations) do table.insert(ids, row.id) end
        table.insert(steps, { op = "migrations_down", label = "migrations", data = { entry_ids = ids } })
    elseif plan.applied_migrations_count > 0 and policy == "leave" then
        payload.warning = "applied migrations were left in place"
    end
    table.insert(steps, {
        op = "governance_apply", label = "governance",
        data = {
            id = plan.dependency.id,
            message = "hub uninstall " .. tostring(plan.dependency.id),
            baseline_version = baseline_version,
        },
    })
    local ledger = step_runner.run(steps, { execute = self:uninstall_step_dispatch(opts) })

    if not ledger.success then
        return self:uninstall_failure(ledger, payload, {
            operation_id = operation_id,
            baseline_version = baseline_version,
        }, opts)
    end

    local apply_result, migration_result
    for _, row in ipairs(ledger.execution.handlers) do
        if row.op == "governance_apply" then apply_result = row.result
        elseif row.op == "migrations_down" then migration_result = row.result end
    end
    payload.apply = apply_result
    payload.warnings = apply_result and apply_result.warnings or {}
    payload.migrations = migration_result
    payload.execution = self:project_ledger(ledger, nil)

    self:emit_operation(opts.actor_id, M.EVENTS.UNINSTALL_FINISHED, operation_id, {
        dependency = payload.dependency,
        apply = apply_result,
        migrations = migration_result,
        warning = payload.warning,
        execution = payload.execution,
    })

    return payload, nil
end

function Service:uninstall_failure(ledger, payload, ctx, opts)
    local rows = ledger.execution.handlers
    local failed = rows[#rows]
    local failed_op = failed and failed.op
    local failed_err = failed and failed.error

    -- The down migration failing first applied nothing to compensate for.
    if failed_op == "migrations_down" then
        payload.execution = self:project_ledger(ledger, nil)
        self:emit_operation(opts.actor_id, M.EVENTS.UNINSTALL_FAILED, ctx.operation_id, {
            dependency = payload.dependency,
            error = error_summary(failed_err),
            execution = payload.execution,
        })
        return nil, failed_err
    end

    local rollback_ledger = step_runner.reverse(registry_restore_first(ledger.execution),
        { execute = self:uninstall_rollback_dispatch(opts, payload) })
    local restore = self:find_rollback_row(rollback_ledger, "restore_registry_version")

    payload.rollback = restore and restore.result or nil
    payload.rollback_error = restore and error_summary(restore.error) or nil
    payload.execution = self:project_ledger(ledger, rollback_ledger)

    local apply_result = self:ledger_result(ledger, "governance_apply")
    local failure_err
    if failed_op == "governance_apply" then
        failure_err = err("UNINSTALL_APPLY_FAILED",
            "dependency migrations were rolled back but registry uninstall failed",
            {
                apply_error = error_summary(failed_err),
                migration_restore = payload.migration_restore,
                migration_restore_error = payload.migration_restore_error,
                execution = execution_details(payload.execution),
            })
    else
        failure_err = failed_err or err("INTERNAL", "hub uninstall failed")
    end

    self:emit_operation(opts.actor_id, M.EVENTS.UNINSTALL_FAILED, ctx.operation_id, {
        dependency = payload.dependency,
        error = error_summary(failure_err),
        rollback = payload.rollback,
        rollback_error = payload.rollback_error,
        migration_restore = payload.migration_restore,
        migration_restore_error = payload.migration_restore_error,
        execution = payload.execution,
    })
    return nil, failure_err
end

function Service:run_migrations(args, opts)
    args = args or {}
    opts = opts or {}
    local operation = args.operation or "up"
    if operation ~= "up" and operation ~= "down" then
        return nil, err("BAD_REQUEST", "operation must be up or down")
    end

    local rows, rows_err = self:migration_rows(args)
    if not rows then return nil, rows_err end

    local ids = {}
    for _, row in ipairs(rows) do
        if operation == "up" then
            if args.only_pending == false or row.status ~= "applied" then
                table.insert(ids, row.id)
            end
        elseif args.only_applied == false or row.status == "applied" then
            table.insert(ids, row.id)
        end
    end

    local payload = {
        operation = operation,
        entry_ids = ids,
        migrations = rows,
        count = #ids,
    }
    if args.dry_run == true or #ids == 0 then
        payload.dry_run = args.dry_run == true
        payload.result = {}
        return payload, nil
    end

    local operation_id = self:new_operation_id()
    payload.operation_id = operation_id
    self:emit_operation(opts.actor_id, M.EVENTS.MIGRATIONS_STARTED, operation_id, {
        operation = operation,
        entry_ids = ids,
        count = #ids,
    })

    local call_params = {
        operation = operation,
        entry_ids = ids,
        actor_id = opts.actor_id,
    }
    if args.only_pending ~= nil then call_params.only_pending = args.only_pending end
    if args.only_applied ~= nil then call_params.only_applied = args.only_applied end

    local result, call_err = self:call_func(M.MIGRATION_HANDLER_FN, call_params)
    if not result then
        self:emit_operation(opts.actor_id, M.EVENTS.MIGRATIONS_FAILED, operation_id, {
            operation = operation,
            entry_ids = ids,
            error = error_summary(call_err),
        })
        return nil, call_err
    end
    payload.result = result
    self:emit_operation(opts.actor_id, M.EVENTS.MIGRATIONS_FINISHED, operation_id, {
        operation = operation,
        entry_ids = ids,
        result = result,
    })
    return payload, nil
end

function M.list_dependencies(args)
    return M.new():list_dependencies(args)
end

function Service:list_migrations(args)
    local rows, rows_err = self:migration_rows(args or {})
    if not rows then return nil, rows_err end
    return { migrations = rows, count = #rows }, nil
end

function M.install(args, opts)
    return M.new():install(args, opts)
end

function M.uninstall(args, opts)
    return M.new():uninstall(args, opts)
end

function M.list_migrations(args)
    return M.new():list_migrations(args)
end

function M.run_migrations(args, opts)
    return M.new():run_migrations(args, opts)
end

return M
