local http = require("http")

local scanner = require("scanner")
local admin_http = require("admin_http")
local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local result, err = scanner.scan()
    if not result then
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = err or "scan failed" })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true, applications = result.applications,
        widgets = result.widgets,
        kit_docs = result.kit_docs,
        scanned_at = result.scanned_at, })
end

return { handler = handler }
