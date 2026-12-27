local json = require("json")
local crypto = require("crypto")
local sql = require("sql")
local time = require("time")
local hash = require("hash")
local logger = require("logger")
local consts = require("mcp_consts")
local collections = require("mcp_collections")

local log = logger:named("keeper.mcp.tokens")
local tokens = {}

-- access_mode values:
--   "any"        — full trait catalog + all tools (root)
--   "traits"     — traits matching trait_filter are activatable; tool surface
--                  derives from active traits
--   "tools_only" — direct tool catalog filtered by tool_filter, no trait layer
--
-- trait_filter / tool_filter shape (see consts.lua):
--   nil  -> no restriction
--   { namespaces, tags_any, tags_all, include_ids, exclude_ids }
--
-- DB columns `available_traits` / `available_tools` hold the serialized filter
-- JSON (object or null); the literal-allowlist semantics they once carried
-- are gone.
local VALID_ACCESS_MODES = { any = true, traits = true, tools_only = true }
local DEFAULT_SESSION_TTL_SECONDS = 7 * 86400
local DEFAULT_TOKEN_AUDIT_TTL_SECONDS = 30 * 86400
local DEFAULT_PRUNE_LIMIT = 500
local MAX_PRUNE_LIMIT = 500
local PRUNE_CHUNK_SIZE = 100
local DEFAULT_TOUCH_MIN_AGE_SECONDS = 3600

-- Raw bearer tokens never sit in the DB. Every column keyed by `token`
-- (keeper_mcp_tokens.token, keeper_mcp_session_state.token) stores the
-- sha256 of the raw value; clients keep sending the raw token and lookups
-- hash it on the way in. Raw value is shown exactly once on create.
local function digest(raw)
    if raw == nil or raw == "" then return nil, "token required" end
    local d, err = hash.sha256(raw)
    if err then return nil, "hash failed: " .. tostring(err) end
    return d, nil
end
tokens.digest = digest

local function bytes_to_hex(bytes)
    local out = {}
    for i = 1, #bytes do
        out[i] = string.format("%02x", string.byte(bytes, i))
    end
    return table.concat(out)
end

local function generate_raw_token()
    local bytes, err = crypto.random.bytes(32)
    if err then return nil, "Failed to generate random token bytes: " .. tostring(err) end
    return "wkmcp_" .. bytes_to_hex(bytes), nil
end
tokens.generate_raw_token = generate_raw_token

local function encode_value(v)
    if v == nil then return nil end
    return json.encode(v)
end

local function decode_value(s, default)
    if not s or s == "" then return default end
    return json.decode(s)
end

local function truthy(v)
    return v == true or v == 1 or v == "1"
end

-- active reports whether a token row still authenticates at now, and why
-- not: the one rule validation and the token listing share.
local function active(row, now)
    if truthy(row.revoked) then return false, "Token revoked" end
    if row.expires_at and row.expires_at > 0 and row.expires_at < now then
        return false, "Token expired"
    end
    return true, nil
end

local function row_to_session(row)
    if not row then return nil end
    local access_mode = row.access_mode
    if not access_mode or access_mode == "" then access_mode = "tools_only" end

    local scopes, scopes_err = collections.decode(row.scopes)
    if scopes_err then return nil, "Invalid token scopes: " .. tostring(scopes_err) end
    local active, active_err = collections.decode(row.default_active)
    if active_err then return nil, "Invalid token default_active: " .. tostring(active_err) end
    local trait_filter, trait_err = decode_value(row.available_traits, nil)
    if trait_err then return nil, "Invalid token trait_filter: " .. tostring(trait_err) end
    local tool_filter, tool_err = decode_value(row.available_tools, nil)
    if tool_err then return nil, "Invalid token tool_filter: " .. tostring(tool_err) end

    return {
        token = nil,           -- raw value known only to the client; injected by tokens.get
        token_hash = row.token,
        label = row.label,
        identity = row.identity,
        scopes = scopes,
        access_mode = access_mode,
        trait_filter = trait_filter,
        tool_filter = tool_filter,
        default_active = active,
        issued_by = row.issued_by,
        created_at = row.created_at,
        expires_at = row.expires_at,
        revoked_at = row.revoked_at,
        revoked_by = row.revoked_by,
    }
