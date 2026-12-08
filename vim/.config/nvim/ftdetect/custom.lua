local function detect_helm(path)
    if vim.fs.find("Chart.yaml", { upward = true, path = vim.fs.dirname(path) })[1] then
        return "helm"
    end
end

vim.filetype.add({
    filename = {
        ["Debfile"] = "debfile",
    },
    extension = {
        Debfile = "debfile",
        service = "systemd",
        tf = "terraform",
    },
    pattern = {
        [".*/templates/.*%.ya?ml"] = detect_helm,
        [".*/templates/.*%.tpl"] = detect_helm,
        ["helmfile.*%.ya?ml"] = "helm",
        -- snitched https://github.com/mfussenegger/nvim-ansible/blob/main/ftdetect/ansible.lua
        [".*/defaults/.*%.ya?ml"] = "yaml.ansible",
        [".*/host_vars/.*%.ya?ml"] = "yaml.ansible",
        [".*/group_vars/.*%.ya?ml"] = "yaml.ansible",
        [".*/group_vars/.*/.*%.ya?ml"] = "yaml.ansible",
        [".*/playbook.*%.ya?ml"] = "yaml.ansible",
        [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
        [".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
        [".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
        [".*/tasks/.*%.ya?ml"] = "yaml.ansible",
        [".*/molecule/.*%.ya?ml"] = "yaml.ansible",
    },
})
