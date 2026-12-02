vim.pack.add({
    "https://github.com/zenbones-theme/zenbones.nvim",
    "https://github.com/aktersnurra/no-clown-fiesta.nvim",
})
MiniMisc.safely("later", function()
    vim.cmd.colorscheme("manuscript")
end)
