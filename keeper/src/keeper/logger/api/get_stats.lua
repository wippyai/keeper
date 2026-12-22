local http = require("http")

local logger_client = require("logger_client")
local admin_http = require("admin_http")
local function handler()
    local res = http.response()
    if not res then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local stats, err = logger_client.get_stats("5s")
    if err then
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = err })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true, stats = stats })
end

return { handler = handler }
