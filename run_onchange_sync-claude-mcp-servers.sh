#!/bin/sh
# Claude Code's user-scope MCP servers, the same on every machine. The list
# below is the whole truth: chezmoi apply adds a server that's missing,
# re-adds one whose settings differ, and removes any user-scope server not
# listed, including one added by hand. It reruns whenever this file changes.
#
# Only the user-scope servers in ~/.claude.json are touched: claude.ai
# connectors, servers that come from plugins and a project's .mcp.json are
# not. A newly added server still needs one login on each machine: /mcp in
# Claude, or `claude mcp login <name>`.
want='{
  "appsignal": { "type": "http", "url": "https://appsignal.com/api/mcp" },
  "paper": { "type": "http", "url": "https://mcp.paper.design" }
}'

if ! command -v claude >/dev/null 2>&1; then
  echo "claude MCP servers: claude not found; install Claude Code, then run chezmoi apply" >&2
  exit 0
fi

have=$(jq -c '.mcpServers // {}' "$HOME/.claude.json" 2>/dev/null) || have='{}'
[ -n "$have" ] || have='{}'

for name in $(printf '%s' "$have" | jq -r 'keys[]'); do
  if ! printf '%s' "$want" | jq -e --arg n "$name" 'has($n)' >/dev/null; then
    claude mcp remove --scope user "$name"
  fi
done

for name in $(printf '%s' "$want" | jq -r 'keys[]'); do
  w=$(printf '%s' "$want" | jq -cS --arg n "$name" '.[$n]')
  h=$(printf '%s' "$have" | jq -cS --arg n "$name" '.[$n] // empty')
  [ "$w" != "$h" ] || continue
  [ -z "$h" ] || claude mcp remove --scope user "$name"
  claude mcp add-json --scope user "$name" "$w"
done
