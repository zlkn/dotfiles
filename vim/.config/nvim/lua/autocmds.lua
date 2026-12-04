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
        if vim.o.buftype ~= "nofile" then
            vim.cmd("checktime")
        end
    end,
})

-- Highlight on yank
autocmd("TextYankPost", {
    group = augroup("highlight_yank"),
    callback = function()
        local timeout = 400
        vim.hl.on_yank({ higroup = "IncSearch", timeout = timeout })

        -- local old_hl = vim.api.nvim_get_hl(0, { name = "MiniCursorwordCurrent" })
        -- vim.api.nvim_set_hl(0, "MiniCursorwordCurrent", { link = "IncSearch" })
        -- vim.highlight.on_yank({ higroup = "IncSearch", timeout = timeout })
        -- vim.defer_fn(function()
        --     vim.api.nvim_set_hl(0, "MiniCursorwordCurrent", old_hl)
        -- end, timeout)
    end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
autocmd({ "BufWritePre" }, {
    group = augroup("create_dir"),
    callback = function(event)
        if event.match:match("^%w%w+:[\\/][\\/]") then
            return
        end
        local file = vim.uv.fs_realpath(event.match) or event.match
        vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
    end,
})

-- Remember last cursor place
local cursor_restore_exclude = { gitcommit = true, gitrebase = true }
autocmd("BufReadPost", {
    group = augroup("global"),
    callback = function(args)
        local buf = args.buf
        if cursor_restore_exclude[vim.bo[buf].filetype] or vim.bo[buf].buftype ~= "" then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(buf, '"')
        local lcount = vim.api.nvim_buf_line_count(buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- https://www.reddit.com/r/neovim/comments/1ms0jrs/poor_mans_autoformatter_with_treesitter/
-- LSP and fallback treesitter autoformat
-- vim.api.nvim_create_autocmd('BufWritePre', {
--     pattern = '*',
--     callback = function()
--         if next(vim.lsp.get_clients { bufnr = 0 }) ~= nil then
--             vim.lsp.buf.format { async = false }
--         else
--             local pos = vim.api.nvim_win_get_cursor(0)
--             vim.cmd 'normal! gg0=G'
--             vim.api.nvim_win_set_cursor(0, pos)
--         end
--     end,
-- })

-- -- Show cursorline in current window in normal mode
-- autocmd({ "InsertLeave", "WinEnter" }, {
--     group = augroup("cursorline"),
--     callback = function()
--         vim.o.cursorline = true
--     end,
-- })
--
-- -- Hide cursorline in insert mode and on windows leave
-- autocmd({ "InsertEnter", "WinLeave" }, {
--     group = augroup("cursorline"),
--     callback = function()
--         vim.o.cursorline = false
--     end,
-- })

-- Show diagnostics in virtual lines only after cursor pause
local diag_shown = false
local diag_group = augroup("diagnostic_virtual_lines")

autocmd("CursorHold", {
    group = diag_group,
    callback = function()
        if diag_shown then
            return
        end
        local lnum = vim.api.nvim_win_get_cursor(0)[1] - 1
        if #vim.diagnostic.get(0, { lnum = lnum }) > 0 then
            vim.diagnostic.config({ virtual_lines = { current_line = true } })
            diag_shown = true
        end
    end,
})

autocmd({ "CursorMoved", "InsertEnter", "BufLeave" }, {
    group = diag_group,
    callback = function()
        if diag_shown then
            vim.diagnostic.config({ virtual_lines = false })
            diag_shown = false
        end
    end,
})
