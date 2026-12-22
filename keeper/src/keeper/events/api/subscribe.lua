local http = require("http")

local admin_http = require("admin_http")
local events_consts = require("events_consts")

-- Subscription control for the keeper admin event bus. Admin status is the gate:
-- the endpoint verifies the caller is an active admin (authoritative DB check),
-- then instructs that user's relay hub to join or leave the bus group. The hub
-- itself only honors this instruction from an in-runtime process, never from a
-- ws client, so the admin check here is the trust boundary.

local function hub_pid(user_id: string): string?
    return process.registry.lookup(events_consts.HUB.PREFIX .. user_id)
end

local function subscribe()
    local res = http.response()
    local actor = admin_http.require_admin(res)
    if not actor then return end
    local user_id = actor:id()

    local pid = hub_pid(user_id)
    if not pid then
        res:write_json({ success = true, subscribed = false, reason = "no active realtime connection" })
        return
    end

    process.send(pid, events_consts.HUB.SUBSCRIBE, {
        scope = events_consts.BUS,
        group = events_consts.GROUP,
    })
    res:write_json({ success = true, subscribed = true, topics = events_consts.TOPICS })
end

local function unsubscribe()
    local res = http.response()
    local actor = admin_http.require_admin(res)
    if not actor then return end
    local user_id = actor:id()

    local pid = hub_pid(user_id)
    if pid then
        process.send(pid, events_consts.HUB.UNSUBSCRIBE, {
            group = events_consts.GROUP,
        })
    end
    res:write_json({ success = true, subscribed = false })
end

return { subscribe = subscribe, unsubscribe = unsubscribe }
