local http = require("http")
local git_client = require("git_client")
local consts = require("git_consts")
local admin_http = require("admin_http")

local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end

    local cluster_id = req:param("id")
    local rec_id = req:param("rec_id")
    if not cluster_id or cluster_id == "" or not rec_id or rec_id == "" then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "cluster id and recommendation id required" })
        return
    end

    local body = req:body_json() or {}
    local state = body.state
    if not state or not consts.is_rec_state(state) then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = "state must be one of: open, acknowledged, fixed, split" })
        return
    end

    local result, err = git_client.update_recommendation(cluster_id, rec_id, state)
    if err then
        local status = err:find("unknown") and http.STATUS.NOT_FOUND or http.STATUS.INTERNAL_ERROR
        res:set_status(status)
        res:set_content_type(http.CONTENT.JSON)
        res:write_json({ success = false, error = err })
        return
    end

    res:set_status(http.STATUS.OK)
    res:set_content_type(http.CONTENT.JSON)
    res:write_json({ success = true,
        cluster_id = result.cluster_id,
        recommendation_id = result.recommendation_id,
        state = result.state })
end

return { handler = handler }
