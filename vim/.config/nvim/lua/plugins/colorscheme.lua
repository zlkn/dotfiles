MiniMisc.safely("now", function()
    vim.cmd.colorscheme("manuscript")
end)

MiniMisc.safely("later", function()
    vim.pack.add({
        { src = "https://github.com/zenbones-theme/zenbones.nvim" },
    })
end)
