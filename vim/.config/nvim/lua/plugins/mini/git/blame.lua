local M = {}

local ns = vim.api.nvim_create_namespace("MyGitBlame")
local enabled = true
local job, active_buf

local function format_blame(out)
    if out:match("^0+%s") then
        return " Not Committed Yet"
    end
    local author, time = out:match("\nauthor ([^\n]+)"), out:match("\nauthor%-time (%d+)")
    if not author or not time then
        return
    end
    return string.format(" %s • %s • %s", author, os.date("%Y-%m-%d", tonumber(time)), out:match("\nsummary ([^\n]+)") or "")
end

local function clear()
    if job then
        pcall(job.kill, job, 15)
        job = nil
    end
    if active_buf and vim.api.nvim_buf_is_valid(active_buf) then
        vim.api.nvim_buf_clear_namespace(active_buf, ns, 0, -1)
    end
    active_buf = nil
end

local function show(buf, fname, root)
    if not enabled then
        return
    end
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local cmd = { "git", "blame", "-L", line .. "," .. line, "--porcelain" }
    local opts = { text = true, cwd = root }

    if vim.bo[buf].modified then
        if vim.api.nvim_buf_line_count(buf) > 10000 then
            return
        end
        local eol = vim.bo[buf].fileformat == "dos" and "\r\n" or "\n"
        vim.list_extend(cmd, { "--contents", "-" })
        opts.stdin = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), eol) .. eol
    end
    vim.list_extend(cmd, { "--", fname })

    clear()
    active_buf = buf
    local cur
    cur = vim.system(cmd, opts, function(res)
        local text = res.code == 0 and res.stdout and format_blame(res.stdout)
        if not text then
            return
        end
        vim.schedule(function()
            if job ~= cur or not vim.api.nvim_buf_is_valid(buf) then
                return
            end
            job = nil
            vim.api.nvim_buf_set_extmark(buf, ns, line - 1, 0, {
                virt_text = { { text, "MyGitBlame" } },
                virt_text_pos = "eol",
                hl_mode = "combine",
                priority = 10,
            })
        end)
    end)
    job = cur
end

function M.setup()
    local group = vim.api.nvim_create_augroup("ag_git_blame_ghost", { clear = true })

    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "MiniGitUpdated",
        callback = function(ev)
            local buf = (type(ev.data) == "table" and ev.data.buf) or ev.buf
            if not vim.api.nvim_buf_is_valid(buf) or vim.b[buf].ag_blame or vim.bo[buf].buftype ~= "" then
                return
            end
            local s, fname = vim.b[buf].minigit_summary, vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf))
            if not (s and s.root and s.head and fname) then
                return
            end

            vim.b[buf].ag_blame = true
            local root = vim.uv.fs_realpath(s.root) or s.root
            local on_show = function()
                show(buf, fname, root)
            end

            vim.keymap.set("n", "<leader>tb", function()
                enabled = not enabled
                if enabled then
                    on_show()
                else
                    clear()
                end
                vim.notify((enabled and "Enable" or "Disable") .. " git blame", vim.log.levels.INFO)
            end, { buffer = buf, desc = "Toggle git blame" })
            vim.api.nvim_create_autocmd("CursorHold", { group = group, buffer = buf, callback = on_show })
            vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave", "TextChanged" }, {
                group = group,
                buffer = buf,
                callback = function()
                    if buf == active_buf then
                        clear()
                    end
                end,
            })
        end,
    })
end

return M
