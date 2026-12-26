local yaml = require("yaml")
local hash = require("hash")
local consts = require("overlay_consts")
local state_ops = require("state_ops")

local materialize = {}

type RegistryEntry = {
    id: string,
    kind: string,
    meta: {[string]: unknown}?,
    data: {[string]: unknown}?,
}

type FileConfig = {
    extension: string?,
    source_field: string?,
}

local function get_file_config(entry)
    local config = consts.RFS.EXTENSIONS[entry.kind]

    if not config then
        return nil, nil
    end

    if type(config) == "table" and config.extension then
        return config.extension, config.source_field
    end

    if type(config) == "table" and entry.meta and type(entry.meta.type) == "string" then
        local by_type = config :: {[string]: FileConfig}
        local type_config = by_type[entry.meta.type]
        if type_config and type_config.extension then
            return type_config.extension, type_config.source_field
        end
    end

    return nil, nil
end

function materialize.get_file_config(entry: RegistryEntry): FileConfig?
    local extension, source_field = get_file_config(entry)
    if not extension and not source_field then return nil end
    return { extension = extension, source_field = source_field }
end

function materialize.has_content(entry: unknown): boolean
    if type(entry) ~= "table" then
        return false
    end
    local rec = entry :: {[string]: unknown}
    if type(rec.kind) ~= "string" then
        return false
    end
    local extension, source_field = get_file_config(rec)
    if not extension or not source_field then
        return false
    end
    if type(rec.data) ~= "table" then
        return false
    end
    local data = rec.data :: {[string]: unknown}
    local field_value = data[source_field]
    return type(field_value) == "string" and field_value ~= "" and field_value:match("^file://") == nil
end

local HEADER_CACHE_MAX = 4096
local header_cache: {[string]: string} = {}
local header_cache_size = 0
local HEADER_YAML_OPTS = {
    indent = 2,
    field_order = consts.FIELD_ORDER,
    sort_unordered = true
}

materialize.HEADER_CACHE_MAX = HEADER_CACHE_MAX

function materialize.header_cache_size(): number
    return header_cache_size
end

function materialize.clear_header_cache()
    header_cache = {}
    header_cache_size = 0
end

local function get_header_yaml(entry_ns: string)
    local cached = header_cache[entry_ns]
    if cached then
        return cached, nil
    end
    local header_yaml, err = yaml.encode({
        version = "1.0",
        namespace = entry_ns
    }, HEADER_YAML_OPTS)
    if err then
        return nil, "Failed to encode header: " .. err
    end
    if header_cache_size >= HEADER_CACHE_MAX then
        header_cache = {}
        header_cache_size = 0
    end
    header_cache[entry_ns] = header_yaml
    header_cache_size = header_cache_size + 1
    return header_yaml, nil
end

local function build_yaml_entry(entry: RegistryEntry)
    local entry_ns, entry_name = entry.id:match("([^:]+):(.+)")
    if not entry_ns or not entry_name then
        return nil, "Invalid entry ID format: " .. entry.id
    end

    local yaml_entry = {
        name = entry_name,
        kind = entry.kind
    }

    if entry.meta and next(entry.meta) then
        yaml_entry.meta = entry.meta
    end

    if entry.data then
        for k, v in pairs(entry.data) do
            yaml_entry[k] = v
        end
    end

    local entry_yaml, err = yaml.encode(yaml_entry, HEADER_YAML_OPTS)

    if err then
        return nil, "Failed to encode entry YAML: " .. err
    end

    return entry_yaml, nil
end

