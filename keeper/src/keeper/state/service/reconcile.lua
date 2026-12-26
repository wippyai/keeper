local registry = require("registry")
local sql = require("sql")
local logger = require("logger")
local consts = require("consts")
local schema = require("schema")
local state_ops = require("state_ops")
local materialize = require("materialize")

local log = logger:named("state.reconcile")

local M = {}

function M.edge_key(edge)
    return edge.source_id .. "|" .. edge.target_id .. "|" .. edge.edge_type
end
local edge_key = M.edge_key

function M.index_entries_by_chunks(entries)
    local entries_by_id = {}
    for _, entry in ipairs(entries) do
        local def_hash = nil
        local content_hash = nil

        if entry.chunks then
            for _, chunk in ipairs(entry.chunks) do
                if chunk.type == consts.CHUNK_TYPE.DEFINITION then
                    def_hash = chunk.hash
                elseif chunk.type == consts.CHUNK_TYPE.CONTENT then
                    content_hash = chunk.hash
                end
            end
        end

        entries_by_id[entry.id] = {
            id = entry.id,
            kind = entry.kind,
            definition_hash = def_hash,
            content_hash = content_hash,
        }
    end
    return entries_by_id
end
local index_entries_by_chunks = M.index_entries_by_chunks

function M.index_edges_by_key(edges)
    local edge_map = {}
    for _, edge in ipairs(edges) do
        edge_map[edge_key(edge)] = true
    end
    return edge_map
end
local index_edges_by_key = M.index_edges_by_key

function M.needs_update(materialized, state_entry)
    if state_entry.definition_hash ~= materialized.definition_hash then
        return true
    end
    if materialized.content_hash and state_entry.content_hash ~= materialized.content_hash then
        return true
    end
    return false
end
local needs_update = M.needs_update

