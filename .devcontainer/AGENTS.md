# Dev Environment Guide

## Usage
### Shared Baseline
- Provided: container image `mcr.microsoft.com/devcontainers/universal:2`, user `codespace`, workspace at `/workspaces/<repo>`.
- Provided: `~/.local/bin` on `PATH`, Corepack enabled, global `@openai/codex`, repo added to git `safe.directory`.
- Provided: Node ≥ 22; scripts auto-install Node 22 via `nvm` when the runtime is older.
- Lifecycle: `post-create.sh` runs once, `post-start.sh` on every boot; both are idempotent, guarded with `|| true`, and log with `[local|codespace|cloud ...]` prefixes.
- After post-start: if `package.json` exists the scripts run `npm install` then `npm run prepare`; failures are logged without stopping the container.
- Constraint: no Dev Container "features" - they are often broken or too slow to rebuild.

### Local Dev Container (`.devcontainer/local/`)
- Persistent volumes: `gh_auth`, `codex_auth`, `npm_cache`, `bash_history_data`.
- VS Code extensions: ESLint, Prettier, Tailwind, GitLens, Error Lens, Material Icons, Quiet Light theme, OpenAI ChatGPT, TOML, YAML, Vitest Explorer, TypeScript Next.
- Secrets: optional local `.env` (keep uncommitted).

### GitHub Codespaces (`.devcontainer/codespace/`)
- Uses the cached Universal image; rebuilds stay fast by avoiding Dev Container features.
- Secrets flow via GitHub Secrets; `.env` ignored.
- VS Code extensions: ESLint, Prettier, Tailwind, GitLens, Vitest Explorer, TypeScript Next.

### Codex Cloud (`.devcontainer/codex/`)
- Managed in the Codex Cloud UI; only shell hooks live in the repo.
- Setup mirrors the baseline and relocates the pnpm store to `~/.pnpm-store` when pnpm exists.
- Maintenance keeps `PATH` hydrated and runs the same npm workspace hydration.

### Golden Commands
- `npm install`
- `npm run dev`
- `npm run dev --workspace client`
- `npm run dev --workspace server`
- `npm run storybook --workspace client`
- `codex --help`

## Modification
- Keep logic in `post-create.sh`/`post-start.sh`; reuse logging prefixes and defensive `command -v` checks with `|| true`.
- Maintain Node parity by extending the existing `meets_req` + `nvm` helpers if requirements change.
- Install new tooling via npm/Corepack or into `~/.local/bin`; append PATH entries once in `~/.bashrc`.
- Extend VS Code extensions only where that environment needs them; remember Codex Cloud has no editor integration.
- Preserve storage strategy: Docker volumes locally, none in Codespaces, pnpm store outside the repo in Codex Cloud.
- If introducing Dev Container features or new mounts, document why and test across all environments to avoid regressions.

## Debugging
- Re-run lifecycle scripts manually (`bash .devcontainer/<env>/post-create.sh`, `bash .devcontainer/<env>/post-start.sh`) to surface suppressed errors.
- Validate Node/Corepack (`node -v`, `corepack --version`) and rerun the `install_node_22` helper if needed.
- Confirm PATH injection via `grep ~/.bashrc` and `echo $PATH`; source the file to pick up changes.
- Check Codex CLI (`codex --help`) and reinstall with `npm i -g @openai/codex` if missing.
- Codex Cloud: verify pnpm store location (`pnpm config get store-dir`) and workspace writability.
- Inspect container logs (VS Code Remote Containers output, Codespaces Logs & Diagnostics, Codex Cloud transcripts) using the script prefixes to pinpoint failing steps.
