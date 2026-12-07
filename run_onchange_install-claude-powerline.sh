#!/bin/sh
# Claude Code's status line (see dot_claude/modify_settings.json).
# Installed once rather than run through npx, which checks the npm
# registry on every render. Pinned; change the version here to upgrade.
# Where npm comes from mise's Node, a new Node version loses the package:
# run the npm install below again by hand.
if ! command -v npm >/dev/null 2>&1; then
  echo "claude-powerline: npm not found; install Node, then run chezmoi apply" >&2
  exit 0
fi
npm install -g @owloops/claude-powerline@1.34.0
