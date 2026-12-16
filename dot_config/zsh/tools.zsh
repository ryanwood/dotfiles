# Tool hooks. Every one is guarded, so a tool that isn't installed on this
# machine is skipped silently.

# mise needs no hook here: shims mode only adds the shims dir to PATH, and
# path.zsh already does that (and keeps ~/.local/bin ahead of it).

# zoxide gives you `z` (replaces jethrokuan/z)
_have zoxide && eval "$(zoxide init zsh)"

# fzf: Ctrl-R history, Ctrl-T files, Alt-C directories (needs fzf 0.48+)
if _have fzf; then
  _fzf_init="$(fzf --zsh 2>/dev/null)" && [[ -n $_fzf_init ]] && eval "$_fzf_init"
  unset _fzf_init
fi

# worktrunk: loaded on first use, same idea as the fish function
wt() {
  unfunction wt
  eval "$(command wt config shell init zsh)"
  wt "$@"
}

# --- prompt ------------------------------------------------------------------
# Themes live in ~/.config/starship/*.toml. Switch live with `starship_theme dev`,
# or start a shell with STARSHIP_THEME=dev zsh. Run it with no argument to list them.
starship_theme() {
  local dir="$XDG_CONFIG_HOME/starship"
  if [[ -z $1 ]]; then
    print -l "$dir"/*.toml(N:t:r)
    return
  fi
  [[ -f $dir/$1.toml ]] || { print -u2 "no such theme: $1"; return 1; }
  export STARSHIP_THEME=$1 STARSHIP_CONFIG=$dir/$1.toml
}

if _have starship; then
  export STARSHIP_THEME="${STARSHIP_THEME:-catppuccin}"
  export STARSHIP_CONFIG="$XDG_CONFIG_HOME/starship/$STARSHIP_THEME.toml"
  eval "$(starship init zsh)"
fi
