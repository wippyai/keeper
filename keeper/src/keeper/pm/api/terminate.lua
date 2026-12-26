local http = require("http")
local process = require("process")
local logger = require("logger")
local admin_http = require("admin_http")
local log = logger:named("keeper.pm.api.terminate")
local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local body = req:body_json()
    if not body or not body.pid then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "missing pid in request body" })
        return
    end

    local ok, err = process.terminate(tostring(body.pid))
    if err then
        log:error("failed to terminate process", { pid = tostring(body.pid), error = tostring(err) })
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "Failed to terminate process" })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true, pid = body.pid, terminated = ok })
end

return { handler = handler }
