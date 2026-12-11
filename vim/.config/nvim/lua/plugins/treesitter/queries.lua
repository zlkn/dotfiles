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

    -- Like `#offset! @cap 1 0 0 0`, but resets start column to 0 (for YAML block scalars
    -- where `|` sits at a non-zero column and must not slice the first content line).
    vim.treesitter.query.add_directive("offset-next-line!", function(match, _, _, pred, metadata)
        local id = pred[2]
        local node = first_node(match, pred)
        if not node then
            return
        end
        local srow, _, erow, ecol = node:range()
        if srow + 1 < erow or (srow + 1 == erow and ecol > 0) then
            metadata[id] = metadata[id] or {}
            metadata[id].range = { srow + 1, 0, erow, ecol }
        end
    end, { force = true })
end)
