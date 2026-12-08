vim.pack.add({ "https://github.com/stevearc/conform.nvim" })

MiniMisc.safely("later", function()
    require("conform").setup({
        format_on_save = {
            timeout_ms = 500,
            lsp_format = "fallback",
        },
        formatters_by_ft = {
            lua = { "stylua" },
            hcl = { "packer_fmt" },
            terraform = { "terraform_fmt" },
            tf = { "terraform_fmt" },
            ["terraform-vars"] = { "terraform_fmt" },
        },
    })
end)
