local http = require("http")
local hub = require("hub")
local api_http = require("api_http")
local admin_http = require("admin_http")

-- Answers a README request from the Hub SDK `sdk`; a failed Hub call answers with its error kind.
local function respond(req, res, sdk)
    local module_ref = req:query("module")
    if not module_ref or module_ref == "" then
        api_http.write_error(res, "BAD_REQUEST", "module query parameter is required")
        return
    end

    local opts = {}
    local version = req:query("version")
    if version and version ~= "" then opts.version = version end

    local result, call_err = sdk.modules.readme(module_ref, opts)
    if not result then
        api_http.write_service_error(res, call_err)
        return
    end

    api_http.write_ok(res, {
        content = result.content or "",
        filename = result.filename or "",
        version = result.version or version or "",
    })
end

local function handler()
    local res = http.response()
    local req = http.request()
    if not res or not req then return nil, "Failed to get HTTP context" end

    if not admin_http.require_admin(res) then return end
    respond(req, res, hub)
end

return { handler = handler, respond = respond }
