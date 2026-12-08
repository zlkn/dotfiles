vim.pack.add({
    { src = "https://github.com/nvim-lualine/lualine.nvim", name = "lualine" },
})

local function lualine_aqua()
    local palette = require("palette")
    local function mode_color(fg)
        return {
            a = { fg = fg, bg = "NONE" },
            b = { fg = fg, bg = "NONE" },
            c = { fg = fg, bg = "NONE" },
        }
    end

    return {
        normal = mode_color(palette.normal),
        insert = mode_color(palette.ansi.green),
        visual = mode_color(palette.ansi.magenta),
        replace = mode_color(palette.ansi.red),
        command = mode_color(palette.ansi.yellow),
        terminal = mode_color(palette.ansi.cyan),
        inactive = mode_color(palette.extra.gray2),
    }
end

local function keytrail_in_yaml()
    local cache = { buf = -1, tick = -1, row = -1, col = -1, value = "" }
    return function()
        local buf = vim.api.nvim_get_current_buf()
        if not vim.treesitter.highlighter.active[buf] then
            return ""
        end
        local ft = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
        if ft ~= "yaml" and ft ~= "json" then
            return ""
        end

        local tick = vim.api.nvim_buf_get_changedtick(buf)
        local cursor = vim.api.nvim_win_get_cursor(0)
        if cache.buf == buf and cache.tick == tick and cache.row == cursor[1] and cache.col == cursor[2] then
            return cache.value
        end

        local path = require("yaml").get_treesitter_path(ft)
        local value = (path and path ~= "") and (" " .. path) or ""
        cache = { buf = buf, tick = tick, row = cursor[1], col = cursor[2], value = value }
        return value
    end
end

local mode_icons = {
    n = " ", -- Normal
    i = " ", -- Insert
    v = "󱈅 ", -- Visual
    V = "󱈅 ", -- Visual line
    ["\22"] = "󱈅 ", -- Visual block (<C-v>)
    s = "󰒅 ", -- Select
    S = "󰒅 ", -- Select line
    ["\19"] = "󰒅 ", -- Select block (<C-s>)
    c = " ", -- Command
    R = " ", -- Replace
    t = " ", -- Terminal
}

local function mode()
    local current_mode = vim.fn.mode()
    return mode_icons[current_mode] or current_mode
end

local function git_branch()
    local summary = vim.b.minigit_summary
    if not summary then
        return ""
    end
    local head = summary.head_name or ""
    if head == "" and summary.head then
        head = summary.head:sub(1, 7)
    end
    return head
end

local function mini_diff_source()
    local summary = vim.b.minidiff_summary
    if not summary then
        return nil
    end
    return {
        added = summary.add,
        modified = summary.change,
        removed = summary.delete,
    }
end

local function git_root()
    local root = (vim.b.minigit_summary or {}).root
    if not root then
        return ""
    end
    return "󱉭 " .. vim.fs.basename(root)
end

MiniMisc.safely("later", function()
    require("lualine").setup({
        options = {
            theme = lualine_aqua,
            always_show_tabline = true,
            globalstatus = true,
            section_separators = "",
            component_separators = "",
            disabled_filetypes = {
                statusline = {},
                winbar = {},
            },
            ignore_focus = {
                "minipick",
            },
        },
        sections = {
            lualine_a = { mode },
            lualine_b = {
                { git_branch, icon = "" },
                { "diff", source = mini_diff_source },
            },
            lualine_c = {},
            lualine_x = {
                {
                    "diagnostics",
                    symbols = {
                        error = vim.g.symbols.error,
                        warn = vim.g.symbols.warn,
                        hint = vim.g.symbols.hint,
                        info = vim.g.symbols.info,
                    },
                },
            },
            lualine_y = {
                "searchcount",
                {
                    function()
                        return "✻"
                    end,
                    cond = function()
                        return package.loaded.brygga ~= nil and require("brygga").client_count() > 0
                    end,
                },
                {
                    "lsp_status",
                    icon = "󱔸 ",
                    symbols = {
                        spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
                        done = "✓",
                        separator = " ",
                    },
                    ignore_lsp = {},
                    show_name = true,
                },
            },
            lualine_z = { "progress", "filetype", "fileformat" },
        },
        tabline = {
            lualine_c = {
                { git_root },
                {
                    "filename",
                    file_status = true,
                    newfile_status = false,
                    path = 1,
                    shorting_target = 40,
                    symbols = {
                        modified = " ",
                        readonly = "󱚳 ",
                        unnamed = "",
                        newfile = "[New]",
                    },
                },
                { keytrail_in_yaml() },
            },
            lualine_z = {},
        },
    })
end)
