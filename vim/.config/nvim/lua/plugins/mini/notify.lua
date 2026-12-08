MiniMisc.safely("now", function()
    local win_config = function()
        local has_tabline = vim.o.showtabline == 2 or (vim.o.showtabline == 1 and #vim.api.nvim_list_tabpages() > 1)
        return { anchor = "NE", col = vim.o.columns, row = has_tabline and 1 or 0 }
    end
    require("mini.notify").setup({ window = { config = win_config, winblend = 0 } })
end)
