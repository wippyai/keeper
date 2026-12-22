local test = require("test")
local api_test = require("api_test")
local http_client = require("http_client")
local json = require("json")
local process = require("process")
local channel = require("channel")
local time = require("time")
local funcs = require("funcs")
local security = require("security")

local topic_count = 0

-- Each case listens on its own topic: a worker whose client disconnected outlives the case.
local function listen_steps()
    topic_count = topic_count + 1
    local topic = "hub.install.step." .. tostring(topic_count)
    return process.listen(topic), topic
end

local URL = api_test.endpoint("/api/keeper-test/hub/install")

local function post(args, topic, timeout, operation)
    args.observer = process.pid()
    args.topic = topic
    return http_client.post(URL .. "?operation=" .. (operation or "install"), {
        headers = { ["Content-Type"] = "application/json" },
        body = json.encode(args),
        timeout = timeout,
    })
end

-- Sends the request in the background and returns the channel its answer arrives on.
local function start(args, topic, operation)
    local answered = channel.new(1)
    coroutine.spawn(function()
        local res, client_err = post(args, topic, "5s", operation)
        answered:send({ res = res, err = client_err })
    end)
    return answered
end

local function answer_of(answered)
    local timeout = time.after("10s")
    local result = channel.select({ answered:case_receive(), timeout:case_receive() })
    assert(result.channel == answered, "the change has not been answered")
    return result.value.res, result.value.err
end

-- A client that disconnected gets no answer; the exit of its worker is what the answer waits for.
local function watch_worker()
    local worker = assert(process.registry.lookup("keeper.hub.install"))
    local events = process.events()
    assert(process.monitor(worker))
    return function()
        local timeout = time.after("10s")
        while true do
            local result = channel.select({ events:case_receive(), timeout:case_receive() })
            assert(result.channel ~= timeout, "the worker has not ended")
            local event = result.value
            if event.kind == process.event.EXIT and event.from == worker then return end
        end
    end
end

local function next_step(steps)
    local timeout = time.after("5s")
    local result = channel.select({ steps:case_receive(), timeout:case_receive() })
    if result.channel == timeout then return nil end
    return result.value
end

local function assert_steps(steps, expected)
    for _, step in ipairs(expected) do
        test.eq(next_step(steps), step)
    end
end

-- The identity and scope a root MCP session gives its tools.
local function as_admin()
    local policy = assert(security.policy("app.hub_install:allow"))
    return funcs.new():with_actor(security.new_actor("hub-install-fixture", {})):with_scope(security.new_scope({ policy }))
end

local BUSY = "CONFLICT: another Hub install is still running"

local INSTALL_STEPS = { "apply_started", "apply_done", "migrations", "bootloaders" }

