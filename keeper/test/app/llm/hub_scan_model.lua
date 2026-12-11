-- SPDX-License-Identifier: MPL-2.0
local channel = require("channel")
local json = require("json")
local store = require("store")

local function review(args)
    local messages = assert(json.encode(args.messages))
    if messages:find("keeper/empty-fixture", 1, true) then
        local state = assert(store.get("app:hub_scan_state"))
        assert(state:set("reviewer_waiting", true))
        channel.new():receive()
    end
    return { status = "warnings", summary = "Fixture review", findings = {
        { severity = "warning", title = "Fixture finding", detail = "Fixture detail", location = "defaults.fixture:resolved" },
    } }
end

local function generate(args)
    local result = review(args)
    return { success = true, result = { content = "```json\n" .. assert(json.encode(result)) .. "\n```" } }
end

local function structured_output(args)
    local schema = assert(args.schema)
    assert(schema.type == "object" and schema.additionalProperties == false)
    assert(schema.properties.findings.type == "array")
    return { success = true, result = { data = review(args) } }
end

return { generate = generate, structured_output = structured_output }
