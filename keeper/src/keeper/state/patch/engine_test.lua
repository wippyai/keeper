local test = require("test")
local engine = require("engine")
local consts = require("patch_consts")

local ERR = consts.ERR

local function define_tests()
    test.describe("engine.apply_one — validation passthrough", function()
        test.it("rejects malformed patch with validator code", function()
            local r, e = engine.apply_one("not a table")
            test.is_nil(r)
            test.not_nil(e)
            test.eq(e.code, ERR.INVALID_PATCH)
        end)

        test.it("rejects entry id without colon", function()
            local r, e = engine.apply_one({ target = "entry", id = "noColon", op = "view" })
            test.is_nil(r)
            test.eq(e.code, ERR.INVALID_TARGET)
        end)

        test.it("rejects unknown op for target", function()
            local r, e = engine.apply_one({ target = "fs", path = "frontend/x", op = "bogus" })
            test.is_nil(r)
            test.eq(e.code, ERR.INVALID_OP)
        end)
    end)

    test.describe("engine.apply_one — view (no changeset needed)", function()
        test.it("views existing main entry and formats with line numbers", function()
            local r, e = engine.apply_one({
                target = "entry",
                id = "keeper.state.patch:engine",
                op = "view",
            })
            test.is_nil(e)
            test.not_nil(r)
            if not r then error("view result missing") end
            test.eq(type(r.content), "string")
            test.not_nil(r.content:find("1: "), "expects line-numbered output")
        end)

        test.it("returns NOT_FOUND for missing entry", function()
            local r, e = engine.apply_one({
                target = "entry",
                id = "nonexistent.ns:missing_entry_xyz",
                op = "view",
            })
            test.is_nil(r)
            test.eq(e.code, ERR.NOT_FOUND)
        end)

        test.it("views local-module frontend files without a changeset", function()
            local r, e = engine.apply_one({
                target = "fs",
                path = "plugins/git/frontend/applications/git/package.json",
                op = "view",
            })
            test.is_nil(e)
            test.not_nil(r)
            if not r then error("view result missing") end
            test.not_nil(r.content:find("@wippy/app-keeper-git", 1, true))
        end)
    end)

    test.describe("engine.apply_one — branch guard", function()
        test.it("blocks mutation when no active branch (or main)", function()
            local r, e = engine.apply_one({
                target = "entry",
                id = "app.scratch:probe_engine",
                op = "delete",
            }, { branch = "main" })
            test.is_nil(r)
            test.eq(e.code, ERR.NO_BRANCH)
        end)
    end)
end

return { define_tests = test.run_cases(define_tests) }