local function define_tests()
    test.describe("Hub install request lifetime", function()
        test.it("finishes migrations and bootloaders after the client disconnects during apply", function()
            local steps, topic = listen_steps()
            local _, client_err = post({ apply_for = "800ms" }, topic, "200ms")
            test.not_nil(client_err)
            test.eq(next_step(steps), "apply_started")
            local wait_for_exit = watch_worker()
            assert_steps(steps, { "apply_done", "migrations", "bootloaders" })
            wait_for_exit()
        end)

        test.it("answers a connected client with the install payload", function()
            local steps, topic = listen_steps()
            local res, client_err = post({}, topic, "5s")
            test.is_nil(client_err)
            assert_steps(steps, INSTALL_STEPS)
            test.eq(res.status_code, 200)
            test.contains(res.headers["Content-Type"] or res.headers["content-type"], "application/json")
            local raw_body = assert(res.body, "expected an install response body")
            local body = json.decode(raw_body)
            test.eq(body.success, true)
            test.eq(body.operation_id, "op-1")
            test.contains(raw_body, '"warnings":' .. json.encode({}))
        end)

        test.it("keeps the caller's actor and scope in the install", function()
            local _, topic = listen_steps()
            local res, client_err = post({}, topic, "5s")
            test.is_nil(client_err)
            local raw_body = assert(res.body, "expected an install response body")
            local body = json.decode(raw_body)
            test.eq(body.actor_option, "hub-install-fixture")
            test.eq(body.actor, "hub-install-fixture")
            test.eq(body.can_report, true)
        end)

        test.it("answers a service error with its status, code and details", function()
            local _, topic = listen_steps()
            local res, client_err = post({ fail = true }, topic, "5s")
            test.is_nil(client_err)
            test.eq(res.status_code, 500)
            local raw_body = assert(res.body, "expected an install response body")
            local body = json.decode(raw_body)
            test.eq(body.success, false)
            test.eq(body.code, "MIGRATIONS_FAILED")
            test.eq(body.error, "migrations failed")
            test.eq(body.details.baseline_version, 7)
        end)

        test.it("answers an unreadable body with BAD_REQUEST", function()
            local res, client_err = http_client.post(URL, {
                headers = { ["Content-Type"] = "application/json" },
                body = "{not json",
                timeout = "5s",
            })
            test.is_nil(client_err)
            test.eq(res.status_code, 400)
            test.eq(json.decode(res.body).code, "BAD_REQUEST")
        end)

        test.it("rejects an install while another one runs, even with its client gone, then admits the next", function()
            local steps, topic = listen_steps()
            local _, client_err = post({ apply_for = "800ms" }, topic, "200ms")
            test.not_nil(client_err)
            test.eq(next_step(steps), "apply_started")
            local wait_for_exit = watch_worker()

            local rejected, rejected_err = post({}, topic, "5s")
            test.is_nil(rejected_err)
            test.eq(rejected.status_code, 409)
            test.eq(json.decode(rejected.body).code, "CONFLICT")

            assert_steps(steps, { "apply_done", "migrations", "bootloaders" })
            wait_for_exit()

            local admitted, admitted_err = post({}, topic, "5s")
            test.is_nil(admitted_err)
            test.eq(admitted.status_code, 200)
            assert_steps(steps, INSTALL_STEPS)
        end)

        for _, operation in ipairs({ "install", "uninstall" }) do
            test.it("refuses the " .. operation .. " of the dependency tool while a change runs", function()
                local steps, topic = listen_steps()
                local answered = start({ apply_for = "800ms" }, topic)
                test.eq(next_step(steps), "apply_started")

                local result, err = as_admin():call("keeper.hub.tools:dependencies",
                    { action = operation, component = "keeper/not-installed", id = "app.hub_install:not_installed" })
                test.is_nil(result)
                test.contains(tostring(err), BUSY)
                assert_steps(steps, { "apply_done", "migrations", "bootloaders" })
                local res, client_err = answer_of(answered)
                test.is_nil(client_err)
                test.eq(res.status_code, 200)
            end)
        end

        test.it("refuses an install while an uninstall runs", function()
            local steps, topic = listen_steps()
            local answered = start({ apply_for = "800ms" }, topic, "uninstall")
            test.eq(next_step(steps), "uninstall_started")

            local rejected, rejected_err = post({}, topic, "5s")
            test.is_nil(rejected_err)
            test.eq(rejected.status_code, 409)
            test.eq(json.decode(rejected.body).code, "CONFLICT")
            assert_steps(steps, { "uninstall_done" })
            local res, client_err = answer_of(answered)
            test.is_nil(client_err)
            test.eq(res.status_code, 200)
        end)

        test.it("gives a Lua caller the result and the error of the service", function()
            local _, topic = listen_steps()
            local function call(args)
                args.observer = process.pid()
                args.topic = topic
                local answer = assert(as_admin():call("app.hub_install:stub_call", { operation = "uninstall", args = args }))
                return answer.result, answer.err
            end

            local result, err = call({})
            test.is_nil(err)
            test.eq(result.operation_id, "op-2")
            test.eq(result.actor_option, "hub-install-fixture")
            test.is_nil(result.success)

            local failed, failure = call({ fail = true })
            test.is_nil(failed)
            test.eq(failure.code, "MIGRATIONS_APPLIED")
            test.eq(failure.message, "migrations are applied")
            test.eq(failure.details.migrations[1], "app:one")
        end)

        test.it("runs a dry run alongside an install", function()
            local steps, topic = listen_steps()
            local answered = start({ apply_for = "800ms" }, topic)
            test.eq(next_step(steps), "apply_started")

            local dry, dry_err = post({ dry_run = true }, topic, "5s")
            test.is_nil(dry_err)
            test.eq(dry.status_code, 200)
            local seen = {}
            for _ = 1, 7 do
                seen[#seen + 1] = next_step(steps)
            end
            test.contains(table.concat(seen, ","), "dry_run")
            local res, client_err = answer_of(answered)
            test.is_nil(client_err)
            test.eq(res.status_code, 200)
        end)
    end)
end

local run = test.run_cases(define_tests)
return { define_tests = run }
