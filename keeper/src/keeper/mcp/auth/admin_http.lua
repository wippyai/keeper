local http = require("http")
local security = require("security")

local mcp_auth = require("mcp_auth")

local M = {}

-- The caller of a Keeper endpoint when that caller is an active administrator.
-- Answers the request with 401 or 403 and returns nil for everybody else.
function M.require_admin(res)
    local actor = security.actor()
    if not actor then
        res:set_status(http.STATUS.UNAUTHORIZED)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, code = "UNAUTHORIZED", error = "Authentication required" })
        return nil
    end

    local ok, admin_err = mcp_auth.verify_admin_user(actor:id())
    if not ok then
        local status, payload = mcp_auth.admin_failure(admin_err)
        res:set_status(status)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json(payload)
        return nil
    end
    return actor
end

return M
