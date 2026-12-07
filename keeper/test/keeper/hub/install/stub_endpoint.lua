local http = require("http")
local install_request = require("install_request")

local function handler()
    local res = http.response()
    local req = http.request()
    local wait, wait_err = install_request.wait_duration(req:query("wait_seconds"))
    if wait_err then
        res:set_status(http.STATUS.BAD_REQUEST)
        res:write_json({ success = false, code = "BAD_REQUEST", error = wait_err })
        return
    end
    install_request.respond(res, req:body(), { actor_id = "hub-install-fixture" }, "app.hub_install:stub_worker", wait)
end

return { handler = handler }
