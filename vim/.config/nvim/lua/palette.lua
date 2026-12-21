local M = {}

function M.get()
    local palette
    if vim.o.background == "dark" then
        palette = require("palette_aqua_night")
    else
        palette = require("palette_aqua_day")
    end
    return palette
end

return M
