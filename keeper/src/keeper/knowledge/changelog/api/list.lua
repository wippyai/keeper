local http = require("http")

local changelog_repo = require("changelog_repo")
local admin_http = require("admin_http")
local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local entries, err = changelog_repo.list({
        namespace = req:query("namespace"),
        entry_id = req:query("entry_id"),
        op_type = req:query("op_type"),
        since = req:query("since"),
        limit = tonumber(req:query("limit")) or 100,
        offset = tonumber(req:query("offset")) or 0,
    })
    if err then
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = err })
        return
    end

    entries = entries or {}
    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true, entries = entries, count = #entries })
end

return { handler = handler }
