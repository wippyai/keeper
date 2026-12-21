local test = require("test")
local central = require("central")
local consts = require("gov_consts")

local function now()
    return { unix = function() return 100 end }
end

local function command(payload, from)
    return {
        topic = function() return consts.TOPICS.COMMANDS end,
        payload = function() return { data = function() return payload end } end,
        from = function() return from end,
    }
end

local function exit(worker, result)
    return { kind = "exit", from = worker, result = result }
end

local function run_steps(steps, handover)
    local inbox = { case_receive = function(self) return self end }
    local events = { case_receive = function(self) return self end }
    local sent, spawned, options_calls, upgrades = {}, {}, {}, {}
    local selects = 0
    local process = {
        event = { CANCEL = "cancel", EXIT = "exit", OUTDATED = "outdated" },
        registry = { register = function() return true end },
        set_options = function(opts)
            options_calls[#options_calls + 1] = opts
            return true, nil
        end,
        upgrade = function(id, args)
            upgrades[#upgrades + 1] = { id = id, args = args }
            return { status = "upgraded", id = id, args = args }
        end,
        inbox = function() return inbox end,
        events = function() return events end,
        spawn_monitored = function(worker, host, payload)
            spawned[#spawned + 1] = { worker = worker, host = host, payload = payload }
            return "worker-" .. tostring(#spawned)
        end,
        send = function(to, topic, body)
            sent[#sent + 1] = { to = to, topic = topic, body = body }
            return true
        end,
    }
    local channel = {
        select = function()
            selects = selects + 1
            local step = table.remove(steps, 1)
            if not step then return { ok = false } end
            return { ok = true, channel = step.channel == "inbox" and inbox or events, value = step.value }
        end,
    }
    local registry = {
        current_version = function()
            -- Match the successful worker result so this focused coordinator
            -- test does not publish a real version-change notification.
            return { id = function() return "version-after" end }
        end,
    }
    local result = central._run_with({
        process = process,
        channel = channel,
        time = { now = now },
        registry = registry,
        handover = handover,
    })
    return result, sent, spawned, selects, { options = options_calls, upgrades = upgrades }
end

local function apply(id, respond_to)
    return {
        id = id,
        operation = consts.OPERATIONS.APPLY_CHANGES,
        respond_to = respond_to,
        changeset = {
            { kind = consts.REGISTRY_OPERATIONS.UPDATE, entry = { id = "app:test" } },
        },
        options = {},
    }
end

local function define_tests()
    test.describe("gov.service.central queue", function()
        test.it("runs a mutation that arrives while another runs once the first has exited", function()
            local _, sent, spawned = run_steps({
                { channel = "inbox", value = command(apply("first", "reply.first"), "caller.first") },
                { channel = "inbox", value = command(apply("second", "reply.second"), "caller.second") },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
                { channel = "events", value = exit("worker-2", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 2)
            test.eq(#sent, 2)
            test.eq(sent[1].topic, "reply.first")
            test.is_true(sent[1].body.success)
            test.eq(sent[2].to, "caller.second")
            test.eq(sent[2].topic, "reply.second")
            test.eq(sent[2].body.request_id, "second")
            test.is_true(sent[2].body.success)
        end)

        test.it("starts queued mutations in arrival order", function()
            local _, sent, spawned = run_steps({
                { channel = "inbox", value = command(apply("first", "reply.first"), "caller.first") },
                { channel = "inbox", value = command(apply("second", "reply.second"), "caller.second") },
                { channel = "inbox", value = command(apply("third", "reply.third"), "caller.third") },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
                { channel = "events", value = exit("worker-2", { value = { success = true, version = "version-after" } }) },
                { channel = "events", value = exit("worker-3", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 3)
            test.eq(sent[1].topic, "reply.first")
            test.eq(sent[2].topic, "reply.second")
            test.eq(sent[3].topic, "reply.third")
        end)

        test.it("starts the next mutation after the running one failed", function()
            local _, sent, spawned = run_steps({
                { channel = "inbox", value = command(apply("first", "reply.first"), "caller.first") },
                { channel = "inbox", value = command(apply("second", "reply.second"), "caller.second") },
                { channel = "events", value = exit("worker-1", { error = "worker failed" }) },
                { channel = "events", value = exit("worker-2", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 2)
            test.is_false(sent[1].body.success)
            test.is_true(sent[2].body.success)
        end)

        test.it("answers a queued mutation whose caller already stopped waiting without running it", function()
            local expired = apply("late", "reply.late")
            expired.deadline = 50
            local _, sent, spawned = run_steps({
                { channel = "inbox", value = command(apply("first", "reply.first"), "caller.first") },
                { channel = "inbox", value = command(expired, "caller.late") },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 1)
            test.eq(#sent, 2)
            test.eq(sent[2].topic, "reply.late")
            test.is_false(sent[2].body.success)
            test.is_true(sent[2].body.message:find(consts.ERRORS.OPERATION_IN_PROGRESS, 1, true) ~= nil)
        end)

        test.it("rejects the queued mutations when cancellation starts the drain", function()
            local _, sent, spawned = run_steps({
                { channel = "inbox", value = command(apply("first", "reply.first"), "caller.first") },
                { channel = "inbox", value = command(apply("second", "reply.second"), "caller.second") },
                { channel = "events", value = { kind = "cancel" } },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 1)
            test.eq(#sent, 2)
            test.eq(sent[1].topic, "reply.second")
            test.is_false(sent[1].body.success)
            test.is_true(sent[1].body.message:find(consts.ERRORS.OPERATION_IN_PROGRESS, 1, true) ~= nil)
            test.eq(sent[2].topic, "reply.first")
            test.is_true(sent[2].body.success)
        end)
    end)

    test.describe("gov.service.central drain", function()
        test.it("delivers the success reply once when cancel arrives before worker exit", function()
            local result, sent, spawned = run_steps({
                { channel = "inbox", value = command(apply("original", "reply.original"), "caller.original") },
                { channel = "events", value = { kind = "cancel" } },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(result.status, "completed")
            test.eq(#spawned, 1)
            test.eq(spawned[1].worker, "keeper.gov.service:changeset")
            test.eq(spawned[1].payload.changeset[1].entry.id, "app:test")
            test.eq(#sent, 1)
            test.eq(sent[1].to, "caller.original")
            test.eq(sent[1].topic, "reply.original")
            test.eq(sent[1].body.request_id, "original")
            test.is_true(sent[1].body.success)
        end)

        test.it("routes a worker error once to the original reply channel while draining", function()
            local _, sent = run_steps({
                { channel = "inbox", value = command(apply("original", "reply.original"), "caller.original") },
                { channel = "events", value = { kind = "cancel" } },
                { channel = "events", value = exit("worker-1", { error = "worker failed" }) },
            })
            test.eq(#sent, 1)
            test.eq(sent[1].to, "caller.original")
            test.eq(sent[1].topic, "reply.original")
            test.eq(sent[1].body.request_id, "original")
            test.is_false(sent[1].body.success)
            test.eq(sent[1].body.message, "Operation failed")
            test.eq(sent[1].body.timestamp, 100)
            test.is_nil(sent[1].body.error)
            test.is_nil(sent[1].body.changeset)
            test.is_nil(sent[1].body.details)
            test.is_nil(sent[1].body.warnings)
        end)

        test.it("returns promptly when cancellation has no pending worker", function()
            local result, sent, _, selects = run_steps({
                { channel = "events", value = { kind = "cancel" } },
            })
            test.eq(result.status, "completed")
            test.eq(#sent, 0)
            test.eq(selects, 1)
        end)

        test.it("rejects a second mutation while draining the first worker", function()
            local _, sent, spawned = run_steps({
                { channel = "inbox", value = command(apply("original", "reply.original"), "caller.original") },
                { channel = "events", value = { kind = "cancel" } },
                { channel = "inbox", value = command(apply("busy", "reply.busy"), "caller.busy") },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 1)
            test.eq(#sent, 2)
            test.eq(sent[1].to, "caller.busy")
            test.eq(sent[1].topic, "reply.busy")
            test.is_false(sent[1].body.success)
            test.is_true(sent[1].body.message:find(consts.ERRORS.OPERATION_IN_PROGRESS, 1, true) ~= nil)
            test.eq(sent[2].to, "caller.original")
            test.eq(sent[2].topic, "reply.original")
            test.is_true(sent[2].body.success)
        end)
    end)

    test.describe("gov.service.central upgrade", function()
        test.it("opts into upgradable delivery and upgrades immediately when idle on outdated", function()
            local result, sent, spawned, selects, hooks = run_steps({
                { channel = "events", value = { kind = "outdated" } },
            })
            test.eq(#hooks.options, 1)
            test.is_true(hooks.options[1].upgradable)
            test.eq(#hooks.upgrades, 1)
            test.is_nil(hooks.upgrades[1].id)
            test.is_nil(hooks.upgrades[1].args)
            test.eq(result.status, "upgraded")
            test.eq(#sent, 0)
            test.eq(#spawned, 0)
            test.eq(selects, 1)
        end)

        test.it("drains the active worker on outdated and hands queued mutations to the upgraded coordinator", function()
            local result, sent, spawned, _, hooks = run_steps({
                { channel = "inbox", value = command(apply("first", "reply.first"), "caller.first") },
                { channel = "events", value = { kind = "outdated" } },
                { channel = "inbox", value = command(apply("second", "reply.second"), "caller.second") },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 1)
            test.eq(#sent, 1)
            test.eq(sent[1].to, "caller.first")
            test.eq(sent[1].topic, "reply.first")
            test.is_true(sent[1].body.success)
            test.eq(#hooks.upgrades, 1)
            test.eq(result.status, "upgraded")
            test.not_nil(hooks.upgrades[1].args)
            test.eq(#hooks.upgrades[1].args.queue, 1)
            test.eq(hooks.upgrades[1].args.queue[1].from, "caller.second")
            test.eq(hooks.upgrades[1].args.queue[1].payload.id, "second")
        end)

        test.it("replays handed-over queued mutations on startup and rejects expired ones", function()
            local expired = apply("expired", "reply.expired")
            expired.deadline = 50
            local _, sent, spawned = run_steps({
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
            }, {
                queue = {
                    { from = "caller.expired", payload = expired },
                    { from = "caller.second", payload = apply("second", "reply.second") },
                },
            })
            test.eq(#spawned, 1)
            test.eq(#sent, 2)
            test.eq(sent[1].topic, "reply.expired")
            test.is_false(sent[1].body.success)
            test.eq(sent[2].topic, "reply.second")
            test.is_true(sent[2].body.success)
        end)

        test.it("exits instead of upgrading when cancel arrives after outdated during drain", function()
            local result, sent, spawned, _, hooks = run_steps({
                { channel = "inbox", value = command(apply("first", "reply.first"), "caller.first") },
                { channel = "events", value = { kind = "outdated" } },
                { channel = "inbox", value = command(apply("second", "reply.second"), "caller.second") },
                { channel = "events", value = { kind = "cancel" } },
                { channel = "events", value = exit("worker-1", { value = { success = true, version = "version-after" } }) },
            })
            test.eq(#spawned, 1)
            test.eq(#hooks.upgrades, 0)
            test.eq(result.status, "completed")
            test.eq(#sent, 2)
            test.eq(sent[1].topic, "reply.second")
            test.is_false(sent[1].body.success)
            test.eq(sent[2].topic, "reply.first")
            test.is_true(sent[2].body.success)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
