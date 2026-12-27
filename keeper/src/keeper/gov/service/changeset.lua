local registry = require("registry")
local logger = require("logger")
local consts = require("consts")
local observers = require("observers")
local consumer_uses = require("consumer_uses")
local plan_guard = require("plan_guard")

local log = logger:named("gov.service.changeset")

local M = {}

local function snapshot_entries()
    local snapshot, snapshot_err = registry.snapshot()
    if not snapshot then
        return nil, "registry.snapshot failed: " .. tostring(snapshot_err)
    end
    local entries, entries_err = snapshot:entries()
    if not entries then
        return nil, "registry snapshot entries failed: " .. tostring(entries_err)
    end
    return entries, nil
end

local function build_delta(before_entries, after_entries)
    local changeset, delta_err = registry.build_delta(
        before_entries,
        after_entries
    )
    if not changeset then
        return nil, "registry.build_delta failed: " .. tostring(delta_err)
    end
    return changeset, nil
end

local function failed_result(message, err, request_id, user_id, extra)
    local out = {
        success = false,
        message = message,
        error = tostring(err or message),
        request_id = request_id,
        user_id = user_id,
    }
    for key, value in pairs(extra or {}) do out[key] = value end
    return out
end

function M.merge_options(base_options, override_options)
    local merged = {}
    if type(base_options) == "table" then
        for k, v in pairs(base_options) do merged[k] = v end
    end
    if type(override_options) == "table" then
        for k, v in pairs(override_options) do merged[k] = v end
    end
    return merged
end

function M.count_errors(issues)
    if type(issues) ~= "table" then return 0 end
    local n = 0
    for _, issue in ipairs(issues) do
        if issue.type == "error" then n = n + 1 end
    end
    return n
end

-- Pure shape validation for a changeset array. Returns a list of issue rows
-- (same shape as logger-bound validate_changeset emits).
function M.check_basic_shape(changeset)
    local issues = {}

    if type(changeset) ~= "table" or #changeset == 0 then
        table.insert(issues, {
            id = "changeset", type = "error",
            message = consts.ERRORS.NO_CHANGESET,
        })
        return issues
    end

    local managed_namespaces = consts.get_managed_namespaces()

    for i, item in ipairs(changeset) do
        local item_id = "item:" .. i

        if not item.kind or not item.entry then
            table.insert(issues, {
                id = item_id, type = "error",
                message = "Missing kind or entry field",
            })
        elseif item.kind ~= consts.REGISTRY_OPERATIONS.CREATE
            and item.kind ~= consts.REGISTRY_OPERATIONS.UPDATE
            and item.kind ~= consts.REGISTRY_OPERATIONS.DELETE then
            table.insert(issues, {
                id = item.entry.id or item_id, type = "error",
                message = consts.ERRORS.INVALID_OPERATION .. ": " .. tostring(item.kind),
            })
        elseif item.kind == consts.REGISTRY_OPERATIONS.DELETE and not item.entry.id then
            table.insert(issues, {
                id = item_id, type = "error",
                message = consts.ERRORS.MISSING_ENTRY_ID,
            })
        elseif item.entry.id then
            local namespace = item.entry.id:match("^([^:]+):")
            if namespace and not consts.is_namespace_managed(namespace) then
                table.insert(issues, {
                    id = item.entry.id, type = "error",
                    message = consts.ERRORS.UNMANAGED_NAMESPACE .. ": '" .. namespace ..
                        "'. Managed namespaces: " .. table.concat(managed_namespaces, ", "),
                })
            end
        end
    end

    return issues
end

local function validate_changeset(changeset, request_id, options, user_id)
    log:debug("Validating changeset", {
        count = changeset and #changeset or 0,
        request_id = request_id,
        original_options = options
    })

    local issues = M.check_basic_shape(changeset)

    if #issues == 1 and issues[1].id == "changeset" then
        return nil, consts.ERRORS.NO_CHANGESET, issues
    end

    local error_count = M.count_errors(issues)
    if error_count > 0 then
        log:error("Basic validation failed", {
            error_count = error_count,
            request_id = request_id
        })
        return nil, "Changeset validation failed", issues
    end

    log:info("Changeset validation completed successfully", {
        changeset_count = #changeset,
        issue_count = #issues,
        request_id = request_id
    })

    return changeset, nil, issues
end

