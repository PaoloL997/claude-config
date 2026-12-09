#!/usr/bin/env bash
#
# Recreate the user-scope MCP servers of Claude Code on this machine.
#
# Usage: ./mcp.sh
#
# Secrets are read from environment variables and never written in this file.
#
# There are no user-scope MCP servers to recreate at the moment:
#   - the claude.ai connectors (Gmail, Google Drive, Google Calendar,
#     Google Sheets, Todoist, Excalidraw, Microsoft 365, Claude Docs) come
#     with your claude.ai login;
#   - context7 comes with the context7 plugin (see plugins.md).
#
# To add a server, append a block like this one at the end of the file:
#
#   : "${EXAMPLE_API_KEY:?set EXAMPLE_API_KEY before running mcp.sh}"
#   claude mcp add --transport http --scope user example \
#     https://mcp.example.com/mcp \
#     --header "Authorization: Bearer ${EXAMPLE_API_KEY}"
#
# Note: Claude Code stores what you pass here in ~/.claude.json on this
# machine, which is excluded from the repo.

set -euo pipefail

command -v claude >/dev/null 2>&1 || {
  echo "error: the claude CLI is not on PATH" >&2
  exit 1
}

echo "No user-scope MCP servers to add."
