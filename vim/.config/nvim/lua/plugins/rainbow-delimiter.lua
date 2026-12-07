vim.pack.add({ "https://github.com/HiPhish/rainbow-delimiters.nvim" }, { load = function() end })

local loaded = false

local function ensure_loaded()
    if loaded then
        return
    end
    vim.g.rainbow_delimiters = {
        highlight = {
            "RainbowDelimiterRed",
            "RainbowDelimiterYellow",
            "RainbowDelimiterBlue",
            "RainbowDelimiterOrange",
            "RainbowDelimiterGreen",
            "RainbowDelimiterViolet",
            "RainbowDelimiterCyan",
        },
        condition = function()
            return false
        end,
    }
    vim.cmd.packadd("rainbow-delimiters.nvim")
    loaded = true
end

vim.keymap.set("n", "<leader>tr", function()
    ensure_loaded()
    local rd = require("rainbow-delimiters")
    rd.toggle(0)
    vim.notify((rd.is_enabled(0) and "Enable" or "Disable") .. " rainbow delimiters")
end, { desc = "Toggle rainbow delimiters" })
