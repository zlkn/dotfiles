MiniMisc.safely("now", function()
    local files = require("mini.files")
    files.setup({
        windows = {
            preview = true,
            width_focus = 50,
            width_preview = 80,
        },
        options = {
            use_as_default_explorer = true,
        },
    })
    vim.keymap.set("n", "<leader>fm", function()
        local buf_name = vim.api.nvim_buf_get_name(0)
        local path = (buf_name ~= "" and vim.uv.fs_stat(buf_name)) and buf_name or vim.uv.cwd()
        files.open(path, true)
    end, { desc = "Open MiniFiles" })
    vim.keymap.set("n", "<leader>fM", function()
        require("mini.files").open(vim.uv.cwd())
    end, { desc = "Open MiniFiles in CWD" })
end)