end

function tokens.create(params)
    local access_mode = params.access_mode or "tools_only"
    if not VALID_ACCESS_MODES[access_mode] then
        return nil, "invalid access_mode: " .. tostring(access_mode)
    end

    local scopes, scopes_err = collections.strings(params.scopes)
    if scopes_err then return nil, "Invalid token scopes: " .. tostring(scopes_err) end
    local active, active_err = collections.strings(params.default_active)
    if active_err then return nil, "Invalid token default_active: " .. tostring(active_err) end

    local raw_token, uerr = generate_raw_token()
    if uerr then return nil, uerr end
    local token_hash, herr = digest(raw_token)
    if herr then return nil, herr end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return nil, "Database error: " .. tostring(db_err) end

    local now = time.now():unix()
    local expires = params.expires_at or 0
    local issued_by = params.issued_by or params.identity or ""

    local _, exec_err = sql.builder.insert("keeper_mcp_tokens")
        :set_map({
            token = token_hash,
            label = params.label or "",
            identity = params.identity or "root",
            scopes = encode_value(scopes),
            access_mode = access_mode,
            available_traits = encode_value(params.trait_filter),
            available_tools = encode_value(params.tool_filter),
            default_active = encode_value(active),
            issued_by = issued_by,
            created_at = now,
            expires_at = expires,
            revoked = 0,
        })
        :run_with(db)
        :exec()
    db:release()

    if exec_err then return nil, "Insert failed: " .. tostring(exec_err) end

    return {
        token = raw_token,
        label = params.label or "",
        identity = params.identity or "root",
        scopes = scopes,
        access_mode = access_mode,
        trait_filter = params.trait_filter,
        tool_filter = params.tool_filter,
        default_active = active,
        issued_by = issued_by,
        created_at = now,
        expires_at = params.expires_at,
    }, nil
end

function tokens.get(raw_token)
    local token_hash, herr = digest(raw_token)
    if herr then return nil, herr end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return nil, "Database error: " .. tostring(db_err) end

    local rows, query_err = sql.builder.select(
            "token", "label", "identity", "scopes", "access_mode", "available_traits", "available_tools",
            "default_active", "issued_by", "created_at", "expires_at", "revoked", "revoked_at", "revoked_by"
        )
        :from("keeper_mcp_tokens")
        :where("token = ?", token_hash)
        :run_with(db)
        :query()
    db:release()

    if query_err then return nil, "Query failed: " .. tostring(query_err) end
    if not rows or #rows == 0 then return nil end

    local row = rows[1]
    local _, inactive_reason = active(row, time.now():unix())
    if inactive_reason then return nil, inactive_reason end

    local session, session_err = row_to_session(row)
    if session_err then return nil, session_err end
    -- Callers (handler, dispatch, broker naming) key everything off session.token.
    -- Return the caller's raw value so downstream keys (session_state, SSE
    -- broker name) match across requests from the same bearer.
    session.token = raw_token
    return session, nil
end

function tokens.list()
    local db, db_err = sql.get(consts.db_id())
    if db_err then return nil, "Database error: " .. tostring(db_err) end

    local rows, query_err = db:query([[
        SELECT token, label, identity, scopes, access_mode, available_traits, available_tools,
               default_active, issued_by, created_at, expires_at, revoked, revoked_at, revoked_by
        FROM keeper_mcp_tokens ORDER BY created_at DESC
    ]])
    db:release()

    if query_err then return nil, "Query failed: " .. tostring(query_err) end

    local result = {}
    local now = time.now():unix()
    for _, row in ipairs(rows or {}) do
        local entry, entry_err = row_to_session(row)
        if entry_err then return nil, entry_err end
        entry.revoked = truthy(row.revoked)
        entry.active = (active(row, now))
        table.insert(result, entry)
    end
    return result, nil
