MiniMisc.safely("now", function()
    local function get_prev_line_lang(source, node)
        local row = node:start()
        if row == 0 then
            return nil
        end
        local line
        if type(source) == "number" then
            line = vim.api.nvim_buf_get_lines(source, row - 1, row, false)[1]
        elseif type(source) == "string" then
            line = vim.split(source, "\n", { plain = true })[row]
        end
        return line and line:match("^%s*#%s*language=%s*([%w_%-]+)")
    end

    local function first_node(match, pred)
        local nodes = match[pred[2]]
        return type(nodes) == "table" and nodes[1] or nodes
    end

    vim.treesitter.query.add_predicate("has-prev-lang-comment?", function(match, _, source, pred)
        local node = first_node(match, pred)
        if not node then
            return false
        end
        return get_prev_line_lang(source, node) ~= nil
    end, { force = true })

    vim.treesitter.query.add_predicate("not-has-prev-lang-comment?", function(match, _, source, pred)
        local node = first_node(match, pred)
        if not node then
            return true
        end
        return get_prev_line_lang(source, node) == nil
    end, { force = true })

    vim.treesitter.query.add_directive("set-lang-from-prev-comment!", function(match, _, source, pred, metadata)
        local node = first_node(match, pred)
        if not node then
            return
        end
        local lang = get_prev_line_lang(source, node)
        if lang then
            metadata["injection.language"] = lang
        end
    end, { force = true })
end)
