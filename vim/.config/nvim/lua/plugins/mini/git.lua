MiniMisc.safely("later", function()
    local git = require("mini.git")
    git.setup()

    local ns_id = vim.api.nvim_create_namespace("MyGitBlame")

    local function show_blame_ghost()
        local buf = vim.api.nvim_get_current_buf()
        if vim.bo[buf].buftype ~= "" then return end

        local fname = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf))
        if not fname then return end

        local data = git.get_buf_data(buf)
        if not data or not data.root then return end

        local line = vim.api.nvim_win_get_cursor(0)[1]
        local contents = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"

        vim.api.nvim_buf_clear_namespace(buf, ns_id, 0, -1)

        vim.system({ "git", "blame", "-L", line .. "," .. line, "--porcelain", "--contents", "-", "--", fname },
            { text = true, cwd = data.root, stdin = contents }, function(obj)
                if obj.code ~= 0 or not obj.stdout then
                    return
                end

                local author = obj.stdout:match("author ([^\n]+)")
                local summary = obj.stdout:match("summary ([^\n]+)")
                local time = obj.stdout:match("author%-time (%d+)")
                if not author or not time then return end
                local date = os.date("%Y-%m-%d", tonumber(time))
                local text = string.format(" %s • %s • %s", author, date, summary or "")

                vim.schedule(function()
                    if not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_get_current_buf() ~= buf then return end
                    if vim.api.nvim_win_get_cursor(0)[1] ~= line then return end
                    vim.api.nvim_buf_clear_namespace(buf, ns_id, 0, -1)
                    vim.api.nvim_buf_set_extmark(buf, ns_id, line - 1, 0, {
                        virt_text = { { text, "MyGitBlame" } },
                        virt_text_pos = "eol",
                        hl_mode = "combine",
                        priority = 10,
                    })
                end)
            end)
    end

    local map = vim.keymap.set
    map("n", "<leader>gb", show_blame_ghost, { desc = "Show line blame ghost" })

    local group = vim.api.nvim_create_augroup("ag_git_blame_ghost", { clear = true })

    vim.api.nvim_create_autocmd("CursorMoved", {
        group = group,
        callback = function(args)
            vim.api.nvim_buf_clear_namespace(args.buf, ns_id, 0, -1)
        end,
    })

    vim.api.nvim_create_autocmd("CursorHold", {
        group = group,
        callback = show_blame_ghost,
    })
end)
