# PATH order, sourced from ~/.zshenv (every shell) and again from .zprofile
# (login shells), because macOS's path_helper reorders PATH after .zshenv runs.
# typeset -U keeps entries unique, so re-prepending just moves them to the front.
typeset -U path PATH

[[ -d /Applications/Postgres.app/Contents/Versions/17/bin ]] &&
  path=(/Applications/Postgres.app/Contents/Versions/17/bin $path)
[[ -d $HOME/.stripe/bin ]] && path=($HOME/.stripe/bin $path)

# mise shims, not `mise activate`: same as the fish setup and the Paseo unit
path=($HOME/.local/bin $HOME/.npm-global/bin $HOME/.local/share/mise/shims $path)
export PATH
