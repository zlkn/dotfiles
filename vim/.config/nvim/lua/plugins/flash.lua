vim.pack.add({ "https://github.com/folke/flash.nvim" })

MiniMisc.safely("later", function()
    require("flash").setup({
        modes = {
            char = {
                enabled = true, -- Enhance f, F, t, T motions
            },
        },
    })

    vim.keymap.set({ "n", "x", "o" }, "<CR>", function()
        if vim.bo.buftype ~= "" or vim.fn.getcmdwintype() ~= "" then
            return "<CR>"
        end
        return "<Cmd>lua require('flash').jump()<CR>"
    end, { desc = "Start flash jump mode", expr = true, silent = true })
end)
