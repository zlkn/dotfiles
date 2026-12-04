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
                        enabled = false,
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
                    if vim.uv.fs_realpath(path) ~= vim.uv.fs_realpath(vim.fn.stdpath("config")) and vim.uv.fs_stat(path .. "/.luarc.json") then
                        return
                    end
                end

                client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
                    runtime = {
                        -- Tell the language server which version of Lua you're using
                        -- (most likely LuaJIT in the case of Neovim)
                        version = "LuaJIT",
                    },
                    -- Make the server aware of Neovim runtime files
                    workspace = {
                        checkThirdParty = true,
                        library = {
                            vim.env.VIMRUNTIME,
                            -- Depending on the usage, you might want to add additional paths here.
                            "${3rd}/luv/library",
                            -- "${3rd}/busted/library",
                        },
                        -- or pull in all of 'runtimepath'. NOTE: this is a lot slower and will cause issues when working on your own configuration (see https://github.com/neovim/nvim-lspconfig/issues/3189)
                        -- library = vim.api.nvim_get_runtime_file("", true)
                    },
                })
            end,

            settings = {
                Lua = {
                    hint = { enable = true },
                    diagnostics = {
                        globals = { "vim", "MiniMisc", "MiniPick", "MiniFiles", "none", "MiniExtra" },
                    },
                },
            },

        },
        yamlls = {
            filetypes = { "yaml", "yml", "yaml.docker-compose", "yaml.ansible" },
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
                        -- Must disable built-in schemaStore support to use
                        -- schemas from SchemaStore.nvim plugin
                        enable = false,
                        -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
                        url = "",
                    },
                    schemas = {
                        ["https://json.schemastore.org/kustomization.json"] = "kustomization.{yml,yaml}",
                        ["https://raw.githubusercontent.com/docker/compose/master/compose/config/compose_spec.json"] =
                        "docker-compose*.{yml,yaml}",
                        ["https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/argoproj.io/application_v1alpha1.json"] =
                        "*.Application.yaml",
                        ["https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/argoproj.io/applicationset_v1alpha1.json"] =
                        "*.ApplicationSet.yaml",
                        ["https://raw.githubusercontent.com/ansible/ansible-lint/main/src/ansiblelint/schemas/ansible.json#/$defs/playbook"] =
                        "playbooks/**/*.{yml,yaml}",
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
        }
    }

    -- Advertise what 'mini.completion' supports: snippets, label details and
    -- `additionalTextEdits` resolve (auto-import)
    vim.lsp.config("*", { capabilities = require("mini.completion").get_lsp_capabilities() })

    local enabled_lsp = { "yamlls", "helm_ls", "lua_ls", "dockerls", "ruff", "basedpyright", "gopls", "ansiblels" }

    for _, lsp in ipairs(enabled_lsp) do
        local opts = options[lsp] or options.default
        -- print("options: " .. vim.inspect(opts))

        vim.lsp.config(lsp, opts)
        vim.lsp.enable(lsp)
    end
end)
