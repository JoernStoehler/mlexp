#!/usr/bin/env bash
# Codex Cloud: setup script (runs once for new container). Keep resilient.
set -u
say() { echo "[cloud setup] $*"; }

WORKSPACE="$(pwd)"

# Ensure ~/.local/bin on PATH for interactive shells
if ! grep -Fq "~/.local/bin" "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

# Enable package manager shims via corepack if available
if command -v corepack >/dev/null 2>&1; then
  corepack enable || true
fi

# Install codex-cli if npm available
if command -v npm >/dev/null 2>&1; then
  npm i -g @openai/codex || true
fi

git config --global --add safe.directory "$WORKSPACE" >/dev/null 2>&1 || true

# Ensure pnpm uses a global store outside the repo for reliability
if command -v pnpm >/dev/null 2>&1; then
  pnpm config set store-dir "$HOME/.pnpm-store" >/dev/null 2>&1 || true
fi
say "Setup done. Maintenance will hydrate deps."
