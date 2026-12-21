local install_request = require("install_request")

local function handler(input)
    local result, err = install_request[input.operation](
        input.args, { actor_id = "hub-install-fixture" }, "app.hub_install:stub_worker")
    return { result = result, err = err }
end

return { handler = handler }
