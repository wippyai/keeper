local http = require("http")
local gov_consts = require("gov_consts")
local admin_http = require("admin_http")

local function handler()
    local res = http.response()
    if not res then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local config = gov_consts.get_config()
    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({
        success = true,
        managed_namespaces = config.managed_namespaces,
        linter_level = config.linter_level,
        source_fs_id = config.source_fs_id,
        process_host = config.process_host,
        env_ids = gov_consts.ENV_IDS,
    })
end

return { handler = handler }
