local http = require("http")
local env = require("env")
local logger = require("logger")
local admin_http = require("admin_http")
local log = logger:named("keeper.gov.env.api.set_variable")
local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end
    if not req:is_content_type(http.CONTENT.JSON) then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "Request must be application/json" })
        return
    end

    local body, perr = req:body_json()
    if perr then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "Invalid JSON request body" })
        return
    end

    if not body.key or body.key == "" then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "Missing required field: key" })
        return
    end
    if body.value == nil then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "Missing required field: value" })
        return
    end

    local ok, err = env.set(tostring(body.key), tostring(body.value))
    if not ok then
        log:error("failed to set environment variable", { key = tostring(body.key), error = tostring(err) })
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "Failed to set environment variable" })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true, message = "Environment variable set successfully",
        key = body.key, })
end

return { handler = handler }
