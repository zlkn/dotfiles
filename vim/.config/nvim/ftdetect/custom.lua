local function detect_helm(path)
    if vim.fs.root(path, "Chart.yaml") then
        return "helm"
    end
end

local function detect_ansible(path)
    if vim.fs.root(path, { "ansible.cfg", ".ansible-lint", "galaxy.yml" }) then
        return "yaml.ansible"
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
        -- Unambiguous Ansible paths
        [".*/host_vars/.*%.ya?ml"] = "yaml.ansible",
        [".*/group_vars/.*%.ya?ml"] = "yaml.ansible",
        [".*/playbook.*%.ya?ml"] = "yaml.ansible",
        [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
        [".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
        [".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
        [".*/roles/.*/defaults/.*%.ya?ml"] = "yaml.ansible",
        [".*/molecule/.*%.ya?ml"] = "yaml.ansible",
        -- Generic directory names: only treat as Ansible inside an Ansible repo
        [".*/defaults/.*%.ya?ml"] = detect_ansible,
        [".*/tasks/.*%.ya?ml"] = detect_ansible,
        [".*/handlers/.*%.ya?ml"] = detect_ansible,
    },
})
