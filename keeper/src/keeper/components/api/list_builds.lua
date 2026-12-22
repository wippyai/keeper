local http = require("http")

local builds = require("builds")
local admin_http = require("admin_http")
local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local component_id = req:query("component_id")
    local limit = tonumber(req:query("limit")) or 50

    local rows, err = builds.list(component_id, limit)
    if not rows then
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = err or "list failed" })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true, builds = rows })
end

return { handler = handler }
