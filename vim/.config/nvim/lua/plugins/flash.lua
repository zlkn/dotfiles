vim.pack.add({ "https://github.com/folke/flash.nvim" })
MiniMisc.safely("later", function()
    require("flash").setup({
        modes = {
            char = {
                enabled = true, -- Disable f, F, t, T motion
            },
        },
    })
    vim.keymap.set({ "n", "x", "o" }, "<CR>", function()
        if vim.bo.buftype ~= "" or vim.fn.getcmdwintype() ~= "" then
            return "<CR>"
        end
        return "<Cmd>lua require('flash').jump()<CR>"
    end, { desc = "Start flash jump mode", expr = true, silent = true })

    -- vim.keymap.set({ "n", "x", "o" }, "<c-space>", function()
    --     require("flash").treesitter({
    --         actions = {
    --             ["<c-space>"] = "next",
    --             ["<BS>"] = "prev",
    --         },
    --     })
    -- end, { desc = "Treesitter incremental selection" })
end)
