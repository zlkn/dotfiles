vim.g.mapleader = " "

vim.o.mouse = "a" -- Enable mouse support

-- Disable netrw (use mini.files instead)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Persistent undo (stored in stdpath("state")/undo) and safe writes without leaving backups
vim.o.undofile = true
vim.o.backup = false
vim.o.writebackup = true

-- UI options
vim.o.number = true
vim.o.cmdheight = 0
vim.o.laststatus = 3
vim.o.showtabline = 2
vim.o.showmode = false
vim.o.scrolloff = 5
vim.o.wrap = false -- Display long lines as just one line
vim.o.cursorline = true -- Highlight the current line
vim.o.statuscolumn = "%l%s" -- Sign column after numbers
vim.o.signcolumn = "yes" -- Always show sign column (otherwise it will shift text)
vim.o.fillchars = "eob: " -- Don't show `~` outside of buffer
vim.o.updatetime = 1000

vim.opt.clipboard = "unnamedplus" -- Copy to system clipboard
vim.opt.winborder = "rounded"

-- Editing & fallback indentation (overridden by .editorconfig / ftplugin / treesitter)
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.ignorecase = true -- Ignore case when searching (use `\C` to force not doing that)
vim.o.incsearch = true -- Show search results while typing
vim.o.infercase = true -- Infer letter cases for a richer built-in keyword completion
vim.o.smartcase = true -- Don't ignore case when searching if pattern has upper case

vim.o.completeopt = "menuone,noselect,fuzzy,nosort" -- Customize completions
vim.o.virtualedit = "block" -- Allow going past the end of line in visual block mode

vim.opt.guicursor = {
    "n-v-c:block-Cursor/lCursor-blinkwait6000-blinkon800-blinkoff200",
    "i-ci:ver25-Cursor/lCursor-blinkwait6000-blinkon800-blinkoff200",
    "r:hor50-Cursor/lCursor-blinkwait6000-blinkon800-blinkoff200",
}

vim.g.symbols = {
    error = "✘ ",
    warn = "󱐌 ",
    info = " ",
    hint = "󰌶 ",
}

vim.diagnostic.config({
    virtual_lines = false,
    virtual_text = false,
    underline = false,
    float = {
        header = false,
        border = "rounded",
        focusable = true,
    },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = vim.g.symbols.error,
            [vim.diagnostic.severity.WARN] = vim.g.symbols.warn,
            [vim.diagnostic.severity.INFO] = vim.g.symbols.info,
            [vim.diagnostic.severity.HINT] = vim.g.symbols.hint,
        },
    },
    severity_sort = true,
    update_in_insert = false,
})

-- Display invisible characters (indent guides are handled by mini.indentscope)
vim.opt.list = true
vim.opt.listchars:append({
    tab = "▏ ",
    trail = "·",
})
