return require("migration").define(function()
    local schema = require("state_schema")

    migration("Key search rows by chunk", function()
        database("sqlite", function()
            up(function(db)
                local ok, err = schema.reindex_search(db)
                if err then error(err) end
                return ok
            end)

            down(function()
                return true
            end)
        end)
    end)
end)