local function validate_version_id(version_id)
    log:debug("Validating version ID", { version_id = version_id })

    local issues = {}

    if not version_id or type(version_id) ~= "string" then
        table.insert(issues, {
            id = "version:input",
            type = "error",
            message = consts.ERRORS.INVALID_VERSION_ID
        })
        return nil, consts.ERRORS.INVALID_VERSION_ID, issues
    end

    local history = registry.history()
    if not history then
        table.insert(issues, {
            id = "version:history",
            type = "error",
            message = consts.ERRORS.REGISTRY_HISTORY_UNAVAILABLE
        })
        return nil, consts.ERRORS.REGISTRY_HISTORY_UNAVAILABLE, issues
    end

    local version, err = history:get_version(tonumber(version_id) or 0)
    if not version then
        table.insert(issues, {
            id = "version:" .. version_id,
            type = "error",
            message = consts.ERRORS.VERSION_NOT_FOUND .. ": " .. version_id
        })
        return nil, consts.ERRORS.VERSION_NOT_FOUND .. ": " .. version_id, issues
    end

    return version_id, nil, issues
end

-- Plan the staged changes and let before_apply observers add operations that
-- must land in the same registry version, for example the security scope
-- updates for the policies that a module install brings. Without such
-- observers nothing is planned. A failed plan adds nothing: the apply then
-- reports the same error.
function M.prepare_before_apply(changes, changeset, request_id, user_id)
    if #observers.list_before_apply() == 0 then return {}, {} end
    local plan, plan_err = changes:plan()
    if not plan then
        log:warn("Changeset plan failed; before_apply observers skipped", {
            error = tostring(plan_err), request_id = request_id, user_id = user_id,
        })
        return {}, {}, nil, plan_err
    end
    local ops, warnings = observers.run_before_apply(changeset, plan.changes or {}, request_id, user_id)
    return ops, warnings, plan, nil
end

