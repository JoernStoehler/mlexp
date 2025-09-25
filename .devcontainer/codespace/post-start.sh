#!/usr/bin/env bash
set -u
say() { echo "[codespace post-start] $*"; }

WORKSPACE="${WORKSPACE:-$(pwd)}"

# Ensure PATH for this non-interactive shell
export PATH="$HOME/.local/bin:${PATH}"

# Workspace deps (npm workspaces)
if [ -f "$WORKSPACE/package.json" ]; then
  npm install || say "npm install failed (non-fatal)"
  npm run prepare || true
fi

say "Done"