end

local function rollback_tx(tx, context)
    local _, rb_err = tx:rollback()
    if rb_err then
        log:warn("MCP token transaction rollback failed", {
            context = context,
            error = tostring(rb_err),
        })
    end
end

local function affected_count(res)
    if type(res) ~= "table" and type(res) ~= "userdata" then
        return nil, "database exec returned invalid result metadata"
    end
    local n = tonumber(res.rows_affected)
    if not n or n ~= n or n < 0 or math.floor(n) ~= n then
        return nil, "database exec returned invalid rows_affected: " .. tostring(res.rows_affected)
    end
    return n, nil
end

-- Revoke by hashed identifier (as surfaced by tokens.list). Raw tokens are
-- never recoverable from the DB, so the admin surface identifies rows by
-- their hash.
function tokens.revoke(token_hash, revoked_by)
    if not token_hash or token_hash == "" then
        return nil, "token hash required"
    end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return nil, "Database error: " .. tostring(db_err) end

    local tx, tx_err = db:begin()
    if tx_err then
        db:release()
        return nil, "Revoke failed: " .. tostring(tx_err)
    end

    local now = time.now():unix()
    local result, exec_err = sql.builder.update("keeper_mcp_tokens")
        :set_map({ revoked = 1, revoked_at = now, revoked_by = revoked_by or "" })
        :where("token = ?", token_hash)
        :run_with(tx)
        :exec()

    if exec_err then
        rollback_tx(tx, "revoke.update")
        db:release()
        return nil, "Revoke failed: " .. tostring(exec_err)
    end
    local rev_affected, rev_count_err = affected_count(result)
    if rev_count_err then
        rollback_tx(tx, "revoke.rows_affected")
        db:release()
        return nil, "Revoke failed: " .. rev_count_err
    end
    if rev_affected == 0 then
        rollback_tx(tx, "revoke.not_found")
        db:release()
        return false, "token not found"
    end

    local _, del_err = sql.builder.delete("keeper_mcp_session_state")
        :where("token = ?", token_hash)
        :run_with(tx)
        :exec()
    if del_err then
        rollback_tx(tx, "revoke.delete_state")
        db:release()
        return nil, "Revoke session cleanup failed: " .. tostring(del_err)
    end

    local _, commit_err = tx:commit()
    db:release()
    if commit_err then return nil, "Revoke commit failed: " .. tostring(commit_err) end
    return true, nil
end

local function normalize_ttl(value, default)
    if value == nil then return default, nil end
    local n = tonumber(value)
    if not n or n ~= n or n < 0 then
        return nil, "invalid ttl"
    end
    return math.floor(n), nil
end

local function normalize_limit(value)
    local n = math.floor(tonumber(value) or DEFAULT_PRUNE_LIMIT)
    if n < 1 then return DEFAULT_PRUNE_LIMIT end
    if n > MAX_PRUNE_LIMIT then return MAX_PRUNE_LIMIT end
    return n
end

local function touch_session_state_on_db(db, key, session_id, min_age, now)
    local res, exec_err = sql.builder.update("keeper_mcp_session_state")
        :set_map({ updated_at = now })
        :where("token = ? AND session_id = ? AND updated_at <= ?", key, session_id, now - min_age)
        :run_with(db)
        :exec()
    if exec_err then return false, "Touch failed: " .. tostring(exec_err) end
    local count, count_err = affected_count(res)
    if count_err then return false, "Touch failed: " .. count_err end
    return count > 0, nil
end

