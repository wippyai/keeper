local http = require("http")

local token_store = require("mcp_tokens")
local admin_http = require("admin_http")

local function handler()
    local res = http.response()

    if not admin_http.require_admin(res) then return end

    local tokens, err = token_store.list()
    if err then
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:write_json({ success = false, error = err })
        return
    end

    -- Raw tokens are not recoverable after creation; expose the hash as token_id
    -- for revoke and a short display prefix for the UI.
    local masked = {}
    local active_count = 0
    for _, t in ipairs(tokens or {}) do
        if t.active then active_count = active_count + 1 end
        local token_id = t.token_hash
        table.insert(masked, {
            token = token_id and (token_id:sub(1, 8) .. "...") or "",
            token_id = token_id,
            label = t.label,
            identity = t.identity,
            issued_by = t.issued_by,
            access_mode = t.access_mode,
            scopes = t.scopes,
            trait_filter = t.trait_filter,
            tool_filter = t.tool_filter,
            default_active = t.default_active,
            created_at = t.created_at,
            expires_at = t.expires_at,
            revoked = t.revoked,
            active = t.active,
            revoked_at = t.revoked_at,
            revoked_by = t.revoked_by,
        })
    end

    res:set_status(http.STATUS.OK)
    res:write_json({ success = true, tokens = masked, count = #masked, active_count = active_count })
end

return { handler = handler }
