local http = require("http")
local hub = require("hub")
local api_http = require("api_http")
local admin_http = require("admin_http")

-- Answers a catalogue request from the Hub SDK `sdk`; a failed Hub call answers with its error kind.
local function respond(req, res, sdk)
    local query = req:query("q") or req:query("query")
    local page, page_size = api_http.pagination(req)

    local result, call_err
    if query and query ~= "" then
        result, call_err = sdk.modules.search(query, { page = page, page_size = page_size })
    else
        local opts = { page = page, page_size = page_size }
        local visibility = req:query("visibility")
        if visibility and visibility ~= "" then opts.visibility = visibility end
        local module_type = req:query("type")
        if module_type and module_type ~= "" then opts.type = module_type end
        local sort_order = req:query("sort")
        if sort_order and sort_order ~= "" then opts.sort_order = sort_order end
        result, call_err = sdk.modules.list(opts)
    end

    if not result then
        api_http.write_service_error(res, call_err)
        return
    end

    api_http.write_ok(res, {
        items = result.items or {},
        total = result.total or 0,
        page = result.page or page,
        page_size = result.page_size or page_size,
        query = query or "",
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
