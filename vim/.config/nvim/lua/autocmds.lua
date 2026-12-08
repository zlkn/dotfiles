local function augroup(name)
    return vim.api.nvim_create_augroup("ag_" .. name, { clear = true })
end

local autocmd = vim.api.nvim_create_autocmd

-- Resize windows if the Vim window got resized
autocmd("VimResized", {
    group = augroup("resize_splits"),
    callback = function()
        local current_tab = vim.fn.tabpagenr()
        vim.cmd("tabdo wincmd =")
        vim.cmd("tabnext " .. current_tab)
    end,
})

-- Reread file on external changes
autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
    group = augroup("checktime"),
    callback = function()
        if vim.bo.buftype == "" then
            vim.cmd("checktime")
        end
    end,
})

-- Highlight on yank
autocmd("TextYankPost", {
    group = augroup("highlight_yank"),
    callback = function()
        vim.hl.on_yank({ higroup = "IncSearch", timeout = 400 })
    end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
autocmd("BufWritePre", {
    group = augroup("create_dir"),
    callback = function(event)
        if event.match:match("^%w%w+:[\\/][\\/]") then
            return
        end
        local file = vim.uv.fs_realpath(event.match) or event.match
        vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
    end,
})

-- Remember last cursor place (BufWinEnter runs after filetypedetect and guarantees active window)
local cursor_restore_exclude = { gitcommit = true, gitrebase = true }
autocmd("BufWinEnter", {
    group = augroup("cursor_restore"),
    callback = function(args)
        local buf = args.buf
        if vim.b[buf].ag_cursor_restored then
            return
        end
        vim.b[buf].ag_cursor_restored = true
        if cursor_restore_exclude[vim.bo[buf].filetype] or vim.bo[buf].buftype ~= "" then
            return
        end
        if vim.api.nvim_win_get_buf(0) ~= buf then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(buf, '"')
        local lcount = vim.api.nvim_buf_line_count(buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Show diagnostics in virtual lines only for the current buffer/line after cursor pause
local diag_vline_ns = vim.api.nvim_create_namespace("ag_cursorhold_diag")
local diag_buf = nil
local diag_group = augroup("diagnostic_virtual_lines")

local function hide_cursorhold_diag()
    if diag_buf then
        if vim.api.nvim_buf_is_valid(diag_buf) then
            vim.diagnostic.handlers.virtual_lines.hide(diag_vline_ns, diag_buf)
        end
        diag_buf = nil
    end
end

autocmd("CursorHold", {
    group = diag_group,
    callback = function(args)
        hide_cursorhold_diag()
        local buf = args.buf
        if not vim.diagnostic.is_enabled({ bufnr = buf }) then
            return
        end
        local lnum = vim.api.nvim_win_get_cursor(0)[1] - 1
        local diags = vim.diagnostic.get(buf, { lnum = lnum })
        if #diags > 0 then
            vim.diagnostic.handlers.virtual_lines.show(diag_vline_ns, buf, diags, { virtual_lines = {} })
            diag_buf = buf
        end
    end,
})

autocmd({ "CursorMoved", "InsertEnter", "BufLeave", "DiagnosticChanged" }, {
    group = diag_group,
    callback = hide_cursorhold_diag,
})
