fish_add_path --prepend /opt/pipx/venvs/ansible/bin

if status is-interactive
# Commands to run in interactive sessions can go here
end


SETUVAR --export VAULT_ADDR:$(pass show sw/services/vault/address)


fish_add_path --prepend "/home/yzolkin/.local/bin"
fish_add_path --prepend "/home/yzolkin/.local/npm-bin/bin"
