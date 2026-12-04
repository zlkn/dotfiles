local map = vim.keymap.set
-- Enhance buffer scroling
map("n", "<S-Enter>", "<C-d>", { noremap = true, silent = true })
map("n", "<C-Enter>", "<C-u>", { noremap = true, silent = true })

-- Permanent delete without copy in buffer
map({ "n", "x" }, "x", '"_x')
map({ "n", "x" }, "X", '"_X')

-- Keymaps for run lua code in selection
map("n", "<leader>rx", "<cmd>source %<CR>", { desc = "Execute lua code" })
map("x", "<leader>rx", ":.lua<CR>", { desc = "Execute lua code" })

-- Split window
map("n", "<leader>\\", "<cmd>vsplit<CR>", { desc = "Split vertical" })
map("n", "<leader>-", "<cmd>split<CR>", { desc = "Split horizontal" })

-- Jump
map("n", "L", ":bnext<CR>", { noremap = true, silent = true })
map("n", "H", ":bprev<CR>", { noremap = true, silent = true })

-- Exit
-- Map <leader>qq to exit without saving
map("n", "<leader>qq", ":q!<CR>", { desc = "Exit buffer without saving", noremap = true, silent = true })
map("n", "<leader>qa", ":qa!<CR>", { desc = "Exit nvim without saving", noremap = true, silent = true })

-- Map <leader>wq to save and then exit
map("n", "<leader>wq", ":wq<CR>", { desc = "Save and Exit", noremap = true, silent = true })
map("n", "<leader>ww", ":w<CR>", { desc = "Save and Format", noremap = true, silent = false })

-- map("n", "[d", function()
--     vim.diagnostic.jump({ count = -1, float = false })
-- end)
-- map("n", "]d", function()
--     vim.diagnostic.jump({ count = 1, float = false })
-- end)

-- make < > shifts keep selection
map("x", "<", "<gv", { noremap = true, silent = true })
map("x", ">", ">gv", { noremap = true, silent = true })

vim.keymap.set("n", "<C-Space>", "van", { remap = true, desc = "Select treesitter node" })
vim.keymap.set("x", "<C-Space>", "an", { remap = true, desc = "Expand to parent treesitter node" })

-- somewhere in your init.lua or a helper module:

-- Create a Vim command
-- vim.cmd([[command! YamlCurrentPosition lua print(require('yaml').get_treesitter_path('yaml')) ]])
vim.api.nvim_create_user_command("YamlCurrentPosition", function()
    print(require("yaml").get_treesitter_path("yaml"))
end, {})
-- vim.cmd([[command! YamlGetAllPaths lua print(require('yaml').get_all_paths()) ]])
vim.api.nvim_create_user_command("YamlGetAllPaths", function()
    vim.print(require("yaml").get_all_paths())
end, {})

vim.api.nvim_create_user_command("YamlSchemas", function()
    local client = vim.lsp.get_clients({ bufnr = 0, name = "yamlls" })[1]
    if not client then
        vim.notify("No yamlls client attached to current buffer", vim.log.levels.WARN)
        return
    end
    local schemas = client.config.settings and client.config.settings.yaml and client.config.settings.yaml.schemas
    vim.print(schemas or {})
end, {})

vim.api.nvim_create_user_command("Yaml", function()
    require("yaml").yaml_get_json_schema()
end, {})

local function CopyRelativePathToClipboard()
    local filepath = vim.api.nvim_buf_get_name(0)
    if filepath == "" then
        vim.notify("No file loaded", vim.log.levels.WARN)
        return
    end

    local relative_path = vim.fn.fnamemodify(filepath, ":.")

    -- Copy to system clipboard
    vim.fn.setreg("+", relative_path)

    -- Optionally notify
    vim.notify("Copied relative path to clipboard: " .. relative_path, vim.log.levels.INFO)
end

map("n", "<leader>cp", CopyRelativePathToClipboard, { desc = "Copy relative path to clipboard" })
map("n", "<leader>ct", function()
    MiniTrailspace.trim()
    MiniTrailspace.trim_last_lines()
end, { desc = "Trim trailing whitespace" })
vim.keymap.set('n', '<leader>cd', function()
    local line = vim.api.nvim_win_get_cursor(0)[1] - 1
    local diagnostics = vim.diagnostic.get(0, { lnum = line })

    if vim.tbl_isempty(diagnostics) then
        vim.notify("No diagnostics on current line", vim.log.levels.WARN)
        return
    end

    -- Combine messages (if there are multiple diagnostics on the same line)
    local lines = {}
    for _, diag in ipairs(diagnostics) do
        table.insert(lines, diag.message)
    end
    local message = table.concat(lines, "\n")

    -- Save to system clipboard ('+' register)
    vim.fn.setreg('+', message)
    vim.notify("Copied diagnostic:\n" .. message, vim.log.levels.INFO)
end, { desc = "Copy line diagnostics to clipboard" })

-- Toggle current hlsearch
map("n", "<leader>th", function()
    vim.v.hlsearch = vim.v.hlsearch ~= 1
    vim.print((vim.o.hlsearch and vim.v.hlsearch == 1 and "Enable" or "Disable") .. " hlsearch")
end, { desc = "Toggle hlsearch" })

-- Toggle inlay_hint
map("n", "<leader>ti", function()
    local enabled = not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    vim.lsp.inlay_hint.enable(enabled, { bufnr = 0 })
    print((enabled and "Enable" or "Disable") .. " inlay hints")
end, { desc = "Toggle inlay hint" })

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
