local M = {}
local H = {}

M.setup = function()
    local group = vim.api.nvim_create_augroup("ag_git_blame_ghost", { clear = true })

    vim.keymap.set("n", "<leader>tb", function()
        H.enabled = not H.enabled
        if H.enabled then
            H.show()
        else
            H.clear()
        end
        vim.notify((H.enabled and "Enable" or "Disable") .. " git blame", vim.log.levels.INFO)
    end, { desc = "Toggle git blame" })

    vim.api.nvim_create_autocmd("CursorHold", { group = group, callback = H.show })
    vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave", "WinLeave", "TextChanged", "BufUnload" }, {
        group = group,
        callback = function(event)
            if event.buf == H.active_buf then
                H.clear()
            end
        end,
    })
end

-- Helper data ================================================================
H.ns = vim.api.nvim_create_namespace("MyGitBlame")
H.enabled = true
H.job = nil
H.active_buf = nil

-- Helper functionality =======================================================
H.show = function()
    if not H.enabled then
        return
    end

    local buf = vim.api.nvim_get_current_buf()
    local fname, root = H.get_target(buf)
    if not fname then
        return
    end

    H.clear()
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local cmd, opts = H.build_cmd(buf, fname, root, line)
    if not cmd then
        return
    end

    local current_job
    local ok, proc = pcall(vim.system, cmd, opts, function(result)
        local text = result.code == 0 and result.stdout and H.format_blame(result.stdout)
        vim.schedule(function()
            H.apply_result(current_job, buf, line, text)
        end)
    end)
    if ok then
        current_job, H.job, H.active_buf = proc, proc, buf
    end
end

H.clear = function()
    if H.job then
        pcall(H.job.kill, H.job, 15)
        H.job = nil
    end
    if H.active_buf and vim.api.nvim_buf_is_valid(H.active_buf) then
        vim.api.nvim_buf_clear_namespace(H.active_buf, H.ns, 0, -1)
    end
    H.active_buf = nil
end

H.get_target = function(buf)
    local summary = vim.b[buf].minigit_summary
    local fname = vim.api.nvim_buf_get_name(buf)
    local is_git_buf = summary and summary.root and summary.head and summary.head ~= "" and vim.bo[buf].buftype == ""
    if not is_git_buf or fname == "" or not vim.uv.fs_stat(fname) then
        return
    end

    local status = summary.status or ""
    if status == "??" or status == "!!" or vim.startswith(status, "A") then
        return
    end

    local root = summary.root
    if not vim.startswith(fname, root .. "/") then
        fname, root = vim.uv.fs_realpath(fname), vim.uv.fs_realpath(root) or root
    end
    return fname, root
end

H.build_cmd = function(buf, fname, root, line)
    local cmd = { "git", "--no-optional-locks", "-c", "gc.auto=0", "blame", "-L", line .. "," .. line, "--porcelain" }
    local opts = { text = true, cwd = root, timeout = 3000, stderr = false }

    if vim.bo[buf].modified then
        if vim.api.nvim_buf_line_count(buf) > 10000 then
            return
        end
        local eol = vim.bo[buf].fileformat == "dos" and "\r\n" or "\n"
        local tail = (vim.bo[buf].eol or vim.bo[buf].fixeol) and eol or ""
        vim.list_extend(cmd, { "--contents", "-" })
        opts.stdin = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), eol) .. tail
    end

    vim.list_extend(cmd, { "--", fname })
    return cmd, opts
end

H.apply_result = function(current_job, buf, line, text)
    if H.job ~= current_job then
        return
    end
    H.job = nil

    local same_buf = text and vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_get_current_buf() == buf
    if not same_buf or line > vim.api.nvim_buf_line_count(buf) or vim.api.nvim_win_get_cursor(0)[1] ~= line then
        H.active_buf = nil
        return
    end

    vim.api.nvim_buf_set_extmark(buf, H.ns, line - 1, 0, {
        virt_text = { { text, "MyGitBlame" } },
        virt_text_pos = "eol",
        hl_mode = "combine",
        priority = 10,
    })
end

H.format_blame = function(stdout)
    if stdout:match("^0+%s") then
        return " Not Committed Yet"
    end
    local author, time = stdout:match("\nauthor ([^\n]+)"), stdout:match("\nauthor%-time (%d+)")
    if not author or not time then
        return
    end
    local summary = stdout:match("\nsummary ([^\n]+)")
    return string.format(" %s • %s%s", author, os.date("%Y-%m-%d", tonumber(time)), summary and (" • " .. summary) or "")
end

return M
