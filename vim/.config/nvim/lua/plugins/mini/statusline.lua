local M = {}

local function escape(str)
    return (str:gsub("%%", "%%%%"))
end

local mode_icons = {
    n = "",
    i = "",
    v = "󱈅",
    V = "󱈅",
    ["\22"] = "󱈅",
    s = "󰒅",
    S = "󰒅",
    ["\19"] = "󰒅",
    c = "",
    R = "",
    t = "",
}

local mode_hls = {
    n = "MiniStatuslineModeNormal",
    i = "MiniStatuslineModeInsert",
    v = "MiniStatuslineModeVisual",
    V = "MiniStatuslineModeVisual",
    ["\22"] = "MiniStatuslineModeVisual",
    s = "MiniStatuslineModeVisual",
    S = "MiniStatuslineModeVisual",
    ["\19"] = "MiniStatuslineModeVisual",
    R = "MiniStatuslineModeReplace",
    c = "MiniStatuslineModeCommand",
    t = "MiniStatuslineModeOther",
}

local fileformat_icons = {
    unix = "",
    dos = "",
    mac = "",
}

local diag_levels = {
    { severity = vim.diagnostic.severity.ERROR, hl = "DiagnosticError", key = "error" },
    { severity = vim.diagnostic.severity.WARN,  hl = "DiagnosticWarn",  key = "warn" },
    { severity = vim.diagnostic.severity.INFO,  hl = "DiagnosticInfo",  key = "info" },
    { severity = vim.diagnostic.severity.HINT,  hl = "DiagnosticHint",  key = "hint" },
}

local function is_picker_active()
    return vim.bo.filetype == "minipick" or (MiniPick ~= nil and MiniPick.is_picker_active())
end

local function current_mode()
    local m = vim.fn.mode():sub(1, 1)
    return mode_icons[m] or m, mode_hls[m] or "MiniStatuslineModeOther"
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
    if head == "" then
        return ""
    end
    return " " .. escape(head)
end

local function git_diff(reset_hl)
    local summary = vim.b.minidiff_summary
    if not summary then
        return ""
    end
    local parts = {}
    if (summary.add or 0) > 0 then
        table.insert(parts, "%#MiniDiffSignAdd#+" .. summary.add)
    end
    if (summary.change or 0) > 0 then
        table.insert(parts, "%#MiniDiffSignChange#~" .. summary.change)
    end
    if (summary.delete or 0) > 0 then
        table.insert(parts, "%#MiniDiffSignDelete#-" .. summary.delete)
    end
    if #parts == 0 then
        return ""
    end
    return table.concat(parts, " ") .. "%#" .. reset_hl .. "#"
end

local function diagnostics(reset_hl)
    local counts = vim.diagnostic.count(0)
    local parts = {}
    for _, lvl in ipairs(diag_levels) do
        local n = counts[lvl.severity]
        if n and n > 0 then
            table.insert(parts, "%#" .. lvl.hl .. "#" .. vim.g.symbols[lvl.key] .. n)
        end
    end
    if #parts == 0 then
        return ""
    end
    return table.concat(parts, " ") .. "%#" .. reset_hl .. "#"
end

local function macro_recording()
    local reg = vim.fn.reg_recording()
    return reg ~= "" and ("@" .. reg) or ""
end

local function brygga_status()
    local brygga = package.loaded.brygga
    if brygga and brygga.client_count() > 0 then
        return "✻"
    end
    return ""
end

local function lsp_clients()
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    if #clients == 0 then
        return ""
    end
    local names = {}
    for _, client in ipairs(clients) do
        table.insert(names, escape(client.name))
    end
    return "󱔸 " .. table.concat(names, " ")
end

local function filetype_info()
    local ft = vim.bo.filetype
    if ft == "" then
        return ""
    end
    if MiniIcons then
        local icon = MiniIcons.get("filetype", ft)
        if icon and icon ~= "" then
            return icon .. " " .. ft
        end
    end
    return ft
