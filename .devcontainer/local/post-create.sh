#!/usr/bin/env bash
set -u
say() { echo "[local post-create] $*"; }

WORKSPACE="${WORKSPACE:-/workspaces/${localWorkspaceFolderBasename:-workspace}}"

# Ensure ~/.local/bin on PATH for user-installed tools
if ! grep -Fq "~/.local/bin" "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

# Ensure Node.js version satisfies the repo baseline (>=22). Prefer Node 22 via nvm when available.
if command -v node >/dev/null 2>&1; then
  NODE_V=$(node -v | sed 's/v//')
else
  NODE_V="0.0.0"
fi

meets_req() {
  # args: version comparator minimal
  # naive compare: major.minor
  V="$1"; MIN="$2"; MAJOR=${V%%.*}; MINOR=${V#*.}; MINOR=${MINOR%%.*}
  RMAJOR=${MIN%%.*}; RMINOR=${MIN#*.}; RMINOR=${RMINOR%%.*}
  if [ "$MAJOR" -gt "$RMAJOR" ]; then return 0; fi
  if [ "$MAJOR" -lt "$RMAJOR" ]; then return 1; fi
  [ "$MINOR" -ge "$RMINOR" ]
}

install_node_22() {
  if [ -s "/usr/local/share/nvm/nvm.sh" ]; then
    # shellcheck disable=SC1091
    . "/usr/local/share/nvm/nvm.sh"
    nvm install 22 || true
    nvm alias default 22 || true
    nvm use 22 || true
  fi
}

if ! meets_req "$NODE_V" "22.0"; then
  say "Node $NODE_V < 22; attempting to install Node 22 via nvm"
  install_node_22
fi

# Enable corepack for npm/pnpm/yarn shims (we use npm in this repo)
corepack enable || true

# Install codex-cli globally
npm i -g @openai/codex || true

# Ensure repo marked safe for Git
git config --global --add safe.directory "$WORKSPACE" >/dev/null 2>&1 || true

say "Ready"
