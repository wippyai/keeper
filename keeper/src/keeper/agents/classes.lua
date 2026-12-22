-- The classes that a registry entry declares: `class` is one word or a list of words.
local M = {}

-- The declared words, and the reason when the declaration has another shape.
function M.list(meta)
    local class = meta and meta.class
    if class == nil then return {}, nil end
    if type(class) == "string" then return { class }, nil end
    if type(class) ~= "table" then
        return {}, "class is one word or a list of words, got " .. type(class)
    end

    local words, fault = {}, nil
    for key, value in pairs(class) do
        if type(key) ~= "number" or type(value) ~= "string" then
            fault = "class is one word or a list of words"
        end
    end
    for _, value in ipairs(class) do
        if type(value) == "string" then table.insert(words, value) end
    end
    return words, fault
end

function M.has(meta, name)
    for _, word in ipairs((M.list(meta))) do
        if word == name then return true end
    end
    return false
end

return M
