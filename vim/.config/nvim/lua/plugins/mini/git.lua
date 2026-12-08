MiniMisc.safely("later", function()
    local git = require("mini.git")
    git.setup()

    local ns_id = vim.api.nvim_create_namespace("MyGitBlame")
    local max_modified_lines = 10000
    local active_job = nil
    local req_id = 0

    local function cancel_blame_job()
        if active_job then
            pcall(active_job.kill, active_job, 15)
            active_job = nil
        end
    end

    local function clear_blame(buf)
        req_id = req_id + 1
        cancel_blame_job()
        if buf and vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_clear_namespace(buf, ns_id, 0, -1)
        end
    end

    local function show_blame_ghost()
        local buf = vim.api.nvim_get_current_buf()
        if vim.bo[buf].buftype ~= "" then
            return
        end

        local fname = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf))
        if not fname then
            return
        end

        local data = git.get_buf_data(buf)
        if not data or not data.root then
            return
        end

        local line = vim.api.nvim_win_get_cursor(0)[1]
        local cmd = { "git", "blame", "-L", line .. "," .. line, "--porcelain" }
        local opts = { text = true, cwd = data.root }

        if vim.bo[buf].modified then
            if vim.api.nvim_buf_line_count(buf) > max_modified_lines then
                return
            end
            table.insert(cmd, "--contents")
            table.insert(cmd, "-")
            opts.stdin = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
        end
        table.insert(cmd, "--")
        table.insert(cmd, fname)

        clear_blame(buf)
        local current_req = req_id

        active_job = vim.system(cmd, opts, function(obj)
            if current_req ~= req_id then
                return
            end
            active_job = nil
            if obj.code ~= 0 or not obj.stdout then
                return
            end

            local text
            if obj.stdout:match("^0+%s") then
                text = " Not Committed Yet"
            else
                local author = obj.stdout:match("\nauthor ([^\n]+)")
                local summary = obj.stdout:match("\nsummary ([^\n]+)")
                local time = obj.stdout:match("\nauthor%-time (%d+)")
                if not author or not time then
                    return
                end
                local date = os.date("%Y-%m-%d", tonumber(time))
                text = string.format(" %s • %s • %s", author, date, summary or "")
            end

            vim.schedule(function()
                if current_req ~= req_id then
                    return
                end
                if not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_get_current_buf() ~= buf then
                    return
                end
                if vim.api.nvim_win_get_cursor(0)[1] ~= line then
                    return
                end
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

    vim.keymap.set("n", "<leader>gb", show_blame_ghost, { desc = "Show line blame ghost" })

    local group = vim.api.nvim_create_augroup("ag_git_blame_ghost", { clear = true })

    vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave", "TextChanged" }, {
        group = group,
        callback = function(args)
            clear_blame(args.buf)
        end,
    })

    vim.api.nvim_create_autocmd("CursorHold", {
        group = group,
        callback = show_blame_ghost,
    })
end)
