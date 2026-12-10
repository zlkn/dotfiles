local M = {}

local ns_id = vim.api.nvim_create_namespace("MyGitBlame")
local max_modified_lines = 10000

local active_job = nil
local active_buf = nil
local req_id = 0

local function parse_porcelain(stdout)
    if stdout:match("^0+%s") then
        return " Not Committed Yet"
    end

    local author = stdout:match("\nauthor ([^\n]+)")
    local time = stdout:match("\nauthor%-time (%d+)")
    if not author or not time then
        return nil
    end

    local summary = stdout:match("\nsummary ([^\n]+)") or ""
    return string.format(" %s • %s • %s", author, os.date("%Y-%m-%d", tonumber(time)), summary)
end

local function build_request(buf, line)
    if vim.bo[buf].buftype ~= "" then
        return nil
    end

    local fname = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf))
    if not fname then
        return nil
    end

    local data = require("mini.git").get_buf_data(buf)
    if not data or not data.root or not data.head then
        return nil
    end

    local cmd = { "git", "blame", "-L", line .. "," .. line, "--porcelain" }
    local opts = { text = true, cwd = vim.uv.fs_realpath(data.root) or data.root }

    if vim.bo[buf].modified then
        if vim.api.nvim_buf_line_count(buf) > max_modified_lines then
            return nil
        end
        local eol = vim.bo[buf].fileformat == "dos" and "\r\n" or "\n"
        vim.list_extend(cmd, { "--contents", "-" })
        opts.stdin = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), eol) .. eol
    end

    vim.list_extend(cmd, { "--", fname })
    return cmd, opts
end

local function render(buf, line, text)
    if not vim.api.nvim_buf_is_valid(buf) or vim.api.nvim_get_current_buf() ~= buf then
        return
    end
    if vim.api.nvim_win_get_cursor(0)[1] ~= line then
        return
    end

    vim.api.nvim_buf_set_extmark(buf, ns_id, line - 1, 0, {
        virt_text = { { text, "MyGitBlame" } },
        virt_text_pos = "eol",
        hl_mode = "combine",
        priority = 10,
    })
end

function M.clear(buf)
    if not active_buf and not active_job then
        return
    end
    if buf == 0 then
        buf = vim.api.nvim_get_current_buf()
    end
    if buf and active_buf and buf ~= active_buf then
        return
    end

    req_id = req_id + 1
    if active_job then
        pcall(active_job.kill, active_job, 15)
        active_job = nil
    end
    if active_buf and vim.api.nvim_buf_is_valid(active_buf) then
        vim.api.nvim_buf_clear_namespace(active_buf, ns_id, 0, -1)
    end
    active_buf = nil
end

function M.show()
    local buf = vim.api.nvim_get_current_buf()
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local cmd, opts = build_request(buf, line)
    if not cmd then
        return
    end

    M.clear()
    req_id = req_id + 1
    local current_req = req_id
    active_buf = buf

    active_job = vim.system(cmd, opts, function(obj)
        if current_req ~= req_id then
            return
        end
        active_job = nil

        if obj.code ~= 0 or not obj.stdout then
            return
        end

        local text = parse_porcelain(obj.stdout)
        if not text then
            return
        end

        vim.schedule(function()
            if current_req == req_id then
                render(buf, line, text)
            end
        end)
    end)
end

function M.setup()
    vim.keymap.set("n", "<leader>gb", M.show, { desc = "Show line blame ghost" })

    local group = vim.api.nvim_create_augroup("ag_git_blame_ghost", { clear = true })

    vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave", "TextChanged" }, {
        group = group,
        callback = function(args)
            M.clear(args.buf)
        end,
    })

    vim.api.nvim_create_autocmd("CursorHold", {
        group = group,
        callback = M.show,
    })
end

return M
