local http = require("http")
local install_request = require("install_request")
local admin_http = require("admin_http")

local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    local actor = admin_http.require_admin(res)
    if not actor then return end

    install_request.respond(res, "uninstall", req:body(), { actor_id = actor:id() })
end

return { handler = handler }
