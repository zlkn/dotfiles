MiniMisc.safely("later", function()
    require("mini.jump").setup()

    local jump2d = require("mini.jump2d")
    jump2d.setup({
        labels = "asdfghjklqwertyuiopzxcvbnm",
        view = {
            dim = true,
            n_steps_ahead = 2,
        },
        allowed_lines = {
            blank = false,
            fold = false,
        },
        allowed_windows = {
            current = true,
            not_current = true,
        },
        mappings = {
            start_jumping = "",
        },
        silent = true,
    })

    -- Enter native IncSearch with <CR> in normal buffers
    vim.keymap.set({ "n", "x", "o" }, "<CR>", function()
        if vim.bo.buftype ~= "" or vim.fn.getcmdwintype() ~= "" then
            return "<CR>"
        end
        return "/"
    end, { desc = "Search (IncSearch + jump2d)", expr = true })

    local function apply_case_flags(pattern)
        if pattern:find("\\[cC]") then
            return pattern
        end
        if vim.o.ignorecase and not (vim.o.smartcase and pattern:find("%u")) then
            return "\\c" .. pattern
        end
        return "\\C" .. pattern
    end

    local function has_multiple_visible_matches(re, current_only)
        local wins = current_only and { vim.api.nvim_get_current_win() } or vim.api.nvim_tabpage_list_wins(0)
        local count = 0

        for _, win in ipairs(wins) do
            if vim.api.nvim_win_get_config(win).relative == "" then
                local buf = vim.api.nvim_win_get_buf(win)
                vim.api.nvim_win_call(win, function()
                    local top = vim.fn.line("w0")
                    local bot = vim.fn.line("w$")
                    local lnum = top

                    while lnum <= bot do
                        local fold_end = vim.fn.foldclosedend(lnum)
                        if fold_end ~= -1 then
                            lnum = fold_end + 1
                        else
                            local line = vim.api.nvim_buf_get_lines(buf, lnum - 1, lnum, false)[1] or ""
                            local col = 0
                            while col < #line do
                                local s, e = re:match_line(buf, lnum - 1, col)
                                if not s then
                                    break
                                end
                                count = count + 1
                                if count >= 2 then
                                    return
                                end
                                col = col + s + math.max(1, e - s)
                            end
                            lnum = lnum + 1
                        end
                    end
                end)
                if count >= 2 then
                    return true
                end
            end
        end

        return false
    end

    local group = vim.api.nvim_create_augroup("ag_search_jump2d", { clear = true })
    local prev_mode = nil

    vim.api.nvim_create_autocmd("ModeChanged", {
        group = group,
        pattern = "*:c",
        callback = function()
            prev_mode = vim.v.event.old_mode
        end,
    })

    vim.api.nvim_create_autocmd("CmdlineLeave", {
        group = group,
        pattern = { "/", "?" },
        callback = function()
            if vim.v.event.abort then
                return
            end
            if prev_mode ~= "n" and prev_mode ~= "v" and prev_mode ~= "V" and prev_mode ~= "\22" then
                return
            end
            if vim.bo.buftype ~= "" or vim.fn.getcmdline() == "" then
                return
            end

            local in_visual = prev_mode == "v" or prev_mode == "V" or prev_mode == "\22"
            vim.schedule(function()
                local pattern = vim.fn.getreg("/")
                if pattern == "" then
                    return
                end

                local vim_pat = apply_case_flags(pattern)
                local ok, re = pcall(vim.regex, vim_pat)
                if not ok or not has_multiple_visible_matches(re, in_visual) then
                    return
                end

                jump2d.start({
                    spotter = jump2d.gen_spotter.vimpattern(vim_pat),
                    allowed_windows = { current = true, not_current = not in_visual },
                    hooks = {
                        after_jump = function()
                            vim.cmd.nohlsearch()
                        end,
                    },
                })
            end)
        end,
    })
end)
