vim.pack.add({ "https://github.com/HiPhish/rainbow-delimiters.nvim" })
MiniMisc.safely("later", function()
    local suite_rainbow = {
        "RainbowDelimiterRed",
        "RainbowDelimiterYellow",
        "RainbowDelimiterBlue",
        "RainbowDelimiterOrange",
        "RainbowDelimiterGreen",
        "RainbowDelimiterViolet",
        "RainbowDelimiterCyan",
    }

    -- Enable rainbow delimeters on demand
    vim.g.rainbow_delimiters_enabled = false

    require("rainbow-delimiters.setup").setup({
        highlight = suite_rainbow,
        condition = function()
            return false
        end,
    })

    local toggle_rainbow_delimiter = function()
        local rd = require("rainbow-delimiters")
        rd.toggle(0)
        vim.notify((rd.is_enabled(0) and "Enable" or "Disable") .. " rainbow delimiters")
    end
    vim.keymap.set("n", "<leader>tr", toggle_rainbow_delimiter, { desc = "Toggle rainbow delimiters" })
end)
