local M = {}

-- Jump to a given row:col in buf_id, in the window that triggered the picker
M.yaml_jump_to_node = function(buf_id, path)
    local sr, sc = path:match("^(%d+):(%d+)|")
    if not sr or not sc then
        return
    end
    local row, col = tonumber(sr), math.max(0, tonumber(sc) - 1) -- col is 0-based

    -- Get the window that launched the picker
    local state = MiniPick.get_picker_state()
    local win = state and state.windows and state.windows.target
    if not win or not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf_id then
        vim.notify("Target window not showing buffer " .. buf_id, vim.log.levels.ERROR)
        return
    end

    vim.api.nvim_set_current_win(win)
    vim.cmd("normal! m'")
    vim.api.nvim_win_set_cursor(win, { row, col })
    vim.cmd("normal! zv")
end

M.yaml_keytrail = function(_, opts)
    local items = require("yaml").get_all_paths()
    local buf_id = vim.api.nvim_get_current_buf()

    local source = {
        name = "YamlKeytrail",
        items = items,
        choose = function(item)
            M.yaml_jump_to_node(buf_id, item)
        end,
    }

    opts = vim.tbl_deep_extend("force", { source = source }, opts or {})
    return MiniPick.start(opts)
end

MiniMisc.safely("later", function()
    require("mini.pick").setup({
        window = {
            prompt_prefix = " ",
            config = function()
                local max_width = vim.o.columns
                local width = max_width

                if max_width > 160 then
                    width = math.floor(max_width * 0.618)
                elseif max_width > 120 then
                    width = 120
                end

                return { width = width, border = "rounded" }
            end,
        },
    })

    local map = vim.keymap.set
    local registry = MiniPick.registry

    registry.yaml_keytrail = M.yaml_keytrail

    map("n", "<leader><leader>", registry.files, { desc = "Files in rootdir" })
    map("n", "<leader>/", registry.grep_live, { desc = "Live grep" })
    map("n", "<leader>,", registry.buffers, { desc = "Open buffers" })
    map("n", "<leader>pgm", function()
        MiniExtra.pickers.git_files({ scope = "modified" })
    end, { desc = "Git modified files" })
    map("n", "<leader>pgh", function()
        MiniExtra.pickers.git_hunks()
    end, { desc = "Git hunks" })
    map("n", "<leader>pgc", "<cmd>Pick git_commits<CR>", { desc = "Git commits" })
    map("n", "<leader>pr", registry.resume, { desc = "Resume last search" })
    map("n", "<leader>pd", "<cmd>Pick diagnostic<CR>", { desc = "Diagnostics" })

    map("n", "<leader>*", function()
        local word = vim.fn.expand("<cword>")
        if word == "" then
            return
        end

        -- Defer query setting until after the picker window opens
        vim.schedule(function()
            if MiniPick.is_picker_active() then
                MiniPick.set_picker_query(vim.fn.split(word, "\\zs"))
            end
        end)

        MiniPick.builtin.grep_live()
    end, { desc = "Live grep word under cursor" })

    map("n", "<leader>py", "<cmd>Pick yaml_keytrail<CR>", { desc = "Pick YAML keytrail" })

    map("n", "<leader>pc", function()
        MiniPick.builtin.grep({ pattern = "^<<<<<<<" })
    end, { desc = "Merge conflicts" })
end)

MiniMisc.safely("now", function()
    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("ag_lsp_pick_keymaps", { clear = true }),
        callback = function(args)
            local map = function(lhs, rhs, desc)
                vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
            end

            map("gD", "<cmd>Pick lsp scope='declaration'<CR>", "Goto declaration")
            map("gd", "<cmd>Pick lsp scope='definition'<CR>", "Goto definition")
            map("gri", "<cmd>Pick lsp scope='implementation'<CR>", "Goto implementation")
            map("grr", "<cmd>Pick lsp scope='references'<CR>", "Goto references")
            map("gy", "<cmd>Pick lsp scope='type_definition'<CR>", "Goto t[y]pe definition")
        end,
    })
end)
