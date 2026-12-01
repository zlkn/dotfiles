vim.g.mapleader = " "

vim.o.mouse = "a" -- Enable mouse support

-- disable netrw
-- use mini-files instead
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Don't spawn trash on fs
vim.o.undofile = true     -- Enable persistent undo (see also `:h undodir`)
vim.o.backup = false      -- Don't store backup while overwriting the file
vim.o.writebackup = false -- Don't store backup while overwriting the file

-- UI options
vim.o.number = true
vim.o.cmdheight = 0
vim.o.scrolloff = 5
vim.o.wrap = false          -- Display long lines as just one line
vim.o.cursorline = true     -- Highlight the current line
vim.o.statuscolumn = "%l%s" -- Sign columng after numbers
vim.o.signcolumn = "yes"    -- Always show sign column (otherwise it will shift text)
vim.o.fillchars = "eob: "   -- Don't show `~` outside of buffer
vim.o.updatetime = 1000

vim.opt.clipboard = "unnamedplus" -- Copy to system clipbiard
vim.opt.winborder = "rounded"

-- Editing
vim.o.ignorecase = true                             -- Ignore case when searching (use `\C` to force not doing that)
vim.o.incsearch = true                              -- Show search results while typing
vim.fn.searchcount({ maxcount = 0 })                -- maxcount = 0 makes the number not be capped at 99
vim.o.infercase = true                              -- Infer letter cases for a richer built-in keyword completion
vim.o.smartcase = true                              -- Don't ignore case when searching if pattern has upper case
vim.o.smartindent = true                            -- Make indenting smart

vim.o.completeopt = "menuone,noselect,fuzzy,nosort" -- Customize completions
vim.o.virtualedit = "block"                         -- Allow going past the end of line in visual block mode
vim.o.formatoptions = "qjl1"                        -- Don't autoformat comments

-- -- stolen from tjdevries
-- vim.o.formatoptions = {
--     - "a" -- Auto formatting is BAD.
--     - "t" -- Don't auto format my code. I got linters for that.
--     + "c" -- In general, I like it when comments respect textwidth
--     + "q" -- Allow formatting comments w/ gq
--     - "o" -- O and o, don't continue comments
--     - "r" -- But do continue when pressing enter.
--     + "n" -- Indent past the formatlistpat, not underneath it.
--     + "j" -- Auto-remove comments if possible.
--     - "2" -- I'm not in gradeschool anymore
--     }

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
    underline = false,
    float = {
        -- UI.
        header = false,
        border = "single",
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

-- Enable the display of invisible characters
vim.opt.list = true

-- Configure the characters used for tabs and leading spaces
vim.opt.listchars:append({
    -- For tabs: A pipe followed by a space
    tab = "▏ ",

    -- For spaces: A pipe followed by spaces.
    -- NOTE: Adjust the spaces after the pipe to match your indent size!
    -- e.g., "▏ " for an indent of 2, or "▏   " for an indent of 4.
    leadmultispace = "▏   ",
    trail = "·",
})