function materialize.entry(raw_entry: unknown)
    if type(raw_entry) ~= "table" then
        return nil, "Invalid entry: missing id or kind"
    end
    local raw = raw_entry :: {[string]: unknown}
    if type(raw.id) ~= "string" or type(raw.kind) ~= "string" then
        return nil, "Invalid entry: missing id or kind"
    end
    local entry: RegistryEntry = {
        id = raw.id,
        kind = raw.kind,
        meta = type(raw.meta) == "table" and (raw.meta :: {[string]: unknown}) or nil,
        data = type(raw.data) == "table" and (raw.data :: {[string]: unknown}) or nil,
    }

    local entry_ns, entry_name = entry.id:match("([^:]+):(.+)")
    if not entry_ns or not entry_name then
        return nil, "Invalid entry ID format: " .. entry.id
    end

    local header_yaml, err = get_header_yaml(entry_ns)
    if err then
        return nil, err
    end

    local extension, source_field = get_file_config(entry)
    local content = nil
    local content_hash = nil

    if extension and source_field then
        if entry.data and entry.data[source_field] then
            local field_value = entry.data[source_field]

            if type(field_value) == "string" and field_value ~= "" then
                if not field_value:match("^file://") then
                    content = field_value

                    local hash_err
                    content_hash, hash_err = hash.sha256(content)
                    if hash_err then
                        return nil, "Failed to hash content: " .. hash_err
                    end

                    local filename = entry_name
                    if not filename:match(extension .. "$") then
                        filename = filename .. extension
                    end

                    if not entry.data then
                        entry.data = {}
                    end
                    entry.data[source_field] = consts.RFS.PATH.FILE_PROTOCOL .. filename
                end
            end
        end
    end

    local entry_yaml, err = build_yaml_entry(entry)
    if err then
        return nil, err
    end

    local definition = header_yaml .. "\nentries:\n  # " .. entry.id .. "\n  - " .. entry_yaml:gsub("\n", "\n    ")

    local def_hash, hash_err = hash.sha256(definition)
    if hash_err then
        return nil, "Failed to hash definition: " .. hash_err
    end

    local attributes = {}
    if entry.meta and type(entry.meta) == "table" then
        for k, v in pairs(entry.meta) do
            if type(v) == "string" or type(v) == "number" or type(v) == "boolean" then
                attributes["meta." .. k] = tostring(v)
            end
        end
    end

    return {
        id = entry.id,
        kind = entry.kind,
        definition = definition,
        definition_hash = def_hash,
        content = content,
        content_hash = content_hash,
        attributes = attributes
    }
end

function materialize.format_entry_structured(entry, include_filename)
    if not entry or not entry.id then
        return nil
    end

    local lines = {}

    local definition_content = nil
    local source_content = nil
    local source_filename = nil

    if entry.chunks then
        for _, chunk in ipairs(entry.chunks) do
            if chunk.type == "definition" then
                definition_content = chunk.content
            elseif chunk.type == "content" then
                source_content = chunk.content
            end
        end
    end

    if definition_content then
        table.insert(lines, "<definition>")

        -- Dedent each entry block by 4 chars. The entry list marker `  - ` is 4
        -- chars; continuation lines are 4-space indented. Nested lists like
        -- `      - http` dedent to `  - http`, preserving YAML list structure.
        -- Lines inside the entry are rendered verbatim: `#` lines and blank
        -- lines inside block scalars are content. Entry-level header comments
        -- (`  # ns:name`) sit at 2-space indent and stay outside the entry.
        local in_entries_section = false
        local in_entry = false
        local entry_lines = {}

        for line in (definition_content .. "\n"):gmatch("([^\n]*)\n") do
            if line:match("^entries:") then
                in_entries_section = true
            elseif in_entries_section then
                if line:match("^  %- ") then
                    in_entry = true
                    table.insert(entry_lines, line:sub(5))
                elseif line:match("^    ") then
                    table.insert(entry_lines, line:sub(5))
                elseif in_entry and line:match("^%s*$") then
                    table.insert(entry_lines, "")
                end
            end
        end
        while #entry_lines > 0 and entry_lines[#entry_lines] == "" do
            table.remove(entry_lines)
        end

        for _, line in ipairs(entry_lines) do
            if line:match("^source:%s*file://") then
                source_filename = line:match("^source:%s*file://(.+)$")
            end
            table.insert(lines, line)
        end

        table.insert(lines, "</definition>")
    end

    if source_content and source_content ~= "" then
        table.insert(lines, "")
        if include_filename and source_filename then
            table.insert(lines, "<source filename=\"" .. source_filename .. "\">")
        else
            table.insert(lines, "<source>")
        end
        table.insert(lines, source_content)
        table.insert(lines, "</source>")
    end

    return table.concat(lines, "\n")
end

