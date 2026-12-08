local M = {}

local delimiter = "."

-- Helper: extract key from node text, removing one leading and one trailing quote
---@param key string
local function clean_key(key)
    return key:gsub("^[\"']", ""):gsub("[\"']$", "")
end

function M.get_treesitter_path(ft)
    local lang = ft or vim.treesitter.language.get_lang(vim.bo.filetype)
    local ok_parser, parser = pcall(vim.treesitter.get_parser, 0, lang)
    if not ok_parser or not parser then
        return nil
    end

    local trees = parser:parse()
    if not trees or not trees[1] then
        return nil
    end

    local root = trees[1]:root()
    if not root then
        return nil
    end

    local cursor = vim.api.nvim_win_get_cursor(0)
    local row, col = cursor[1] - 1, cursor[2]
    local node = root:named_descendant_for_range(row, col, row, col)
    if not node then
        return nil
    end

    ---@type string[]
    local path = {}
    while node do
        local type = node:type()

        -- Handle both YAML and JSON object properties
        if type == "block_mapping_pair" or type == "flow_mapping_pair" or type == "flow_pair" or type == "pair" then
            local key_node = node:field("key")[1]
            if key_node then
                local key = clean_key(vim.treesitter.get_node_text(key_node, 0))
                table.insert(path, 1, key)
            end
        end

        -- Handle both YAML and JSON array items
        local parent = node:parent()
        if type == "block_sequence_item" and parent then
            local index = 0
            for child in parent:iter_children() do
                if child == node then
                    break
                end
                if child:type() == type then
                    index = index + 1
                end
            end
            table.insert(path, 1, "[" .. index .. "]")
        elseif parent and (parent:type() == "array" or parent:type() == "flow_sequence") and node:named() and type ~= "comment" then
            local index = 0
            for child in parent:iter_children() do
                if child == node then
                    break
                end
                if child:named() and child:type() ~= "comment" then
                    index = index + 1
                end
            end
            table.insert(path, 1, "[" .. index .. "]")
        end

        node = parent
    end

    if #path == 0 then
        return nil
    end

    local result = path[1]
    for i = 2, #path do
        local seg = path[i]
        if seg:sub(1, 1) == "[" then
            result = result .. seg
        else
            result = result .. delimiter .. seg
        end
    end
    return result
end

---Get all possible paths in the current document
---@return string[] paths Array of paths formatted as "line:col|path"
function M.get_all_paths()
    local ft = vim.treesitter.language.get_lang(vim.bo.filetype)
    local ok_parser, parser = pcall(vim.treesitter.get_parser, 0, ft)
    if not ok_parser or not parser then
        return {}
    end

    local trees = parser:parse()
    if not trees or not trees[1] then
        return {}
    end

    local root = trees[1]:root()
    if not root then
        return {}
    end

    local function add_position(sr, sc, path)
        return (sr + 1) .. ":" .. (sc + 1) .. "|" .. path
    end

    local paths = {}

    local function traverse_node(node, current_path)
        local type = node:type()

        -- Handle YAML and JSON container nodes
        if
            type == "stream"
            or type == "document"
            or type == "program"
            or type == "block_node"
            or type == "flow_node"
            or type == "object"
            or type == "block_mapping"
            or type == "flow_mapping"
        then
            for child in node:iter_children() do
                traverse_node(child, current_path)
            end
            return
        end

        -- Handle YAML block sequences in O(N)
        if type == "block_sequence" then
            local index = 0
            for child in node:iter_children() do
                if child:type() == "block_sequence_item" then
                    local sr, sc = child:range()
                    local new_path = current_path .. "[" .. index .. "]"
                    table.insert(paths, add_position(sr, sc, new_path))
                    for item_child in child:iter_children() do
                        traverse_node(item_child, new_path)
                    end
                    index = index + 1
                end
            end
            return
        end

        -- Handle JSON arrays and YAML flow sequences
        if type == "array" or type == "flow_sequence" then
            local index = 0
            for child in node:iter_children() do
                if child:named() and child:type() ~= "comment" then
                    local sr, sc = child:range()
                    local new_path = current_path .. "[" .. index .. "]"
                    table.insert(paths, add_position(sr, sc, new_path))
                    traverse_node(child, new_path)
                    index = index + 1
                end
            end
            return
        end

        -- Handle object properties
        if type == "pair" or type == "block_mapping_pair" or type == "flow_mapping_pair" or type == "flow_pair" then
            local key_node = node:field("key")[1]
            if key_node then
                local key = clean_key(vim.treesitter.get_node_text(key_node, 0))
                local sr, sc = node:range()
                local new_path = current_path .. (current_path ~= "" and delimiter or "") .. key
                table.insert(paths, add_position(sr, sc, new_path))

                local value_node = node:field("value")[1]
                if value_node then
                    traverse_node(value_node, new_path)
                end
            end
        end
    end

    traverse_node(root, "")

    return paths
end

function M.yaml_get_json_schema()
    local client = vim.lsp.get_clients({ bufnr = 0, name = "yamlls" })[1]
    if not client then
        vim.notify("No yamlls client attached", vim.log.levels.WARN)
        return
    end

    local uri = vim.uri_from_bufnr(0)
    client:request("yaml/get/jsonSchema", uri, function(err, schemas)
        if err then
            vim.notify("Error fetching schemas: " .. err.message, vim.log.levels.ERROR)
            return
        end
        if not schemas or vim.tbl_isempty(schemas) then
            vim.notify("No schemas in use for this document", vim.log.levels.INFO)
            return
        end
        for _, s in ipairs(schemas) do
            vim.notify(string.format("Schema: %s (%s)", s.uri, s.name or "no name"), vim.log.levels.INFO)
        end
    end, 0)
end

function M.setup()
    vim.api.nvim_create_user_command("YamlCurrentPosition", function()
        vim.notify(M.get_treesitter_path() or "No YAML/JSON path at cursor", vim.log.levels.INFO)
    end, {})

    vim.api.nvim_create_user_command("YamlGetAllPaths", function()
        vim.print(M.get_all_paths())
    end, {})

    vim.api.nvim_create_user_command("YamlSchemas", function()
        local client = vim.lsp.get_clients({ bufnr = 0, name = "yamlls" })[1]
        if not client then
            vim.notify("No yamlls client attached to current buffer", vim.log.levels.WARN)
            return
        end
        local schemas = client.config.settings and client.config.settings.yaml and client.config.settings.yaml.schemas
        vim.print(schemas or {})
    end, {})

    vim.api.nvim_create_user_command("Yaml", function()
        M.yaml_get_json_schema()
    end, {})
end

return M
