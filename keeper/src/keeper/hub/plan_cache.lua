-- SPDX-License-Identifier: MPL-2.0
-- Short-lived, registry-version-keyed cache for verified Hub install plans.
-- Each applicable plan gets a server-minted plan_id attached to its canonical
-- install_payload and bound to both the exact registry version and the exact
-- canonical payload digest. Follow-up install requests submitting that
-- install_payload reuse the plan without repeating native dependency resolution;
-- any registry advance, TTL expiry, or payload modification misses cleanly.
local store = require("store")
local json = require("json")
local time = require("time")
local hash = require("hash")

local M = {}

M.STORE_ID = "keeper.hub:plan_cache"
M.TTL_SECONDS = 120
M.KEY_PREFIX = "plan:v1:"

-- Execution-time control fields that do not alter the planned resolution.
local CONTROL_FIELDS = {
    plan_id = true,
    planned_resolution = true,
    dry_run = true,
}

local function is_array(t: any): boolean
    if type(t) ~= "table" then return false end
    local count = 0
    for k in pairs(t) do
        if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
            return false
        end
        count = count + 1
    end
    return count == #t
end

-- Injective type-tagged representation so maps and arrays of pairs never collide.
local function canonicalize(value: any, top_level: boolean?): any
    local t = type(value)
    if t ~= "table" then
        return { t, value }
    end
    if not top_level and is_array(value) and #value > 0 then
        local out: { any } = { "a" }
        for i = 1, #value do
            out[i + 1] = canonicalize(value[i], false)
        end
        return out
    end
    local keys = {}
    for k in pairs(value) do
        local ks = tostring(k)
        if not (top_level and CONTROL_FIELDS[ks]) then
            keys[#keys + 1] = ks
        end
    end
    if #keys == 0 then
        return { "e" }
    end
    table.sort(keys)
    local out: { any } = { "m" }
    for i = 1, #keys do
        local k = keys[i]
        out[i + 1] = { k, canonicalize(value[k], false) }
    end
    return out
end

function M.payload_digest(payload: any): string?
    if type(payload) ~= "table" then return nil end
    local encoded, err = json.encode(canonicalize(payload, true))
    if err or type(encoded) ~= "string" or encoded == "" then return nil end
    return encoded
end

local function cache_key(ver: number, plan_id: string): string
    return M.KEY_PREFIX .. tostring(math.floor(ver)) .. ":" .. plan_id
end

local function open_store(store_id: string?): any
    local ok, handle, err = pcall(store.get, store_id or M.STORE_ID)
    if not ok or err or not handle then return nil end
    return handle
end

function M.delete(snapshot_version: any, plan_id: any, opts: table?): boolean
    local ver = tonumber(snapshot_version)
    if not ver or type(plan_id) ~= "string" or plan_id == "" then return false end
    local handle = open_store(opts and opts.store_id)
    if not handle then return false end
    local ok, del_ok, del_err = pcall(function() return handle:delete(cache_key(ver, plan_id)) end)
    pcall(function() handle:release() end)
    return ok and del_ok == true and del_err == nil
end

function M.get(snapshot_version: any, args: any, opts: table?): (any?, any?)
    local ver = tonumber(snapshot_version)
    if not ver or type(args) ~= "table" then return nil, nil end
    local plan_id = type(args.plan_id) == "string" and args.plan_id or ""
    if plan_id == "" then return nil, nil end
    local digest = M.payload_digest(args)
    if not digest then return nil, nil end

    local handle = open_store(opts and opts.store_id)
    if not handle then return nil, nil end
    local key = cache_key(ver, plan_id)
    local ok, raw, get_err = pcall(function() return handle:get(key) end)
    if not ok or get_err or type(raw) ~= "string" or raw == "" then
        pcall(function() handle:release() end)
        return nil, nil
    end
    local dec_ok, entry = pcall(json.decode, raw)
    if not dec_ok or type(entry) ~= "table" then
        pcall(function() handle:delete(key) end)
        pcall(function() handle:release() end)
        return nil, nil
    end
    local now = math.floor(time.now():unix())
    if tonumber(entry.snapshot_version) ~= math.floor(ver) or (tonumber(entry.expires_at) or 0) <= now then
        pcall(function() handle:delete(key) end)
        pcall(function() handle:release() end)
        return nil, nil
    end
    pcall(function() handle:release() end)
    if entry.payload_digest ~= digest or type(entry.plan) ~= "table" then
        return nil, nil
    end
    return entry.plan, entry.batch
end

function M.put(snapshot_version: any, plan: any, batch: any?, opts: table?): string?
    local ver = tonumber(snapshot_version)
    if not ver or type(plan) ~= "table" then return nil end
    if plan.applicable ~= true or type(plan.native_plan) ~= "table" or type(plan.install_payload) ~= "table" then
        return nil
    end
    local digest = M.payload_digest(plan.install_payload)
    if not digest then return nil end
    local plan_id, hash_err = hash.sha256(digest)
    if hash_err or type(plan_id) ~= "string" or plan_id == "" then return nil end
    local ttl = math.max(1, math.floor(tonumber(opts and opts.ttl_seconds) or M.TTL_SECONDS))
    local payload, enc_err = json.encode({
        snapshot_version = math.floor(ver),
        expires_at = math.floor(time.now():unix()) + ttl,
        payload_digest = digest,
        plan = plan,
        batch = batch,
    })
    if enc_err or type(payload) ~= "string" then return nil end

    local handle = open_store(opts and opts.store_id)
    if not handle then return nil end
    local ok, set_ok, set_err = pcall(function() return handle:set(cache_key(ver, plan_id), payload, ttl) end)
    pcall(function() handle:release() end)
    if not ok or set_ok ~= true or set_err ~= nil then return nil end
    plan.install_payload.plan_id = plan_id
    return plan_id
end

return M
