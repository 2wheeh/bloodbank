# <img src="assets/icons/bprune-icon.svg" width="32" alt=""> bprune

Blood-native terminal pruner for linked Git worktrees and build artifacts — live parallel TUI for humans, TOON/JSON CLI for agents.

![bprune live TUI](assets/tui.png)

## Targets

- **Git worktrees**: linked checkouts under scanned roots and `~/.t3/worktrees` (override via `BPRUNE_WORKTREES_DIR` / `--worktrees-dir`, skip with `--no-default-worktrees`).
- **Build outputs**: JS/TS (`node_modules`, `.next`, `.turbo`), Rust (`target`), Swift (`.build`), Kotlin/Gradle (`build`, `.gradle`).

Repeat `--root PATH` to scan multiple trees and `--ignore PATH` to exclude absolute or root-relative paths. Scans stay on each root's filesystem. Inside Git-ignored containers, discovery looks for linked worktrees up to two levels deep. Use a separate scan rooted at a deeper checkout to inspect it.

## Build & run

Requires Blood `0.0.28` and Git.

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood pkg fetch
blood build bprune.main --release -o bprune
./bprune --demo                                # sample data, never deletes
./bprune --root . --no-default-worktrees       # live scan of current directory
```

## Live TUI

In a terminal, bprune opens one screen with a pulse or lens scan view, `~`-shortened paths (full path in the footer when focused and truncated), and parallel deletion while you browse. **Deletion is permanent — nothing goes to Trash.**

- **Tier 1** (eligible builds, clean merged worktrees): `Space` or click deletes immediately.
- **Tier 2** (dirty, unmerged, detached, default branch, or unknown ignored files like `.env`): `Space`, then `y` or `Enter` on the same row to force removal. A second `Space` or click never confirms.
- **Blocked** (CWD, locked, Git op in progress, nested repo, unverifiable registration): disabled.

Keys: `↑`/`↓` or `j`/`k` move · `←`/`→` or `h`/`l` scroll a long path in the footer · `Tab`/`Shift+Tab` scope · `s` sort · `a` age · `/` search · `Esc` cancel/clear · `q`/`Ctrl+C` quit.
Display: min `42×14`, `--no-anim`, `NO_COLOR=1`, `BLOOD_TERM_GLYPHS=octant|block|ascii`, `--ascii`.

## Agent CLI

When stdin or stdout is piped, bprune defaults to a TOON dry run. Only `--yes` deletes, and it applies Tier 1 rules only.

```sh
./bprune --llms
./bprune --dry-run --root . --no-default-worktrees --scope build --older 30d --json
./bprune --yes     --root . --no-default-worktrees --scope build --older 30d --json
```

- Flags: `--help`, `-V`/`--version`, `--llms`, `--scope all|worktrees|build`, `--older 12h|14d|2w|3M|1y`, `--format toon|json|jsonl`, `--json`, `--full-output`.
- Exit codes: `0` ok (including skips; check `summary.incomplete` in previews) · `1` incomplete scan stopped pruning or deletion failed · `2` invalid input, I/O, or terminal error.

## Safety

- Tracked build outputs are skipped. Descriptor-relative `DirFd` traversal opens directories without following symlinks and checks `same_entry` (device, inode, type, mtime) before removal.
- Blood reads Git indexes, status and history in-process. Unsupported layouts and ambiguous status results use isolated Git checks or are blocked. Config includes are blocked. Removal rechecks identity, config and status before running `/usr/bin/git worktree remove` with hooks and fsmonitor disabled.
- `RECLAIMED` counts allocated bytes without double-counting nested builds; `DISK FREE` samples the first root's filesystem.

[MIT License](LICENSE)
