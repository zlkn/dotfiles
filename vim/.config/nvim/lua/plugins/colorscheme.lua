vim.pack.add({
    "https://github.com/zenbones-theme/zenbones.nvim",
    "https://github.com/aktersnurra/no-clown-fiesta.nvim",
})
MiniMisc.safely("now", function()
    vim.cmd.colorscheme("manuscript")
end)
