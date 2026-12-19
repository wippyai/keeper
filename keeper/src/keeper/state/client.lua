local consts = require("state_consts")
local uuid = require("uuid")
local time = require("time")
local registry = require("registry")

local state_client = {}

local function generate_channel_name()
    local id, err = uuid.v4()
    if err then
        error("Failed to generate UUID for channel name: " .. err)
    end
    return "state.response." .. id
end

local function send_and_wait(message, timeout, timed_out)
    timeout = timeout or "5s"

    local response_channel_name = generate_channel_name()
    message.respond_to = response_channel_name
    local response_channel = process.listen(response_channel_name)

    local ok = process.send(consts.PROCESS_NAMES.ORCHESTRATOR, consts.TOPICS.COMMANDS, message)
    if not ok then
        return nil, "Failed to send message to orchestrator"
    end

    local timeout_ch = time.after(timeout)

    local result = channel.select({
        response_channel:case_receive(),
        timeout_ch:case_receive()
    })

    if result.channel == timeout_ch then
        return nil, timed_out or ("Operation timed out after " .. timeout)
    end

    local response = result.value

    if not response.success then
        return nil, response.error or "Unknown error"
    end

    return response, nil
end

function state_client.sync_branch(branch, entry_ids, timeout)
    if not branch or branch == "" then
        return nil, "Branch parameter required"
    end

    if not entry_ids or type(entry_ids) ~= "table" or #entry_ids == 0 then
        return nil, "entry_ids parameter required (non-empty array)"
    end

    local message = {
        operation = consts.OPERATIONS.SYNC_BRANCH,
        branch = branch,
        entry_ids = entry_ids
    }

    local response, err = send_and_wait(message, timeout)
    if not response then
        return nil, err
    end

    return true, nil
end

-- Waits until the state view reflects registry version `version`. The wait belongs to the reader: a timeout says
-- the view is still catching up, not that the registry change failed.
function state_client.wait_synced(version, timeout)
    if version == nil then
        return nil, "version parameter required"
    end
    timeout = timeout or consts.WAIT_SYNCED_TIMEOUT

    local response, err = send_and_wait({
        operation = consts.OPERATIONS.WAIT_SYNCED,
        version = version,
    }, timeout, "The state view is still catching up with registry version " .. tostring(version) ..
        " after " .. timeout .. "; retry shortly")
    if not response then
        return nil, err
    end

    return response.version, nil
end

-- Waits until the state view reflects the registry as it is now.
function state_client.wait_current(timeout)
    local version, err = registry.current_version()
    if err or not version then
        return nil, "Failed to read the current registry version: " .. tostring(err)
    end
    return state_client.wait_synced(version:id(), timeout)
end

return state_client