function materialize.to_set_command(materialized, branch)
    if not materialized then
        return nil, "Materialized entry required"
    end

    return {
        type = state_ops.COMMAND.SET_ENTRY,
        payload = {
            id = materialized.id,
            kind = materialized.kind,
            definition = materialized.definition,
            content = materialized.content,
            attributes = materialized.attributes,
            branch = branch or consts.BRANCH.MAIN
        }
    }
end

function materialize.to_delete_command(entry_id, branch)
    if not entry_id or entry_id == "" then
        return nil, "Entry ID required"
    end

    return {
        type = state_ops.COMMAND.DELETE_ENTRY,
        payload = {
            id = entry_id,
            branch = branch or consts.BRANCH.MAIN
        }
    }
end

local COMPILED_DEPENDENCY_PATHS = {}
for edge_type, paths in pairs(consts.DEPENDENCY_PATHS) do
    for _, path in ipairs(paths) do
        local segs = {}
        for part in path:gmatch("[^%.]+") do
            table.insert(segs, part)
        end
        if #segs >= 2 then
            local root = table.remove(segs, 1)
            local has_wildcard = false
            for i = 1, #segs do
                if segs[i] == "*" then
                    has_wildcard = true
                    break
                end
            end
            table.insert(COMPILED_DEPENDENCY_PATHS, {
                edge_type = edge_type,
                root = root,
                segs = segs,
                seg_count = #segs,
                has_wildcard = has_wildcard,
                is_modules = (path == "data.modules"),
            })
        end
    end
end

local function emit_edge_value(value, entry_id, entry_ns, edge_type, is_modules, seen, edges)
    if type(value) == "string" then
        if value ~= "" then
            local resolved = (is_modules or value:find(":", 1, true)) and value or (entry_ns .. ":" .. value)
            local key = resolved .. "|" .. edge_type
            if not seen[key] then
                seen[key] = true
                edges[#edges + 1] = {
                    source_id = entry_id,
                    target_id = resolved,
                    edge_type = edge_type,
                    metadata = {}
                }
            end
        end
    elseif type(value) == "table" then
        for i = 1, #value do
            local v = value[i]
            if type(v) == "string" and v ~= "" then
                local resolved = (is_modules or v:find(":", 1, true)) and v or (entry_ns .. ":" .. v)
                local key = resolved .. "|" .. edge_type
                if not seen[key] then
                    seen[key] = true
                    edges[#edges + 1] = {
                        source_id = entry_id,
                        target_id = resolved,
                        edge_type = edge_type,
                        metadata = {}
                    }
                end
            end
        end
    end
end

local function walk_nested_edges(data, segs, index, seg_count, entry_id, entry_ns, edge_type, is_modules, seen, edges)
    if type(data) ~= "table" then
        return
    end
    local segment = segs[index]
    if segment == "*" then
        if index == seg_count then
            for _, value in pairs(data) do
                emit_edge_value(value, entry_id, entry_ns, edge_type, is_modules, seen, edges)
            end
        else
            for _, value in pairs(data) do
                walk_nested_edges(value, segs, index + 1, seg_count, entry_id, entry_ns, edge_type, is_modules, seen, edges)
            end
        end
        return
    end
    local next_val = data[segment]
    if next_val == nil then
        return
    end
    if index == seg_count then
        emit_edge_value(next_val, entry_id, entry_ns, edge_type, is_modules, seen, edges)
    else
        walk_nested_edges(next_val, segs, index + 1, seg_count, entry_id, entry_ns, edge_type, is_modules, seen, edges)
    end
end

function materialize.extract_edges(entry)
    local edges = {}

    if not entry or not entry.id then
        return edges
    end

    local entry_ns = entry.id:match("([^:]+):")
    if not entry_ns then
        return edges
    end

    local meta = entry.meta
    local data = entry.data
    if not meta and not data then
        return edges
    end

    local seen = {}
    local entry_id = entry.id

    for i = 1, #COMPILED_DEPENDENCY_PATHS do
        local spec = COMPILED_DEPENDENCY_PATHS[i]
        local root_tbl = (spec.root == "meta") and meta or data
        if root_tbl then
            local segs = spec.segs
            local seg_count = spec.seg_count
            if seg_count == 1 and not spec.has_wildcard then
                local val = root_tbl[segs[1]]
                if val ~= nil then
                    emit_edge_value(val, entry_id, entry_ns, spec.edge_type, spec.is_modules, seen, edges)
                end
            elseif not spec.has_wildcard then
                local node = root_tbl
                for s = 1, seg_count do
                    if type(node) ~= "table" then
                        node = nil
                        break
                    end
                    node = node[segs[s]]
                end
                if node ~= nil then
                    emit_edge_value(node, entry_id, entry_ns, spec.edge_type, spec.is_modules, seen, edges)
                end
            else
                walk_nested_edges(root_tbl, segs, 1, seg_count, entry_id, entry_ns, spec.edge_type, spec.is_modules, seen, edges)
            end
        end
    end

    return edges
