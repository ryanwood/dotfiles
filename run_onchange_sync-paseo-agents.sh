#!/bin/sh
# Paseo's agent providers and profiles, the same on every machine. The lists
# below are the whole truth: chezmoi apply replaces agents.providers and
# daemon.agentProfiles in ~/.paseo/config.json with them, including any
# added or edited in the app, and leaves the rest of the file alone (each
# machine's listen, relay and auth). It reruns whenever this file changes,
# then reloads the daemon.
#
# A session that brainstorms, debugs or digs deep runs on the
# claude-superpowers provider with Think's model, mode and thinking (the
# workflow plugin's sessions skill). That provider runs
# ~/.claude/bin/claude-superpowers, also from chezmoi; its path is written
# out from $HOME on each machine, since Paseo runs it without a shell.
providers='{
  "claude": {
    "shownModels": ["claude-opus-5-6", "claude-sonnet-5-6"],
    "enabled": true
  },
  "claude-superpowers": {
    "extends": "claude",
    "label": "Claude + Superpowers",
    "command": ["HOME/.claude/bin/claude-superpowers"],
    "shownModels": ["claude-opus-5-6"],
    "additionalModels": [
      { "id": "claude-opus-5-6", "label": "Opus 5.6 🚀" }
    ]
  }
}'

profiles='[
  {
    "id": "agent_profile_think",
    "name": "Think",
    "provider": "claude",
    "model": "claude-opus-5-6",
    "modeId": "auto",
    "thinkingOptionId": "medium",
    "notes": "Use where the session'\''s own model has to judge: a session that starts by brainstorming (a slice from its issue to its PR included), debugs or digs deep; investigations, audits and root-cause analysis; second opinions (advisor, committee); a `/code-review high <PR>` asked for on its own; and anything that reads production data or query plans."
  },
  {
    "id": "agent_profile_do",
    "name": "Do",
    "provider": "claude",
    "model": "claude-sonnet-5-6",
    "modeId": "auto",
    "thinkingOptionId": "medium",
    "notes": "Use for work already decided, where the brief makes the hard decisions: review fixes, rebases, PR description updates, data pulls, or a plan the user approved. Not for brainstorming, reviews, investigations or production data; use Think."
  }
]'

config="$HOME/.paseo/config.json"
if [ ! -f "$config" ]; then
  echo "Paseo agents: $config not found; set up Paseo, then run chezmoi apply" >&2
  exit 0
fi
if ! command -v jq >/dev/null 2>&1; then
  echo "Paseo agents: jq not found; install jq, then run chezmoi apply" >&2
  exit 0
fi

providers=$(printf '%s' "$providers" | jq -c --arg home "$HOME" \
  '.["claude-superpowers"].command[0] |= sub("^HOME"; $home)')

have=$(jq -cS '{p: (.agents.providers // {}), a: (.daemon.agentProfiles // [])}' "$config")
want=$(jq -ncS --argjson p "$providers" --argjson a "$profiles" '{p: $p, a: $a}')
[ "$have" != "$want" ] || exit 0

tmp=$(mktemp "$config.XXXXXX")
jq --argjson p "$providers" --argjson a "$profiles" \
  '.agents.providers = $p | .daemon.agentProfiles = $a' "$config" >"$tmp" &&
  chmod 600 "$tmp" && mv "$tmp" "$config" || { rm -f "$tmp"; exit 1; }

paseo=$(command -v paseo || echo "$HOME/.local/bin/paseo")
[ -x "$paseo" ] && "$paseo" reload >/dev/null 2>&1 ||
  echo "Paseo agents: updated; reload the Paseo daemon to pick them up" >&2
