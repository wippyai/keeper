-- SPDX-License-Identifier: MPL-2.0
local time = require("time")

local function run()
    time.sleep("2s")
    return { success = true }
end

return { run = run }
