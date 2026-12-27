local registry = require("registry")
local json = require("json")
local hub_sdk = require("hub")
local gov_consts = require("gov_consts")
local ownership = require("ownership")
local native_preview = require("native_preview")
local consumer_uses = require("consumer_uses")
local plan_cache = require("plan_cache")
local plan_guard = require("plan_guard")

type ServiceError = unknown
type Parameter = { name: string, value: any }
type RequirementTarget = { entry?: string, path?: string }
type HubRequirement = {
    name?: string,
    description?: string,
    default?: any,
    required?: boolean,
    meta?: {[string]: unknown},
    targets?: { RequirementTarget },
}
type HubDependencyRef = {
    org?: string,
    name?: string,
    version?: string,
    version_constraint?: string,
}
type VersionPart = {
    major: number,
    minor: number,
    patch: number,
    prerelease: string,
    raw: string,
}
type DependencyBinding = {
    component: string,
    parameters: { Parameter },
}
type VersionItem = {
    id?: string,
    source?: string,
    entries?: { unknown },
    version: string,
    yanked?: boolean,
    dependencies?: { HubDependencyRef },
    requirements?: { HubRequirement },
    entry_count?: number,
    entry_kinds?: { string },
    resource_kinds?: {[string]: string},
    resource_private?: {[string]: boolean},
    policy_groups?: { string },
    dependency_parameters?: { DependencyBinding },
    lua_modules?: { string },
    size_bytes?: number,
    digest?: string,
    protected?: boolean,
}
type DependencyEntryData = {
    component: string,
    version: string,
    parameters?: { Parameter },
}
type DependencyEntry = {
    id: string,
    kind: string,
    meta: {[string]: unknown},
    data: DependencyEntryData,
}
type GraphNode = {
    module: string,
    org: string,
    name: string,
    namespace: string,
    version: string,
    version_id?: string,
    source?: string,
    constraint: string,
    depth: number,
    parent: string?,
    path: string,
    direct: boolean,
    dependencies: { HubDependencyRef },
    requirements: { HubRequirement },
    resource_kinds?: {[string]: string},
    resource_private?: {[string]: boolean},
    policy_groups?: { string },
    dependency_parameters?: { DependencyBinding },
}
type ConstraintPart = {
    op: string,
    any?: boolean,
    major?: number,
    minor?: number,
    version?: VersionPart,
}
type PlannerDeps = {
    registry: unknown?,
    catalog: unknown?,
    gov: unknown?,
    ownership: unknown?,
}
type PlannerInstance = {
    registry: unknown,
    catalog: unknown,
    gov: unknown,
    ownership: unknown,
    version_cache: {[string]: {VersionItem}},
    native_preview_refusal?: {error: ServiceError},
    plan_install: (PlannerInstance, unknown) -> (unknown, unknown?),
}

local M = {}

local Planner = {}
Planner.__index = Planner

M.DEFAULT_DEP_NAMESPACE = "app.deps"
M.DEFAULT_VERSION = ">=v0.0.0"
M.DEFAULT_PLAN_MAX_DEPTH = 10
M.DEFAULT_PLAN_MAX_MODULES = 200

local function trim(value: unknown): string
    return string.match(tostring(value or ""), "^%s*(.-)%s*$") or ""
end

local function shallow_copy(src)
    local out = {}
    for k, v in pairs(src or {}) do out[k] = v end
    return out
end

local ERROR_KIND_BY_CODE = {
    BAD_REQUEST = errors.INVALID,
    NOT_FOUND = errors.NOT_FOUND,
    CONFLICT = errors.CONFLICT,
    PARAMETER_TARGET_TRANSITIVE = errors.INVALID,
    UNAVAILABLE = errors.UNAVAILABLE,
}

-- Error details survive a string-keyed conversion only: array parts are
-- dropped when a table crosses into errors.new details. Rows are keyed by
-- their 1-based position rendered as a string so both the rows and their
-- order survive to API responses.
function M.position_keyed(rows)
    local out = {}
    for i, row in ipairs(rows or {}) do
        out[tostring(i)] = row
    end
    return out
end

local function err(code: string, message: string, details: unknown?): unknown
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

local function err_message(e, fallback)
    if not e then return fallback end
    local ok, method = pcall(function() return e.message end)
    if ok and type(method) == "function" then
        local called, message = pcall(method, e)
        if called then return message end
    end
    if type(e) == "table" then return e.message or e.error or fallback end
    return tostring(e)
end

-- A Hub call that failed because the Hub could not be reached keeps that
-- cause: the caller can retry, and the request itself is not in conflict.
local function resolution_unavailable(e): boolean?
    local ok, kind = pcall(function() return (e :: any):kind() end)
    if ok and (kind == errors.UNAVAILABLE or kind == errors.TIMEOUT) then return true end
    return nil
end

local function hub_lookup_code(e): string
    return resolution_unavailable(e) and "UNAVAILABLE" or "INTERNAL"
end

-- A resolution that failed because the Hub could not be reached is reported
-- as unavailable, not as a conflict in the requested graph.
local function resolution_failure(rows)
    local summaries = {}
    local code = "CONFLICT"
    for _, row in ipairs(rows) do
        table.insert(summaries, tostring(row.module) .. " (" .. tostring(row.constraint) .. "): " .. tostring(row.message))
        if row.unavailable then code = "UNAVAILABLE" end
    end
    return err(code, "dependency resolution failed: " .. table.concat(summaries, "; "),
        { errors = M.position_keyed(rows) })
end

local function err_details(e)
    if not e then return nil end
    local ok, method = pcall(function() return e.details end)
    if ok and type(method) == "function" then
        local called, details = pcall(method, e)
        if called then return details end
    end
    if type(e) == "table" then return e.details end
    return nil
end

