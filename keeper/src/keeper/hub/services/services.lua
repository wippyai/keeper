local funcs = require("funcs")

local CHECK = "keeper.hub.services:check"

local M = {}

-- What runs now, to be given to stopped_since after a registry change.
function M.running()
    return funcs.call(CHECK)
end

-- The ids of the services that the changes since then left down.
function M.stopped_since(earlier)
    return funcs.call(CHECK, earlier)
end

return M
