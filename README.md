# <img src="assets/icons/bloodbank-icon.svg" width="32" alt=""> bloodbank

Blood-native terminal pruner for linked Git worktrees and build artifacts — parallel TUI for humans, CLI & MCP for agents.

![bloodbank live TUI](assets/tui.png)

## Install

```sh
brew install 2wheeh/tap/bloodbank
# or without Homebrew (macOS / Linux):
curl -fsSL https://github.com/2wheeh/bloodbank/releases/latest/download/install.sh | sh
```

Prebuilt binaries are on [Releases](https://github.com/2wheeh/bloodbank/releases). From source (Blood `0.0.28`): `blood pkg fetch && blood build bloodbank.main --release -o bloodbank`.

## Usage

```sh
bloodbank                              # scan current directory & linked worktrees
bloodbank --demo                       # sample data, never deletes
bloodbank ~/Projects ~/.t3/worktrees   # inspect specific paths or orphan worktrees
```

Agent CLI & MCP (powered by [incur](https://github.com/wevm/incur)):

```sh
bloodbank scan  --scope build --older 30d --json .
bloodbank prune --scope build --older 30d --json .
bloodbank mcp add                      # register MCP server with agents
bloodbank skills add                   # sync SKILL.md to agents
```

Run `bloodbank --help` or `bloodbank --llms` for all flags, output formats, and shell completions.

## Targets & Safety

- **Targets** — linked Git worktrees (same filesystem; `--no-worktrees` limits to given paths) and untracked builds ≥ 1 MB (`node_modules`, `.next`, `.turbo`, `target`, `.build`, `build`, `.gradle`).
- **Tiers** — **Tier 1** (eligible builds, clean merged worktrees): `Space`/click or `prune` · **Tier 2** (dirty, unmerged, detached, default branch, `.env`): `Space` then `y`/`Enter` in TUI, skipped by `prune` · **Blocked** (CWD, locked, active Git op, nested repo): disabled.
- **Safety** — **deletion is permanent** (no Trash). Symlink-safe `DirFd` traversal re-verifies identity and Git state before removal, and `prune` aborts on incomplete scans.

Keys: `↑↓`/`jk` move · `Tab` scope · `s` sort · `a` age · `/` search · `Enter` stop scan · `r` rescan · `q` quit.

[MIT License](LICENSE)
