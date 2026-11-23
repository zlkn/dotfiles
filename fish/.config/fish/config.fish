status is-interactive; or return

if not set -q VAULT_ADDR
    fish -c 'set -l addr (pass show sw/services/vault/address 2>/dev/null); and set -Ux VAULT_ADDR $addr' &
    disown
end

fish_add_path --prepend /opt/pipx/venvs/ansible/bin
fish_add_path --prepend "/home/yzolkin/.local/bin"
fish_add_path --prepend "/home/yzolkin/.local/npm-bin/bin"
