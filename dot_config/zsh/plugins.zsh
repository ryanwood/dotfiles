# Plugins are git clones managed by chezmoi (see .chezmoiexternal.toml at the
# repo root), so the paths are identical on every machine. No plugin manager.
_zp="$XDG_DATA_HOME/zsh"

[[ -r $_zp/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
  source "$_zp/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Must be the last thing sourced
[[ -r $_zp/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
  source "$_zp/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

unset _zp
