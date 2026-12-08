local map = vim.keymap.set

-- Enhance buffer scrolling
map("n", "<S-Enter>", "<C-d>", { silent = true })
map("n", "<C-Enter>", "<C-u>", { silent = true })

-- Permanent delete without copying to register
map({ "n", "x" }, "x", '"_x')
map({ "n", "x" }, "X", '"_X')

-- Run Lua code
map("n", "<leader>rx", "<cmd>source %<CR>", { desc = "Source current file" })
map("x", "<leader>rx", ":lua<CR>", { desc = "Execute selected Lua" })

-- Split window
map("n", "<leader>\\", "<cmd>vsplit<CR>", { desc = "Split vertical" })
map("n", "<leader>-", "<cmd>split<CR>", { desc = "Split horizontal" })

-- Buffer navigation
map("n", "L", "<cmd>bnext<CR>", { desc = "Next buffer", silent = true })
map("n", "H", "<cmd>bprev<CR>", { desc = "Prev buffer", silent = true })

-- Quit / Write (lowercase safe, uppercase force)
map("n", "<leader>qq", "<cmd>q<CR>", { desc = "Quit window", silent = true })
map("n", "<leader>qQ", "<cmd>q!<CR>", { desc = "Force quit window", silent = true })
map("n", "<leader>qa", "<cmd>qa<CR>", { desc = "Quit all", silent = true })
map("n", "<leader>qA", "<cmd>qa!<CR>", { desc = "Force quit all", silent = true })
map("n", "<leader>wq", "<cmd>wq<CR>", { desc = "Save and quit", silent = true })
map("n", "<leader>ww", "<cmd>w<CR>", { desc = "Save buffer" })
map("n", "<leader>wW", "<cmd>noautocmd w<CR>", { desc = "Save without format/autocmds" })

-- Keep visual selection when shifting
map("x", "<", "<gv", { silent = true })
map("x", ">", ">gv", { silent = true })

-- Treesitter incremental selection (built-in 0.12 `an` / `in`)
map("n", "<C-Space>", "van", { remap = true, desc = "Select treesitter node" })
map("x", "<C-Space>", "an", { remap = true, desc = "Expand treesitter node" })
map("x", "<BS>", "in", { remap = true, desc = "Shrink treesitter node" })

local function copy_relative_path()
    local filepath = vim.api.nvim_buf_get_name(0)
    if filepath == "" then
        vim.notify("No file loaded", vim.log.levels.WARN)
        return
    end

    local relative_path = vim.fn.fnamemodify(filepath, ":.")
    vim.fn.setreg("+", relative_path)
    vim.notify("Copied relative path: " .. relative_path, vim.log.levels.INFO)
end

map("n", "<leader>cp", copy_relative_path, { desc = "Copy relative path" })
map("n", "<leader>ct", function()
    MiniTrailspace.trim()
    MiniTrailspace.trim_last_lines()
end, { desc = "Trim trailing whitespace" })

map("n", "<leader>cd", function()
    local line = vim.api.nvim_win_get_cursor(0)[1] - 1
    local diagnostics = vim.diagnostic.get(0, { lnum = line })

    if vim.tbl_isempty(diagnostics) then
        vim.notify("No diagnostics on current line", vim.log.levels.WARN)
        return
    end

    local lines = {}
    for _, diag in ipairs(diagnostics) do
        table.insert(lines, diag.message)
    end
    local message = table.concat(lines, "\n")

    vim.fn.setreg("+", message)
    vim.notify("Copied diagnostic:\n" .. message, vim.log.levels.INFO)
end, { desc = "Copy line diagnostics" })

-- Toggle current hlsearch
map("n", "<leader>th", function()
    vim.v.hlsearch = vim.v.hlsearch ~= 1
    vim.notify((vim.o.hlsearch and vim.v.hlsearch == 1 and "Enable" or "Disable") .. " hlsearch", vim.log.levels.INFO)
end, { desc = "Toggle hlsearch" })

-- Toggle inlay hints
map("n", "<leader>ti", function()
    local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    vim.lsp.inlay_hint.enable(enabled, { bufnr = 0 })
    vim.notify((enabled and "Enable" or "Disable") .. " inlay hints", vim.log.levels.INFO)
end, { desc = "Toggle inlay hints" })

map("n", "<leader>gd", function()
    MiniDiff.toggle_overlay()
end, { desc = "Toggle diff overlay" })

map("n", "<leader>gg", "<cmd>Git diff<CR>", { desc = "Git diff" })

-- vim.pack plugin manager
map("n", "<leader>vp", function()
    vim.pack.update()
end, { desc = "Update plugins (vim.pack)" })

map("n", "<leader>vl", function()
    vim.pack.update(nil, { offline = true })
end, { desc = "List installed plugins (vim.pack)" })
