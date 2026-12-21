-- SPDX-License-Identifier: MPL-2.0
local security = require("security")
local audit = require("audit")
local hub_service = require("hub_service")
local helpers = require("helpers")
local plan_guard = require("plan_guard")
local planner = require("planner")
local requirement_fill = require("requirement_fill")

local M = {}
local TOOL_ID = "keeper.hub.tools:dependencies"
local MAX_SUGGESTIONS = 10

type HandleDeps = {
    actor_id: string?,
    hub_service: unknown?,
    planner: unknown?,
    requirement_fill: unknown?,
}

local function compact_dependency(dep: any)
    if type(dep) ~= "table" then return nil end
    local out: { [string]: unknown } = {}
    if dep.id ~= nil then out.id = dep.id end
    if dep.component ~= nil then out.component = dep.component end
    if dep.version ~= nil then out.version = dep.version end
    return out
end

local function value_key(value: any): string
    local kind = type(value)
    if kind ~= "table" then return kind .. ":" .. tostring(value) end
    local keys: { any } = {}
    for k in pairs(value) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local parts: { string } = {}
    for _, k in ipairs(keys) do
        parts[#parts + 1] = value_key(k) .. "=" .. value_key(value[k])
    end
    return "table:{" .. table.concat(parts, ",") .. "}"
end

local function compact_suggestions(rows: any): ({ unknown }?, number, boolean)
    if type(rows) ~= "table" or #rows == 0 then return nil, 0, false end
    local out: { unknown } = {}
    local seen: { [string]: boolean } = {}
    local total = 0
    for _, row in ipairs(rows) do
        local value = type(row) == "table" and row.value or row
        if value ~= nil and value ~= "" then
            local key = value_key(value)
            if not seen[key] then
                seen[key] = true
                total = total + 1
                if #out < MAX_SUGGESTIONS then
                    out[#out + 1] = value
                end
            end
        end
    end
    if #out == 0 then return nil, 0, false end
    return out, total, total > #out
end

local function resolution_version_map(native_plan: any): { [string]: string }
    local map: { [string]: string } = {}
    local modules = type(native_plan) == "table"
        and type(native_plan.resolution) == "table"
        and native_plan.resolution.modules or nil
    if type(modules) ~= "table" then return map end
    for _, row in ipairs(modules) do
        if type(row) == "table" and type(row.name) == "string" and row.name ~= "" and type(row.version) == "string" then
            map[row.name] = row.version
        end
    end
    return map
end

local function compact_modules(plan_list: { any }, native_plan: any)
    local resolved = resolution_version_map(native_plan)
    local by_name: { [string]: any } = {}
    local order: { string } = {}
    for _, plan in ipairs(plan_list) do
        for _, node in ipairs(type(plan) == "table" and type(plan.graph) == "table" and plan.graph or {}) do
            local name = type(node) == "table" and node.module or nil
            if type(name) == "string" and name ~= "" then
                local existing = by_name[name]
                local new_version = resolved[name] or (type(node.version) == "string" and node.version or "")
                local old_version = type(node.installed_version) == "string" and node.installed_version ~= ""
                    and node.installed_version or nil
                if not existing then
                    local action
                    if not old_version then
                        action = node.installed == true and "keep" or "install"
                    elseif plan_guard.release_of(old_version) == plan_guard.release_of(new_version) then
                        action = "keep"
                    else
                        action = "update"
                    end
                    local row: { [string]: unknown } = {
                        module = name,
                        new_version = new_version,
                        action = action,
                        direct = node.direct == true,
                    }
                    if old_version then row.old_version = old_version end
                    by_name[name] = row
                    order[#order + 1] = name
                elseif node.direct == true then
                    existing.direct = true
                end
            end
        end
    end
    local out: { any } = {}
    for _, name in ipairs(order) do out[#out + 1] = by_name[name] end
    return out
end

local function compact_missing_requirements(plan_list: { any })
    local out: { any } = {}
    local seen: { [string]: boolean } = {}
    local seen_total: { [string]: boolean } = {}
    local total = 0
    local function is_invalid_source(source: any): boolean
        return type(source) == "string" and source:sub(-8) == "_invalid"
    end
    for _, plan in ipairs(plan_list) do
        if type(plan) == "table" then
            local reqs = plan.requirements
            if type(reqs) == "table" then
                for _, row in ipairs(reqs) do
                    if type(row) == "table" then
                        local id = tostring(row.parameter_name or row.full_id or row.name or "")
                        if id ~= "" and not seen_total[id] then
                            seen_total[id] = true
                            total = total + 1
                        end
                        if (row.missing == true or row.invalid == true) and id ~= "" and not seen[id] then
                            seen[id] = true
                            local item: { [string]: unknown } = {
                                name = id,
                                module = row.module,
                            }
                            if type(row.description) == "string" and row.description ~= "" then
                                item.description = row.description
                            end
                            if type(row.expected_kind) == "string" and row.expected_kind ~= "" then
                                item.expected_kind = row.expected_kind
                            end
                            if type(row.expected_type) == "string" and row.expected_type ~= "" then
                                item.expected_type = row.expected_type
                            end
                            if row.required == false then
                                item.required = false
                            end
                            if row.default ~= nil and row.default ~= "" then
                                item.default = row.default
                            end
                            if row.value_source == "conflict" or is_invalid_source(row.value_source) then
                                item.value_source = row.value_source
                            end
                            if row.invalid == true then
                                if row.value ~= nil then item.value = row.value end
                                if type(row.invalid_reason) == "string" and row.invalid_reason ~= "" then
                                    item.invalid_reason = row.invalid_reason
                                end
                            end
                            local suggestions, suggestions_total, truncated = compact_suggestions(row.suggestions)
                            if suggestions then
                                item.suggestions = suggestions
                                if truncated then
                                    item.suggestions_total = suggestions_total
                                    item.suggestions_truncated = true
                                end
                            end
                            out[#out + 1] = item
                        end
                    end
                end
            else
                if type(plan.requirement_count) == "number" then
                    total = total + plan.requirement_count
                end
                for _, id in ipairs(type(plan.missing_requirements) == "table" and plan.missing_requirements or {}) do
                    local name = type(id) == "table" and tostring(id.name or "") or tostring(id)
                    if name ~= "" and not seen[name] then
                        seen[name] = true
                        out[#out + 1] = { name = name }
                    end
                end
            end
        end
    end
    return out, total
end

local function compact_planned_migrations(raw: any, plan_list: { any })
    local out: { any } = {}
    local seen: { [string]: boolean } = {}
    local function add_rows(rows: any)
        if type(rows) ~= "table" then return end
        for _, row in ipairs(rows) do
            if type(row) == "table" and type(row.id) == "string" and row.id ~= "" and not seen[row.id] then
                seen[row.id] = true
                local item: { [string]: unknown } = {
                    id = row.id,
                    module = row.module,
                }
                if row.target_db ~= nil then item.target_db = row.target_db end
                if row.timestamp ~= nil then item.timestamp = row.timestamp end
                if row.status ~= nil then item.status = row.status end
                out[#out + 1] = item
            end
        end
    end
    add_rows(raw.planned_migrations)
    for _, plan in ipairs(plan_list) do
        if type(plan) == "table" then
            add_rows(plan.planned_migrations)
        end
    end
    return out
end

local function compact_migration_run(run: any)
    if type(run) ~= "table" then return nil end
    local out: { [string]: unknown } = {
        operation = run.operation,
        count = run.count or 0,
        entry_ids = run.entry_ids or {},
    }
    if run.dry_run ~= nil then out.dry_run = run.dry_run end
    if run.result ~= nil then out.result = run.result end
    return out
end

local function compact_bootloaders(run: any)
    if type(run) ~= "table" then return nil end
    local out: { [string]: unknown } = {
        count = run.count or 0,
    }
    if type(run.modules) == "table" then out.modules = run.modules end
    if type(run.entry_ids) == "table" then out.entry_ids = run.entry_ids end
    return out
end

local function batch_applicable(raw: any): boolean
    if type(raw.applicable) == "boolean" then return raw.applicable end
    if type(raw.plans) == "table" then
        for _, plan in ipairs(raw.plans) do
            if type(plan) == "table" and plan.applicable == false then return false end
        end
    end
    return true
end

local function shape_plan(raw: any)
    if type(raw) ~= "table" then return raw end
    local is_batch = type(raw.plans) == "table"
    local plan_list = is_batch and raw.plans or { raw }
    local modules = compact_modules(plan_list, raw.native_plan)
    local missing, requirement_count = compact_missing_requirements(plan_list)
    local migrations = compact_planned_migrations(raw, plan_list)

    local out: { [string]: unknown } = {
        applicable = raw.applicable == true,
        module_count = #modules > 0 and #modules or (raw.module_count or 0),
        modules = modules,
        requirement_count = requirement_count,
        missing_requirements = missing,
        migrations = migrations,
    }
    if is_batch then
        local deps_list: { any } = {}
        for _, p in ipairs(plan_list) do
            local d = compact_dependency(type(p) == "table" and p.dependency or nil)
            if d then deps_list[#deps_list + 1] = d end
        end
        out.dependencies = deps_list
        local policy = raw.migration_policy
        if policy == nil and type(raw.install_payload) == "table" then
            policy = raw.install_payload.migration_policy
        end
        if policy == nil and type(plan_list[1]) == "table" then
            policy = plan_list[1].migration_policy
        end
        if policy ~= nil then out.migration_policy = policy end
    else
        local d = compact_dependency(raw.dependency)
        if d then out.dependency = d end
        if raw.migration_policy ~= nil then out.migration_policy = raw.migration_policy end
    end
    if type(raw.native_plan) == "table" and type(raw.native_plan.digest) == "string" then
        out.plan_digest = raw.native_plan.digest
    end
    if type(raw.native_resolution_error) == "table" then
        local err_out: { [string]: unknown } = {
            kind = raw.native_resolution_error.kind,
            message = raw.native_resolution_error.message,
        }
        if raw.native_resolution_error.details ~= nil then
            err_out.details = raw.native_resolution_error.details
        end
        out.native_resolution_error = err_out
    end
    return out
end

local function shape_install(raw: any)
    if type(raw) ~= "table" then return raw end
    local native_plan = raw.native_plan or (type(raw.plan) == "table" and raw.plan.native_plan or nil)
    if not native_plan and type(raw.plans) == "table" and type(raw.plans[1]) == "table" then
        native_plan = raw.plans[1].native_plan
    end
    local plan_source = raw.plan or (type(raw.plans) == "table" and {
        plans = raw.plans,
        applicable = batch_applicable(raw),
        migration_policy = raw.migration_policy,
        native_plan = native_plan,
        native_resolution_error = raw.native_resolution_error,
    } or nil)
    local plan_list = raw.plan and { raw.plan } or (type(raw.plans) == "table" and raw.plans or {})

    if raw.dry_run == true then
        local out: { [string]: unknown }
        if plan_source then
            out = shape_plan(plan_source)
        else
            out = {
                applicable = true,
                module_count = 0,
                modules = {},
                requirement_count = 0,
                missing_requirements = {},
                migrations = {},
            }
        end
        if raw.dependency then out.dependency = compact_dependency(raw.dependency) end
        if type(raw.dependencies) == "table" then
            local deps_list: { any } = {}
            for _, d in ipairs(raw.dependencies) do
                local c = compact_dependency(d)
                if c then deps_list[#deps_list + 1] = c end
            end
            out.dependencies = deps_list
        end
        if raw.migration_policy ~= nil then out.migration_policy = raw.migration_policy end
        out.dry_run = true
        if raw.execution ~= nil then out.execution = raw.execution end
        return out
    end

    local modules = compact_modules(plan_list, native_plan)
    local out: { [string]: unknown } = {
        module_count = #modules,
        modules = modules,
    }
    if raw.dependency then out.dependency = compact_dependency(raw.dependency) end
    if type(raw.dependencies) == "table" then
        local deps_list: { any } = {}
        for _, d in ipairs(raw.dependencies) do
            local c = compact_dependency(d)
            if c then deps_list[#deps_list + 1] = c end
        end
        out.dependencies = deps_list
    end
    if raw.operation_id ~= nil then out.operation_id = raw.operation_id end
    if type(native_plan) == "table" and type(native_plan.digest) == "string" then
        out.plan_digest = native_plan.digest
    end
    if raw.baseline_version ~= nil then out.baseline_version = raw.baseline_version end
    if type(raw.apply) == "table" and raw.apply.version ~= nil then
        out.applied_version = raw.apply.version
    end
    if raw.migration_policy ~= nil then out.migration_policy = raw.migration_policy end
    local migrations = compact_migration_run(raw.migrations)
    if migrations then out.migrations = migrations end
    local bootloaders = compact_bootloaders(raw.bootloaders)
    if bootloaders then out.bootloaders = bootloaders end
    if raw.warnings ~= nil then out.warnings = raw.warnings end
    if raw.execution ~= nil then out.execution = raw.execution end
    return out
end

local function shape_uninstall(raw: any)
    if type(raw) ~= "table" then return raw end
    local out: { [string]: unknown } = {}
    if raw.dependency then out.dependency = compact_dependency(raw.dependency) end
    if raw.dry_run ~= nil then out.dry_run = raw.dry_run end
    if raw.applicable ~= nil then out.applicable = raw.applicable end
    if raw.blocked ~= nil then out.blocked = raw.blocked end
    if raw.operation_id ~= nil then out.operation_id = raw.operation_id end
    if raw.baseline_version ~= nil then out.baseline_version = raw.baseline_version end
    if type(raw.apply) == "table" and raw.apply.version ~= nil then
        out.applied_version = raw.apply.version
    end
    if raw.migration_policy ~= nil then out.migration_policy = raw.migration_policy end
    if type(raw.preview) == "table" then
        local function project(rows: any, include_used_by: boolean)
            local list: { any } = {}
            for _, row in ipairs(type(rows) == "table" and rows or {}) do
                if type(row) == "table" then
                    local item: { [string]: unknown } = {
                        module = row.name,
                        version = row.version,
                    }
                    if include_used_by and type(row.used_by) == "table" and #row.used_by > 0 then
                        item.used_by = row.used_by
                    end
                    list[#list + 1] = item
                end
            end
            return list
        end
        out.modules = {
            removed = project(raw.preview.removed, false),
            kept = project(raw.preview.kept, true),
        }
        if type(raw.preview.warnings) == "table" and #raw.preview.warnings > 0 then
            out.warnings = raw.preview.warnings
        end
    end
    if raw.migrations ~= nil then
        out.migrations = compact_migration_run(raw.migrations)
    elseif type(raw.plan) == "table" then
        local rows = raw.plan.applied_migrations or raw.plan.migrations or {}
        local list: { any } = {}
        for _, row in ipairs(type(rows) == "table" and rows or {}) do
            if type(row) == "table" then
                local item: { [string]: unknown } = {
                    id = row.id,
                    module = row.module,
                    status = row.status,
                }
                if row.target_db ~= nil then item.target_db = row.target_db end
                if row.timestamp ~= nil then item.timestamp = row.timestamp end
                list[#list + 1] = item
            end
        end
        out.migrations = list
    end
    if raw.warning ~= nil then out.warning = raw.warning end
    if raw.execution ~= nil then out.execution = raw.execution end
    return out
end

function M._handle(input: unknown?, deps: HandleDeps?)
    deps = deps or {}
    local normalized, input_err = helpers.input_table(input)
    if not normalized then return nil, input_err end
    input = normalized
    local args_input = input :: any
    local action = args_input.action or "list"
    local svc = (deps.hub_service or hub_service) :: any
    local plan = (deps.planner or planner) :: any
    local args = helpers.copy_args(args_input)

    if action == "list" then
        return svc.list_dependencies(args)
    elseif action == "plan" then
        local result, err = plan.plan_install(args)
        if not result then return nil, err end
        return shape_plan(result), nil
    elseif action == "fill_gaps" then
        return (deps.requirement_fill or requirement_fill).fill_gaps(args)
    elseif action == "install" then
        if not deps.actor_id or deps.actor_id == "" then
            return nil, "actor_id is required"
        end
        local result, err = svc.install(args, { actor_id = deps.actor_id })
        if not result then return nil, err end
        return shape_install(result), nil
    elseif action == "uninstall" then
        if not deps.actor_id or deps.actor_id == "" then
            return nil, "actor_id is required"
        end
        local result, err = svc.uninstall(args, { actor_id = deps.actor_id })
        if not result then return nil, err end
        return shape_uninstall(result), nil
    end

    return nil, "unknown Hub dependency action: " .. tostring(action)
end

local function handler(input)
    local allowed, access_err = helpers.require_access(security, TOOL_ID)
    if not allowed then return nil, access_err end
    local normalized, input_err = helpers.input_table(input)
    if not normalized then return nil, input_err end
    input = normalized
    return audit.wrap({
        tool = "hub_dependencies",
        discriminator = "hub_dependencies." .. tostring(input.action or "list"),
        target = input.component or input.id,
        params = {
            action = input.action,
            component = input.component,
            id = input.id,
            version = input.version,
            dry_run = input.dry_run,
            migration_policy = input.migration_policy,
        },
        summarise = function(result, err)
            if err then return "hub dependency operation failed" end
            if type(result) ~= "table" then return "hub dependency operation" end
            if input.action == "list" then
                return "listed " .. tostring(result.count or 0) .. " Hub dependencies"
            elseif input.action == "plan" then
                return "planned " .. tostring(result.module_count or 0) .. " Hub modules"
            elseif input.action == "install" then
                return "installed Hub dependency " .. tostring(result.dependency and result.dependency.component or input.component)
            elseif input.action == "uninstall" then
                return "uninstalled Hub dependency " .. tostring(result.dependency and result.dependency.component or input.component or input.id)
            end
            return "hub dependency operation"
        end,
    }, function()
        local action = input.action or "list"
        local actor_id, actor_err
        if action == "install" or action == "uninstall" then
            if security.can("hub.write", TOOL_ID) ~= true then
                return nil, errors.new({kind = errors.PERMISSION_DENIED, message = "Hub dependency action requires hub.write"})
            end
            actor_id, actor_err = helpers.current_actor_id(security)
            if not actor_id then return nil, actor_err end
        end

        local result, err = M._handle(input, { actor_id = actor_id })
        if not result then return nil, helpers.service_error(err, "Hub operation failed") end
        return result, nil
    end)
end

return { handler = handler, _handle = M._handle }
