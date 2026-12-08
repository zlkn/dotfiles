vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter-context" })

MiniMisc.safely("later", function()
    require("treesitter-context").setup({
        max_lines = 4,
        min_window_height = 30,
        mode = "topline",
    })
end)
