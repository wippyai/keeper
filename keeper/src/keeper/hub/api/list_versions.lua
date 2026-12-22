local http = require("http")
local hub = require("hub")
local api_http = require("api_http")
local admin_http = require("admin_http")

-- Answers a version list request from the Hub SDK `sdk`; a failed Hub call answers with its error kind.
local function respond(req, res, sdk)
    local module_ref = req:query("module")
    if not module_ref or module_ref == "" then
        api_http.write_error(res, "BAD_REQUEST", "module query parameter is required")
        return
    end

    local page, page_size = api_http.pagination(req)

    local result, call_err = sdk.versions.list(module_ref, { page = page, page_size = page_size })
    if not result then
        api_http.write_service_error(res, call_err)
        return
    end

    api_http.write_ok(res, {
        items = result.items or {},
        total = result.total or 0,
        page = result.page or page,
        page_size = result.page_size or page_size,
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
