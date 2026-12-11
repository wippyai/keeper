-- SPDX-License-Identifier: MPL-2.0
local M = {}

M.CODE = "CONSUMER_USE_BROKEN"

local function nonempty(value)
    return type(value) == "string" and value ~= ""
end

local function valid_use(use)
    if type(use) ~= "table" or (use.optional ~= nil and type(use.optional) ~= "boolean") then return false end
    if use["function"] ~= nil then
        return nonempty(use["function"]) and use.contract == nil and use.method == nil
    end
    return nonempty(use.contract) and nonempty(use.method)
end

local function declarations(entry)
    local meta = entry and entry.meta
    local uses = type(meta) == "table" and meta.uses
    return type(uses) == "table" and uses or {}
end

local function same_use(entry, use)
    for _, prior in ipairs(declarations(entry)) do
        if valid_use(prior) and prior["function"] == use["function"]
            and prior.contract == use.contract and prior.method == use.method
            and (prior.optional == true) == (use.optional == true) then
            return true
        end
    end
    return false
end

local function defaults(entries)
    local result = {}
    for _, entry in pairs(entries) do
        local data = entry.data
        if entry.kind == "contract.binding" and type(data) == "table" and type(data.contracts) == "table" then
            for _, implementation in ipairs(data.contracts) do
                if type(implementation) == "table" and implementation.default == true
                    and nonempty(implementation.contract) then
                    local id = implementation.contract
                    -- Multiple defaults have no stable winner in a graph snapshot.
                    if result[id] == nil then result[id] = entry
                    elseif result[id] ~= entry then
                        result[id] = false
                    end
                end
            end
        end
    end
    return result
end

local function callable(entry)
    local kind = entry and entry.kind
    return type(kind) == "string" and (kind == "function.lua" or kind:sub(1, 13) == "function.lua."
        or kind == "function.wasm" or kind == "function.wat")
end

local function function_status(entry)
    if not entry then return "function missing" end
    if not callable(entry) then return "non-callable entry (" .. tostring(entry.kind) .. ")" end
    return true
end

local function mapped_function(binding, method)
    -- The runtime dispatches the first matching mapping in binding order.
    for _, implementation in ipairs(binding.data.contracts) do
        local methods = type(implementation) == "table" and implementation.methods
        local target = type(methods) == "table" and methods[method]
        if nonempty(target) then return target end
    end
    return nil
end

local function resolve(entries, bindings, use)
    if use["function"] then
        local entry = entries[use["function"]]
        if not entry and use.optional == true then return true end
        return function_status(entry), entry
    end

    local definition = entries[use.contract]
    if not definition and use.optional == true then return true end
    if not definition then return "contract missing" end
    if definition.kind ~= "contract.definition" then return "entry is " .. tostring(definition.kind), definition end

    local binding = bindings[use.contract]
    local methods = type(definition.data) == "table" and definition.data.methods
    for _, method in ipairs(type(methods) == "table" and methods or {}) do
        if type(method) == "table" and method.name == use.method then
            if binding == nil then return "default binding missing", definition end
            if type(binding) ~= "table" then return nil end
            local target = mapped_function(binding, use.method)
            if not target then return "method unmapped in " .. binding.id, binding end
            local status = function_status(entries[target])
            if status == true then return true, binding end
            return target .. " is unavailable through " .. binding.id .. " (" .. status .. ")", binding
        end
    end
    return "method missing from contract definition", definition
end

local function owner(entry)
    local registry = entry and entry.registry
    return type(registry) == "table" and registry.owner or nil
end

local function module_version(resolution, module)
    for _, row in ipairs(resolution and resolution.modules or {}) do
        if row.name == module then return row.version end
    end
    return nil
end

-- The native delta contains expanded modules, including deletions. Compare
-- the same declaration on both sides so an already broken use cannot gate
-- unrelated plans. New declarations must resolve in the resulting graph.
function M.check(state, plan, desired)
    local installed = {}
    for _, entry in ipairs(state.entries) do installed[entry.id] = entry end
    if not desired then
        desired = {}
        for id, entry in pairs(installed) do desired[id] = entry end
        for _, change in ipairs(plan.changes) do
            if change.op == "delete" then desired[change.entry.id] = nil
            else desired[change.entry.id] = change.entry end
        end
    end

    local before_bindings, after_bindings
    local issue
    for id, entry in pairs(desired) do
        for _, use in ipairs(declarations(entry)) do
            if valid_use(use) then
                if not use["function"] and not after_bindings then
                    before_bindings, after_bindings = defaults(installed), defaults(desired)
                end
                local selected, provider = resolve(desired, after_bindings, use)
                if type(selected) == "string" then
                    local previous, previous_provider = resolve(installed, before_bindings, use)
                    if previous == true or not same_use(installed[id], use) then
                        local symbol = use["function"] or (use.contract .. "#" .. use.method)
                        if not issue or id < issue.caller_entry
                            or (id == issue.caller_entry and symbol < issue.symbol) then
                            local module = owner(provider) or owner(previous_provider)
                            local version = module_version(plan.resolution, module)
                            issue = {
                                code = M.CODE,
                                caller_entry = id,
                                provider_module = module or "unknown",
                                provider_version = version or (module and not provider and "absent" or "unknown"),
                                symbol = symbol,
                                expected = use["function"] and "callable function" or "method mapped to a callable function",
                                selected = selected,
                            }
                        end
                    end
                end
            end
        end
    end
    if not issue then return nil end
    local message = string.format("%s uses %s from %s@%s. Expected %s, selected %s",
        issue.caller_entry, issue.symbol, issue.provider_module, issue.provider_version, issue.expected, issue.selected)
    return errors.new({kind = errors.CONFLICT, message = message, details = issue})
end

return M
