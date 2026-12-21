-- SPDX-License-Identifier: MPL-2.0
local M = {}

M.CODE = "PLAN_OUTDATED"

type ModuleEntry = { module: string, version: string }
type ResolutionDiff = { module: string, planned_version: string, available_version: string }

local function trim(value: unknown): string
    return string.match(tostring(value or ""), "^%s*(.-)%s*$") or ""
end

-- The release a version names: a leading "v" and semver build metadata
-- ("+build") do not identify a different release.
function M.release_of(version: unknown): string
    local release = string.gsub(trim(version), "^v", "")
    return (string.gsub(release, "%+.*$", ""))
end

local function invalid_option(message: string): (nil, unknown)
    return nil, errors.new({
        kind = errors.INVALID,
        message = message,
        details = { code = "BAD_REQUEST" },
    })
end

local function normalize_rows(rows: { any }, strict: boolean): ({ ModuleEntry }?, unknown?)
    local by_module: { [string]: string } = {}
    local order: { string } = {}
    for _, row in ipairs(rows) do
        if type(row) ~= "table" then
            if strict then
                return invalid_option("expected_resolution entries must be objects with module and version")
            end
        else
            local name = trim(row.module or row.name)
            local version = trim(row.version)
            if name == "" or version == "" then
                if strict then
                    return invalid_option("expected_resolution entries require non-empty module and version")
                end
            else
                local prior = by_module[name]
                if prior == nil then
                    by_module[name] = version
                    order[#order + 1] = name
                elseif M.release_of(prior) ~= M.release_of(version) then
                    if strict then
                        return invalid_option("expected_resolution contains conflicting versions for " .. name)
                    end
                end
            end
        end
    end
    if #order == 0 then
        if strict then
            return invalid_option("expected_resolution must contain at least one module")
        end
        return nil, nil
    end
    table.sort(order)
    local out: { ModuleEntry } = {}
    for _, name in ipairs(order) do
        out[#out + 1] = { module = name, version = by_module[name] }
    end
    return out, nil
end

function M.from_resolution(resolution: any): { ModuleEntry }?
    if type(resolution) ~= "table" or type(resolution.modules) ~= "table" then return nil end
    local rows = normalize_rows(resolution.modules, false)
    return rows
end

-- Validate an optional expected_resolution / planned_resolution option.
-- Nil leaves the caller unbound, matching existing behavior.
function M.parse_option(input: any): ({ ModuleEntry }?, unknown?)
    if input == nil then return nil, nil end
    if type(input) ~= "table" then
        return invalid_option("expected_resolution must be a list of {module, version} entries")
    end
    local rows = input.modules ~= nil and input.modules or input
    if type(rows) ~= "table" then
        return invalid_option("expected_resolution.modules must be an array")
    end
    return normalize_rows(rows, true)
end

local function format_message(diffs: { ResolutionDiff }): string
    local first = diffs[1]
    local more = #diffs - 1
    if first.available_version == "" then
        if more == 0 then
            return string.format(
                "%s %s is no longer part of this update. Nothing was changed. Start the update again.",
                first.module, first.planned_version)
        end
        local suffix = more == 1 and "1 more module" or (tostring(more) .. " more modules")
        return string.format(
            "%s %s and %s changed while this update was being prepared. Nothing was changed. Start the update again.",
            first.module, first.planned_version, suffix)
    end
    if more == 0 then
        return string.format(
            "%s %s was published while this update was being prepared. Nothing was changed. Start the update again.",
            first.module, first.available_version)
    end
    local suffix = more == 1 and "1 more module" or (tostring(more) .. " more modules")
    return string.format(
        "%s %s and %s were published while this update was being prepared. Nothing was changed. Start the update again.",
        first.module, first.available_version, suffix)
end

-- Compare the confirmed module resolution with the freshly planned one.
function M.compare(expected: { ModuleEntry }, actual_resolution: any): unknown?
    local expected_map: { [string]: string } = {}
    local actual_map: { [string]: string } = {}
    local seen: { [string]: boolean } = {}
    local names: { string } = {}

    local function track(name: string)
        if not seen[name] then
            seen[name] = true
            names[#names + 1] = name
        end
    end

    for _, row in ipairs(expected or {}) do
        local name = trim(row.module or (row :: any).name)
        local version = trim(row.version)
        if name ~= "" then
            expected_map[name] = version
            track(name)
        end
    end

    local actual_rows = type(actual_resolution) == "table"
        and (type(actual_resolution.modules) == "table" and actual_resolution.modules or actual_resolution)
        or {}
    for _, row in ipairs(actual_rows) do
        if type(row) == "table" then
            local name = trim(row.module or row.name)
            local version = trim(row.version)
            if name ~= "" then
                actual_map[name] = version
                track(name)
            end
        end
    end

    table.sort(names)
    local diffs: { ResolutionDiff } = {}
    for _, name in ipairs(names) do
        local planned = expected_map[name] or ""
        local available = actual_map[name] or ""
        if M.release_of(planned) ~= M.release_of(available) then
            diffs[#diffs + 1] = {
                module = name,
                planned_version = planned,
                available_version = available,
            }
        end
    end

    if #diffs == 0 then return nil end

    local first = diffs[1]
    return errors.new({
        kind = errors.CONFLICT,
        retryable = true,
        message = format_message(diffs),
        details = {
            code = M.CODE,
            module = first.module,
            planned_version = first.planned_version,
            available_version = first.available_version,
        },
    })
end

-- True when a runtime ApplyPlan error reports plan-input drift between plan() and apply().
function M.is_apply_drift(e: any): boolean
    if type(e) ~= "userdata" or not errors.is(e, errors.CONFLICT) or e:retryable() ~= true then
        return false
    end
    local details = e:details()
    if type(details) ~= "table" then return false end
    return type(details.plan_digest) == "string" and type(details.current_digest) == "string"
end

function M.apply_drift_error(e: any): unknown
    local details = type(e) == "userdata" and e:details() or nil
    local out: { [string]: unknown } = { code = M.CODE }
    if type(details) == "table" then
        if type(details.plan_digest) == "string" then out.plan_digest = details.plan_digest end
        if type(details.current_digest) == "string" then out.current_digest = details.current_digest end
    end
    return errors.new({
        kind = errors.CONFLICT,
        retryable = true,
        message = "A newer release was published while this update was being prepared. Nothing was changed. Start the update again.",
        details = out,
    })
end

return M
