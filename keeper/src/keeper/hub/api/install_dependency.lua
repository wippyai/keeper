local http = require("http")
local api_http = require("api_http")
local install_request = require("install_request")

local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    local actor = api_http.require_admin_actor(res)
    if not actor then return end

    local wait, wait_err = install_request.wait_duration(req:query("wait_seconds"))
    if wait_err then
        api_http.write_error(res, "BAD_REQUEST", wait_err)
        return
    end

    install_request.respond(res, req:body(), { actor_id = actor:id(), authorize_components = true }, nil, wait)
end

return { handler = handler }