end

local function fileformat_icon()
    local ff = vim.bo.fileformat
    return fileformat_icons[ff] or ff
end

local function git_root()
    local root = (vim.b.minigit_summary or {}).root
    if not root then
        return ""
    end
    return "󱉭 " .. escape(vim.fs.basename(root))
end

local function buffer_filename()
    local name = vim.api.nvim_buf_get_name(0)
    if name == "" then
        return ""
    end
    local path = vim.fn.fnamemodify(name, ":.")
    if #path > math.max(20, vim.o.columns - 40) then
        path = vim.fn.pathshorten(path)
    end
    local status = ""
    if vim.bo.modified then
        status = status .. " "
    end
    if vim.bo.readonly or not vim.bo.modifiable then
        status = status .. " 󱚳"
    end
    return escape(path) .. status
end

local keytrail_cache = { buf = -1, tick = -1, row = -1, col = -1, value = "" }
local function keytrail_in_yaml()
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
    if
        keytrail_cache.buf == buf
        and keytrail_cache.tick == tick
        and keytrail_cache.row == cursor[1]
        and keytrail_cache.col == cursor[2]
    then
        return keytrail_cache.value
    end

    local path = require("yaml").get_treesitter_path(ft)
    local value = (path and path ~= "") and (" " .. escape(path)) or ""
    keytrail_cache = { buf = buf, tick = tick, row = cursor[1], col = cursor[2], value = value }
    return value
end

local last_statusline = ""
local last_tabline = ""

function M.tabline()
    if is_picker_active() and last_tabline ~= "" then
        return last_tabline
    end

    local _, mode_hl = current_mode()
    local parts = {}
    for _, part in ipairs({ git_root(), buffer_filename(), keytrail_in_yaml() }) do
        if part ~= "" then
            table.insert(parts, part)
        end
    end

    last_tabline = "%#" .. mode_hl .. "# " .. table.concat(parts, "  ") .. " %="
    return last_tabline
end

MiniMisc.safely("now", function()
    local statusline = require("mini.statusline")

    statusline.setup({
        use_icons = true,
        content = {
            active = function()
                if is_picker_active() and last_statusline ~= "" then
                    return last_statusline
                end

                local mode_icon, mode_hl = current_mode()
                local search = statusline.section_searchcount({ trunc_width = 75 })

                last_statusline = statusline.combine_groups({
                    { hl = mode_hl, strings = { mode_icon, git_branch(), git_diff(mode_hl) } },
                    "%=",
                    {
                        hl = mode_hl,
                        strings = {
                            diagnostics(mode_hl),
                            macro_recording(),
                            search,
                            brygga_status(),
                            lsp_clients(),
                            "%P",
                            filetype_info(),
                            fileformat_icon(),
                        },
                    },
                })
                return last_statusline
            end,
            inactive = function()
                return statusline.combine_groups({
                    { hl = "MiniStatuslineInactive", strings = { "%f" } },
                })
            end,
        },
    })

    vim.o.tabline = "%!v:lua.require('plugins.mini.statusline').tabline()"

    local group = vim.api.nvim_create_augroup("ag_statusline", { clear = true })

    vim.api.nvim_create_autocmd({ "ModeChanged", "BufEnter", "BufModifiedSet", "WinEnter" }, {
        group = group,
        callback = function()
            vim.cmd.redrawtabline()
        end,
    })

    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        group = group,
        callback = function(args)
            local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
            if lang == "yaml" or lang == "json" then
                vim.cmd.redrawtabline()
            end
        end,
    })

    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = { "MiniGitUpdated", "MiniDiffUpdated" },
        callback = function()
            vim.cmd.redrawstatus()
            vim.cmd.redrawtabline()
        end,
    })

    vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach", "RecordingEnter", "RecordingLeave", "DiagnosticChanged" }, {
        group = group,
        callback = function()
            vim.schedule(function()
                vim.cmd.redrawstatus()
            end)
        end,
    })
end)

return M
