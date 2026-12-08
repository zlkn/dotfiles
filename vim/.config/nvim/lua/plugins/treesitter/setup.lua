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
    local installed = require("nvim-treesitter.config").get_installed()
    local missing = vim.tbl_filter(function(p)
        return not vim.tbl_contains(installed, p)
    end, parsers)

    if #missing > 0 then
        require("nvim-treesitter").install(missing)
    end

    -- 1 MB max filesize limit for treesitter
    local max_filesize = 1024 * 1024

    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
        callback = function(args)
            local fname = vim.api.nvim_buf_get_name(args.buf)
            if fname ~= "" then
                local ok, stats = pcall(vim.uv.fs_stat, fname)
                if ok and stats and stats.size > max_filesize then
                    return
                end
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
