# Ported from ~/.config/fish/functions

# mkdir -p, then cd into the last argument (unless it's a flag)
mcd() {
  command mkdir -p "$@" || return
  [[ ${@[-1]} == -* ]] || cd -- "${@[-1]}"
}

# Work in progress: commit everything to pause a branch, undo it to resume
gwip() {
  git add -A
  git rm ${(f)"$(git ls-files --deleted)"} 2>/dev/null
  git commit --no-verify --no-gpg-sign -m '--wip-- [skip ci]'
}

gunwip() {
  git log -n 1 | grep -q -- '--wip--' && git reset HEAD~1
}

# List the directory after every cd (the fish cd-ls plugin). LS_AFTER_CD=false turns it off.
: ${LS_AFTER_CD:=true}
_ls_after_cd() { [[ $LS_AFTER_CD == true ]] && ls }
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _ls_after_cd