end

function materialize.edges_to_commands(edges, branch)
    local commands = {}

    for _, edge in ipairs(edges) do
        if type(edge.source_id) == "string" and edge.source_id ~= "" and
           type(edge.target_id) == "string" and edge.target_id ~= "" and
           type(edge.edge_type) == "string" and edge.edge_type ~= "" then
            table.insert(commands, {
                type = state_ops.COMMAND.SET_EDGE,
                payload = {
                    source_id = edge.source_id,
                    target_id = edge.target_id,
                    edge_type = edge.edge_type,
                    metadata = edge.metadata,
                    branch = branch or consts.BRANCH.MAIN,
                }
            })
        end
    end

    return commands
end

-- Convert state entry (with chunks) to registry entry format
function materialize.state_entry_to_registry(state_entry)
    if not state_entry or not state_entry.id or not state_entry.kind then
        return nil, "Invalid state entry: missing id or kind"
    end

    -- Extract definition and content from chunks
    local definition_content = nil
    local source_content = nil

    if state_entry.chunks then
        for _, chunk in ipairs(state_entry.chunks) do
            if chunk.type == "definition" then
                definition_content = chunk.content
            elseif chunk.type == "content" then
                source_content = chunk.content
            end
        end
    end

    if not definition_content or definition_content == "" then
        return nil, "State entry has no definition chunk"
    end

    -- Parse the definition YAML
    local parsed, err = yaml.decode(definition_content)
    if err then
        return nil, "Failed to parse definition YAML: " .. err
    end

    if not parsed.entries or #parsed.entries == 0 then
        return nil, "Definition has no entries"
    end

    local yaml_entry = parsed.entries[1]

    -- Build registry entry structure
    local entry_id = type(state_entry.id) == "string" and state_entry.id or ""
    local entry_kind = type(state_entry.kind) == "string" and state_entry.kind or ""
    local registry_entry: RegistryEntry = {
        id = entry_id,
        kind = entry_kind,
        meta = nil,
        data = {}
    }

    -- Extract meta if present
    if yaml_entry.meta and next(yaml_entry.meta) then
        registry_entry.meta = yaml_entry.meta
    end

    -- Build data field - exclude name, kind, meta
    for k, v in pairs(yaml_entry) do
        if k ~= "name" and k ~= "kind" and k ~= "meta" then
            registry_entry.data[k] = v
        end
    end

    -- If there's source content and a source field with file:// reference, resolve it
    if source_content and source_content ~= "" then
        local extension, source_field = get_file_config(registry_entry)
        if source_field then
            local field_value = registry_entry.data and registry_entry.data[source_field]
            if type(field_value) == "string" then
                local filename = field_value:match("^" .. consts.RFS.PATH.FILE_PROTOCOL .. "(.+)$")
                if filename then
                    -- Replace file:// reference with actual content
                    registry_entry.data[source_field] = source_content
                end
            else
                -- No source field in data, add it
                registry_entry.data[source_field] = source_content
            end
        end
    end

    -- function.lua config normalization. 99% of entries want `method = "handler"`
    -- and empty `modules`/`imports` tables make Go unmarshal reject the config
    -- (slices reject `{}`, maps reject `[]`). Defaulting here means every caller
    -- — submit preflight, push, test — sees a well-formed registry entry.
    if registry_entry.kind == "function.lua" then
        local data = registry_entry.data
        if not data.method or data.method == "" then
            data.method = "handler"
        end
        if type(data.modules) == "table" and next(data.modules) == nil then
            data.modules = nil
        end
        if type(data.imports) == "table" and next(data.imports) == nil then
            data.imports = nil
        end
    end

    return registry_entry, nil
end

return materialize
