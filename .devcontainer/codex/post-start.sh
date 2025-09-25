#!/usr/bin/env bash
# Codex Cloud: maintenance script (runs on every start). Idempotent.
set -u
say() { echo "[cloud start] $*"; }

WORKSPACE="$(pwd)"

# Ensure PATH for this non-interactive shell
export PATH="$HOME/.local/bin:${PATH}"

# Workspace deps (npm workspaces)
if [ -f "$WORKSPACE/package.json" ]; then
  if command -v npm >/dev/null 2>&1; then
    npm install || say "npm install failed (non-fatal)"
    npm run prepare || true
  fi
fi

say "Maintenance done"
