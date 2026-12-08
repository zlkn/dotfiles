vim.pack.add({
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

MiniMisc.safely("now", function()
    require("nvim-treesitter").setup({})

    local parsers = {
        "sql",
        "bash",
        "c",
        "cpp",
        "rust",
        "go",
        "gomod",
        "gosum",
        "ini",
        "meson",
        "starlark",
        "diff",
        "dockerfile",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "lua",
        "luadoc",
        "luap",
        "markdown",
        "markdown_inline",
        "printf",
        "python",
        "query",
        "regex",
        "toml",
        "tsx",
        "vim",
        "vimdoc",
        "xml",
        "yaml",
        "terraform",
        "hcl",
        "jinja",
        "jinja_inline",
        "helm",
        "gotmpl",
    }

    -- Only trigger background installation for missing parsers
    MiniMisc.safely("later", function()
        local installed = require("nvim-treesitter.config").get_installed()
        local missing = vim.tbl_filter(function(p)
            return not vim.tbl_contains(installed, p)
        end, parsers)

        if #missing > 0 then
            require("nvim-treesitter").install(missing)
        end
    end)

    -- 1 MB max buffer size limit for treesitter
    local max_filesize = 1024 * 1024

    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("ag_treesitter_start", { clear = true }),
        callback = function(args)
            local size = vim.api.nvim_buf_get_offset(args.buf, vim.api.nvim_buf_line_count(args.buf))
            if size > max_filesize then
                return
            end
            if pcall(vim.treesitter.start, args.buf) then
                local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
                if lang and vim.treesitter.query.get(lang, "indents") then
                    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end
        end,
    })
end)
