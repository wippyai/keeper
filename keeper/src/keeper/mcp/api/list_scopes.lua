local http = require("http")

local auth = require("mcp_auth")
local policy = require("mcp_policy")
local admin_http = require("admin_http")

local function handler()
    local res = http.response()

    if not admin_http.require_admin(res) then return end

    local presets, presets_err = policy.list_presets()
    if presets_err then
        res:set_status(http.STATUS.INTERNAL_ERROR)
        res:write_json({ success = false, error = presets_err })
        return
    end

    res:set_status(http.STATUS.OK)
    res:write_json({
        success = true,
        scopes = policy.list_scopes(),
        presets = presets,
        config = {
            enabled = auth.enabled(),
            url = auth.public_url(),
            path = auth.path(),
        },
    })
end

return { handler = handler }
