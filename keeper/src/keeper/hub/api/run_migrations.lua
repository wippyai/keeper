local http = require("http")
local hub_service = require("hub_service")
local api_http = require("api_http")
local admin_http = require("admin_http")

local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    local actor = admin_http.require_admin(res)
    if not actor then return end

    local body, body_err = api_http.json_body(req)
    if not body then
        api_http.write_error(res, "BAD_REQUEST", body_err)
        return
    end

    local result, service_err = hub_service.run_migrations(body, { actor_id = actor:id() })
    if not result then
        api_http.write_service_error(res, service_err)
        return
    end
    api_http.write_ok(res, result)
end

return { handler = handler }
