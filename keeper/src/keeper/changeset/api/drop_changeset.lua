local http = require("http")

local client = require("client")
local admin_http = require("admin_http")
local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    local actor = admin_http.require_admin(res)
    if not actor then return end

    local changeset_id = req:param("id") or req:query("id")
    if not changeset_id or changeset_id == "" then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "workspace id is required" })
        return
    end

    local body = req:body_json() or {}

    local result, err = client.drop({
        changeset_id = changeset_id,
        reason       = body.reason or "dropped by " .. actor:id(),
    })
    if err then
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = err })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true, result = result })
end

return { handler = handler }
