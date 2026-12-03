vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("ag_vimpack", { clear = true }),
    callback = function(ev)
        local data = ev.data
        if data.spec.name == "nvim-treesitter" and (data.kind == "install" or data.kind == "update") then
            if not data.active then
                vim.cmd.packadd("nvim-treesitter")
            end
            require("nvim-treesitter").update()
        end
    end,
})

vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })
require("mini.misc").setup()

require("options")
require("autocmds")
require("keymaps")

require("mini.visits").setup()
require("mini.trailspace").setup()
require('mini.indentscope').setup({ symbol = "▏" })

require("plugins.mini.clue")
require("plugins.mini.files")
require("plugins.mini.pairs")
require("plugins.mini.pick")
require("plugins.mini.extra")
require("plugins.mini.surround")
require("plugins.mini.cursorword")
require("plugins.mini.hipatterns")
require("plugins.mini.icons")
require("plugins.mini.notify")
require("plugins.mini.git")
require("plugins.mini.diff")
require("plugins.mini.snippets")

-- Enhance ui
require("plugins.colorscheme")
require("plugins.rainbow-delimiter")
require("plugins.smart-splits")
require("plugins.lualine")
require("plugins.flash")

-- Syntax highlight
require("plugins.nvim-treesitter")
require("plugins.nvim-treesitter-context")

-- LSP/completion/autoformat/docs
require("plugins.nvim-lspconfig")
require("plugins.completion")
require("plugins.brygga")
require("plugins.conform")
