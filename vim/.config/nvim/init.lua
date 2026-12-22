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

-- THIS IS COMMENT
vim.pack.add({ "https://github.com/nvim-mini/mini.nvim" })
require("mini.misc").setup()

require("options")
require("autocmds")
require("keymaps")

MiniMisc.safely("later", function()
    require("mini.trailspace").setup()
    require("mini.indentscope").setup({ symbol = "▏" })
    require("yaml").setup()
end)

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
require("plugins.mini.statusline")
require("plugins.mini.jump")

-- Enhance UI
require("plugins.colorscheme")
require("plugins.rainbow-delimiter")
require("plugins.smart-splits")

-- Syntax highlighting
require("plugins.treesitter")
require("plugins.nvim-treesitter-context")

-- Completion / LSP / autoformat / docs
require("plugins.completion")
require("plugins.nvim-lspconfig")
require("plugins.brygga")
require("plugins.conform")