local function deep_equal(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do
        local bv = b[k]
        if bv == nil then return false end
        if v ~= bv and not deep_equal(v, bv) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end

function M.entries_equal(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    if a.id ~= b.id or a.kind ~= b.kind then return false end
    if not deep_equal(a.meta, b.meta) then return false end
    if not deep_equal(a.data, b.data) then return false end
    return true
end
local entries_equal = M.entries_equal

function M.can_skip_unchanged(entry, prev_entry, state_entry)
    if not prev_entry or not state_entry or state_entry.definition_hash == nil then
        return false
    end
    if state_entry.content_hash == nil and materialize.has_content(entry) then
        return false
    end
    return entries_equal(prev_entry, entry)
end
local can_skip_unchanged = M.can_skip_unchanged

local function get_state_entries(db, branch)
    log:debug("Loading state entries", {branch = branch})

    local rows, err = db:query([[
        SELECT e.id, e.kind, c.chunk_type, c.content_hash
        FROM keeper_overlay_entries e
        LEFT JOIN keeper_overlay_chunks c ON c.entry_id = e.id AND c.branch = e.branch
        WHERE e.branch = ? AND e.deleted = 0
    ]], { branch })
    if err then
        log:error("Failed to read state entries", {error = err})
        return nil, err
    end

    local entries_by_id = {}
    local count = 0
    for _, row in ipairs(rows or {}) do
        local rec = entries_by_id[row.id]
        if not rec then
            rec = {
                id = row.id,
                kind = row.kind,
                definition_hash = nil,
                content_hash = nil,
            }
            entries_by_id[row.id] = rec
            count = count + 1
        end
        if row.chunk_type == consts.CHUNK_TYPE.DEFINITION then
            rec.definition_hash = row.content_hash
        elseif row.chunk_type == consts.CHUNK_TYPE.CONTENT then
            rec.content_hash = row.content_hash
        end
    end

    log:debug("State entries loaded", {count = count})

    return entries_by_id, nil, count
end

local function get_state_edges(db, branch)
    log:debug("Loading state edges", {branch = branch})

    local edges, err = db:query([[
        SELECT source_id, target_id, edge_type
        FROM keeper_overlay_edges
        WHERE branch = ?
    ]], { branch })
    if err then
        log:error("Failed to read state edges", {error = err})
        return nil, err
    end

    log:debug("State edges loaded", {count = #(edges or {})})

    return index_edges_by_key(edges or {}), nil
end

local function load_previous_entries(from_version, current_version)
    if type(from_version) ~= "number" or from_version <= 0 or from_version == current_version then
        return nil
    end
    if type(registry.snapshot_at) ~= "function" then
        return nil
    end
    local prev_snapshot, snap_err = registry.snapshot_at(from_version)
    if snap_err or not prev_snapshot then
        log:debug("Previous snapshot unavailable for delta reconcile; falling back to full scan", {
            from_version = from_version,
            error = snap_err,
        })
        return nil
    end
    local prev_entries, entries_err = prev_snapshot:entries()
    if entries_err or not prev_entries then
        log:debug("Failed to read previous snapshot entries; falling back to full scan", {
            from_version = from_version,
            error = entries_err,
        })
        return nil
    end
    local by_id = {}
    for _, entry in ipairs(prev_entries) do
        by_id[entry.id] = entry
    end
    return by_id
end

local function reconcile(args)
    log:debug("Starting state reconciliation")

    log:debug("Getting registry snapshot")
    local snapshot, err = registry.snapshot()
    if err then
        log:error("Failed to get registry snapshot", { error = err })
        return nil, err
    end

    log:debug("Getting registry entries")
    local registry_entries, err = snapshot:entries()
    if err then
        log:error("Failed to get registry entries", { error = err })
        return nil, err
    end

    local current_version = snapshot:version():id()
    log:debug("Retrieved registry entries", { count = #registry_entries, version = current_version })

    local db, db_err = sql.get(consts.DATABASE.RESOURCE_ID)
    if db_err then
        log:error("Failed to connect to database", { error = db_err })
        return nil, consts.ERRORS.DB_CONNECTION_FAILED .. ": " .. db_err
    end

    local _, schema_err = schema.ensure(db)
    if schema_err then
        db:release()
        log:error("Failed to ensure state schema", { error = schema_err })
        return nil, consts.ERRORS.DB_OPERATION_FAILED .. ": " .. schema_err
    end

    log:debug("Loading state entries from database")
    local state_entries, entries_err, state_count = get_state_entries(db, consts.BRANCH.MAIN)
    if entries_err then
        db:release()
        log:error("Failed to get state entries", { error = entries_err })
        return nil, entries_err
    end

    local from_version = type(args) == "table" and tonumber(args.from_version) or nil
    local prev_by_id = (state_count > 0) and load_previous_entries(from_version, current_version) or nil
    local state_edges = nil

    log:debug("Retrieved state entries", { count = state_count, delta = prev_by_id ~= nil })
    log:debug("Starting entry reconciliation", { total = #registry_entries })

    local commands = {}
    local stats = {
        created = 0,
        updated = 0,
        unchanged = 0,
        failed = 0
    }

    local registry_ids = {}
    local progress_interval = 100
    local last_progress = 0

    for i, entry in ipairs(registry_entries) do
        log:debug("Processing entry", { index = i, id = entry.id })

        if i - last_progress >= progress_interval then
            log:debug("Reconciliation progress", {
                processed = i,
                total = #registry_entries,
                percent = math.floor((i / #registry_entries) * 100),
                created = stats.created,
                updated = stats.updated,
                unchanged = stats.unchanged,
                failed = stats.failed
            })
            last_progress = i
        end

        registry_ids[entry.id] = true

        local state_entry = state_entries[entry.id]
        if prev_by_id and can_skip_unchanged(entry, prev_by_id[entry.id], state_entry) then
            stats.unchanged = stats.unchanged + 1
            goto continue
        end

        local materialized, mat_err = materialize.entry(entry)
        if not materialized then
            log:warn("Failed to materialize entry", { id = entry.id, error = mat_err })
            stats.failed = stats.failed + 1
            goto continue
        end

        if not state_entry then
            local cmd, cmd_err = materialize.to_set_command(materialized, consts.BRANCH.MAIN)
            if cmd then
                table.insert(commands, cmd)
                stats.created = stats.created + 1

                local edges = materialize.extract_edges(entry)
                local edge_commands = materialize.edges_to_commands(edges, consts.BRANCH.MAIN)
                for _, edge_cmd in ipairs(edge_commands) do
                    table.insert(commands, edge_cmd)
                end
            else
                log:warn("Failed to create command", { id = entry.id, error = cmd_err })
                stats.failed = stats.failed + 1
            end
        elseif needs_update(materialized, state_entry) then
            local cmd, cmd_err = materialize.to_set_command(materialized, consts.BRANCH.MAIN)
            if cmd then
                table.insert(commands, cmd)
                stats.updated = stats.updated + 1

                local edges = materialize.extract_edges(entry)
                local edge_commands = materialize.edges_to_commands(edges, consts.BRANCH.MAIN)
                for _, edge_cmd in ipairs(edge_commands) do
                    table.insert(commands, edge_cmd)
                end
            else
                log:warn("Failed to create update command", { id = entry.id, error = cmd_err })
                stats.failed = stats.failed + 1
            end
        else
            stats.unchanged = stats.unchanged + 1

            if state_edges == nil then
                local loaded_edges, edges_err = get_state_edges(db, consts.BRANCH.MAIN)
                if edges_err then
                    db:release()
                    log:error("Failed to get state edges", { error = edges_err })
                    return nil, edges_err
                end
                state_edges = loaded_edges
            end

            local edges = materialize.extract_edges(entry)
            for _, edge in ipairs(edges) do
                if not state_edges[edge_key(edge)] then
                    local edge_commands = materialize.edges_to_commands({ edge }, consts.BRANCH.MAIN)
                    for _, edge_cmd in ipairs(edge_commands) do
                        table.insert(commands, edge_cmd)
                    end
                end
            end
        end

        ::continue::
    end

    log:debug("Checking for deleted entries")

    for entry_id, _ in pairs(state_entries) do
        if not registry_ids[entry_id] then
            local cmd, cmd_err = materialize.to_delete_command(entry_id, consts.BRANCH.MAIN)
            if cmd then
                table.insert(commands, cmd)
                log:debug("Entry deleted from registry", { id = entry_id })
            else
                log:warn("Failed to create delete command", { id = entry_id, error = cmd_err })
            end
        end
    end

    log:debug("Reconciliation analysis complete", {
        total_commands = #commands,
        created = stats.created,
        updated = stats.updated,
        unchanged = stats.unchanged,
        failed = stats.failed
    })

    if #commands == 0 then
        db:release()
        log:debug("No changes to apply")
        return {
            success = true,
            changes_made = false,
            version = current_version,
            stats = stats
        }
    end

    local batch_size = 100
    local total_batches = math.ceil(#commands / batch_size)

    log:debug("Applying commands in batches", {
        total_commands = #commands,
        batch_size = batch_size,
        total_batches = total_batches
    })

    for i = 1, #commands, batch_size do
        local batch_end = math.min(i + batch_size - 1, #commands)
        local batch = {}
        for j = i, batch_end do
            table.insert(batch, commands[j])
        end

        local batch_num = math.floor((i - 1) / batch_size) + 1

        local tx, tx_err = db:begin()
        if tx_err then
            db:release()
            log:error("Failed to begin transaction", { batch = batch_num, error = tx_err })
            return nil, "Failed to begin transaction: " .. tx_err
        end

        local _, exec_err = state_ops.execute(tx, batch)
        if exec_err then
            tx:rollback()
            db:release()
            log:error("Batch execution failed", { batch = batch_num, error = exec_err })
            return nil, exec_err
        end

        local _, commit_err = tx:commit()
        if commit_err then
            tx:rollback()
            db:release()
            log:error("Batch commit failed", { batch = batch_num, error = commit_err })
            return nil, "Failed to commit transaction: " .. commit_err
        end

        log:debug("Batch applied", {
            batch = batch_num,
            total = total_batches,
            commands = #batch
        })
    end

    db:release()

    log:debug("Reconciliation completed successfully", stats)

    return {
        success = true,
        changes_made = true,
        version = current_version,
        stats = stats,
        commands_sent = #commands
    }
end

local function run(args)
    log:debug("State reconciliation worker starting")

    local result, err = reconcile(args)
    if err then
        log:error("Reconciliation failed", { error = err })
        return { success = false, error = err }
    end

    log:debug("Reconciliation worker exiting with result", {
        success = result.success,
        changes_made = result.changes_made
    })

    return result
end

M.run = run
return M
