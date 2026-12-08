vim.pack.add({ "https://github.com/b0o/SchemaStore.nvim", "https://github.com/neovim/nvim-lspconfig" })

MiniMisc.safely("now", function()
    local options = {
        default = {},
        ansiblels = {
            cmd = { "ansible-language-server", "--stdio" },
            settings = {
                ansible = {
                    python = { interpreterPath = "python3" },
                    ansible = { path = "ansible" },
                    executionEnvironment = { enabled = false },
                    validation = {
                        enabled = true,
                        lint = { enabled = true, path = "ansible-lint" },
                    },
                },
            },
            filetypes = { "yaml.ansible" },
            root_markers = { "ansible.cfg", ".ansible-lint" },
        },
        basedpyright = {
            settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
        },
        lua_ls = {
            cmd = { "lua-language-server" },
            filetypes = { "lua" },
            on_init = function(client)
                if client.workspace_folders then
                    local path = client.workspace_folders[1].name
                    if vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc") then
                        return
                    end
                end

                client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
                    runtime = {
                        version = "LuaJIT",
                    },
                    workspace = {
                        checkThirdParty = false,
                        library = {
                            vim.env.VIMRUNTIME,
                            "${3rd}/luv/library",
                        },
                    },
                })
            end,
            settings = {
                Lua = {
                    hint = { enable = true },
                },
            },
        },
        yamlls = {
            filetypes = { "yaml", "yaml.docker-compose" },
            before_init = function(_, config)
                config.settings.yaml.schemas = vim.tbl_deep_extend(
                    "force",
                    require("schemastore").yaml.schemas(),
                    config.settings.yaml.schemas or {}
                )
            end,
            settings = {
                redhat = { telemetry = { enabled = false } },
                yaml = {
                    keyOrdering = false,
                    format = {
                        enable = false,
                    },
                    completion = true,
                    validate = true,
                    hover = true,
                    schemaStore = {
                        -- Disable built-in schemaStore support in favor of SchemaStore.nvim
                        enable = false,
                        -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
                        url = "",
                    },
                    schemas = {
                        ["https://json.schemastore.org/kustomization.json"] = "kustomization.{yml,yaml}",
                        ["https://raw.githubusercontent.com/docker/compose/master/compose/config/compose_spec.json"] = "docker-compose*.{yml,yaml}",
                        ["https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/argoproj.io/application_v1alpha1.json"] = "*.Application.yaml",
                        ["https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/argoproj.io/applicationset_v1alpha1.json"] = "*.ApplicationSet.yaml",
                        kubernetes = {
                            "*.DaemonSet.yaml",
                            "*.Deployment.yaml",
                            "*.StatefulSet.yaml",
                            "*.ReplicaSet.yaml",
                            "*.Service.yaml",
                            "*.Pod.yaml",
                            "*.Namespace.yaml",
                            "*.ConfigMap.yaml",
                            "*.Secret.yaml",
                            "*.Job.yaml",
                            "*.CronJob.yaml",
                            "*.PersistentVolume.yaml",
                            "*.PersistentVolumeClaim.yaml",
                            "*.StorageClass.yaml",
                            "*.Ingress.yaml",
                            "*.NetworkPolicy.yaml",
                            "*.ServiceAccount.yaml",
                            "*.Role.yaml",
                            "*.RoleBinding.yaml",
                            "*.ClusterRole.yaml",
                            "*.ClusterRoleBinding.yaml",
                        },
                    },
                },
            },
        },
    }

    -- Advertise what 'mini.completion' supports: snippets, label details and
    -- `additionalTextEdits` resolve (auto-import)
    vim.lsp.config("*", { capabilities = require("mini.completion").get_lsp_capabilities() })

    local enabled_lsp = {
        "yamlls",
        "helm_ls",
        "lua_ls",
        "dockerls",
        "ruff",
        "basedpyright",
        "gopls",
        "ansiblels",
        "terraformls",
        "terragrunt_ls",
    }

    for _, lsp in ipairs(enabled_lsp) do
        local opts = options[lsp] or options.default
        vim.lsp.config(lsp, opts)
        vim.lsp.enable(lsp)
    end
end)