local function execute_changeset(changeset, options, request_id, user_id, reg)
    reg = reg or registry
    local expected_resolution, expected_err = plan_guard.parse_option(options and options.expected_resolution)
    if expected_err then
        return failed_result(expected_err:message(), expected_err:message(), request_id, user_id, {
            details = expected_err:details(),
        })
    end
    log:info("Executing changeset", {
        changeset_count = #changeset,
        options = options,
        request_id = request_id,
        user_id = user_id
    })

    local snapshot, err = reg.snapshot()
    if not snapshot then
        log:error("Failed to create registry snapshot", {
            error = err,
            request_id = request_id,
            user_id = user_id
        })
        return {
            success = false,
            message = "Failed to create registry snapshot",
            error = err or "Unknown error",
            request_id = request_id,
            user_id = user_id
        }
    end

    if options and options.expected_version ~= nil then
        local expected_version = tonumber(options.expected_version)
        if not expected_version or math.floor(expected_version) ~= expected_version then
            return failed_result("expected_version must be an integer", "expected_version must be an integer", request_id, user_id, {
                details = { code = "BAD_REQUEST" },
            })
        end
        local snap_ver = type(snapshot.version) == "function" and snapshot:version() or nil
        local current_version = snap_ver and tonumber(snap_ver:id()) or nil
        if current_version == nil or current_version ~= expected_version then
            local msg = "registry version moved from " .. tostring(expected_version)
                .. " to " .. tostring(current_version) .. " since the plan was computed"
            return failed_result(msg, msg, request_id, user_id, {
                details = {
                    code = plan_guard.CODE,
                    expected_version = expected_version,
                    current_version = current_version,
                },
            })
        end
    end

    local changes = snapshot:changes()
    if not changes then
        log:error("Failed to get changes object", {
            request_id = request_id,
            user_id = user_id
        })
        return {
            success = false,
            message = "Failed to get changes object from snapshot",
            error = "Changes object not available",
            request_id = request_id,
            user_id = user_id
        }
    end

    local function stage(op)
        local kind = op.kind
        local entry = op.entry

        if kind == consts.REGISTRY_OPERATIONS.CREATE then
            log:debug("Creating entry", {
                id = entry.id or (entry.namespace and entry.name and (entry.namespace .. ":" .. entry.name)),
                request_id = request_id,
                user_id = user_id
            })
            changes:create(entry)
        elseif kind == consts.REGISTRY_OPERATIONS.UPDATE then
            log:debug("Updating entry", {
                id = entry.id or (entry.namespace and entry.name and (entry.namespace .. ":" .. entry.name)),
                request_id = request_id,
                user_id = user_id
            })
            changes:update(entry)
        elseif kind == consts.REGISTRY_OPERATIONS.DELETE then
            local id = entry.id or (entry.namespace and entry.name and (entry.namespace .. ":" .. entry.name))
            log:debug("Deleting entry", {
                id = id,
                request_id = request_id,
                user_id = user_id
            })
            changes:delete(id)
        end
    end

    for _, op in ipairs(changeset) do stage(op) end

    local extra_ops, extra_warnings, plan, plan_err = M.prepare_before_apply(changes, changeset, request_id, user_id)
    for _, op in ipairs(extra_ops) do stage(op) end

    local needs_plan = options.validate_consumer_uses == true or expected_resolution ~= nil
    if needs_plan then
        -- Apply the exact native plan checked here, including observer ops.
        if (#extra_ops > 0 or not plan) and not plan_err then plan, plan_err = changes:plan() end
        if not plan then
            return failed_result("Failed to plan changes before apply: " .. tostring(plan_err), plan_err, request_id, user_id)
        end
        if expected_resolution then
            local actual_resolution, res_err = plan_guard.from_resolution(plan.resolution)
            if not actual_resolution then
                return failed_result(res_err:message(), res_err:message(), request_id, user_id, {
                    details = res_err:details(),
                    before_apply_warnings = extra_warnings,
                })
            end
            local drift_err = plan_guard.compare(expected_resolution, actual_resolution)
            if drift_err then
                return failed_result(drift_err:message(), drift_err:message(), request_id, user_id, {
                    details = drift_err:details(),
                    before_apply_warnings = extra_warnings,
                })
            end
        end
        if options.validate_consumer_uses == true then
            local state, state_err = snapshot:state()
            if not state then
                return failed_result("Failed to read registry snapshot before apply: " .. tostring(state_err), state_err, request_id, user_id)
            end
            local uses_err = consumer_uses.check(state, plan)
            if uses_err then
                return failed_result(uses_err:message(), uses_err, request_id, user_id, {
                    details = uses_err:details(),
                })
            end
        end
    end

    local version, err = changes:apply()
    if not version then
        if plan_guard.is_apply_drift(err) then
            local drift_err = plan_guard.apply_drift_error(err)
            return failed_result(drift_err:message(), drift_err:message(), request_id, user_id, {
                details = drift_err:details(),
                before_apply_warnings = extra_warnings,
            })
        end
        if err and tostring(err):find("no changes to apply") then
            log:info("No changes needed to be applied", {
                request_id = request_id,
                user_id = user_id
            })
            return {
                success = true,
                message = "No changes needed to be applied",
                request_id = request_id,
                user_id = user_id,
                before_apply_warnings = extra_warnings,
            }
        else
            log:error("Failed to apply changes", {
                error = err,
                request_id = request_id,
                user_id = user_id
            })
            return {
                success = false,
                message = "Failed to apply changes to registry",
                error = err or "Unknown error",
                request_id = request_id,
                user_id = user_id,
                before_apply_warnings = extra_warnings,
            }
        end
    end

    log:info("Successfully applied changeset", {
        version = version:id(),
        request_id = request_id,
        user_id = user_id
    })

    return {
        success = true,
        message = "Successfully applied changes to registry",
        version = version:id(),
        request_id = request_id,
        user_id = user_id,
        before_apply_ops = extra_ops,
        before_apply_warnings = extra_warnings,
    }
end

local function execute_version(version_id, options, request_id, user_id)
    log:info("Executing version application", {
        version_id = version_id,
        options = options,
        request_id = request_id,
        user_id = user_id
    })

    local history = registry.history()
    if not history then
        return {
            success = false,
            message = "Registry history unavailable",
            error = "Failed to get registry history",
            request_id = request_id,
            user_id = user_id
        }
    end

    local version, ver_err = history:get_version(tonumber(version_id) or 0)
    if not version then
        log:error("Failed to get registry version", {
            version_id = version_id,
            error = ver_err,
            request_id = request_id,
            user_id = user_id
        })
        return {
            success = false,
            message = "Failed to get registry version: " .. version_id,
            error = ver_err or "Unknown error",
            request_id = request_id,
            user_id = user_id
        }
    end

    local success, err = registry.apply_version(version)
    if not success then
        log:error("Failed to apply registry version", {
            version_id = version_id,
            error = err,
            request_id = request_id,
            user_id = user_id
        })
        return {
            success = false,
            message = "Failed to apply registry version: " .. version_id,
            error = err or "Unknown error",
            request_id = request_id,
            user_id = user_id
        }
    end

    log:info("Successfully applied registry version", {
        version_id = version_id,
        request_id = request_id,
        user_id = user_id
    })

    return {
        success = true,
        message = "Successfully applied registry version: " .. version_id,
        version = version_id,
        request_id = request_id,
        user_id = user_id
    }
end

local function run_post_processing(changeset, result, request_id, user_id)
    if not result.success then
        log:debug("Skipping post-processing for failed operation", {
            request_id = request_id,
            user_id = user_id
        })
        return nil
    end

    log:info("Running post-processing", {
        request_id = request_id,
        user_id = user_id,
        has_changeset = changeset ~= nil
    })

    return observers.run_observers(changeset or {}, result, request_id, user_id)
end

local function run(args, overrides)
    log:info("Starting changeset process")

    if not args then
        log:error("No arguments provided")
        return {
            success = false,
            message = consts.ERRORS.INVALID_ARGUMENTS,
            error = "Missing required arguments"
        }
    end

    local request_id = args.request_id
    local user_id = args.user_id

    if not request_id then
        log:warn("No request_id provided")
        request_id = "unknown"
    end

    log:info("Processing request", {
        request_id = request_id,
        user_id = user_id,
        has_changeset = args.changeset ~= nil,
        has_version_id = args.version_id ~= nil,
        options = args.options
    })

    local result
    local changeset = args.changeset
    local validation_details = {}
    local needs_baseline = args.version_id ~= nil
    local baseline_version
    local baseline_entries

    if needs_baseline then
        local version, version_err = registry.current_version()
        if not version then
            return failed_result("Failed to capture registry baseline", version_err,
                request_id, user_id)
        end
        baseline_version = version
        local entries, entries_err = snapshot_entries()
        if not entries then
            return failed_result("Failed to capture registry baseline entries", entries_err,
                request_id, user_id)
        end
        baseline_entries = entries
    end

    if args.changeset then
        local validated_changeset, err, issues = validate_changeset(args.changeset, request_id, args.options or {}, user_id)

        validation_details = issues or {}

        if not validated_changeset then
            log:error("Changeset validation failed", {
                error = err,
                request_id = request_id,
                user_id = user_id,
                issue_count = #validation_details
            })
            return {
                success = false,
                message = "Changeset validation failed",
                error = err,
                details = validation_details,
                options = args.options,
                user_id = user_id,
                request_id = request_id
            }
        end

        result = execute_changeset(validated_changeset, args.options or {}, request_id, user_id, overrides and overrides.registry)
        changeset = validated_changeset
        if result.before_apply_ops and #result.before_apply_ops > 0 then
            changeset = {}
            for _, op in ipairs(validated_changeset) do table.insert(changeset, op) end
            for _, op in ipairs(result.before_apply_ops) do table.insert(changeset, op) end
        end
        result.before_apply_ops = nil

    elseif args.version_id then
        local validated_version, err, issues = validate_version_id(tostring(args.version_id))

        validation_details = issues or {}

        if not validated_version then
            log:error("Version validation failed", {
                error = err,
                request_id = request_id,
                user_id = user_id
            })
            return {
                success = false,
                message = "Version validation failed",
                error = err,
                details = validation_details,
                options = args.options,
                user_id = user_id,
                request_id = request_id
            }
        end

        result = execute_version(validated_version, args.options or {}, request_id, user_id)

        -- Version application is a real entry changeset even though the caller
        -- supplied only a version id. Reconstruct that delta so state
        -- reconciliation and observers see the same operation that the
        -- registry applied.
        if result.success then
            local applied_entries, entries_err = snapshot_entries()
            if not applied_entries then
                local restored, restore_err = registry.apply_version(baseline_version)
                return failed_result("Applied registry version but could not inspect its entries", entries_err,
                    request_id, user_id, {
                        rollback = restored == true,
                        rollback_error = restore_err,
                    })
            end
            local version_changeset, delta_err = build_delta(baseline_entries, applied_entries)
            if not version_changeset then
                local restored, restore_err = registry.apply_version(baseline_version)
                return failed_result("Applied registry version but could not reconstruct its changeset", delta_err,
                    request_id, user_id, {
                        rollback = restored == true,
                        rollback_error = restore_err,
                    })
            end
            changeset = version_changeset
            result.is_version_operation = true
        end

    else
        log:error("Invalid arguments - requires changeset or version_id", {
            request_id = request_id,
            user_id = user_id
        })
        return {
            success = false,
            message = consts.ERRORS.INVALID_ARGUMENTS,
            error = "Must provide either changeset or version_id",
            details = {},
            request_id = request_id,
            user_id = user_id
        }
    end

    result.details = result.details or validation_details
    result.changeset = changeset

    local warnings = run_post_processing(changeset, result, request_id, user_id) or {}
    for _, warning in ipairs(result.before_apply_warnings or {}) do table.insert(warnings, warning) end
    result.before_apply_warnings = nil
    if #warnings > 0 then result.warnings = warnings end

    log:debug("Completed changeset process", {
        success = result.success,
        request_id = request_id,
        user_id = user_id
    })

    return result
end

M.run = function(args) return run(args) end
M._run_with = function(overrides, args) return run(args, overrides) end
return M