local function starts_with(s: string, prefix: string): boolean
    return string.sub(tostring(s or ""), 1, #prefix) == prefix
end

local function is_array(t): boolean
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

function M.parse_component(component)
    component = tostring(trim(component))
    if component == "" then
        return nil, err("BAD_REQUEST", "component is required")
    end
    local org, name = string.match(component, "^([%w_.-]+)/([%w_.-]+)$")
    if not org or not name then
        return nil, err("BAD_REQUEST", "component must be in org/module form")
    end
    if org == "" or name == "" then
        return nil, err("BAD_REQUEST", "component must include both org and module")
    end
    return { org = org, module = name, component = org .. "/" .. name }, nil
end

function M.module_namespace(component: string): string?
    local parsed = M.parse_component(component)
    if not parsed then return nil end
    return parsed.org .. "." .. parsed.module
end

function M.sanitize_dependency_name(name)
    name = string.gsub(string.lower(trim(name)), "[^%w_.-]", "_")
    name = string.gsub(name, "^[_%.%-]+", "")
    name = string.gsub(name, "[_%.%-]+$", "")
    if name == "" then return nil end
    return name
end

function M.validate_namespace(namespace)
    namespace = trim(namespace)
    if namespace == "" then
        return nil, err("BAD_REQUEST", "namespace is required")
    end
    if string.find(namespace, "..", 1, true) or string.sub(namespace, 1, 1) == "." or string.sub(namespace, -1) == "." then
        return nil, err("BAD_REQUEST", "namespace must be dot-separated identifiers")
    end
    for part in string.gmatch(namespace, "[^.]+") do
        if not string.match(part, "^[A-Za-z][A-Za-z0-9_]*$") then
            return nil, err("BAD_REQUEST", "namespace must be dot-separated identifiers")
        end
    end
    if not string.match(namespace, "^[A-Za-z0-9_.]+$") then
        return nil, err("BAD_REQUEST", "namespace must be dot-separated identifiers")
    end
    return namespace, nil
end

function M.resolve_dependency_id(args)
    args = args or {}
    local explicit = tostring(trim(args.id))
    if explicit ~= "" then
        local ns, name = string.match(explicit, "^([^:]+):(.+)$")
        if not ns or not name or name == "" then
            return nil, err("BAD_REQUEST", "id must be namespace:name")
        end
        local ok_ns, ns_err = M.validate_namespace(ns)
        if not ok_ns then return nil, ns_err end
        return explicit, nil
    end

    local parsed, comp_err = M.parse_component(args.component)
    if not parsed then return nil, comp_err end

    local ns, ns_err = M.validate_namespace(args.namespace or M.DEFAULT_DEP_NAMESPACE)
    if not ns then return nil, ns_err end

    local name: string? = trim(args.name)
    if name == "" then
        name = M.sanitize_dependency_name(parsed.module)
    else
        name = M.sanitize_dependency_name(name)
    end
    if not name then
        return nil, err("BAD_REQUEST", "dependency name cannot be empty")
    end
    return ns .. ":" .. name, nil
end

local function entry_namespace(id: unknown): string?
    return tostring(id or ""):match("^([^:]+):")
end

local function entry_name(id: unknown): string?
    return tostring(id or ""):match("^[^:]+:(.+)$")
end

local function requirements_from_entries(entries)
    local out = {}
    for _, entry in ipairs(entries or {}) do
        if type(entry) == "table" and entry.kind == "ns.requirement" then
            local id = trim(entry.id)
            local data = type(entry.data) == "table" and entry.data or entry
            local meta = shallow_copy(type(data.meta) == "table" and data.meta or {})
            for key, value in pairs(type(entry.meta) == "table" and entry.meta or {}) do
                meta[key] = value
            end
            local name = trim(data.name)
            if name == "" then name = trim(entry_name(id)) end
            if name ~= "" then
                table.insert(out, {
                    id = id,
                    namespace = entry_namespace(id),
                    name = name,
                    meta = meta,
                    description = data.description or meta.description or meta.comment,
                    default = data.default,
                    required = data.required,
                    targets = data.targets or {},
                })
            end
        end
    end
    return out
end

local function dependency_component(entry): string
    local data = entry and entry.data or {}
    return trim(data.component)
end

local function namespace_score(namespace: string, count: number): number
    local lower = string.lower(namespace)
    local score = count * 100
    if lower == M.DEFAULT_DEP_NAMESPACE then score = score + 40 end
    if lower == "deps" or lower:match("%.deps$") then score = score + 30 end
    if lower == "dependencies" or lower:match("%.dependencies$") then score = score + 20 end
    if lower == "app" or lower:match("^app%.") then score = score + 10 end
    return score
end

local function managed_namespaces_from(gov): { string }
    local getter = type(gov) == "table" and gov.get_managed_namespaces or nil
    if type(getter) == "function" then
        local ok, namespaces = pcall(getter)
        if ok and type(namespaces) == "table" then
            local out = {}
            for _, ns in ipairs(namespaces) do
                ns = trim(ns)
                if ns ~= "" then table.insert(out, ns) end
            end
            if #out > 0 then return out end
        end
    end
    return { "app", "keeper" }
end

local function namespace_is_managed_by(gov, namespace: string): boolean
    namespace = trim(namespace)
    if namespace == "" then return false end

    local checker = type(gov) == "table" and gov.is_namespace_managed or nil
    if type(checker) == "function" then
        local ok, managed = pcall(checker, namespace)
        if ok and managed == true then return true end
    end

    for _, root in ipairs(managed_namespaces_from(gov)) do
        if namespace == root or namespace:sub(1, #root + 1) == root .. "." then
            return true
        end
    end
    return false
end

-- Placement heuristics must honor an explicit governance answer. The broader
-- namespace_is_managed_by helper retains the legacy app/keeper fallback for a
-- deployment that has not configured governance yet, but that fallback must
-- not make an existing arbitrary cluster look intentionally managed.
local function namespace_is_explicitly_managed_by(gov, namespace: string): boolean
    namespace = trim(namespace)
    if namespace == "" then return false end

    local checker = type(gov) == "table" and gov.is_namespace_managed or nil
    if type(checker) == "function" then
        local ok, managed = pcall(checker, namespace)
        if ok then return managed == true end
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

local function default_dependency_namespace_for(gov): string
    if namespace_is_managed_by(gov, M.DEFAULT_DEP_NAMESPACE) then return M.DEFAULT_DEP_NAMESPACE end

    local roots = managed_namespaces_from(gov)
    for _, root in ipairs(roots) do
        if root ~= "keeper" then return root .. ".deps" end
    end
    return (roots[1] or "app") .. ".deps"
end

local function deep_copy(value)
    if type(value) ~= "table" then return value end
    -- JSON decoding carries the shape of an empty object or array into the
    -- registry. Copying only the keys would discard that shape.
    if next(value) == nil then return (json.decode((json.encode(value)))) end
    local out = {}
    for k, v in pairs(value) do out[k] = deep_copy(v) end
    return out
end

-- A requirement parameter carries the shape the module declares: scalars keep
-- their JSON types (especially false), and an object or array value stays
-- structured data all the way into the dependency entry.
local function parameter_value(value)
    local kind = type(value)
    if kind == "table" then return deep_copy(value) end
    if kind == "boolean" or kind == "number" then return value end
    return tostring(value or "")
end

local function is_private_entry(entry): boolean
    return type(entry) == "table" and type(entry.meta) == "table" and entry.meta.private == true
end

local function planned_entry_metadata(entries): ({[string]: string}, {string}, {DependencyBinding}, {[string]: boolean})
    local resource_kinds: {[string]: string} = {}
    local resource_private: {[string]: boolean} = {}
    local policy_groups: {string} = {}
    local policy_group_seen: {[string]: boolean} = {}
    local dependency_parameters: {DependencyBinding} = {}
    for _, entry in ipairs(entries or {}) do
        if type(entry) == "table" then
            if entry.id and entry.kind then
                resource_kinds[entry.id] = entry.kind
                resource_private[entry.id] = is_private_entry(entry)
            end
            local data = type(entry.data) == "table" and entry.data or entry
            if entry.kind == "security.policy" then
                for _, group in ipairs(type(data.groups) == "table" and data.groups or {}) do
                    local value = trim(group)
                    if value ~= "" and not policy_group_seen[value] then
                        policy_group_seen[value] = true
                        table.insert(policy_groups, value)
                    end
                end
            elseif entry.kind == "ns.dependency" then
                local component = trim(data.component)
                local params = type(data.parameters) == "table" and data.parameters or {}
                if component ~= "" and #params > 0 then
                    local copied: {Parameter} = {}
                    for _, param in ipairs(params) do
                        if type(param) == "table" then
                            local name = trim(param.name)
                            if name ~= "" then
                                table.insert(copied, { name = name, value = parameter_value(param.value) })
                            end
                        end
                    end
                    if #copied > 0 then
                        table.insert(dependency_parameters, { component = component, parameters = copied })
                    end
                end
            end
        end
    end
    return resource_kinds, policy_groups, dependency_parameters, resource_private
end

local function value_is_empty(value): boolean
    if value == nil then return true end
    if type(value) == "string" then return trim(value) == "" end
    return false
end

local function requirement_has_binding(row): boolean
    return not value_is_empty(row.value) or (row.value ~= nil and row.value_source ~= nil
        and row.value_source ~= "empty" and row.value_source ~= "conflict")
end

-- Structured values are compared and deduplicated by content: two objects with
-- the same fields are the same configuration regardless of table identity.
local function value_key(value): string
    if type(value) ~= "table" then return type(value) .. ":" .. tostring(value) end
    if next(value) == nil then return "table:" .. (json.encode(value) or "[]") end
    local keys = {}
    for k in pairs(value) do table.insert(keys, k) end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts = {}
    for _, k in ipairs(keys) do
        table.insert(parts, tostring(k) .. "=" .. value_key(value[k]))
    end
    return "table:{" .. table.concat(parts, ",") .. "}"
end

local function value_label(value): string
    if type(value) ~= "table" then return tostring(value) end
    local encoded, encode_err = json.encode(value)
    if encoded and not encode_err then return encoded end
    return value_key(value)
end

function M.parameter_value_is_empty(value): boolean
    return value_is_empty(value)
end

-- Callers matching a planned parameter against a recorded one compare by
-- content: a structured value is never the same table on both sides.
function M.parameter_values_equal(a, b): boolean
    return value_key(a) == value_key(b)
end

function M.normalize_parameters(input): ({ Parameter }?, unknown?)
    if input == nil then return {}, nil end
    if type(input) ~= "table" then
        return nil, err("BAD_REQUEST", "parameters must be an array of {name,value} or an object map") :: unknown?
    end

    local out: { Parameter } = {}
    local seen = {}

    local function add(name, value)
        name = trim(name)
        if name == "" then
            return err("BAD_REQUEST", "parameter name is required")
        end
        if seen[name] then
            return err("BAD_REQUEST", "duplicate parameter: " .. name)
        end
        seen[name] = true
        if value == nil then value = "" end
        table.insert(out, { name = name, value = parameter_value(value) })
        return nil
    end

    if is_array(input) then
        for i, item in ipairs(input) do
            if type(item) ~= "table" then
                return nil, err("BAD_REQUEST", "parameters[" .. i .. "] must be an object") :: unknown?
            end
            local add_err = add(item.name, item.value)
            if add_err then return nil, add_err end
        end
    else
        local keys = {}
        for k in pairs(input) do table.insert(keys, k) end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        for _, k in ipairs(keys) do
            local add_err = add(k, input[k])
            if add_err then return nil, add_err end
        end
    end

    return out, nil
end

function M.build_dependency_entry(args)
    args = args or {}
    local parsed, comp_err = M.parse_component(args.component)
    if not parsed then return nil, comp_err end

    local id, id_err = M.resolve_dependency_id(args)
    if not id then return nil, id_err end

    local parameters, param_err = M.normalize_parameters(args.parameters)
    if not parameters then return nil, param_err end

    local data = {
        component = parsed.component,
        version = trim(args.version) ~= "" and trim(args.version) or M.DEFAULT_VERSION,
    }
    if #parameters > 0 then data.parameters = parameters end

    return {
        id = id,
        kind = "ns.dependency",
        dependency_root = true,
        meta = shallow_copy(args.meta or {}),
        data = data,
    }, nil
end

function M.dependency_summary(entry)
    local data = entry and entry.data or {}
    return {
        id = entry.id,
        namespace = (entry.id and string.match(tostring(entry.id), "^([^:]+):")) or nil,
        name = (entry.id and string.match(tostring(entry.id), "^[^:]+:(.+)$")) or nil,
        kind = entry.kind,
        component = data.component,
        version = data.version,
        parameters = data.parameters or {},
        meta = entry.meta or {},
    }
end

local function version_parts(version): VersionPart?
    version = tostring(trim(version)):gsub("^v", "")
    local core, build = string.match(version, "^([^+]*)%+([%w%-%.]+)$")
    if not core then
        if string.find(version, "+", 1, true) then return nil end
        core = version
    end
    if build and (string.find(build, "..", 1, true) or build:sub(1, 1) == "." or build:sub(-1) == ".") then
        return nil
    end
    local maj, min, patch, pre = string.match(core, "^(%d+)%.(%d+)%.(%d+)%-(.+)$")
    if not maj then
        maj, min, patch = string.match(core, "^(%d+)%.(%d+)%.(%d+)$")
    end
    if not maj then return nil end
    return {
        major = tonumber(maj) or 0,
        minor = tonumber(min) or 0,
        patch = tonumber(patch) or 0,
        prerelease = pre or "",
        raw = version,
    }
end

-- SemVer 2.0 section 11: identifiers compare left to right, numeric ones as
-- numbers and below alphanumeric ones; a shorter equal prefix is lower.
local function compare_prereleases(a: string, b: string): number
    local left, right = {}, {}
    for id in string.gmatch(a, "[^.]+") do table.insert(left, id) end
    for id in string.gmatch(b, "[^.]+") do table.insert(right, id) end
    for i = 1, math.min(#left, #right) do
        local l, r = left[i], right[i]
        if l ~= r then
            local ln = string.match(l, "^%d+$")
            local rn = string.match(r, "^%d+$")
            if ln and rn then
                -- Valid numeric identifiers have no leading zeroes. Comparing
                -- their digits avoids losing precision for large identifiers.
                if #l ~= #r then return #l < #r and -1 or 1 end
                return l < r and -1 or 1
            end
            if ln then return -1 end
            if rn then return 1 end
            return l < r and -1 or 1
        end
    end
    if #left == #right then return 0 end
    return #left < #right and -1 or 1
end

local function compare_versions(a: unknown, b: unknown): number
    local left = type(a) == "table" and (a :: VersionPart) or version_parts(a)
    local right = type(b) == "table" and (b :: VersionPart) or version_parts(b)
    if not left and not right then return 0 end
    if not left then return -1 end
    if not right then return 1 end
    for _, k in ipairs({ "major", "minor", "patch" }) do
        if left[k] ~= right[k] then return left[k] < right[k] and -1 or 1 end
    end
    if left.prerelease == right.prerelease then return 0 end
    if left.prerelease == "" then return 1 end
    if right.prerelease == "" then return -1 end
    return compare_prereleases(left.prerelease, right.prerelease)
end

local function best_version(items)
    if type(items) ~= "table" then return nil end
    local arr = items :: {VersionItem}
    local best
    for _, item in ipairs(arr) do
        if not item.yanked and trim(item.version) ~= "" then
            if not best or compare_versions(item.version, best.version) > 0 then
                best = item
            end
        end
    end
    return best or arr[1] or nil
end

local function split_constraint(constraint): { string }
    constraint = tostring(trim(constraint)):gsub(",", " ")
    local parts: { string } = {}
    for p in string.gmatch(constraint, "%S+") do table.insert(parts, p) end
    return parts
end

local function parse_constraint_part(part): ConstraintPart?
    part = tostring(part or "")
    if part == "*" or part == "x" or part == "X" then
        return { op = "*", any = true }
    end
    local op = "="
    local ver = part
    for _, candidate in ipairs({ ">=", "<=", "!=", "^", "~", ">", "<", "=" }) do
        if string.sub(part, 1, #candidate) == candidate then
            op = candidate
            ver = string.sub(part, #candidate + 1)
            break
        end
    end
    ver = tostring(ver or "")
    local wildcard_major = string.match(ver, "^(%d+)%.([xX%*])$")
    if wildcard_major then
        return { op = "wildcard_minor", major = tonumber(wildcard_major) }
    end
    local major, minor, wildcard_patch = string.match(ver, "^(%d+)%.(%d+)%.([xX%*])$")
    if major and wildcard_patch then
        return { op = "wildcard_patch", major = tonumber(major), minor = tonumber(minor) }
    end
    local parsed = version_parts(ver)
    if not parsed then return nil end
    return { op = op, version = parsed }
end

local function satisfies_part(version: VersionPart, part: ConstraintPart): boolean
    if part.any then return true end
    if part.op == "wildcard_minor" then return version.major == part.major end
    if part.op == "wildcard_patch" then
        return version.major == part.major and version.minor == part.minor
    end

    local rhs = part.version
    if not rhs then return false end
    local cmp = compare_versions(version, rhs)
    if part.op == "=" then return cmp == 0 end
    if part.op == "!=" then return cmp ~= 0 end
    if part.op == ">" then return cmp > 0 end
    if part.op == ">=" then return cmp >= 0 end
    if part.op == "<" then return cmp < 0 end
    if part.op == "<=" then return cmp <= 0 end
    if part.op == "^" then
        if cmp < 0 then return false end
        local base = part.version
        if base.major > 0 then return version.major == base.major end
        if base.minor > 0 then return version.major == 0 and version.minor == base.minor end
        return version.major == 0 and version.minor == 0 and version.patch == base.patch
    end
    if part.op == "~" then
        return cmp >= 0 and version.major == part.version.major and version.minor == part.version.minor
    end
    return false
end

local function is_semver_constraint(constraint: string): boolean
    constraint = trim(constraint)
    if constraint == "" then return false end
    if starts_with(constraint, "@") then return false end
    if string.find(constraint, "[,<>=~%^!*xX%s]") then return true end
    return false
end

-- The version an ns.dependency entry declares. The entry is the application's
-- authored range, and the runtime keeps an installed module while the range
-- still admits it, so an entry never holds a bare release: an exact release V
-- raises the floor to >=V (npm install foo@V, cargo add), a range or a @label
-- is declared as given, and no version declares the default range. The release
-- is written without a v prefix, the form Hub releases and the application's
-- own declarations use.
function M.declared_version(requested): (string?, unknown?)
    local version = trim(requested)
    if version == "" then return M.DEFAULT_VERSION, nil end
    if starts_with(version, "@") then
        if #version == 1 then
            return nil, err("BAD_REQUEST", "version label must name a label after @", { version = version }) :: unknown?
        end
        return version, nil
    end
    if is_semver_constraint(version) then
        for _, part in ipairs(split_constraint(version)) do
            if not parse_constraint_part(part) then
                return nil, err("BAD_REQUEST", "version " .. version
                    .. " is neither an exact release (0.1.41) nor a range (>=0.1.41, ^0.1.0, =0.1.41)",
                    { version = version }) :: unknown?
            end
        end
        return version, nil
    end
    local release = version_parts(version)
    if not release then
        return nil, err("BAD_REQUEST", "version " .. version
            .. " is neither an exact release (0.1.41) nor a range (>=0.1.41, ^0.1.0, =0.1.41)",
            { version = version }) :: unknown?
    end
    return ">=" .. release.raw, nil
end

local function version_satisfies(version, constraint): boolean
    local parsed = version_parts(version)
    if not parsed then return false end
    local parts = split_constraint(constraint)
    if #parts == 0 then return true end
    for _, raw in ipairs(parts) do
        local part = parse_constraint_part(raw)
        if not part or not satisfies_part(parsed, part) then return false end
    end
    return true
end

-- Whether one resolved version admits a single recorded constraint. Labels are
-- resolved separately by select_version_for_constraints because they require a
-- catalog lookup; this predicate remains useful for installed offline edges.
local function constraint_allows(version, constraint)
    constraint = trim(constraint)
    if constraint == "" or starts_with(constraint, "@") then return true end
    if is_semver_constraint(constraint) then return version_satisfies(version, constraint) end
    local pinned = version_parts(constraint)
    if not pinned then return true end
    return compare_versions(version, pinned) == 0
end

local function module_ref_from_dep(dep: unknown): string?
    if type(dep) ~= "table" then return nil end
    local dep_map = dep :: {[string]: unknown}
    local org = trim(dep_map.org)
    local name = trim(dep_map.name)
    if org == "" or name == "" then return nil end
    return org .. "/" .. name
end

local function has_entry_kind(version, kind: string): boolean
    for _, entry_kind in ipairs((version and version.entry_kinds) or {}) do
        if tostring(entry_kind) == kind then return true end
    end
    return false
end

local function requirement_required(req): boolean
    if req.required == false then return false end
    if req.default ~= nil and trim(req.default) == "" then return false end
    return true
end

-- value_type describes literals; value_kind describes registry references
-- when no literal type is declared. Requirement names do not infer types.
local function requirement_value_kind(req): string?
    if trim(req and req.meta and req.meta.value_type) ~= "" then return nil end
    local explicit = trim(req and req.meta and req.meta.value_kind)
    if explicit ~= "" then return explicit end
    return nil
end

local LITERAL_TYPES = {boolean = true, number = true, integer = true, string = true, object = true, array = true}

local function literal_type_matches(expected, value): boolean
    if expected == "integer" then
        if type(value) ~= "number" then return false end
        local numeric = value :: number
        return numeric % 1 == 0
    end
    if expected == "array" then return is_array(value) end
    if expected == "object" then
        return type(value) == "table" and (next(value) == nil or not is_array(value))
    end
    return type(value) == expected
end

local function requirement_id(node, req): string
    local namespace = trim(req.namespace)
    if namespace == "" then
        namespace = tostring(node.namespace or M.module_namespace(node.module) or node.module)
    end
    return namespace .. ":" .. trim(req.name)
end

local function kind_matches(expected: string, actual: unknown): boolean
    expected = trim(expected)
    local kind = trim(actual)
    if expected == "" or kind == "" then return false end
    if kind == expected then return true end
    return kind:sub(1, #expected + 1) == expected .. "."
end

function M.new(deps: PlannerDeps?)
    deps = deps or {}
    return setmetatable({
        registry = deps.registry or registry,
        catalog = deps.catalog or hub_sdk,
        gov = deps.gov or gov_consts,
        ownership = deps.ownership or ownership,
        version_cache = {},
        version_details_cache = {},
        artifact_cache = {},
    }, Planner) :: PlannerInstance
end

-- One ownership index per planner instance: ownership is resolved from
-- registry-owned metadata, never from entry metadata.
function Planner:ownership_index()
    if not self.__ownership_index then
        self.__ownership_index = self.ownership.new(self.registry)
    end
    return self.__ownership_index
end

function Planner:find_entries(criteria)
    local rows, find_err = self.registry.find(criteria or {})
    if find_err then
        return nil, err("INTERNAL", "registry.find failed: " .. tostring(find_err))
    end
    return rows or {}, nil
end

function Planner:dependency_entries()
    if self.__dependency_entries then return self.__dependency_entries, nil end
    local rows, rows_err = self:find_entries({ [".kind"] = "ns.dependency" })
    if not rows then return nil, rows_err end
    -- Sort a copy: registry.find may hand back a backing slice, and sorting it
    -- in place mutates registry-owned state shared with later readers.
    local out = {}
    for _, entry in ipairs(rows) do table.insert(out, entry) end
    table.sort(out, function(a, b) return tostring(a.id) < tostring(b.id) end)
    self.__dependency_entries = out
    return out, nil
end

-- Deployment roots are dependency directives in namespaces managed by the
-- consuming application. Package dependency edges outside that boundary still
-- participate in graph resolution, but are never install/update destinations.
function Planner:deployment_dependency_entries()
    local rows, rows_err = self:dependency_entries()
    if not rows then return nil, rows_err end
    local out = {}
    local index = self:ownership_index()
    for _, entry in ipairs(rows) do
        local ns = entry_namespace(entry.id)
        local is_root, root_err = index:root_of(entry.id)
        if root_err then return nil, err("INTERNAL", tostring(root_err)) end
        if is_root and ns and namespace_is_managed_by(self.gov, ns) then
            table.insert(out, entry)
        end
    end
    return out, nil
end

-- Precomputes the two per-node install-graph flags from live registry state:
--   installed_names: modules represented by an existing dependency binding
--                    or module-owned registry entries
--   shared_names: modules already reachable from an EXISTING deployment root
--                 other than the one being installed, walking the same offline
--                 installed edges the closure resolver uses. A node in this set
--                 is reused (shared) rather than newly added.
function Planner:install_graph_context(component)
    local exclude = trim(component)

    local installed_names, installed_err = self:ownership_index():module_versions()
    if not installed_names then return nil, err("INTERNAL", tostring(installed_err)) end
    for name in pairs(installed_names) do installed_names[name] = true end

    local dependency_bindings, bindings_err = self:dependency_entries()
    if not dependency_bindings then return nil, bindings_err end
    for _, dep in ipairs(dependency_bindings) do
        local installed_component = dependency_component(dep)
        if installed_component ~= "" then installed_names[installed_component] = true end
    end

    local shared_names = {}
    local deps, deps_err = self:deployment_dependency_entries()
    if not deps then return nil, deps_err end
    local roots = {}
    for _, dep in ipairs(deps) do
        local comp = dependency_component(dep)
        if comp ~= "" and comp ~= exclude then
            table.insert(roots, comp)
        end
    end
    local keep, _, closure_err = self:resolve_dependency_closure({ roots = roots })
    if not keep then return nil, closure_err end
    shared_names = keep

    return { installed_names = installed_names, shared_names = shared_names }, nil
end

function Planner:existing_dependency_for_component(component)
    local wanted = trim(component)
    local deps, deps_err = self:deployment_dependency_entries()
    if not deps then return nil, deps_err end
    local matches = {}
    for _, dep in ipairs(deps) do
        if dependency_component(dep) == wanted then
            table.insert(matches, dep)
        end
    end
    if #matches == 0 then return nil, nil end
    if #matches == 1 then return matches[1], nil end

    local duplicate_ids = {}
    for i, dep in ipairs(matches) do duplicate_ids[tostring(i)] = tostring(dep.id) end
    return nil, err("CONFLICT",
        "multiple application dependency roots declare " .. wanted
            .. "; remove the duplicate roots before installing or updating this component",
        { component = wanted, dependency_ids = duplicate_ids })
end

function Planner:preferred_dependency_namespace(): (string?, unknown?)
    local deps, deps_err = self:deployment_dependency_entries()
    if not deps then return nil, deps_err end

    local counts = {}
    for _, dep in ipairs(deps) do
        local ns = entry_namespace(dep.id)
        if ns and ns ~= "" and namespace_is_explicitly_managed_by(self.gov, ns) then
            counts[ns] = (counts[ns] or 0) + 1
        end
    end

    local best = default_dependency_namespace_for(self.gov)
    local best_score = namespace_score(best, 0)
    for ns, count in pairs(counts) do
        local score = namespace_score(ns, count)
        if score > best_score or (score == best_score and ns < best) then
            best = ns
            best_score = score
        end
    end
    return best, nil
end

function Planner:resolve_dependency_destination_args(args): (unknown?, unknown?)
    local out = shallow_copy(args or {})
    local parsed, comp_err = M.parse_component(out.component)
    if not parsed then return nil, comp_err end

    local explicit_id = trim(out.id)
    local has_explicit_name = trim(out.name) ~= ""
    local has_explicit_namespace = trim(out.namespace) ~= ""
    local existing_root, existing_root_err = self:existing_dependency_for_component(parsed.component)
    if existing_root_err then return nil, existing_root_err end
    if explicit_id == "" and not has_explicit_name and not has_explicit_namespace then
        if existing_root and existing_root.id then
            out.id = existing_root.id
            explicit_id = tostring(existing_root.id)
        end
    end

    if explicit_id == "" and not has_explicit_namespace then
        local namespace, namespace_err = self:preferred_dependency_namespace()
        if not namespace then return nil, namespace_err end
        out.namespace = namespace
    end

    local destination_id, id_err = M.resolve_dependency_id(out)
    if not destination_id then return nil, id_err end
    if existing_root and tostring(existing_root.id) ~= destination_id then
        return nil, err("CONFLICT", parsed.component .. " already has an application dependency root at "
            .. tostring(existing_root.id) .. "; update that root instead of creating " .. destination_id,
            {
                component = parsed.component,
                existing_dependency_id = tostring(existing_root.id),
                requested_dependency_id = destination_id,
            }) :: unknown?
    end
    local destination_namespace = entry_namespace(destination_id)
    local existing, get_err = self.registry.get(destination_id)
    if get_err and not string.find(string.lower(tostring(get_err)), "not found", 1, true) then
        return nil, err("INTERNAL", "failed to inspect dependency destination "
            .. destination_id .. ": " .. tostring(get_err)) :: unknown?
    end
    if existing then
        if existing.kind ~= "ns.dependency" then
            return nil, err("CONFLICT", "dependency destination is already occupied by "
                .. tostring(existing.kind) .. ": " .. destination_id,
                { id = destination_id, existing_kind = existing.kind, component = parsed.component }) :: unknown?
        end
        if not destination_namespace or not namespace_is_managed_by(self.gov, destination_namespace) then
            return nil, err("BAD_REQUEST", "dependency destination is outside the governance-managed dependency namespaces: "
                .. destination_id,
                { id = destination_id, namespace = destination_namespace, component = parsed.component }) :: unknown?
        end
        local existing_component = dependency_component(existing)
        if existing_component ~= "" and existing_component ~= parsed.component then
            -- The default short name can collide across organizations. Pick a
            -- deterministic fully-qualified fallback when the caller did not
            -- explicitly choose the destination name/id.
            if explicit_id == "" and not has_explicit_name then
                out.name = M.sanitize_dependency_name(parsed.org .. "_" .. parsed.module)
                destination_id, id_err = M.resolve_dependency_id(out)
                if not destination_id then return nil, id_err end
                local fallback, fallback_err = self.registry.get(destination_id)
                if fallback_err and not string.find(string.lower(tostring(fallback_err)), "not found", 1, true) then
                    return nil, err("INTERNAL", "failed to inspect dependency destination "
                        .. destination_id .. ": " .. tostring(fallback_err)) :: unknown?
                end
                if fallback then
                    local fallback_component = dependency_component(fallback)
                    local fallback_namespace = entry_namespace(destination_id)
                    if fallback.kind ~= "ns.dependency"
                        or not fallback_namespace
                        or not namespace_is_managed_by(self.gov, fallback_namespace)
                        or fallback_component ~= parsed.component then
                        return nil, err("CONFLICT", "dependency destination is already occupied: "
                            .. destination_id,
                            { id = destination_id, existing_component = fallback_component, component = parsed.component }) :: unknown?
                    end
                end
                existing = fallback
            else
                return nil, err("CONFLICT", "dependency destination " .. destination_id
                    .. " already belongs to " .. existing_component,
                    { id = destination_id, existing_component = existing_component, component = parsed.component }) :: unknown?
            end
        end
    end
    if not destination_namespace or not namespace_is_managed_by(self.gov, destination_namespace) then
        return nil, err("BAD_REQUEST",
            "dependency destination namespace is not managed by governance: "
                .. tostring(destination_namespace or ""),
            { id = destination_id, namespace = destination_namespace, component = parsed.component }) :: unknown?
    end
    local recorded_data = existing and type((existing :: any).data) == "table" and (existing :: any).data or {}
    -- An update that supplies no version keeps the destination's declared
    -- range: the declaration is authored application state, and reinstalling
    -- a component does not rewrite what the application accepts.
    if trim(out.version) == "" and trim(recorded_data.version) ~= "" then
        out.version = trim(recorded_data.version)
    else
        local declared, version_err = M.declared_version(out.version)
        if not declared then return nil, version_err end
        out.version = declared
    end
    -- An update that supplies no parameters keeps the destination's recorded
    -- ones: absence means unchanged, never re-planned. Re-planning let another
    -- root's same-named parameter replace an operator's recorded value.
    local parameters_empty = type(out.parameters) == "table" and next(out.parameters) == nil
    local upgrade_parameters = self.upgrade_parameters and self.upgrade_parameters[destination_id]
    if upgrade_parameters then
        out.parameters = upgrade_parameters
    elseif out.parameters == nil or parameters_empty then
        local recorded_params = type(recorded_data.parameters) == "table" and recorded_data.parameters or {}
        if #recorded_params > 0 then
            local copied = {}
            for _, param in ipairs(recorded_params) do
                table.insert(copied, { name = (param :: any).name, value = (param :: any).value })
            end
            out.parameters = copied
        end
    end
    return out, nil
end

function Planner:replacement_version(component, allow_unchanged_native)
    local changed = self.native_changed_modules and self.native_changed_modules[component] == true
    local unchanged = allow_unchanged_native and self.native_modules and self.native_modules[component] == true
    local native = changed or unchanged
    local index = native and self.native_ownership or self:ownership_index()
    local selection, selection_err = index:selection_of(component)
    if selection_err then return nil, err("INTERNAL", tostring(selection_err)) end
    if not selection or (not native and selection.source ~= "replacement-tree-v1") then return nil, nil end
    local entries, entries_err = index:entries_for(component)
    if entries_err then return nil, err("INTERNAL", tostring(entries_err)) end
    local children, children_err = self:installed_child_components(component, index)
    if children_err then return nil, children_err end
    local dependencies = {}
    for _, child in ipairs(children) do
        local parsed, parse_err = M.parse_component(child.ref)
        if not parsed then return nil, parse_err end
        table.insert(dependencies, {
            org = parsed.org, name = parsed.module, version_constraint = child.constraint,
        })
    end
    local kinds, seen = {}, {}
    for _, entry in ipairs(entries) do
        if not seen[entry.kind] then
            seen[entry.kind] = true
            table.insert(kinds, entry.kind)
        end
    end
    local rk, pg, dp, rp = planned_entry_metadata(entries)
    return {
        version = selection.version,
        source = selection.source,
        digest = selection.digest,
        size_bytes = selection.size_bytes,
        protected = selection.protected,
        dependencies = dependencies,
        requirements = requirements_from_entries(entries),
        resource_kinds = next(rk) ~= nil and rk or nil,
        resource_private = next(rp) ~= nil and rp or nil,
        policy_groups = #pg > 0 and pg or nil,
        dependency_parameters = #dp > 0 and dp or nil,
        entries = entries,
        entry_count = #entries,
        entry_kinds = kinds,
    }, nil
end

-- Build version details directly from an already-installed module in the local
-- registry snapshot when it owns concrete entries, avoiding redundant Hub HTTP
-- round-trips during transitive resolution of unchanged installed modules.
function Planner:installed_version_details(component)
    local index = self:ownership_index()
    local selection, selection_err = index:selection_of(component)
    if selection_err or not selection or trim(selection.version) == "" then return nil, nil end
    local entries, entries_err = index:entries_for(component)
    if entries_err or type(entries) ~= "table" or #entries == 0 then return nil, nil end
    local children, children_err = self:installed_child_components(component, index)
    if children_err then return nil, children_err end
    local dependencies = {}
    for _, child in ipairs(children) do
        local parsed, parse_err = M.parse_component(child.ref)
        if not parsed then return nil, parse_err end
        table.insert(dependencies, {
            org = parsed.org, name = parsed.module, version_constraint = child.constraint,
        })
    end
    local kinds, seen = {}, {}
    for _, entry in ipairs(entries) do
        if not seen[entry.kind] then
            seen[entry.kind] = true
            table.insert(kinds, entry.kind)
        end
    end
    local rk, pg, dp, rp = planned_entry_metadata(entries)
    return {
        version = selection.version,
        source = selection.source,
        digest = selection.digest,
        size_bytes = selection.size_bytes,
        protected = selection.protected,
        dependencies = dependencies,
        requirements = requirements_from_entries(entries),
        resource_kinds = next(rk) ~= nil and rk or nil,
        resource_private = next(rp) ~= nil and rp or nil,
        policy_groups = #pg > 0 and pg or nil,
        dependency_parameters = #dp > 0 and dp or nil,
        entries = entries,
        entry_count = #entries,
        entry_kinds = kinds,
    }, nil
end

function Planner:list_all_versions(component)
    component = trim(component)
    if component == "" then
        return nil, err("BAD_REQUEST", "component is required")
    end
    if self.version_cache[component] then
        return self.version_cache[component], nil
    end
    if not self.catalog or not self.catalog.versions or not self.catalog.versions.list then
        return nil, err("INTERNAL", "hub catalog versions API unavailable")
    end

    local out = {}
    local page = 1
    while true do
        local result, call_err = self.catalog.versions.list(component, { page = page, page_size = 100 })
        if not result then
            return nil, err(hub_lookup_code(call_err), "hub versions lookup failed for " .. component .. ": " .. tostring(call_err))
        end
        for _, item in ipairs(result.items or {}) do table.insert(out, item) end
        local total = tonumber(result.total or 0) or 0
        local page_size = tonumber(result.page_size or 100) or 100
        if #out >= total or #(result.items or {}) < page_size then break end
        page = page + 1
        if page > 50 then
            return nil, err("INTERNAL", "hub versions lookup exceeded pagination guard for " .. component)
        end
    end
    table.sort(out, function(a, b)
        return compare_versions(a.version, b.version) > 0
    end)
    self.version_cache[component] = out
    return out, nil
end

local function cached_version_metadata(cache, component, selected, load)
    local identity = selected and (trim(selected.version) ~= "" and "version:" .. trim(selected.version)
        or trim(selected.id) ~= "" and "id:" .. trim(selected.id))
    if not identity then return load() end
    local module_cache = cache[component]
    if module_cache and module_cache[identity] then return module_cache[identity], nil end
    local value, load_err = load()
    if not value then return nil, load_err end
    if not module_cache then module_cache = {}; cache[component] = module_cache end
    module_cache[identity] = value
    return value, nil
end

function Planner:version_details(component, selected)
    return cached_version_metadata(self.version_details_cache, component, selected, function()
        return self:load_version_details(component, selected)
    end)
end

function Planner:load_version_details(component, selected)
    local replacement, replacement_err = self:replacement_version(component)
    if replacement_err then return nil, replacement_err end
    if replacement and selected then
        replacement.version = selected.version
        return replacement, nil
    end
    if not selected or not self.catalog or not self.catalog.versions or not self.catalog.versions.get then
        local with_deps, dep_err = self:dependency_details(component, selected)
        if not with_deps then return nil, dep_err end
        return self:artifact_requirement_details(component, with_deps)
    end

    local version, id = trim(selected.version), trim(selected.id)
    if version == "" and id == "" then
        return selected, nil
    end

    -- Public Hub GetVersion addresses releases by exact version, even when
    -- the version list also supplies an ID. Keep ID support for other catalogs.
    local get = self.catalog.versions.get
    local detailed
    if version ~= "" then
        detailed = get(component, { version = version })
    end
    if not detailed and id ~= "" then
        detailed = get(component, { id = id })
    end
    if detailed then
        local with_deps, dep_err = self:dependency_details(component, detailed)
        if not with_deps then return nil, dep_err end
        return self:artifact_requirement_details(component, with_deps)
    end

    -- Some Hub implementations return full records from list and do not support
    -- get-by-id/version. Planning must still work from the list payload.
    local with_deps, dep_err = self:dependency_details(component, selected)
    if not with_deps then return nil, dep_err end
    return self:artifact_requirement_details(component, with_deps)
end

function Planner:artifact_requirement_details(component, selected)
    if not selected then return selected, nil end
    local selected_item = selected :: VersionItem
    if not has_entry_kind(selected_item, "ns.requirement") then
        return selected, nil
    end
    local inspected, inspect_err = self:inspect_artifact(component, selected_item)
    if not inspected then
        if #(selected_item.requirements or {}) > 0 then
            return selected, nil
        end
        return nil, err("INTERNAL", "hub artifact inspection failed for " .. component .. ": " .. tostring(inspect_err))
    end

    local inspected_artifact = inspected :: any
    local merged = shallow_copy(selected_item)
    local entry_requirements = requirements_from_entries(inspected_artifact.entries)
    if #entry_requirements > 0 then
        merged.requirements = entry_requirements
    else
        merged.requirements = inspected_artifact.requirements or {}
    end
    local rk, pg, dp, rp = planned_entry_metadata(inspected_artifact.entries)
    merged.resource_kinds = rk
    merged.resource_private = rp
    merged.policy_groups = #pg > 0 and pg or nil
    merged.dependency_parameters = #dp > 0 and dp or nil
    merged.entry_count = inspected_artifact.entry_count or merged.entry_count
    merged.entry_kinds = inspected_artifact.entry_kinds or merged.entry_kinds
    merged.size_bytes = inspected_artifact.size_bytes or merged.size_bytes
    merged.digest = inspected_artifact.digest or merged.digest
    merged.protected = inspected_artifact.protected == true or merged.protected == true
    return merged, nil
end

function Planner:inspect_artifact(component, selected)
    return cached_version_metadata(self.artifact_cache, component, selected, function()
        return self:load_artifact(component, selected)
    end)
end

function Planner:load_artifact(component, selected)
    local replacement, replacement_err = self:replacement_version(component)
    if replacement_err then return nil, replacement_err end
    if replacement then
        return {
            module = component,
            version = selected and selected.version or replacement.version,
            digest = replacement.digest,
            entries = replacement.entries,
        }, nil
    end
    component = trim(component)
    local selected_item = selected :: VersionItem
    if component == "" then
        return nil, err("BAD_REQUEST", "component is required")
    end

    local ref
    if trim(selected_item.version) ~= "" then
        ref = { version = selected_item.version }
    elseif trim(selected_item.id) ~= "" then
        ref = { id = selected_item.id }
    else
        return nil, err("INTERNAL", "cannot inspect Hub artifact without version id or version")
    end

    local versions = self.catalog and self.catalog.versions
    local inspect = versions and versions.inspect
    if versions and type(versions.open) == "function" then
        local pkg, open_err = versions.open(component, ref)
        if pkg then
            local entries, entries_err = pkg:entries({ include_data = true })
            local close_ok, close_err = pcall(function() return pkg:close() end)
            if not close_ok then close_err = tostring(close_err) end
            if type(entries) == "table" then
                return {
                    entries = entries,
                    entry_count = #entries,
                    version = trim(pkg.version) ~= "" and tostring(pkg.version) or selected_item.version,
                    digest = trim(pkg.digest) ~= "" and tostring(pkg.digest) or selected_item.digest,
                    close_error = close_err,
                }, nil
            end
            if type(inspect) ~= "function" then
                return nil, entries_err or open_err or "hub artifact entries unavailable"
            end
        elseif type(inspect) ~= "function" then
            return nil, open_err or "hub artifact open failed"
        end
    end

    if type(inspect) ~= "function" then
        return nil, err("INTERNAL", "hub artifact inspection API unavailable for " .. component)
    end
    return inspect(component, ref)
end

function Planner:dependency_details(component, selected)
    local listed, listed_err = self:listed_dependency_details(component, selected)
    if not listed then return listed, listed_err end
    return self:declared_dependency_details(component, listed)
end

function Planner:listed_dependency_details(component, selected)
    if not selected then return selected, nil end
    local selected_item = selected :: VersionItem
    if #(selected_item.dependencies or {}) > 0 or not has_entry_kind(selected_item, "ns.dependency") then
        return selected, nil
    end
    if not self.catalog or not self.catalog.dependencies or not self.catalog.dependencies.get then
        return nil, err("INTERNAL", "hub dependency metadata API unavailable for " .. component)
    end

    local version = trim(selected_item.version)
    local version_ref = version ~= "" and version or nil
    if not version_ref and trim(selected_item.id) ~= "" then
        version_ref = { id = selected_item.id }
    end
    if not version_ref then
        return nil, err("INTERNAL", "cannot resolve Hub dependencies without version id or version")
    end

    local result, dependency_err = self.catalog.dependencies.get(component, version_ref)
    if not result then
        return nil, err(hub_lookup_code(dependency_err), "hub dependency lookup failed for " .. component .. ": " .. tostring(dependency_err))
    end

    local merged = shallow_copy(selected_item)
    merged.dependencies = result.items or result.dependencies or {}
    return merged, nil
end

-- Hub lists a dependency only when the token can read the module it names, so
-- its list can be shorter than the one the artifact declares. A declared
-- dependency that Hub left out is added back: its lookup then reports that the
-- module is unavailable, in place of a plan that silently lacks its subtree.
function Planner:declared_dependency_details(component, selected)
    if not selected or not has_entry_kind(selected, "ns.dependency") then return selected, nil end
    -- Without the artifact there is nothing to compare, and nothing to install.
    local inspected = self:inspect_artifact(component, selected)
    if not inspected then return selected, nil end

    local listed = {}
    for _, dep in ipairs(selected.dependencies or {}) do
        local ref = module_ref_from_dep(dep)
        if ref then listed[ref] = true end
    end

    local rk, pg, dp, rp = planned_entry_metadata((inspected :: any).entries)
    local merged
    if next(rk) ~= nil or #pg > 0 or #dp > 0 then
        merged = shallow_copy(selected)
        if not merged.resource_kinds then merged.resource_kinds = rk end
        if not merged.resource_private then merged.resource_private = rp end
        if #pg > 0 and not merged.policy_groups then merged.policy_groups = pg end
        if #dp > 0 and not merged.dependency_parameters then merged.dependency_parameters = dp end
    end
    for _, entry in ipairs((inspected :: any).entries or {}) do
        local data = entry.kind == "ns.dependency" and entry.data or nil
        local parsed = data and M.parse_component(data.component)
        if parsed and not listed[parsed.component] then
            listed[parsed.component] = true
            if not merged then
                merged = shallow_copy(selected)
            end
            if merged.dependencies == selected.dependencies then
                merged.dependencies = {}
                for _, dep in ipairs(selected.dependencies or {}) do table.insert(merged.dependencies, dep) end
            end
            table.insert(merged.dependencies, {
                org = parsed.org, name = parsed.module, version_constraint = trim(data.version),
            })
        end
    end
    return merged or selected, nil
end

function Planner:select_version(component, constraint)
    constraint = trim(constraint)
    local versions, versions_err = self:list_all_versions(component)
    if not versions then return nil, versions_err end
    if #versions == 0 then
        return nil, err("NOT_FOUND", "no versions available for " .. component)
    end

    if constraint == "" then
        local selected = best_version(versions)
        return self:version_details(component, selected)
    end

    if starts_with(constraint, "@") then
        if self.catalog.versions.get then
            local label = string.sub(constraint, 2)
            local version, get_err = self.catalog.versions.get(component, { label = label })
            if version then return version, nil end
            return nil, err("NOT_FOUND", "label " .. constraint .. " not found for " .. component .. ": " .. tostring(get_err))
        end
        return nil, err("BAD_REQUEST", "hub catalog does not support label resolution")
    end

    if not is_semver_constraint(constraint) then
        for _, item in ipairs(versions) do
            if item.version == constraint or item.version == ("v" .. constraint) then
                return self:version_details(component, item)
            end
        end
        return nil, err("NOT_FOUND", "version " .. constraint .. " not found for " .. component)
    end

    local selected
    for _, item in ipairs(versions) do
        if not item.yanked and version_satisfies(item.version, constraint) then
            if not selected or compare_versions(item.version, selected.version) > 0 then
                selected = item
            end
        end
    end
    if not selected then
        return nil, err("NOT_FOUND", "no version of " .. component .. " satisfies " .. constraint)
    end
    return self:version_details(component, selected)
end

-- Selects a source or published version in the intersection of every incoming
-- edge constraint. A dependency graph is not a tree: diamonds and cycles can
-- address the same module more than once, and choosing from only the first edge
-- makes the plan depend on traversal order.
function Planner:select_version_for_constraints(component, incoming, preferred, keep_preferred, installed_version)
    incoming = incoming or {}
    if #incoming == 0 then
        incoming = { { constraint = M.DEFAULT_VERSION, required_by = "root", path = component } }
    end

    local labels = {}
    for _, edge in ipairs(incoming) do
        local constraint = trim(edge.constraint)
        if starts_with(constraint, "@") and labels[constraint] == nil then
            local selected, label_err = self:select_version(component, constraint)
            if not selected then return nil, label_err end
            labels[constraint] = tostring(selected.version or "")
        end
    end

    local function admits(item)
        for _, edge in ipairs(incoming) do
            local constraint = trim(edge.constraint)
            if constraint == "" then
                if item.yanked then return false end
            elseif starts_with(constraint, "@") then
                if compare_versions(item.version, labels[constraint]) ~= 0 then return false end
            elseif is_semver_constraint(constraint) then
                if item.yanked or not version_satisfies(item.version, constraint) then return false end
            else
                local pinned = version_parts(constraint)
                if pinned then
                    if compare_versions(item.version, pinned) ~= 0 then return false end
                elseif tostring(item.version) ~= constraint and tostring(item.version) ~= "v" .. constraint then
                    return false
                end
            end
        end
        return true
    end

    -- During traversal, preserve the previous pass's choice while it satisfies
    -- the constraints seen so far. The complete incoming set is intersected
    -- after the pass; eagerly upgrading from a partial set would oscillate in a
    -- compatible diamond (broad edge -> latest, full intersection -> older).
    if keep_preferred and preferred and admits(preferred) then
        return preferred, nil
    end

    local is_direct_root = false
    for _, edge in ipairs(incoming) do
        if edge.required_by == "root" then
            is_direct_root = true
            break
        end
    end

    local replacement, replacement_err = self:replacement_version(component, not is_direct_root)
    if replacement_err then return nil, replacement_err end
    if replacement and admits(replacement) then return replacement, nil end

    -- An unchanged transitive installed module with live registry entries keeps
    -- its version whenever every incoming constraint still admits it; resolve
    -- directly from the local snapshot instead of fetching versions/artifacts
    -- over the Hub network. Direct targets still query the catalog so callers
    -- like security_scan receive published version identifiers and exact refs.
    if not is_direct_root and trim(installed_version) ~= "" then
        local local_installed, local_err = self:installed_version_details(component)
        if local_err then return nil, local_err end
        if local_installed and admits(local_installed) then
            return local_installed, nil
        end
    end

    local versions, versions_err = self:list_all_versions(component)
    if not versions then return nil, versions_err end
    if #versions == 0 then
        return nil, err("NOT_FOUND", "no versions available for " .. component)
    end

    -- The runtime resolves a declaration against the versions it has
    -- installed first: an installed module keeps its version while every
    -- constraint still admits it, and only a constraint that excludes it moves
    -- the selection to the highest admitted release. The plan selects the same
    -- way, so the version it reports is the version the apply installs.
    local selected
    local installed = trim(installed_version) ~= "" and version_parts(installed_version) or nil
    if installed then
        for _, item in ipairs(versions) do
            if compare_versions(item.version, installed) == 0 and admits(item) then
                selected = item
                break
            end
        end
    end
    if not selected then
        for _, item in ipairs(versions) do
            if admits(item) and (not selected or compare_versions(item.version, selected.version) > 0) then
                selected = item
            end
        end
    end
    if not selected then
        local summaries = {}
        local rows = {}
        for _, edge in ipairs(incoming) do
            local constraint = trim(edge.constraint)
            if constraint == "" then constraint = M.DEFAULT_VERSION end
            local required_by = trim(edge.required_by)
            if required_by == "" then required_by = "unknown" end
            table.insert(summaries, constraint .. " (required by " .. required_by .. ")")
            table.insert(rows, {
                constraint = constraint,
                required_by = required_by,
                path = edge.path,
            })
        end
        return nil, err("CONFLICT", "conflicting version constraints for " .. component .. ": "
            .. table.concat(summaries, ", "), {
                component = component,
                constraints = M.position_keyed(rows),
            })
    end

    if preferred and compare_versions(preferred.version, selected.version) == 0 then
        return preferred, nil
    end
    return self:version_details(component, selected)
end

-- Shared worklist graph walker. Starts from a set of roots and, for each
-- module, calls expand(ref, constraint, depth, parent, path) which returns a
-- node to record (or nil) and its child edges as { ref, constraint } items.
-- Dedup, depth/count limits, and error accumulation are handled here so both
-- the Hub install graph and the installed-closure resolver share one walk.
function Planner:walk_graph(roots, expand, opts)
    opts = type(opts) == "table" and (opts :: {[string]: unknown}) or {}
    local max_depth = tonumber(opts.max_depth or M.DEFAULT_PLAN_MAX_DEPTH) or M.DEFAULT_PLAN_MAX_DEPTH
    local max_modules = tonumber(opts.max_modules or M.DEFAULT_PLAN_MAX_MODULES) or M.DEFAULT_PLAN_MAX_MODULES
    local nodes = {}
    local seen = {}
    local resolution_errors = {}

    local function visit(ref, constraint, depth, parent, path)
        if #nodes >= max_modules then
            table.insert(resolution_errors, { module = ref, constraint = constraint, message = "maximum module count exceeded" })
            return
        end
        if depth >= max_depth then
            table.insert(resolution_errors, { module = ref, constraint = constraint, message = "maximum dependency depth exceeded" })
            return
        end
        if seen[ref] then return end
        seen[ref] = true

        local node, children, expand_err = expand(ref, constraint, depth, parent, path)
        if expand_err then
            table.insert(resolution_errors, {
                module = ref,
                constraint = constraint,
                message = err_message(expand_err, "dependency resolution failed"),
                details = err_details(expand_err),
                unavailable = resolution_unavailable(expand_err),
            })
            return
        end
        if node then table.insert(nodes, node) end

        for _, child in ipairs(children or {}) do
            local child_ref = child.ref
            if child_ref and child_ref ~= "" then
                visit(child_ref, child.constraint or "", depth + 1, ref, (path or ref) .. " > " .. child_ref)
            end
        end
    end

    for _, root in ipairs(roots or {}) do
        visit(root.ref, root.constraint or M.DEFAULT_VERSION, 0, nil, root.path or root.ref)
    end

    if #resolution_errors > 0 then
        return nil, resolution_failure(resolution_errors)
    end
    return nodes, nil
end

function Planner:resolve_install_graph(component, constraint, opts)
    opts = type(opts) == "table" and (opts :: {[string]: unknown}) or {}
    local parsed, comp_err = M.parse_component(component)
    if not parsed then return nil, comp_err end

    local ctx, ctx_err = self:install_graph_context(parsed.component)
    if not ctx then return nil, ctx_err end
    local installed_constraints, installed_constraints_err = self:installed_constraints(
        parsed.component, opts.dependency_id)
    if not installed_constraints then return nil, installed_constraints_err end
    local installed_versions, installed_versions_err = self:ownership_index():module_versions()
    if not installed_versions then return nil, err("INTERNAL", tostring(installed_versions_err)) end
    local max_depth = tonumber(opts.max_depth or M.DEFAULT_PLAN_MAX_DEPTH) or M.DEFAULT_PLAN_MAX_DEPTH
    local max_modules = tonumber(opts.max_modules or M.DEFAULT_PLAN_MAX_MODULES) or M.DEFAULT_PLAN_MAX_MODULES
    local preferred = {}
    local max_passes = math.max(8, max_modules * 2)

    -- A pass traverses breadth-first so each node's displayed parent/depth/path
    -- is its shortest discovered route. It then intersects all incoming
    -- constraints. If an intersection changes a selected version, another pass
    -- rebuilds edges from that version; dependencies removed by reselection do
    -- not remain as stale phantom constraints.
    for _ = 1, max_passes do
        local queue = {
            {
                ref = parsed.component,
                constraint = constraint or M.DEFAULT_VERSION,
                depth = 0,
                parent = nil,
                path = parsed.component,
                required_by = "root",
            },
        }
        local head = 1
        local nodes = {}
        local node_by_ref = {}
        local incoming_by_ref = {}
        local resolution_errors = {}

        while head <= #queue do
            local work = queue[head]
            head = head + 1
            local ref = trim(work.ref)
            if ref ~= "" then
                incoming_by_ref[ref] = incoming_by_ref[ref] or {}
                table.insert(incoming_by_ref[ref], {
                    constraint = work.constraint or "",
                    required_by = work.required_by or work.parent or "root",
                    path = work.path,
                })

                if not node_by_ref[ref] then
                    if work.depth >= max_depth then
                        table.insert(resolution_errors, {
                            module = ref,
                            constraint = work.constraint,
                            message = "maximum dependency depth exceeded",
                        })
                    elseif #nodes >= max_modules then
                        table.insert(resolution_errors, {
                            module = ref,
                            constraint = work.constraint,
                            message = "maximum module count exceeded",
                        })
                    else
                        local selected, select_err = self:select_version_for_constraints(
                            ref, incoming_by_ref[ref], preferred[ref], true, installed_versions[ref])
                        if not selected then
                            table.insert(resolution_errors, {
                                module = ref,
                                constraint = work.constraint,
                                message = err_message(select_err, "dependency resolution failed"),
                                details = err_details(select_err),
                                unavailable = resolution_unavailable(select_err),
                            })
                        else
                            local selected_item = selected :: VersionItem
                            local ref_parsed = M.parse_component(ref)
                            local node = {
                                module = ref,
                                org = ref_parsed and ref_parsed.org or (string.match(ref, "^([^/]+)/") or ""),
                                name = ref_parsed and ref_parsed.module or (string.match(ref, "/(.+)$") or ""),
                                namespace = M.module_namespace(ref) or ref,
                                version = selected_item.version or "",
                                source = selected_item.source,
                                version_id = selected_item.id,
                                constraint = work.constraint or "",
                                constraints = incoming_by_ref[ref],
                                depth = work.depth,
                                path = work.path or ref,
                                direct = work.depth == 0,
                                dependencies = selected_item.dependencies or {},
                                requirements = selected_item.requirements or {},
                                resource_kinds = selected_item.resource_kinds,
                                resource_private = selected_item.resource_private,
                                policy_groups = selected_item.policy_groups,
                                dependency_parameters = selected_item.dependency_parameters,
                                __selected = selected_item,
                            }
                            if work.parent then node.parent = work.parent end
                            node.entry_count = selected_item.entry_count
                            node.entry_kinds = selected_item.entry_kinds or {}
                            node.lua_modules = selected_item.lua_modules or {}
                            node.size_bytes = selected_item.size_bytes
                            node.digest = selected_item.digest
                            node.yanked = selected_item.yanked == true
                            node.protected = selected_item.protected == true

                            local installed = ctx.installed_names[ref] == true
                            if not installed then installed = self:module_installed(ref) == true end
                            node.installed = installed
                            node.shared = ctx.shared_names[ref] == true

                            node_by_ref[ref] = node
                            table.insert(nodes, node)
                            for _, dep in ipairs(selected_item.dependencies or {}) do
                                local child_ref = module_ref_from_dep(dep)
                                if child_ref then
                                    table.insert(queue, {
                                        ref = child_ref,
                                        constraint = dep.version_constraint or dep.version or "",
                                        depth = work.depth + 1,
                                        parent = ref,
                                        required_by = ref,
                                        path = (work.path or ref) .. " > " .. child_ref,
                                    })
                                end
                            end
                        end
                    end
                else
                    node_by_ref[ref].constraints = incoming_by_ref[ref]
                end
            end
        end

        local next_preferred = {}
        local changed = false
        local conflicts = {}
        for _, node in ipairs(nodes) do
            local effective_constraints = {}
            for _, edge in ipairs(incoming_by_ref[node.module] or {}) do
                table.insert(effective_constraints, edge)
            end
            for _, existing in ipairs(installed_constraints) do
                -- An installed edge owned by a module in this graph will be
                -- replaced by the install and must not constrain its new
                -- version. Remaining deployment roots and their reachable
                -- module edges still participate in the same intersection.
                if existing.component == node.module
                    and (existing.owner == nil or node_by_ref[existing.owner] == nil) then
                    table.insert(effective_constraints, {
                        constraint = existing.constraint,
                        required_by = existing.required_by,
                        path = existing.entry_id,
                    })
                end
            end
            node.constraints = effective_constraints
            local selected, select_err = self:select_version_for_constraints(
                node.module, effective_constraints, node.__selected, false, installed_versions[node.module])
            if not selected then
                table.insert(conflicts, select_err)
            else
                next_preferred[node.module] = selected
                if compare_versions(selected.version, node.version) ~= 0 then changed = true end
            end
        end

        -- Lookup/depth failures can belong to an outgoing edge from a version
        -- that this same pass just narrowed. Rebuild first; only report failures
        -- after selections and therefore the reachable edge set are stable.
        if changed then
            preferred = next_preferred
        elseif #resolution_errors > 0 then
            return nil, resolution_failure(resolution_errors)
        elseif #conflicts > 0 then
            return nil, conflicts[1]
        else
            for _, node in ipairs(nodes) do node.__selected = nil end
            return nodes, nil
        end
    end

    return nil, err("CONFLICT", "dependency resolution did not converge for " .. parsed.component,
        { component = parsed.component, max_passes = max_passes })
end

-- True when registry ownership attributes any resident entry to the module,
-- i.e. it is installed locally and its dependency edges live in the registry.
function Planner:module_installed(component)
    local installed, installed_err = self:ownership_index():is_installed(component)
    if installed_err then return false, err("INTERNAL", tostring(installed_err)) end
    return installed == true, nil
end

-- Child components of a locally installed module, read from the ns.dependency
-- entries ownership attributes to it (owner == component -> data.component).
function Planner:installed_child_components(component, index)
    local rows, rows_err = (index or self:ownership_index()):entries_of_kind(component, "ns.dependency")
    if not rows then return nil, err("INTERNAL", tostring(rows_err)) end
    local out = {}
    local seen = {}
    for _, row in ipairs(rows) do
        local data = row.data or {}
        local child = trim(data.component)
        if child ~= "" and not seen[child] then
            seen[child] = true
            table.insert(out, { ref = child, constraint = trim(data.version) })
        end
    end
    return out, nil
end

-- Computes the installed dependency closure of a set of deployment roots by
-- walking local registry edges only (module-owned ns.dependency entries:
-- registry owner == component -> data.component). Resolution is fully offline: a
-- ref with no local installation is treated as a leaf and contributes only its
-- own name. Uninstall must never re-resolve against the Hub, because brownfield
-- apps carry roots whose modules are unpublished or never installed (e.g. a
-- source-declared or stale root); a network re-resolve would fail the whole
-- prune on those.
--
-- Returns (keep, unresolved): keep is the set of module names in the closure;
-- unresolved is the set of reached refs that have no local installation and thus
-- unknowable dependency edges. The caller may surface that uncertainty in a
-- preview, but live installed state remains the registry itself.
--
-- Soundness contract: this offline closure is correct because governance install
-- writes each module's complete edge set atomically -- a module's ns.definition
-- and every module-owned ns.dependency row (ownership owner == it) land in ONE
-- all-or-nothing governance changeset. So an installed module always exposes its
-- FULL edge set here; a partial edge set (some edges present, one missing) implies
-- registry corruption, which is out of scope. Where such corruption manifests as
-- an edgeless remaining root it is surfaced as unresolved rather than inferred.
function Planner:resolve_dependency_closure(args)
    args = args or {}

    local roots = {}
    for _, root in ipairs(args.roots or {}) do
        local component
        if type(root) == "table" then
            component = dependency_component(root)
            if component == "" then component = trim((root :: {[string]: unknown}).component) end
        else
            component = trim(root)
        end
        if component ~= "" then
            table.insert(roots, { ref = component })
        end
    end

    local unresolved = {}
    local function expand(ref, constraint, depth, parent, path)
        local installed, inst_err = self:module_installed(ref)
        if inst_err then return nil, nil, inst_err end
        if not installed then
            unresolved[ref] = true
            return { module = ref }, {}, nil
        end
        local children, edges_err = self:installed_child_components(ref)
        if not children then return nil, nil, edges_err end
        return { module = ref }, children, nil
    end

    local nodes, walk_err = self:walk_graph(roots, expand, {
        max_depth = args.max_depth,
        max_modules = args.max_modules,
    })
    if not nodes then return nil, nil, walk_err end

    local keep = {}
    for _, node in ipairs(nodes) do keep[node.module] = true end
    return keep, unresolved, nil
end

-- Supplied fully-qualified parameters can only configure the root module.
-- The install pipeline attaches parameters to the root's dependency entry, so
-- a full id addressing a transitive module's requirement would be recorded but
-- never applied; refuse it loudly instead of installing into the conflict the
-- parameter was meant to avoid. Bare names keep their fan-out semantics.
local function validate_parameter_targets(graph, parameters)
    local node_by_namespace = {}
    for _, node in ipairs(graph or {}) do
        node_by_namespace[tostring(node.namespace)] = node
    end
    for _, param in ipairs(parameters or {}) do
        local ns = string.match(tostring(param.name or ""), "^([^:]+):")
        local node = ns and node_by_namespace[ns] or nil
        if node and node.depth > 0 then
            return err("PARAMETER_TARGET_TRANSITIVE",
                "parameter " .. tostring(param.name) .. " targets a requirement of the transitive module "
                    .. tostring(node.module) .. "; parameters apply only to the module being installed. Install "
                    .. tostring(node.module) .. " as an explicit root with this parameter instead",
                { parameter = param.name, module = node.module, dependency_path = node.path })
        end
    end
    return nil
end

-- Version constraints the registry already records offline: every deployment
-- root pins its component, and installed modules pin their children through
-- module-owned ns.dependency edges -- the same rows the closure resolver
-- walks. A root is classified before its owner: the runtime marks an
-- application's own dependency declarations as roots while they stay owned by
-- the application module, and such a declaration is the application's
-- constraint, reported by its entry id. The root this plan replaces -- the
-- destination entry, or any root of the component being installed -- is
-- dropped: its recorded constraint is the one this plan rewrites.
function Planner:installed_constraints(exclude_component, exclude_id)
    exclude_component = trim(exclude_component)
    exclude_id = trim(exclude_id)
    local roots, roots_err = self:deployment_dependency_entries()
    if not roots then return nil, roots_err end
    local remaining_roots = {}
    for _, root in ipairs(roots) do
        if dependency_component(root) ~= exclude_component and tostring(root.id) ~= exclude_id then
            table.insert(remaining_roots, root)
        end
    end
    local reachable, _, closure_err = self:resolve_dependency_closure({ roots = remaining_roots })
    if not reachable then return nil, closure_err end

    local rows, rows_err = self:dependency_entries()
    if not rows then return nil, rows_err end
    local index = self:ownership_index()
    local out = {}
    for _, entry in ipairs(rows) do
        local id = tostring(entry.id)
        local component = dependency_component(entry)
        local constraint = trim(entry.data and entry.data.version)
        local owner, _, owner_err = index:owner_of(entry.id)
        if owner_err then return nil, err("INTERNAL", tostring(owner_err)) end
        local is_root, root_err = index:root_of(entry.id)
        if root_err then return nil, err("INTERNAL", tostring(root_err)) end
        if component ~= "" and constraint ~= "" then
            if is_root then
                if component ~= exclude_component and id ~= exclude_id then
                    table.insert(out, { component = component, constraint = constraint, required_by = id, entry_id = id })
                end
            elseif owner ~= "" and reachable[owner] == true then
                table.insert(out, { component = component, constraint = constraint, required_by = owner, owner = owner })
            end
        end
    end
    local planned = {}
    for _, entry in ipairs(self.batch_entries or {}) do planned[entry.id] = entry end
    for _, row in ipairs(out) do
        local entry = planned[row.entry_id]
        if entry then row.constraint = entry.data.version end
    end
    return out, nil
end

-- Plan==install fidelity: every resolved module version must satisfy the
-- constraints existing installed roots and edges already record, because the
-- install apply enforces them. A mismatch fails the plan with the same
-- conflict the install would raise. Edges owned by a module that is itself in
-- the resolved graph do not bind: this install re-resolves that module and
-- rewrites its edges.
function Planner:validate_graph_constraints(graph, component, dependency_id)
    local constraints, constraints_err = self:installed_constraints(component, dependency_id)
    if not constraints then return constraints_err end

    local node_by_module = {}
    for _, node in ipairs(graph or {}) do node_by_module[node.module] = node end

    local conflicts = {}
    local summaries = {}
    for _, c in ipairs(constraints) do
        local node = node_by_module[c.component]
        local owner_in_graph = c.owner ~= nil and node_by_module[c.owner] ~= nil
        if node and not owner_in_graph and not constraint_allows(node.version, c.constraint) then
            local resolved_required_by = tostring(node.parent or component)
            local summary = "conflicting version constraints for " .. c.component .. ": "
                .. c.constraint .. " (required by " .. c.required_by .. "), "
                .. node.version .. " (required by " .. resolved_required_by .. ")"
            table.insert(conflicts, {
                module = c.component,
                installed_constraint = c.constraint,
                required_by = c.required_by,
                resolved_version = node.version,
                resolved_required_by = resolved_required_by,
                message = summary,
            })
            table.insert(summaries, summary)
        end
    end
    if #conflicts > 0 then
        return err("CONFLICT", table.concat(summaries, "; "), { conflicts = M.position_keyed(conflicts) })
    end
    return nil
end

function Planner:existing_parameter_values()
    local deps, deps_err = self:deployment_dependency_entries()
    if not deps then return nil, deps_err end
    local out = {}
    for _, dep in ipairs(deps) do
        local data = dep.data or {}
        local upgrade_parameters = self.upgrade_parameters and self.upgrade_parameters[dep.id]
        for _, param in ipairs(upgrade_parameters or data.parameters or {}) do
            local name = trim(param.name)
            if name ~= "" then
                table.insert(out, {
                    name = name,
                    value = parameter_value(param.value),
                    dependency_id = tostring(dep.id),
                    component = data.component,
                })
            end
        end
    end
    return out, nil
end

function Planner:plan_requirements(graph, supplied_parameters)
    supplied_parameters = supplied_parameters or {}

    local function find_supplied(full_id, name, direct)
        for _, param in ipairs(supplied_parameters) do
            local param_name = trim(param.name)
            if param_name == full_id then
                return parameter_value(param.value), "provided"
            end
            if direct and param_name == name then
                return parameter_value(param.value), "provided_bare"
            end
        end
        return nil, nil
    end

    local existing, existing_err = self:existing_parameter_values()
    if not existing then return nil, existing_err end

    local function unique_existing_values(name, component)
        local out = {}
        local seen = {}
        for _, param in ipairs(existing or {}) do
            local value = parameter_value(param.value)
            if type(value) == "string" then value = trim(value) end
            local key = value_key(value)
            if not value_is_empty(value) and param.name == name
                and (component == nil or param.component == component) and not seen[key] then
                seen[key] = true
                table.insert(out, {
                    value = value,
                    dependency_id = param.dependency_id,
                    component = param.component,
                })
            end
        end
        return out
    end

    local planned_resources, loaded = shallow_copy(self.native_resources), {}
    local planned_private = shallow_copy(self.native_private)
    local planned_policy_groups = {}
    local planned_dependency_params = {}
    local function add_planned_dependency_params(parent_module, bindings)
        for _, binding in ipairs(bindings or {}) do
            local target = trim(binding.component)
            if target ~= "" then
                local bucket = planned_dependency_params[target] or {}
                planned_dependency_params[target] = bucket
                for _, param in ipairs(binding.parameters or {}) do
                    table.insert(bucket, {
                        name = trim(param.name),
                        value = parameter_value(param.value),
                        parent_module = parent_module,
                    })
                end
            end
        end
    end
    for _, node in ipairs(graph or {}) do
        if node.installed ~= true or node.direct == true then
            if node.resource_kinds then
                for id, kind in pairs(node.resource_kinds) do planned_resources[id] = kind end
                for id, priv in pairs(node.resource_private or {}) do planned_private[id] = priv end
                loaded[node.module] = true
            end
            for _, group in ipairs(node.policy_groups or {}) do
                planned_policy_groups[group] = true
            end
            add_planned_dependency_params(node.module, node.dependency_parameters)
        end
    end

    local function unique_parent_bindings(component, full_id, name)
        local out = {}
        local seen = {}
        for _, param in ipairs(planned_dependency_params[component] or {}) do
            if param.name == full_id or param.name == name then
                local value = parameter_value(param.value)
                if type(value) == "string" then value = trim(value) end
                local key = value_key(value)
                if not value_is_empty(value) and not seen[key] then
                    seen[key] = true
                    table.insert(out, {
                        value = value,
                        dependency_id = param.parent_module,
                        component = component,
                    })
                end
            end
        end
        return out
    end

    local function effective_candidates(kind, candidates)
        local out = {}
        for _, candidate in ipairs(candidates) do
            if planned_resources[candidate.value] == nil then table.insert(out, candidate) end
        end
        for id, actual in pairs(planned_resources) do
            if kind_matches(kind, actual) then
                table.insert(out, {value = id, kind = actual, source = "package", private = planned_private[id] == true})
            end
        end
        table.sort(out, function(a, b) return tostring(a.value) < tostring(b.value) end)
        return out
    end

    -- One registry read serves every requirement of a planning pass.
    local registry_entries
    local function registry_rows()
        if registry_entries then return registry_entries, nil end
        local rows, rows_err = self:find_entries({})
        if not rows then return nil, rows_err end
        registry_entries = rows
        return rows, nil
    end

    local function load_planned_resources(kind)
        for _, node in ipairs(graph or {}) do
            if not loaded[node.module] and (node.installed ~= true or node.direct == true) then
                for _, actual in ipairs(node.entry_kinds or {}) do
                    if kind == nil or kind_matches(kind, actual)
                        or (kind == "security.scope" and actual == "security.policy") then
                        local artifact, artifact_err = self:inspect_artifact(node.module, {
                            id = node.version_id, version = node.version,
                        })
                        if not artifact and kind then return nil, artifact_err end
                        if artifact then
                            local rk, pg, dp, rp = planned_entry_metadata(artifact.entries)
                            for id, entry_kind in pairs(rk) do planned_resources[id] = entry_kind end
                            for id, priv in pairs(rp) do planned_private[id] = priv end
                            for _, group in ipairs(pg) do planned_policy_groups[group] = true end
                            add_planned_dependency_params(node.module, dp)
                            loaded[node.module] = true
                        end
                        break
                    end
                end
            end
        end
        return true, nil
    end

    local function security_scope_candidates(entries)
        local kind = "security.scope"
        local out = {}
        local seen = {}

        local function add(value, actual_kind, label, description)
            value = trim(value)
            if value == "" or seen[value] then return end
            seen[value] = true
            table.insert(out, {
                value = value,
                kind = actual_kind or kind,
                label = trim(label) ~= "" and trim(label) or value,
                description = trim(description),
            })
        end

        for _, row in ipairs(entries) do
            local meta = type(row.meta) == "table" and row.meta or {}
            local data = type(row.data) == "table" and row.data or row
            if row.kind == "security.scope" then
                if not is_private_entry(row) then
                    add(row.id, row.kind, meta.title, meta.comment or meta.description)
                end
            elseif row.kind == "security.policy" then
                for _, group in ipairs(type(data.groups) == "table" and data.groups or {}) do
                    add(group, kind)
                end
            elseif row.kind == "registry.entry" and trim(meta.type) == "kickside.security.role" then
                add(data.role_id, kind, meta.title, meta.comment or meta.description)
            end
        end
        if not self.native_entries then
            for group in pairs(planned_policy_groups) do
                add(group, kind)
            end
        end

        table.sort(out, function(a, b) return tostring(a.value) < tostring(b.value) end)
        return effective_candidates(kind, out)
    end

    local function registry_values_for_kind(kind)
        local ok, load_err = load_planned_resources(kind)
        if not ok then return nil, load_err end
        local rows, rows_err = registry_rows()
        if not rows then return nil, rows_err end
        if kind == "security.scope" then
            return security_scope_candidates(self.native_entries or rows), nil
        end

        local out = {}
        local seen = {}
        for _, row in ipairs(rows) do
            local value = trim(row.id)
            if value ~= "" and kind_matches(kind, row.kind) and not seen[value] then
                seen[value] = true
                table.insert(out, { value = value, kind = row.kind or kind, private = is_private_entry(row) })
            end
        end
        return effective_candidates(kind, out), nil
    end

    local function candidate_set(candidates)
        local out = {}
        for _, candidate in ipairs(candidates or {}) do
            out[trim(candidate.value)] = candidate.kind
        end
        return out
    end

    local function add_suggestion(suggestions, seen, value, label, source, dependency_id, kind, description)
        value = parameter_value(value)
        if type(value) == "string" then value = trim(value) end
        local key = value_key(value)
        if value_is_empty(value) or seen[key] then return end
        seen[key] = true
        table.insert(suggestions, {
            value = value,
            label = label or value_label(value),
            source = source,
            dependency_id = dependency_id,
            kind = kind,
            description = trim(description),
        })
    end

    local function is_secret(req)
        local meta = req.meta or {}
        return req.secret == true or trim(meta.secret) == "true" or trim(meta.value_kind) == "secret"
    end

    local existing_by_short_name = {}
    for _, param in ipairs(existing) do
        local short = entry_name(param.name)
        if short and type(param.value) == "string" then
            local matches = existing_by_short_name[short] or {}
            matches[#matches + 1] = param
            existing_by_short_name[short] = matches
        end
    end

    local live_by_id, scope_by_id
    local function add_short_suggestions(suggestions, seen, req, full_id, kind, candidates)
        local matches = existing_by_short_name[trim(req.name)]
        if not matches or is_secret(req) or trim(req.meta and req.meta.value_type) ~= "" then return true end
        if not live_by_id then
            local rows, rows_err = registry_rows()
            if not rows then return nil, rows_err end
            live_by_id, scope_by_id = {}, {}
            for _, row in ipairs(rows) do live_by_id[row.id] = row end
            for _, scope in ipairs(security_scope_candidates(self.native_entries or rows)) do
                scope_by_id[scope.value] = scope.kind
            end
        end

        for _, match in ipairs(matches) do
            local value = trim(match.value)
            local source = live_by_id[match.name]
            if match.name ~= full_id and not seen[value_key(value)] and value ~= ""
                and (not source or (not is_secret(source) and trim(source.meta and source.meta.value_type) == "")) then
                local actual
                if kind then
                    actual = candidates[value]
                else
                    local live = live_by_id[value]
                    if entry_namespace(value) and planned_resources[value] == nil
                        and not live and not scope_by_id[value] then
                        load_planned_resources(nil)
                    end
                    actual = planned_resources[value]
                    if actual == nil then actual = (live and live.kind) or scope_by_id[value] end
                end
                if actual then
                    add_suggestion(suggestions, seen, value, value .. " from " .. match.dependency_id,
                        "existing_short", match.dependency_id, actual)
                end
            end
        end
        return true
    end

    local out = {}
    local values = {}
    local missing = {}
    local applicable = true

    for _, node in ipairs(graph or {}) do
        -- An installed module reached through another package is existing
        -- application state, not a configuration target of this operation.
        -- Its dependency entry already owns the concrete parameter binding;
        -- evaluating the Hub artifact's requirements here would replace that
        -- binding with a new guess and can block an unrelated install. A
        -- direct install/update remains configurable and is planned normally.
        -- Explicit sibling roots also own their own configuration in a batch.
        if node.direct == true or (node.installed ~= true
            and not (self.batch_components and self.batch_components[node.module])) then
            for _, req in ipairs(node.requirements or {}) do
            local name = trim(req.name)
            if name ~= "" then
                local full_id = requirement_id(node, req)
                local value, source = find_supplied(full_id, name, node.direct)
                local suggestions = {}
                local suggestion_seen = {}
                local expected_kind = requirement_value_kind(req)
                local expected_type = trim(req and req.meta and req.meta.value_type)
                if expected_type ~= "" and not LITERAL_TYPES[expected_type] then
                    return nil, err("BAD_REQUEST", "unsupported requirement value_type: " .. expected_type)
                end
                local registry_candidates = {}
                local public_candidates = {}
                local registry_candidate_set = {}
                if expected_kind then
                    local candidates, candidates_err = registry_values_for_kind(expected_kind)
                    if not candidates then return nil, candidates_err end
                    registry_candidates = candidates
                    registry_candidate_set = candidate_set(candidates)
                    for _, candidate in ipairs(candidates) do
                        if (candidate :: any).private ~= true then
                            table.insert(public_candidates, candidate)
                        end
                    end
                end

                -- Resource kinds resolve registry references; explicit literal
                -- types validate the value itself without changing its shape.
                local function compatible_value(v)
                    if value_is_empty(v) then return false end
                    if expected_type ~= "" then return literal_type_matches(expected_type, v) end
                    if not expected_kind then return true end
                    if type(v) == "table" then return false end
                    v = trim(v)
                    return registry_candidate_set[v] ~= nil
                end

                local exact_existing = unique_existing_values(full_id)
                for _, match in ipairs(exact_existing) do
                    if compatible_value(match.value) then
                        add_suggestion(
                            suggestions,
                            suggestion_seen,
                            match.value,
                            value_label(match.value) .. " from " .. tostring(match.dependency_id),
                            "existing",
                            match.dependency_id,
                            expected_kind
                        )
                    end
                end

                -- Bare names are application profile keys. Reuse them across
                -- managed deployment roots only when every declaration agrees.
                -- existing_parameter_values() already excludes package-owned
                -- transitive edges, so this cannot import package-private state.
                local bare_existing = unique_existing_values(name)
                for _, match in ipairs(bare_existing) do
                    if compatible_value(match.value) then
                        add_suggestion(
                            suggestions,
                            suggestion_seen,
                            match.value,
                            value_label(match.value) .. " from " .. tostring(match.dependency_id),
                            "existing_bare",
                            match.dependency_id,
                            expected_kind
                        )
                    end
                end

                local parent_bindings = node.depth > 0 and unique_parent_bindings(node.module, full_id, name) or {}
                for _, match in ipairs(parent_bindings) do
                    if compatible_value(match.value) then
                        add_suggestion(
                            suggestions,
                            suggestion_seen,
                            match.value,
                            value_label(match.value) .. " from " .. tostring(match.dependency_id),
                            "package_dependency",
                            match.dependency_id,
                            expected_kind
                        )
                    end
                end

                local default_value = parameter_value(req.default)
                if (expected_type == "object" or expected_type == "array") and type(default_value) == "string" and not value_is_empty(default_value) then
                    local decoded, decode_err = json.decode(default_value)
                    if decode_err then
                        return nil, err("BAD_REQUEST", "invalid literal default for " .. full_id .. ": " .. tostring(decode_err))
                    end
                    default_value = decoded
                end
                if type(default_value) == "string" then default_value = trim(default_value) end
                local default_compatible = compatible_value(default_value)
                local invalid_value = false
                local invalid_reason = nil
                if value ~= nil and not value_is_empty(value) and not compatible_value(value) then
                    invalid_value = true
                    invalid_reason = expected_type ~= ""
                        and "value must be an " .. expected_type
                        or "value must reference an existing " .. tostring(expected_kind)
                    source = tostring(source or "provided") .. "_invalid"
                end
                if not value_is_empty(default_value) and default_compatible then
                    add_suggestion(
                        suggestions,
                        suggestion_seen,
                        default_value,
                        "package default: " .. value_label(default_value),
                        "default",
                        nil,
                        expected_kind
                    )
                end

                local suggested, suggestion_err = add_short_suggestions(
                    suggestions, suggestion_seen, req, full_id, expected_kind, registry_candidate_set)
                if not suggested then return nil, suggestion_err end

                for _, candidate in ipairs(public_candidates) do
                    local registry_candidate = candidate :: any
                    add_suggestion(
                        suggestions,
                        suggestion_seen,
                        registry_candidate.value,
                        registry_candidate.label or registry_candidate.value,
                        registry_candidate.source or "registry",
                        nil,
                        registry_candidate.kind,
                        registry_candidate.description
                    )
                end

                if value == nil then
                    local compatible_existing = {}
                    for _, match in ipairs(exact_existing) do
                        if compatible_value(match.value) then table.insert(compatible_existing, match) end
                    end
                    if #compatible_existing == 1 then
                        value = compatible_existing[1].value
                        source = "existing"
                    elseif #compatible_existing > 1 then
                        source = "conflict"
                    end
                end
                if value == nil and source ~= "conflict" and node.depth > 0 then
                    local compatible_parent = {}
                    for _, match in ipairs(parent_bindings) do
                        if compatible_value(match.value) then table.insert(compatible_parent, match) end
                    end
                    if #compatible_parent == 1 then
                        value = compatible_parent[1].value
                        source = "package_dependency"
                    elseif #compatible_parent > 1 then
                        source = "conflict"
                    end
                end
                -- The module's own declared default outranks bare-name reuse:
                -- a same-named parameter on another root is a different
                -- requirement that happens to share a name, not agreement.
                if value == nil and source ~= "conflict" and not value_is_empty(default_value) and default_compatible then
                    value = default_value
                    source = "default"
                end
                if value == nil and source ~= "conflict" and #public_candidates == 1 then
                    value = public_candidates[1].value
                    source = "registry"
                end
                if value == nil and source ~= "conflict" then
                    local compatible_existing = {}
                    for _, match in ipairs(bare_existing) do
                        if compatible_value(match.value) then table.insert(compatible_existing, match) end
                    end
                    if #compatible_existing == 1 then
                        value = compatible_existing[1].value
                        source = "existing_bare"
                    elseif #compatible_existing > 1 then
                        source = "conflict"
                    end
                end
                if value == nil then value = "" end
                values[full_id] = value

                local row = {
                    name = name,
                    short_name = name,
                    parameter_name = full_id,
                    full_id = full_id,
                    module = node.module,
                    namespace = node.namespace,
                    version = node.version,
                    depth = node.depth,
                    dependency_path = node.path,
                    description = req.description,
                    default = req.default,
                    targets = req.targets or {},
                    expected_kind = expected_kind,
                    expected_type = expected_type ~= "" and expected_type or nil,
                    required = requirement_required(req),
                    value = value,
                    value_source = source or "empty",
                    invalid = invalid_value,
                    invalid_reason = invalid_reason,
                    suggestions = suggestions,
                    transitive = node.depth > 0,
                }
                row.missing = row.required and (value_is_empty(value) or row.invalid == true)
                if row.missing or row.invalid then applicable = false end
                table.insert(out, row)
            end
            end
        end
    end

    table.sort(out, function(a, b)
        if a.depth ~= b.depth then return a.depth < b.depth end
        if a.module ~= b.module then return tostring(a.module) < tostring(b.module) end
        return tostring(a.name) < tostring(b.name)
    end)

    local parameters: {Parameter} = {}
    local install_parameters: {Parameter} = {}
    local order_lookup: {[string]: {Parameter}} = {}
    local function remember_order(name: string, parameter: Parameter)
        order_lookup[name] = order_lookup[name] or {}
        table.insert(order_lookup[name], parameter)
    end
    for _, row in ipairs(out) do
        if row.missing then table.insert(missing, row.parameter_name) end
        if row.transitive ~= true and requirement_has_binding(row) and row.invalid ~= true then
            local parameter = { name = row.parameter_name, value = row.value }
            table.insert(parameters, parameter)
            if row.value_source ~= "default" then
                table.insert(install_parameters, parameter)
                remember_order(parameter.name, parameter)
                if row.value_source == "provided_bare" then remember_order(row.name, parameter) end
            end
        end
    end

    -- Preserve authored order while retaining the final resolved values. Rows
    -- above stay sorted for presentation; newly inferred bindings append in
    -- that deterministic order after the caller's recorded/provided bindings.
    local ordered: {Parameter} = {}
    local included: {[string]: boolean} = {}
    local function append(parameter: Parameter)
        if not included[parameter.name] then
            ordered[#ordered + 1] = parameter
            included[parameter.name] = true
        end
    end
    for _, supplied in ipairs(supplied_parameters) do
        for _, parameter in ipairs(order_lookup[trim(supplied.name)] or {}) do append(parameter) end
    end
    for _, parameter in ipairs(install_parameters) do append(parameter) end
    install_parameters = ordered

    return {
        requirements = out,
        applicable = applicable,
        values = values,
        parameters = parameters,
        install_parameters = install_parameters,
        missing = missing,
        count = #out,
    }, nil
end

-- The migration policy an install runs under when the caller names none.
-- Installing a module version without its schema is never a valid state: a
-- Every install defaults to running pending migrations ("up") so installed code
-- never outruns its schema; pass migration_policy="none" to opt out explicitly.
function M.validate_migration_policy(args)
    if type(args) ~= "table" then return "up", nil end
    local raw = args.migration_policy
    if raw ~= nil then
        if raw ~= "up" and raw ~= "none" then
            return nil, err("BAD_REQUEST", "migration_policy must be up or none")
        end
        return raw, nil
    end
    if args.run_migrations == false then
        return nil, err("BAD_REQUEST", "run_migrations is not supported; use migration_policy='none' to skip migrations")
    end
    return "up", nil
end

function M.migration_policy_for(args)
    local policy = M.validate_migration_policy(args)
    return policy or "up"
end

-- Runtime links a requirement through its own module's dependency entry.
-- Inferred values for a new child therefore need a managed root of their own;
-- putting them on the requested parent's entry cannot configure that child.
-- Existing modules are never reconfigured here. Defaults need no host binding.
function Planner:plan_binding_dependencies(requirements, root_entry)
    local by_module = {}
    for _, row in ipairs(requirements or {}) do
        if row.transitive == true and requirement_has_binding(row) and row.invalid ~= true
            and row.value_source ~= "default" and row.value_source ~= "package_dependency" then
            local parameters = by_module[row.module] or {}
            by_module[row.module] = parameters
            table.insert(parameters, { name = row.parameter_name, value = row.value })
        end
    end
    local modules = {}
    for component in pairs(by_module) do table.insert(modules, component) end
    table.sort(modules)

    local bindings = {}
    local destinations = { [root_entry.id] = root_entry.data.component }
    for _, component in ipairs(modules) do
        -- The package edges continue to own version constraints. This root
        -- stores host configuration without pinning future parent updates.
        local args = { component = component, version = M.DEFAULT_VERSION, parameters = by_module[component] }
        local destination, dest_err = self:resolve_dependency_destination_args(args)
        if not destination then return nil, dest_err end
        local id, id_err = M.resolve_dependency_id(destination)
        if not id then return nil, id_err end
        if destinations[id] then
            args.name = M.sanitize_dependency_name(component:gsub("/", "_"))
            destination, dest_err = self:resolve_dependency_destination_args(args)
            if not destination then return nil, dest_err end
            id, id_err = M.resolve_dependency_id(destination)
            if not id then return nil, id_err end
            if destinations[id] then
                return nil, err("CONFLICT", "dependency binding destination collision: " .. id)
            end
        end
        destinations[id] = component
        table.insert(bindings, destination)
    end
    return bindings, nil
end

function Planner:preview_dependencies(dependencies, validate_uses)
    self.native_preview_refusal = nil
    local snapshot, snapshot_err = self.upgrade_snapshot, nil
    if not snapshot then snapshot, snapshot_err = self.registry.snapshot() end
    if snapshot_err then return nil, snapshot_err end
    local state, state_err = snapshot:state()
    if state_err then return nil, state_err end
    local present, desired = {}, {}
    for _, row in ipairs(state.entries) do present[row.id], desired[row.id] = true, row end
    local changes = snapshot:changes()
    for _, dependency in ipairs(dependencies) do
        local _, stage_err
        if present[dependency.id] then _, stage_err = changes:update(dependency)
        else _, stage_err = changes:create(dependency) end
        if stage_err then return nil, stage_err end
    end
    local plan, plan_err = changes:plan()
    if plan_err then
        self.native_preview_refusal = native_preview.refusal(plan_err, snapshot)
        return nil, plan_err
    end
    self.native_modules = {}
    self.native_changed_modules = {}
    self.native_resources = {}
    self.native_private = {}
    for _, change in ipairs(plan.changes) do
        local owner = change.entry.registry and trim(change.entry.registry.owner)
        if owner and owner ~= "" then
            self.native_modules[owner] = true
            self.native_changed_modules[owner] = true
        end
        if change.op == "delete" then
            desired[change.entry.id] = nil
            self.native_resources[change.entry.id] = false
            self.native_private[change.entry.id] = nil
        else
            desired[change.entry.id] = change.entry
            self.native_resources[change.entry.id] = change.entry.kind
            self.native_private[change.entry.id] = is_private_entry(change.entry)
        end
    end
    -- Also mark unchanged installed modules that have concrete owned entries in
    -- the projected snapshot so transitive resolution reads them locally instead
    -- of hitting the remote Hub API for dozens of untouched dependencies.
    local installed_versions = {}
    if type(state.resolution) == "table" and type(state.resolution.modules) == "table" then
        for _, mod in ipairs(state.resolution.modules) do
            local name = trim(mod and mod.name)
            if name ~= "" then installed_versions[name] = trim(mod.version) end
        end
    end
    local owned_in_desired = {}
    for _, row in pairs(desired) do
        local owner = type(row.registry) == "table" and trim(row.registry.owner) or ""
        if owner ~= "" then owned_in_desired[owner] = true end
    end
    if type(plan.resolution) == "table" and type(plan.resolution.modules) == "table" then
        for _, mod in ipairs(plan.resolution.modules) do
            local name = trim(mod and mod.name)
            local version = trim(mod and mod.version)
            if name ~= "" and version ~= "" and installed_versions[name] == version and owned_in_desired[name] then
                self.native_modules[name] = true
            end
        end
    end
    self.native_state = state
    self.native_plan_raw = plan
    self.native_desired = desired
    self.native_validated_uses = false
    if validate_uses then
        local uses_err = consumer_uses.check(state, plan, desired)
        if uses_err then return nil, uses_err end
        self.native_validated_uses = true
    end
    local entries = {}
    for _, row in pairs(desired) do entries[#entries + 1] = row end
    -- Check registry imports against the complete native result, including
    -- resident consumers of removed libraries. Native module aliases ("json"
    -- or ":registry") have no registry namespace and remain runtime-owned.
    local issues = {}
    for _, entry in ipairs(entries) do
        if entry.kind == "function.lua" or entry.kind == "library.lua" or entry.kind == "process.lua" then
            for alias, reference in pairs((entry.data or {}).imports or {}) do
                if type(reference) == "string" and entry_namespace(reference) then
                    if not desired[reference] then
                        issues[#issues + 1] = {entry_id = entry.id, field = "imports." .. tostring(alias),
                            reference = reference, module = entry.registry and entry.registry.owner}
                    end
                end
            end
        end
    end
    if #issues > 0 then
        table.sort(issues, function(a, b)
            if a.entry_id == b.entry_id then return a.field < b.field end
            return a.entry_id < b.entry_id
        end)
        local named = {}
        for _, issue in ipairs(issues) do
            local owner = issue.module and (tostring(issue.module) .. " ") or ""
            named[#named + 1] = owner .. issue.entry_id .. " imports " .. issue.reference
        end
        return nil, err("CONFLICT", "Planned Lua imports do not resolve (" .. table.concat(named, "; ")
            .. "); update their consumers in the same batch", {
            issue_count = #issues, issues = M.position_keyed(issues),
        })
    end
    self.native_entries = entries
    local projected = {entries = entries, resolution = plan.resolution}
    self.native_ownership = self.ownership.new({snapshot = function()
        return {state = function() return projected, nil end}, nil
    end})
    return plan, nil
end

function Planner:validate_projected_uses()
    if self.native_validated_uses then return nil end
    if not self.native_state or not self.native_plan_raw or not self.native_desired then
        return nil
    end
    local uses_err = consumer_uses.check(self.native_state, self.native_plan_raw, self.native_desired)
    if uses_err then return uses_err end
    self.native_validated_uses = true
    return nil
end

local function deep_equal(a: any, b: any): boolean
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        if not deep_equal(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

local function same_parameter_lists(left, right)
    local a = type(left) == "table" and left or {}
    local b = type(right) == "table" and right or {}
    if #a ~= #b then return false end
    local by_name = {}
    for _, row in ipairs(a) do
        if type(row) ~= "table" or type(row.name) ~= "string" then return false end
        by_name[row.name] = row.value
    end
    local seen = {}
    for _, row in ipairs(b) do
        if type(row) ~= "table" or type(row.name) ~= "string" or seen[row.name] then return false end
        seen[row.name] = true
        if not deep_equal(by_name[row.name], row.value) then return false end
    end
    return true
end

local function same_dependency_entries(left, right)
    if type(left) ~= "table" or type(right) ~= "table" or #left ~= #right then
        return false
    end
    local by_id = {}
    for _, entry in ipairs(left) do
        if type(entry) ~= "table" or type(entry.id) ~= "string" then return false end
        by_id[entry.id] = entry
    end
    for _, entry in ipairs(right) do
        if type(entry) ~= "table" or type(entry.id) ~= "string" then return false end
        local prev = by_id[entry.id]
        if not prev then return false end
        if prev.kind ~= entry.kind then return false end
        local pd = type(prev.data) == "table" and prev.data or {}
        local ed = type(entry.data) == "table" and entry.data or {}
        if trim(pd.component) ~= trim(ed.component) or trim(pd.version) ~= trim(ed.version) then
            return false
        end
        if not same_parameter_lists(pd.parameters, ed.parameters) then
            return false
        end
        if not deep_equal(prev.meta or {}, entry.meta or {}) then
            return false
        end
    end
    return true
end

function Planner:preview_install(entry, requirement_plan)
    if self.batch_entries then return self.batch_native, nil end
    local root_args = shallow_copy(entry.data)
    root_args.id, root_args.meta = entry.id, entry.meta
    root_args.parameters = requirement_plan.install_parameters
    local root, root_err = M.build_dependency_entry(root_args)
    if not root then return nil, root_err end
    local dependencies = {root}
    local bindings, bindings_err = self:plan_binding_dependencies(requirement_plan.requirements, root)
    if not bindings then return nil, bindings_err end
    for _, binding in ipairs(bindings) do
        local child, child_err = M.build_dependency_entry(binding)
        if not child then return nil, child_err end
        dependencies[#dependencies + 1] = child
    end
    return self:preview_dependencies(dependencies, true)
end

function M.same_binding_parameters(a, b)
    a, b = a or {}, b or {}
    if #a ~= #b then return false end
    local values = {}
    for _, parameter in ipairs(a) do values[parameter.name] = parameter.value end
    for _, parameter in ipairs(b) do
        if not M.parameter_values_equal(values[parameter.name], parameter.value) then return false end
    end
    return true
end

-- Resolve child ownership once for the native preview and governance apply.
-- Explicit entries win. Shared inferred entries must agree and are staged once.
local function plan_batch_inputs(instance, inputs, args)
    local plans, payload, entries, ids, inferred, applicable = {}, {}, {}, {}, {}, true
    instance.batch_components = {}
    for _, input in ipairs(inputs) do
        instance.batch_components[trim(input.component)] = true
    end
    for _, input in ipairs(inputs) do
        local plan, plan_err = instance:plan_install(input)
        if not plan then return nil, plan_err end
        plans[#plans + 1], payload[#payload + 1] = plan, plan.install_payload
        local entry, entry_err = M.build_dependency_entry(plan.install_payload)
        if not entry then return nil, entry_err end
        entries[#entries + 1], ids[entry.id] = entry, true
        if not plan.applicable then applicable = false end
    end
    for _, plan in ipairs(plans) do
        local selected = {}
        for _, binding in ipairs(plan.binding_dependencies) do
            local entry, entry_err = M.build_dependency_entry(binding)
            if not entry then return nil, entry_err end
            local component = entry.data.component
            local previous = inferred[component]
            if previous then
                if not M.same_binding_parameters(previous.data.parameters, entry.data.parameters) then
                    return nil, err("CONFLICT", "inferred dependency bindings disagree for " .. component)
                end
            else
                if ids[entry.id] then return nil, err("CONFLICT", "duplicate dependency id: " .. entry.id) end
                entries[#entries + 1], ids[entry.id], inferred[component] = entry, true, entry
                selected[#selected + 1] = binding
            end
        end
        plan.binding_dependencies = selected
    end
    return {plans = plans, applicable = applicable,
        install_payload = {dependencies = payload,
            migration_policy = M.migration_policy_for(args)}}, nil, entries
end

local function native_requirement_diagnostics(native_err)
    local details = errors.is(native_err, errors.INVALID) and native_err:details() or nil
    if type(details) ~= "table" or type(details.count) ~= "number" or details.count < 1
        or type(details.errors) ~= "table" or #details.errors == 0 or type(details.requirements) ~= "table"
        or #details.requirements == 0 then
        return nil
    end
    for _, diagnostic in ipairs(details.requirements) do
        local declaration = type(diagnostic) == "table" and diagnostic.declaration
        if type(declaration) ~= "table" or declaration.kind ~= "ns.requirement"
            or declaration.id ~= diagnostic.requirement then
            return nil
        end
    end
    return details.requirements
end

local function selected_module(resolution, component)
    for _, row in ipairs(resolution and resolution.modules or {}) do
        if row.name == component then return row end
    end
end

-- Follow package edges from the final native preview for each migration-enabled root.
function Planner:batch_migration_selection(plans)
    local versions, versions_err = self.native_ownership:module_versions()
    if not versions then return nil, err("INTERNAL", tostring(versions_err)) end

    local selected: {{ module: string, version: string }} = {}
    local seen: {[string]: boolean} = {}
    local function add(component)
        local version = versions[component]
        if version and version ~= "" and not seen[component] then
            seen[component] = true
            table.insert(selected, { module = component, version = version })
        end
    end
    for _, plan in ipairs(plans) do
        if plan.migration_policy == "up" then
            add(plan.dependency.component)
            for _, binding in ipairs(plan.binding_dependencies) do add(binding.component) end
        end
    end

    local index = 1
    while index <= #selected do
        local children, children_err = self:installed_child_components(selected[index].module, self.native_ownership)
        if not children then return nil, err("INTERNAL", tostring(children_err)) end
        for _, child in ipairs(children) do add(child.ref) end
        index = index + 1
    end
    return selected, nil
end

local function owned_declarations(entries, component)
    local by_id = {}
    for _, row in ipairs(entries) do
        if row.kind == "ns.dependency" and row.registry and row.registry.root and row.registry.owner == component then
            by_id[row.id] = row.data
        end
    end
    return by_id
end

local function requirement_aliases(entries)
    local by_module = {}
    for _, row in ipairs(entries) do
        if row.kind == "ns.requirement" and row.registry then
            local owner, name = row.registry.owner, row.id:match(":(.+)$")
            if owner ~= "" and name then
                local by_name = by_module[owner] or {}
                local ids = by_name[name] or {}
                table.insert(ids, row.id)
                by_name[name], by_module[owner] = ids, by_name
            end
        end
    end
    for _, by_name in pairs(by_module) do
        for _, ids in pairs(by_name) do table.sort(ids) end
    end
    return by_module
end

local function parameter_addresses(parameters, aliases)
    local rows, by_name = {}, {}
    for _, parameter in ipairs(parameters or {}) do
        for _, id in ipairs(aliases[parameter.name] or {parameter.name}) do
            if by_name[id] == nil then
                local row = {name = id, value = parameter.value}
                rows[#rows + 1], by_name[id] = row, row
            end
        end
    end
    return rows, by_name
end

local function parameter_drift(active, previous, aliases)
    local _, baseline = parameter_addresses(previous, aliases)
    local active_rows = parameter_addresses(active, aliases)
    local drift = {}
    for _, row in ipairs(active_rows) do
        local shipped = baseline[row.name]
        if not shipped or not M.parameter_values_equal(shipped.value, row.value) then
            drift[#drift + 1] = row
        end
    end
    return drift
end

local function upgrade_parameter_rows(explicit, reviewed, drift, shipped, aliases)
    local rows, provided = parameter_addresses(explicit, aliases)
    local _, reviewed_by_name = parameter_addresses(reviewed, {})
    for _, parameters in ipairs({drift, shipped or {}}) do
        local resolved = parameter_addresses(parameters, aliases)
        for _, row in ipairs(resolved) do
            if not provided[row.name] and not reviewed_by_name[row.name] then
                rows[#rows + 1], provided[row.name] = row, row
            end
        end
    end
    return rows
end

-- A root application replaces its packaged declarations. Compare the
-- installed package's declarations with live roots to carry host edits
-- forward, and let the native planner materialize the successor.
function Planner:prepare_deployment_upgrade(inputs, entries, batch_args)
    local installed, installed_err = self:ownership_index():capture()
    if not installed then return nil, err("INTERNAL", tostring(installed_err)) end
    local resolution = installed.resolution
    local root = resolution and resolution.lock and resolution.lock.root_module
    if not root or root == "" then return true end
    local app_index
    for index, entry in ipairs(entries) do
        if entry.data.component == root then app_index = index; break end
    end
    if not app_index then return true end
    local snapshot, snapshot_err = self.registry.snapshot()
    if not snapshot then return nil, snapshot_err end
    local state, state_err = snapshot:state()
    if not state then return nil, state_err end
    local current = selected_module(state.resolution, root)
    if not current or current.source == "replacement-tree-v1" then return true end
    local target = entries[app_index]
    if not starts_with(target.data.version, "@") and constraint_allows(current.version, target.data.version) then return true end

    local live = owned_declarations(state.entries, root)
    local older = {}
    if next(live) then
        -- The snapshot identifies the installed artifact. Read its declarations
        -- directly: a native preview of that release can reintroduce deleted
        -- roots and try to validate them against the current graph.
        local artifact, artifact_err = self:inspect_artifact(root, current)
        if not artifact or type(artifact.entries) ~= "table" then
            return nil, err(hub_lookup_code(artifact_err), "cannot read installed application declarations for "
                .. root .. "@" .. current.version .. ": " .. err_message(artifact_err, "artifact entries unavailable"))
        end
        local digest = trim(current.digest):lower():gsub("^sha256:", "")
        if digest ~= "" and digest ~= trim(artifact.digest):lower():gsub("^sha256:", "") then
            return nil, err("CONFLICT", "installed application artifact digest changed for " .. root .. "@" .. current.version)
        end
        for _, declaration in ipairs(artifact.entries) do
            if declaration.kind == "ns.dependency" and live[declaration.id] then
                older[declaration.id] = declaration.data
            end
        end
    end

    self.upgrade_snapshot = snapshot
    local upgrade = {}
    for _, entry in ipairs(entries) do
        if not live[entry.id] then upgrade[#upgrade + 1] = entry end
    end
    local previewed_upgrade = upgrade
    local new_plan, new_err = self:preview_dependencies(upgrade)
    local diagnostics = not new_plan and native_requirement_diagnostics(new_err)
    if diagnostics then
        -- Resolve a draft from the requested versions and normalize reviewed
        -- inputs before linking the new release for the comparison.
        self.batch_entries = upgrade
        self.batch_diagnostics, self.batch_diagnostic_error = diagnostics, new_err
        local draft, draft_err, configured = plan_batch_inputs(self, inputs, batch_args)
        self.batch_entries, self.batch_diagnostics, self.batch_diagnostic_error = nil, nil, nil
        if not draft or not draft.applicable then return nil, draft_err, draft end
        local linked = {}
        for _, dependency in ipairs(configured) do
            if not live[dependency.id] then linked[#linked + 1] = dependency end
            if dependency.id == target.id then entries[app_index] = dependency end
        end
        previewed_upgrade = linked
        new_plan, new_err = self:preview_dependencies(linked)
    end
    if not new_plan then return nil, new_err end
    local selected = selected_module(new_plan.resolution, root)
    if not selected or selected.version == current.version then return true, nil, nil, new_plan, previewed_upgrade end

    local newer = owned_declarations(self.native_entries, root)
    local aliases = requirement_aliases(state.entries)
    local new_aliases = requirement_aliases(self.native_entries)
    local root_input = inputs[app_index]
    local reviewed_by_owner, owners = {}, {}
    if root_input.requirement_bindings then
        for _, declaration in ipairs(self.native_entries) do
            if declaration.kind == "ns.requirement" and declaration.registry then
                owners[declaration.id] = declaration.registry.owner
            end
        end
        for _, binding in ipairs(root_input.requirement_bindings) do
            local owner = type(binding) == "table" and owners[binding.name]
            if owner then
                reviewed_by_owner[owner] = reviewed_by_owner[owner] or {}
                table.insert(reviewed_by_owner[owner], binding)
            end
        end
    end
    local forwarded = {}
    local explicitly_requested = {}
    for index, entry in ipairs(entries) do explicitly_requested[entry.id] = index end
    local ids = {}
    for id in pairs(live) do table.insert(ids, id) end
    table.sort(ids)
    self.upgrade_parameters = {}
    for _, id in ipairs(ids) do
        local active, old, released = live[id], older[id], newer[id]
        if old and old.component == active.component then
            local drift = parameter_drift(active.parameters, old.parameters, aliases[active.component] or {})
            local changed_version = trim(active.version) ~= trim(old.version)
            local index = explicitly_requested[id]
            if released and released.component == active.component then
                local args = index and inputs[index] or {
                    id = id, component = active.component, migration_policy = root_input.migration_policy,
                    requirement_bindings = reviewed_by_owner[active.component],
                }
                if not index and args.requirement_bindings then forwarded[active.component] = true end
                local supplied, supplied_err = M.normalize_parameters(index and batch_args.dependencies[index].parameters)
                if not supplied then return nil, supplied_err end
                local parameters = upgrade_parameter_rows(supplied, args.requirement_bindings, drift,
                    released.parameters, new_aliases[active.component] or {})
                self.upgrade_parameters[id] = parameters
                if index or changed_version or #drift > 0 or args.requirement_bindings then
                    args.version = index and args.version or (changed_version and active.version or released.version)
                    args.parameters = parameters
                    local revised, revision_err = M.build_dependency_entry(args)
                    if not revised then return nil, revision_err end
                    index = index or (#entries + 1)
                    entries[index], inputs[index] = revised, args
                end
            elseif changed_version or #drift > 0 then
                return nil, err("CONFLICT", "The application release removes or replaces configured dependency " .. id,
                    {dependency_id = id, component = active.component})
            end
        end
    end
    if next(forwarded) then
        local root_bindings = {}
        for _, binding in ipairs(root_input.requirement_bindings) do
            if type(binding) ~= "table" or not forwarded[owners[binding.name]] then
                table.insert(root_bindings, binding)
            end
        end
        root_input.requirement_bindings = root_bindings
    end
    self.upgrade_selection = {module = root, version = selected.version, digest = selected.digest}
    return true, nil, nil, new_plan, previewed_upgrade
end

function Planner:plan_batch(args)
    if not is_array(args.dependencies) or #args.dependencies == 0 then
        return nil, err("BAD_REQUEST", "dependencies must be a non-empty array")
    end
    local _, batch_policy_err = M.validate_migration_policy(args)
    if batch_policy_err then return nil, batch_policy_err end
    local inputs, entries, ids, components = {}, {}, {}, {}
    for index, item in ipairs(args.dependencies) do
        if type(item) ~= "table" then return nil, err("BAD_REQUEST", "dependencies must contain objects") end
        local input = shallow_copy(item)
        if input.migration_policy == nil then input.migration_policy = args.migration_policy end
        local _, item_policy_err = M.validate_migration_policy(input)
        if item_policy_err then return nil, item_policy_err end
        local destination, destination_err = self:resolve_dependency_destination_args(input)
        if not destination then return nil, destination_err end
        local entry, entry_err = M.build_dependency_entry(destination)
        if not entry then return nil, entry_err end
        local component = entry.data.component
        if components[component] then
            return nil, err("CONFLICT", "dependencies[" .. index .. "] duplicates component " .. component, {
                item = index, component = component, first_item = components[component],
            })
        end
        if ids[entry.id] then
            return nil, err("CONFLICT", "dependencies[" .. index .. "] duplicates dependency id " .. entry.id, {
                item = index, id = entry.id, first_item = ids[entry.id],
            })
        end
        ids[entry.id], components[component] = index, index
        entries[#entries + 1], inputs[#inputs + 1] = entry, destination
    end
    local ready, prepare_err, draft, upgrade_plan, upgrade_entries = self:prepare_deployment_upgrade(inputs, entries, args)
    if not ready then return draft, prepare_err end
    self.batch_entries, self.batch_native = entries, nil
    local native, native_err, previewed_entries
    if upgrade_plan and same_dependency_entries(upgrade_entries, entries) then
        native, previewed_entries = upgrade_plan, upgrade_entries
    else
        previewed_entries = entries
        native, native_err = self:preview_dependencies(entries)
    end
    if not native then
        local diagnostics = native_requirement_diagnostics(native_err)
        if not diagnostics then
            self.batch_entries = nil
            return nil, native_err
        end
        -- A raw batch has not yet incorporated reviewed/inferred bindings.
        -- Reuse normal requirement planning without fabricating a native plan;
        -- unresolved inputs return a blocked batch. Complete inputs still need
        -- the combined native preview before any applicable result is returned.
        self.batch_diagnostics, self.batch_diagnostic_error = diagnostics, native_err
        local draft, draft_err, configured = plan_batch_inputs(self, inputs, args)
        self.batch_diagnostics, self.batch_diagnostic_error = nil, nil
        if not draft or not draft.applicable then
            self.batch_entries, self.batch_native = nil, nil
            return draft, draft_err
        end
        previewed_entries = configured
        native, native_err = self:preview_dependencies(configured)
        if not native then self.batch_entries = nil; return nil, native_err end
    end
    self.batch_native = native
    local result, plan_err, configured = plan_batch_inputs(self, inputs, args)
    if not result or not result.applicable then
        self.batch_entries, self.batch_native = nil, nil
        return result, plan_err
    end
    if same_dependency_entries(previewed_entries, configured) then
        local uses_err = self:validate_projected_uses()
        self.batch_entries, self.batch_native = nil, nil
        if uses_err then return nil, uses_err end
    else
        native, native_err = self:preview_dependencies(configured, true)
        self.batch_entries, self.batch_native = nil, nil
        if not native then return nil, native_err end
    end
    if self.upgrade_selection then
        local expected = self.upgrade_selection
        local selected = selected_module(native.resolution, expected.module)
        if not selected or selected.version ~= expected.version or selected.digest ~= expected.digest then
            return nil, err("CONFLICT", "Retained dependency configuration changes the application package selection. Plan an exact application version.")
        end
    end
    local planned_resolution, res_err = plan_guard.from_resolution(native.resolution)
    if not planned_resolution then return nil, res_err end
    result.native_plan = {digest = native.digest, resolution = native.resolution}
    result.install_payload.planned_resolution = planned_resolution
    local selection, selection_err = self:batch_migration_selection(result.plans)
    if not selection then return nil, selection_err end
    result.migration_selection = selection
    return result, nil
end

local function merge_native_requirements(graph, diagnostics, partial)
    for _, diagnostic in ipairs(diagnostics or {}) do
        if type(diagnostic) ~= "table" then return false end
        local owner, requirement, owner_length = nil, nil, 0
        for _, node in ipairs(graph) do
            for _, existing in ipairs(node.requirements or {}) do
                if requirement_id(node, existing) == diagnostic.requirement then
                    owner, requirement = node, existing
                    break
                end
            end
            if owner then break end
        end
        local declaration = diagnostic.declaration
        if declaration ~= nil then
            if type(declaration) ~= "table" or declaration.kind ~= "ns.requirement"
                or declaration.id ~= diagnostic.requirement then
                return false
            end
            requirement = requirements_from_entries({declaration})[1]
        end
        if not requirement then return false end
        if not owner then
            local namespace = requirement.namespace or ""
            for _, node in ipairs(graph) do
                local prefix = node.namespace
                if (namespace == prefix or namespace:sub(1, #prefix + 1) == prefix .. ".")
                    and #prefix > owner_length then
                    owner, owner_length = node, #prefix
                end
            end
        end
        if not owner and not partial then return false end
        if owner then
            local merged, replaced = {}, false
            for _, existing in ipairs(owner.requirements or {}) do
                if requirement_id(owner, existing) == diagnostic.requirement then
                    merged[#merged + 1], replaced = requirement, true
                else
                    merged[#merged + 1] = existing
                end
            end
            if not replaced then merged[#merged + 1] = requirement end
            owner.requirements = merged
        end
    end
    return true
end

-- The HTTP plan stays rooted at the requested app. The installer also needs
-- the reviewed child plans to commit retained declarations atomically.
function Planner:plan_single_deployment(args)
    local batch, batch_err = self:plan_batch({
        dependencies = {args}, migration_policy = args.migration_policy,
    })
    if not batch then return nil, batch_err end
    local plans = batch.plans :: {any}
    local plan = shallow_copy(plans[1])
    plan.native_plan = batch.native_plan
    plan.applicable = batch.applicable
    plan.install_payload = shallow_copy(plan.install_payload)
    plan.install_payload.requirement_bindings = args.requirement_bindings or {}
    plan.install_payload.planned_resolution = batch.install_payload.planned_resolution
    plan.retained_dependencies = {}
    plan.requirements = shallow_copy(plan.requirements)
    plan.parameter_values = shallow_copy(plan.parameter_values)
    local by_name = {}
    for i, row in ipairs(plan.requirements) do by_name[row.parameter_name] = i end
    for i = 2, #plans do
        local child = plans[i]
        table.insert(plan.retained_dependencies, child.install_payload)
        local route
        for _, node in ipairs(plan.graph) do
            if node.module == child.dependency.component then route = node; break end
        end
        for _, child_row in ipairs(child.requirements) do
            local id = child_row.parameter_name
            if not by_name[id] or not child_row.transitive then
                local row = shallow_copy(child_row)
                row.transitive = true
                row.depth = (route and route.depth or 1) + row.depth
                row.dependency_path = route
                    and (route.path .. child_row.dependency_path:sub(#child.dependency.component + 1))
                    or (plan.dependency.component .. " > " .. child_row.dependency_path)
                local index = by_name[id] or (#plan.requirements + 1)
                by_name[id], plan.requirements[index], plan.parameter_values[id] = index, row, row.value
            end
        end
    end
    plan.missing_requirements = {}
    for _, row in ipairs(plan.requirements) do
        if row.missing then table.insert(plan.missing_requirements, row.parameter_name) end
    end
    plan.requirement_count = #plan.requirements
    return plan, nil, batch
end

function Planner:plan_install(args)
    args = args or {}
    if not self.batch_entries then
        local _, policy_err = M.validate_migration_policy(args)
        if policy_err then return nil, policy_err end
        self.native_ownership, self.native_modules, self.native_changed_modules, self.native_resources, self.native_private, self.native_entries = nil, nil, nil, nil, nil, nil
        self.upgrade_snapshot, self.upgrade_parameters, self.upgrade_selection = nil, nil, nil
        self.batch_components = nil
    end
    if args.dependencies ~= nil then return self:plan_batch(args) end
    local planned_args, dest_err = self:resolve_dependency_destination_args(args)
    if not planned_args then return nil, dest_err end

    local entry, entry_err = M.build_dependency_entry(planned_args)
    if not entry then return nil, entry_err end
    local data = entry.data :: DependencyEntryData

    if not self.batch_entries then
        local state, read_err = self:ownership_index():capture()
        if not state then return nil, err("INTERNAL", tostring(read_err)) end
        local lock = state.resolution and state.resolution.lock
        if lock and lock.root_module == data.component then
            return self:plan_single_deployment(args)
        end
    end

    local graph, graph_err = self:resolve_install_graph(data.component, data.version, {
        max_depth = planned_args.max_depth,
        max_modules = planned_args.max_modules,
        dependency_id = entry.id,
    })
    if not graph then return nil, graph_err end
    if self.batch_diagnostics and not merge_native_requirements(graph, self.batch_diagnostics, true) then
        return nil, self.batch_diagnostic_error
    end

    local target_err = validate_parameter_targets(graph, data.parameters or {})
    if target_err then return nil, target_err end

    local supplied = {}
    for _, parameter in ipairs(data.parameters or {}) do supplied[#supplied + 1] = parameter end
    local reviewed, seen = {}, {}
    for _, binding in ipairs(args.requirement_bindings or {}) do
        if type(binding) ~= "table" or type(binding.name) ~= "string" or seen[binding.name] then
            return nil, err("BAD_REQUEST", "reviewed binding must name one resolved requirement: " .. tostring(binding and binding.name))
        end
        seen[binding.name] = true
        local value = {name = binding.name, value = binding.value}
        reviewed[#reviewed + 1], supplied[#supplied + 1] = value, value
    end

    local constraint_err = self:validate_graph_constraints(graph, data.component, entry.id)
    if constraint_err then return nil, constraint_err end

    local req_plan, req_err = self:plan_requirements(graph, supplied)
    if not req_plan then return nil, req_err end
    local native_plan, native_err = self:preview_install(entry, req_plan)
    local native_resolution_error
    if native_err then
        local details = native_err:details()
        if native_err:kind() ~= errors.INVALID or type(details) ~= "table"
            or type(details.count) ~= "number" or type(details.errors) ~= "table" then
            return nil, native_err
        end
        if type(details.requirements) == "table" and #details.requirements > 0 then
            if not merge_native_requirements(graph, details.requirements) then return nil, native_err end
            req_plan, req_err = self:plan_requirements(graph, supplied)
            if not req_plan then return nil, req_err end
            if req_plan.applicable then
                native_plan, native_err = self:preview_install(entry, req_plan)
                if native_err then return nil, native_err end
            end
        end
        if not native_plan then
            if req_plan.applicable then return nil, native_err end
            native_resolution_error = {kind = native_err:kind(), message = native_err:message(), details = details}
        end
    end
    if native_plan and not self.batch_entries then
        graph, graph_err = self:resolve_install_graph(data.component, data.version, {
            max_depth = planned_args.max_depth, max_modules = planned_args.max_modules, dependency_id = entry.id,
        })
        if not graph then return nil, graph_err end
        target_err = validate_parameter_targets(graph, data.parameters or {})
        if target_err then return nil, target_err end
        constraint_err = self:validate_graph_constraints(graph, data.component, entry.id)
        if constraint_err then return nil, constraint_err end
        req_plan, req_err = self:plan_requirements(graph, supplied)
        if not req_plan then return nil, req_err end
    end
    -- A native refusal lists unresolved declarations only. Keep reviewed
    -- values for other declarations until the combined preview can link the
    -- package and resolve its complete requirement list.
    if not self.batch_diagnostics and not native_resolution_error then
        local declared = {}
        for _, node in ipairs(graph) do
            for _, requirement in ipairs(node.requirements or {}) do
                declared[requirement_id(node, requirement)] = true
            end
        end
        for _, binding in ipairs(reviewed) do
            if not declared[binding.name] then
                return nil, err("BAD_REQUEST", "reviewed binding must name one resolved requirement: " .. binding.name)
            end
        end
    end
    local bindings, bindings_err = self:plan_binding_dependencies(req_plan.requirements, entry)
    if not bindings then return nil, bindings_err end

    local install_payload: { [string]: any } = {
        id = entry.id,
        namespace = M.dependency_summary(entry).namespace,
        component = data.component,
        version = data.version,
        meta = deep_copy(planned_args.meta),
        parameters = req_plan.install_parameters,
        requirement_bindings = reviewed,
        migration_policy = M.migration_policy_for(planned_args),
    }
    if not self.batch_entries and native_plan then
        local planned_resolution, res_err = plan_guard.from_resolution(native_plan.resolution)
        if not planned_resolution then return nil, res_err end
        install_payload.planned_resolution = planned_resolution
    end

    return {
        dependency = M.dependency_summary(entry),
        native_plan = native_plan and {digest = native_plan.digest, resolution = native_plan.resolution} or nil,
        native_resolution_error = native_resolution_error,
        graph = graph,
        module_count = #graph,
        requirements = req_plan.requirements,
        requirement_count = req_plan.count,
        missing_requirements = req_plan.missing,
        applicable = req_plan.applicable,
        parameter_values = req_plan.values,
        recommended_parameters = req_plan.parameters,
        binding_dependencies = bindings,
        migration_policy = M.migration_policy_for(planned_args),
        install_payload = install_payload,
    }, nil
end

function M.plan_install(args)
    local attempt_version
    local result, plan_err, deployment = native_preview.run(function()
        local ver_obj, ver_err = registry.current_version()
        attempt_version = (not ver_err and ver_obj) and tonumber(ver_obj:id()) or nil
        local instance = M.new()
        local planned, err_p, dep = instance:plan_install(args)
        return planned, err_p, instance.native_preview_refusal, dep
    end)
    if not result then return nil, plan_err end
    if attempt_version ~= nil then
        local after_obj, after_err = registry.current_version()
        local after_version = (not after_err and after_obj) and tonumber(after_obj:id()) or nil
        if after_version == attempt_version then
            plan_cache.put(attempt_version, result, deployment)
        end
    end
    return result, nil, deployment
end

return M
