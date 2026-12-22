-- SPDX-License-Identifier: MPL-2.0
local http = require("http")

local function seen()
    local req, res = http.request(), http.response()
    if not req or not res then return nil, "no HTTP context" end
    local token = req:header("Authorization")
    res:set_status(http.STATUS.OK)
    res:write_json({ token = token ~= nil and token ~= "", query = req:query("q") })
end

local function away()
    local res = http.response()
    if not res then return nil, "no HTTP context" end
    res:set_header("Location", "http://127.0.0.1:19097/api/keeper-probe/seen")
    res:set_status(302)
end

return { seen = seen, away = away }
