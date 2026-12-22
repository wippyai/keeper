local http = require("http")
local gov_consts = require("gov_consts")
local admin_http = require("admin_http")

local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local body, parse_err = req:body_json()
    if parse_err or type(body) ~= "table" then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "Invalid JSON body" })
        return
    end

    local namespaces, err = gov_consts.set_managed_namespaces(body.managed_namespaces)
    if not namespaces then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = err or "Invalid managed namespaces" })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({
        success = true,
        managed_namespaces = namespaces,
        message = "Managed namespaces updated",
    })
end

return { handler = handler }