local function ensure_token_writable(tx, db, key, now)
    local builder = sql.builder.select("revoked", "expires_at")
        :from("keeper_mcp_tokens")
        :where("token = ?", key)
    if db and type(db.type) == "function" and db:type() == "postgres" then
        builder = builder:suffix("FOR SHARE")
    end
    local rows, qerr = builder:run_with(tx):query()
    if qerr then return false, "Token state check failed: " .. tostring(qerr) end
    if not rows or #rows == 0 then
        return false, "token not found"
    end
    local row = rows[1]
    if tonumber(row.revoked or 0) == 1 then
        return false, "token revoked"
    end
    local exp = tonumber(row.expires_at or 0)
    if exp and exp > 0 and exp < now then
        return false, "token expired"
    end
    return true, nil
end

local function delete_session_batch(db, rows, extra_where, extra_args)
    local deleted = 0
    for start_idx = 1, #rows, PRUNE_CHUNK_SIZE do
        local end_idx = math.min(start_idx + PRUNE_CHUNK_SIZE - 1, #rows)
        local args = {}
        local key_clause
        if start_idx == end_idx then
            key_clause = "token = ? AND session_id = ?"
            args[1] = rows[start_idx].token
            args[2] = rows[start_idx].session_id
        else
            local tuples = {}
            for i = start_idx, end_idx do
                table.insert(tuples, "(?, ?)")
                table.insert(args, rows[i].token)
                table.insert(args, rows[i].session_id)
            end
            key_clause = "(token, session_id) IN (" .. table.concat(tuples, ", ") .. ")"
        end
        for _, arg in ipairs(extra_args) do
            table.insert(args, arg)
        end
        local res, del_err = sql.builder.delete("keeper_mcp_session_state")
            :where(key_clause .. " AND " .. extra_where, unpack(args))
            :run_with(db)
            :exec()
        if del_err then return deleted, del_err end
        local count, count_err = affected_count(res)
        if count_err then return deleted, count_err end
        deleted = deleted + count
    end
    return deleted, nil
end

local function delete_token_batch(db, rows, extra_where, extra_args)
    local deleted = 0
    for start_idx = 1, #rows, PRUNE_CHUNK_SIZE do
        local end_idx = math.min(start_idx + PRUNE_CHUNK_SIZE - 1, #rows)
        local placeholders = {}
        local args = {}
        for i = start_idx, end_idx do
            table.insert(placeholders, "?")
            table.insert(args, rows[i].token)
        end
        for _, arg in ipairs(extra_args) do
            table.insert(args, arg)
        end
        local where_clause = "token IN (" .. table.concat(placeholders, ", ") .. ") AND " .. extra_where
        local res, del_err = sql.builder.delete("keeper_mcp_tokens")
            :where(where_clause, unpack(args))
            :run_with(db)
            :exec()
        if del_err then return deleted, del_err end
        local count, count_err = affected_count(res)
        if count_err then return deleted, count_err end
        deleted = deleted + count
    end
    return deleted, nil
end

-- Prune stale MCP session state and aged-out revoked/expired token audit rows
-- in bounded, chunked batches (PRUNE_CHUNK_SIZE = 100). Identical across
-- SQLite and PostgreSQL. Preserves active unexpired non-revoked tokens, default
-- session_id = '' rows of active tokens, fresh transport sessions, and
-- revoked/expired tokens within token_audit_ttl_seconds.
function tokens.prune_stale(opts)
    opts = opts or {}

    local session_ttl, sttl_err = normalize_ttl(opts.session_ttl_seconds, DEFAULT_SESSION_TTL_SECONDS)
    if sttl_err then return nil, "invalid session_ttl_seconds" end

    local audit_ttl, attl_err = normalize_ttl(opts.token_audit_ttl_seconds, DEFAULT_TOKEN_AUDIT_TTL_SECONDS)
    if attl_err then return nil, "invalid token_audit_ttl_seconds" end

    local now_unix = opts.now_unix ~= nil and math.floor(tonumber(opts.now_unix) or -1) or time.now():unix()
    if now_unix < 0 then return nil, "invalid now_unix" end

    local limit = normalize_limit(opts.limit)
    local session_cutoff = now_unix - session_ttl
    local audit_cutoff = now_unix - audit_ttl

    local db, db_err = sql.get(consts.db_id())
    if db_err then return nil, "Database error: " .. tostring(db_err) end

    -- Step A: orphaned session state (missing token, revoked, or expired).
    local orphan_rows, orphan_err = sql.builder.select("s.token", "s.session_id")
        :from("keeper_mcp_session_state s")
        :left_join("keeper_mcp_tokens t ON t.token = s.token")
        :where("(t.token IS NULL OR t.revoked = 1 OR (t.expires_at IS NOT NULL AND t.expires_at > 0 AND t.expires_at < ?))", now_unix)
        :order_by("s.updated_at ASC")
        :limit(limit)
        :run_with(db)
        :query()
    if orphan_err then
        db:release()
        return nil, "Prune orphaned sessions query failed: " .. tostring(orphan_err)
    end

    local orphaned_sessions, orphan_del_err = delete_session_batch(
        db,
        orphan_rows or {},
        "NOT EXISTS (SELECT 1 FROM keeper_mcp_tokens t WHERE t.token = keeper_mcp_session_state.token AND t.revoked = 0 AND (t.expires_at IS NULL OR t.expires_at = 0 OR t.expires_at >= ?))",
        { now_unix }
    )
    if orphan_del_err then
        db:release()
        return nil, "Prune orphaned sessions delete failed: " .. tostring(orphan_del_err)
    end

    -- Step B: idle transport sessions only (never touch session_id = '' trait rows,
    -- and never prune a session with a live SSE broker when is_live_session is provided).
    local idle_rows, idle_err = sql.builder.select("token", "session_id")
        :from("keeper_mcp_session_state")
        :where("session_id <> '' AND updated_at <= ?", session_cutoff)
        :order_by("updated_at ASC")
        :limit(limit)
        :run_with(db)
        :query()
    if idle_err then
        db:release()
        return nil, "Prune idle sessions query failed: " .. tostring(idle_err)
    end

    local idle_candidates = {}
    local is_live = type(opts.is_live_session) == "function" and opts.is_live_session or nil
    for _, row in ipairs(idle_rows or {}) do
        if is_live and is_live(row.token, row.session_id) then
            -- Refresh live SSE session liveness so it leaves the stale queue and
            -- cannot starve subsequent idle sessions past LIMIT.
            local _, live_touch_err = touch_session_state_on_db(db, row.token, row.session_id, 0, now_unix)
            if live_touch_err then
                db:release()
                return nil, "Prune live session refresh failed: " .. tostring(live_touch_err)
            end
        else
            table.insert(idle_candidates, row)
        end
    end

    local idle_sessions, idle_del_err = delete_session_batch(
        db,
        idle_candidates,
        "session_id <> '' AND updated_at <= ?",
        { session_cutoff }
    )
    if idle_del_err then
        db:release()
        return nil, "Prune idle sessions delete failed: " .. tostring(idle_del_err)
    end

    -- Step C: aged-out revoked or expired tokens whose session state is gone.
    -- Revocation takes precedence over expiration so a recently revoked token
    -- with an older expires_at keeps its full token_audit_ttl_seconds window.
    local token_rows, tok_err = sql.builder.select("token")
        :from("keeper_mcp_tokens")
        :where("((revoked = 1 AND COALESCE(revoked_at, created_at) <= ?) OR (revoked = 0 AND expires_at IS NOT NULL AND expires_at > 0 AND expires_at <= ?))",
            audit_cutoff, audit_cutoff)
        :order_by("created_at ASC")
        :limit(limit)
        :run_with(db)
        :query()
    if tok_err then
        db:release()
        return nil, "Prune retired tokens query failed: " .. tostring(tok_err)
    end

    local retired_tokens, tok_del_err = delete_token_batch(
        db,
        token_rows or {},
        "((revoked = 1 AND COALESCE(revoked_at, created_at) <= ?) OR (revoked = 0 AND expires_at IS NOT NULL AND expires_at > 0 AND expires_at <= ?)) AND NOT EXISTS (SELECT 1 FROM keeper_mcp_session_state s WHERE s.token = keeper_mcp_tokens.token)",
        { audit_cutoff, audit_cutoff }
    )
    if tok_del_err then
        db:release()
        return nil, "Prune retired tokens delete failed: " .. tostring(tok_del_err)
    end

    db:release()
    return {
        orphaned_sessions = orphaned_sessions,
        idle_sessions = idle_sessions,
        retired_tokens = retired_tokens,
    }, nil
end

-- Trait activation remains credential-scoped, in the unassigned session row.
-- Transport context uses a separate row for each validated session ID.

-- Returns (active_traits, err). A `nil` active_traits value (with no err)
-- signals "no persisted state for this token" so callers can fall back to
-- default_active. An empty array means the caller explicitly cleared the set.
function tokens.get_active_traits(raw_token)
    local key, herr = digest(raw_token)
    if herr then return nil, herr end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return nil, "Database error: " .. tostring(db_err) end

    local rows, query_err = sql.builder.select("active_traits")
        :from("keeper_mcp_session_state")
        :where("token = ? AND session_id = ?", key, "")
        :run_with(db)
        :query()
    db:release()

    if query_err then return nil, "Query failed: " .. tostring(query_err) end
    if not rows or #rows == 0 then return nil, nil end

    return collections.decode(rows[1].active_traits)
end

function tokens.set_active_traits(raw_token, trait_ids)
    local key, herr = digest(raw_token)
    if herr then return false, herr end

    local active, active_err = collections.strings(trait_ids)
    if active_err then return false, active_err end
    local payload, encode_err = json.encode(active)
    if encode_err then return false, encode_err end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return false, "Database error: " .. tostring(db_err) end
    local tx, tx_err = db:begin()
    if tx_err then
        db:release()
        return false, "Upsert failed: " .. tostring(tx_err)
    end
    local now = time.now():unix()

    local writable, write_err = ensure_token_writable(tx, db, key, now)
    if not writable then
        rollback_tx(tx, "set_active_traits.guard")
        db:release()
        return false, write_err
    end

    local _, exec_err = sql.builder.insert("keeper_mcp_session_state")
        :set_map({ token = key, session_id = "", active_traits = payload, updated_at = now })
        :suffix("ON CONFLICT(token, session_id) DO UPDATE SET active_traits = excluded.active_traits, updated_at = excluded.updated_at")
        :run_with(tx)
        :exec()
    if exec_err then
        rollback_tx(tx, "set_active_traits.upsert")
        db:release()
        return false, "Upsert failed: " .. tostring(exec_err)
    end

    local _, commit_err = tx:commit()
    db:release()
    if commit_err then return false, "Upsert commit failed: " .. tostring(commit_err) end
    return true, nil
end

function tokens.clear_active_traits(token)
    return tokens.set_active_traits(token, {})
end

-- Read and mutate the branch/changeset binding in one SQL statement per operation.
local function read_context(raw_token, session_id)
    local key, herr = digest(raw_token)
    if herr then return nil, herr end
    local db, db_err = sql.get(consts.db_id())
    if db_err then return nil, "Database error: " .. tostring(db_err) end
    local rows, query_err = sql.builder.select("overlay_branch", "changeset_id", "updated_at")
        :from("keeper_mcp_session_state")
        :where("token = ? AND session_id = ?", key, session_id)
        :run_with(db):query()
    if query_err then
        db:release()
        return nil, "Query failed: " .. tostring(query_err)
    end
    local row = rows and rows[1] or {}
    if session_id ~= "" and row.updated_at ~= nil then
        local updated_at = tonumber(row.updated_at)
        local now = time.now():unix()
        if updated_at and updated_at <= now - DEFAULT_TOUCH_MIN_AGE_SECONDS then
            local _, touch_err = touch_session_state_on_db(db, key, session_id, DEFAULT_TOUCH_MIN_AGE_SECONDS, now)
            if touch_err then
                log:warn("failed to refresh MCP session state liveness on context read", {
                    session_id = session_id,
                    error = tostring(touch_err),
                })
            end
        end
    end
    db:release()
    return {
        overlay_branch = row.overlay_branch ~= "" and row.overlay_branch or nil,
        changeset_id = row.changeset_id ~= "" and row.changeset_id or nil,
    }, nil
end

local function update_context(raw_token, session_id, set, delete)
    local key, herr = digest(raw_token)
    if herr then return false, herr end
    local now = time.now():unix()
    local set_map = { updated_at = now }
    local values = { token = key, session_id = session_id, updated_at = now }
    local updates = {}
    for _, field in ipairs({ "overlay_branch", "changeset_id" }) do
        local value = type(set) == "table" and set[field] or nil
        local remove = false
        for _, name in ipairs(type(delete) == "table" and delete or {}) do
            if name == field then remove = true end
        end
        if remove or value ~= nil then
            local val = not remove and value or sql.NULL
            values[field] = val
            set_map[field] = val
            table.insert(updates, field .. " = excluded." .. field)
        end
    end
    if #updates == 0 then return true, nil end
    table.insert(updates, "updated_at = excluded.updated_at")
    local db, db_err = sql.get(consts.db_id())
    if db_err then return false, "Database error: " .. tostring(db_err) end
    local tx, tx_err = db:begin()
    if tx_err then
        db:release()
        return false, "Upsert failed: " .. tostring(tx_err)
    end
    local writable, write_err = ensure_token_writable(tx, db, key, now)
    if not writable then
        rollback_tx(tx, "update_context.guard")
        db:release()
        return false, write_err
    end
    if session_id ~= "" then
        -- Transport sessions are created on initialize and deleted on DELETE.
        -- Using UPDATE (never INSERT) prevents an in-flight tool call from
        -- resurrecting a deleted session row after DELETE commits.
        local res, exec_err = sql.builder.update("keeper_mcp_session_state")
            :set_map(set_map)
            :where("token = ? AND session_id = ?", key, session_id)
            :run_with(tx):exec()
        if exec_err then
            rollback_tx(tx, "update_context.update")
            db:release()
            return false, "Update failed: " .. tostring(exec_err)
        end
        local cnt, cnt_err = affected_count(res)
        if cnt_err then
            rollback_tx(tx, "update_context.rows_affected")
            db:release()
            return false, "Update failed: " .. cnt_err
        end
        if cnt == 0 then
            rollback_tx(tx, "update_context.not_found")
            db:release()
            return false, "MCP session not found"
        end
    else
        local _, exec_err = sql.builder.insert("keeper_mcp_session_state")
            :set_map(values)
            :suffix("ON CONFLICT(token, session_id) DO UPDATE SET " .. table.concat(updates, ", "))
            :run_with(tx):exec()
        if exec_err then
            rollback_tx(tx, "update_context.upsert")
            db:release()
            return false, "Upsert failed: " .. tostring(exec_err)
        end
    end
    local _, commit_err = tx:commit()
    db:release()
    if commit_err then return false, "Upsert commit failed: " .. tostring(commit_err) end
    return true, nil
end

local function valid_session_id(id)
    return type(id) == "string" and #id == 64 and not id:find("[^0-9a-f]")
end

function tokens.init_session_state(raw_token, session_id)
    if not valid_session_id(session_id) then return false, "MCP session ID required" end
    local key, herr = digest(raw_token)
    if herr then return false, herr end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return false, "Database error: " .. tostring(db_err) end
    local tx, tx_err = db:begin()
    if tx_err then
        db:release()
        return false, "Session state init failed: " .. tostring(tx_err)
    end
    local now = time.now():unix()
    local writable, write_err = ensure_token_writable(tx, db, key, now)
    if not writable then
        rollback_tx(tx, "init_session_state.guard")
        db:release()
        return false, write_err
    end
    local _, exec_err = sql.builder.insert("keeper_mcp_session_state")
        :set_map({ token = key, session_id = session_id, updated_at = now })
        :suffix("ON CONFLICT(token, session_id) DO NOTHING")
        :run_with(tx):exec()
    if exec_err then
        rollback_tx(tx, "init_session_state.insert")
        db:release()
        return false, "Session state init failed: " .. tostring(exec_err)
    end
    local _, commit_err = tx:commit()
    db:release()
    if commit_err then return false, "Session state init commit failed: " .. tostring(commit_err) end
    return true, nil
end

function tokens.get_session_context(raw_token, session_id)
    if not valid_session_id(session_id) then return nil, "MCP session ID required" end
    return read_context(raw_token, session_id)
end

function tokens.update_session_context(raw_token, session_id, set, delete)
    if not valid_session_id(session_id) then return false, "MCP session ID required" end
    return update_context(raw_token, session_id, set, delete)
end

function tokens.delete_session_state(raw_token, session_id)
    if not valid_session_id(session_id) then return false, "MCP session ID required" end
    local key, herr = digest(raw_token)
    if herr then return false, herr end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return false, "Database error: " .. tostring(db_err) end

    local _, exec_err = sql.builder.delete("keeper_mcp_session_state")
        :where("token = ? AND session_id = ?", key, session_id)
        :run_with(db)
        :exec()
    db:release()

    if exec_err then return false, "Delete failed: " .. tostring(exec_err) end
    return true, nil
end

function tokens.touch_session_state(raw_token, session_id, min_age_seconds, now_unix)
    if not valid_session_id(session_id) then return false, "MCP session ID required" end
    local key, herr = digest(raw_token)
    if herr then return false, herr end

    local min_age, age_err = normalize_ttl(min_age_seconds, DEFAULT_TOUCH_MIN_AGE_SECONDS)
    if age_err then return false, "invalid min_age_seconds" end

    local now = now_unix ~= nil and math.floor(tonumber(now_unix) or -1) or time.now():unix()
    if now < 0 then return false, "invalid now_unix" end

    local db, db_err = sql.get(consts.db_id())
    if db_err then return false, "Database error: " .. tostring(db_err) end

    local touched, touch_err = touch_session_state_on_db(db, key, session_id, min_age, now)
    db:release()
    if touch_err then return false, touch_err end
    return touched, nil
end

-- Existing credential-level accessors retain their unassigned state. Dispatch
-- uses only the transport binding and never inherits these legacy values.
function tokens.get_overlay_branch(raw_token)
    local binding, err = read_context(raw_token, "")
    if err then return nil, err end
    return binding.overlay_branch, nil
end

function tokens.set_overlay_branch(raw_token, branch)
    if branch == nil then return update_context(raw_token, "", nil, { "overlay_branch" }) end
    return update_context(raw_token, "", { overlay_branch = branch })
end

function tokens.clear_overlay_branch(raw_token)
    return tokens.set_overlay_branch(raw_token, nil)
end

function tokens.get_changeset_id(raw_token)
    local binding, err = read_context(raw_token, "")
    if err then return nil, err end
    return binding.changeset_id, nil
end

function tokens.set_changeset_id(raw_token, changeset_id)
    if changeset_id == nil then return update_context(raw_token, "", nil, { "changeset_id" }) end
    return update_context(raw_token, "", { changeset_id = changeset_id })
end

function tokens.clear_changeset_id(raw_token)
    return tokens.set_changeset_id(raw_token, nil)
end

return tokens
