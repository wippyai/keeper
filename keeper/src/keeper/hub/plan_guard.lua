-- SPDX-License-Identifier: MPL-2.0
local M = {}

M.CODE = "PLAN_OUTDATED"

type ModuleEntry = { module: string, version: string }
type ResolutionDiff = { module: string, planned_version: string, available_version: string }

-- Leading "v" and "+build" metadata do not identify a different release.
function M.release_of(version: unknown): string
    local release = string.gsub(tostring(version or ""), "^v", "")
    return (string.gsub(release, "%+.*$", ""))
end

local function is_array(t: unknown): boolean
    if type(t) ~= "table" then return false end
    local tbl = t :: { [any]: any }
    local count = 0
    for k in pairs(tbl) do
        if type(k) ~= "number" or k < 1 or k % 1 ~= 0 then return false end
        count = count + 1
    end
    return count == #tbl
end

local function read_list(rows: unknown, name_key: string, exact_keys: boolean, kind: any, code: string, label: string): ({ ModuleEntry }?, unknown?)
    local function fail(msg: string): (nil, unknown)
        return nil, errors.new({ kind = kind, message = label .. ": " .. msg, details = { code = code } })
    end
    if not is_array(rows) then return fail("must be an array") end
    local seen: { [string]: boolean } = {}
    local out: { ModuleEntry } = {}
    for _, row in ipairs(rows :: { any }) do
        if type(row) ~= "table" then return fail("entries must be objects") end
        if exact_keys then
            for k in pairs(row) do
                if k ~= name_key and k ~= "version" then return fail("unexpected field " .. tostring(k)) end
            end
        end
        local mod, ver = row[name_key], row.version
        if type(mod) ~= "string" or mod == "" or type(ver) ~= "string" or ver == "" then
            return fail("entries require non-empty " .. name_key .. " and version")
        end
        if seen[mod] then return fail("duplicate module " .. mod) end
        seen[mod] = true
        out[#out + 1] = { module = mod, version = ver }
    end
    table.sort(out, function(a, b) return a.module < b.module end)
    return out, nil
end

function M.from_resolution(resolution: any): ({ ModuleEntry }?, unknown?)
    if type(resolution) ~= "table" then
        return nil, errors.new({ kind = errors.INTERNAL, message = "resolution must be a table", details = { code = "INTERNAL" } })
    end
    return read_list(resolution.modules, "name", false, errors.INTERNAL, "INTERNAL", "resolution.modules")
end

function M.parse_option(input: any): ({ ModuleEntry }?, unknown?)
    if input == nil then return nil, nil end
    return read_list(input, "module", true, errors.INVALID, "BAD_REQUEST", "expected_resolution")
end

local function format_message(diffs: { ResolutionDiff }): string
    local first, more = diffs[1], #diffs - 1
    local suffix = more == 1 and "1 more module" or (tostring(more) .. " more modules")
    if first.available_version == "" then
        if more == 0 then
            return string.format("%s %s is no longer part of this update. Nothing was changed. Start the update again.",
                first.module, first.planned_version)
        end
        return string.format("%s %s and %s changed while this update was being prepared. Nothing was changed. Start the update again.",
            first.module, first.planned_version, suffix)
    end
    if more == 0 then
        return string.format("%s %s was published while this update was being prepared. Nothing was changed. Start the update again.",
            first.module, first.available_version)
    end
    return string.format("%s %s and %s were published while this update was being prepared. Nothing was changed. Start the update again.",
        first.module, first.available_version, suffix)
end

-- Compare two validated, sorted {module, version} lists.
function M.compare(expected: { ModuleEntry }, actual: { ModuleEntry }): unknown?
    local diffs: { ResolutionDiff } = {}
    local i, j = 1, 1
    while i <= #expected or j <= #actual do
        local e, a = expected[i], actual[j]
        if a == nil or (e ~= nil and e.module < a.module) then
            diffs[#diffs + 1] = { module = e.module, planned_version = e.version, available_version = "" }
            i = i + 1
        elseif e == nil or a.module < e.module then
            diffs[#diffs + 1] = { module = a.module, planned_version = "", available_version = a.version }
            j = j + 1
        else
            if M.release_of(e.version) ~= M.release_of(a.version) then
                diffs[#diffs + 1] = { module = e.module, planned_version = e.version, available_version = a.version }
            end
            i, j = i + 1, j + 1
        end
    end
    if #diffs == 0 then return nil end
    local first = diffs[1]
    local modules: { [string]: ResolutionDiff } = {}
    for idx, diff in ipairs(diffs) do modules[tostring(idx)] = diff end
    return errors.new({
        kind = errors.CONFLICT,
        retryable = true,
        message = format_message(diffs),
        details = {
            code = M.CODE,
            module = first.module,
            planned_version = first.planned_version,
            available_version = first.available_version,
            modules = modules,
        },
    })
end

function M.is_apply_drift(e: any): boolean
    if type(e) ~= "userdata" or not errors.is(e, errors.CONFLICT) or e:retryable() ~= true then return false end
    local d = e:details()
    return type(d) == "table" and type(d.plan_digest) == "string" and type(d.current_digest) == "string"
end

function M.apply_drift_error(e: any): unknown
    local d = type(e) == "userdata" and e:details() or nil
    local out: { [string]: unknown } = { code = M.CODE }
    if type(d) == "table" then
        if type(d.plan_digest) == "string" then out.plan_digest = d.plan_digest end
        if type(d.current_digest) == "string" then out.current_digest = d.current_digest end
    end
    return errors.new({
        kind = errors.CONFLICT,
        retryable = true,
        message = "A newer release was published while this update was being prepared. Nothing was changed. Start the update again.",
        details = out,
    })
end

return M
