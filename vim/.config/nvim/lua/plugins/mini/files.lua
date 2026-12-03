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
        MiniFiles.open(vim.api.nvim_buf_get_name(0), true)
    end, { desc = "Open MiniFiles" })
    vim.keymap.set("n", "<leader>fM", function()
        require("mini.files").open(vim.uv.cwd())
    end, { desc = "Open MiniFiles in CWD" })
end)
