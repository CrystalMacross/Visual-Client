#!/bin/bash
# Installs RTK + Claude Code plugins (ponytail, ui-ux-pro-max, graphify, rea) in cloud sessions.
set -euo pipefail
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0

marker="$HOME/.claude/.session-start-tools.sha256"
if ! sha256sum --check --status "$marker" 2>/dev/null; then
  rm -f "$marker"
  export PATH="$HOME/.local/bin:$PATH"

  if ! command -v rtk >/dev/null; then
    tmp=$(mktemp -d)
    git clone --depth 1 https://github.com/rtk-ai/rtk "$tmp/rtk"
    # shortcut: pinned to v0.49.0 because the proxy blocks the "latest" lookup, bump when needed
    (cd "$tmp/rtk" && RTK_VERSION=v0.49.0 sh install.sh)
    rm -rf "$tmp"
  fi
  rtk init -g --auto-patch

  while read -r repo plugin; do
    claude plugin marketplace add "$repo"
    claude plugin install "$plugin"
  done <<'LIST'
DietrichGebert/ponytail ponytail@ponytail
nextlevelbuilder/ui-ux-pro-max-skill ui-ux-pro-max@ui-ux-pro-max-skill
Graphify-Labs/graphify graphify@graphify
morluto/rea rea@rea
LIST
  claude plugin disable graphify@synced || true

  mkdir -p "$HOME/.config/ponytail"
  echo '{"defaultMode":"ultra"}' > "$HOME/.config/ponytail/config.json"

  sha256sum "$CLAUDE_PROJECT_DIR/.claude/hooks/session-start.sh" > "$marker"
fi
