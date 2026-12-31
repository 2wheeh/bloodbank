# <img src="assets/icons/bloodbank-icon.svg" width="32" alt=""> bloodbank

Blood-native terminal pruner for linked Git worktrees and build artifacts — live parallel TUI for humans, TOON/JSON CLI for agents.

![bloodbank live TUI](assets/tui.png)

## Targets

`Usage: bloodbank [paths...] [options] | <command>`

Pass one or more relative or absolute paths, or omit them to scan the current directory. Use `--` before a path that starts with a dash (and prefix relative folders with `./` if their name clashes with a subcommand). Repeat `--ignore PATH` for absolute or root-relative exclusions. Each scan stays on its root's filesystem. Roots and worktrees cannot be symbolic links.

- **Git worktrees** include linked checkouts inside the supplied paths. For each enclosing or discovered repository, bloodbank also reads `<common_dir>/worktrees/*/gitdir` to find linked checkouts elsewhere on the same filesystem. This lookup stops after one pass. Use `--no-worktrees` to stay inside the supplied paths. Batch `scan`/`prune --scope build` also stays inside those paths. In the live view, `--scope build` selects the initial tab and keeps worktrees available for Tab switching.
- **Build outputs** cover JS/TS (`node_modules`, `.next`, `.turbo`), Rust (`target`), Swift (`.build`), and Kotlin/Gradle (`build`, `.gradle`). Standalone builds under 1 MB are omitted from the inventory and survive `prune`. Worktrees appear at every size. Their sizes and removal include small child builds.

Inside Git-ignored containers, the directory walk looks for linked worktrees up to two levels deep. Supply a deeper checkout directly to inspect it. To find orphans in a standalone worktree folder, pass the folder explicitly.

## Build & run

Requires Blood `0.0.28` and Git. Source: [2wheeh/bloodbank](https://github.com/2wheeh/bloodbank).

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood pkg fetch
blood build bloodbank.main --release -o bloodbank
./bloodbank --demo                         # sample data, never deletes
./bloodbank                                # current directory and linked worktrees
./bloodbank --no-worktrees . ../project    # limit discovery to two paths
./bloodbank ~/.t3/worktrees                # inspect a standalone folder for orphans
```

Optional shell alias: `alias bb=bloodbank` (or `alias bbank=bloodbank` if `bb` is used by Babashka).

## Live TUI

In a terminal, bloodbank opens one screen with a pulse scan view, `~`-shortened paths (full path in the footer when focused and truncated), and parallel deletion while you browse. **Deletion is permanent — nothing goes to Trash.**

- **Tier 1** (eligible builds, clean merged worktrees): `Space` or click deletes immediately.
- **Tier 2** (dirty, unmerged, detached, default branch, or unknown ignored files like `.env`): `Space`, then `y` or `Enter` on the same row to force removal. A second `Space` or click never confirms.
- **Blocked** (CWD, locked, Git op in progress, nested repo, unverifiable registration): disabled.

Keys: `↑`/`↓` or `j`/`k` move · `←`/`→` or `h`/`l` scroll a long path in the footer · `Tab`/`Shift+Tab` scope · `s` sort · `a` age · `/` search · `Enter` stop scan early (when ready) · `r` rescan partial results · `Esc` cancel/clear · `q`/`Ctrl+C` quit.
Display: min `42×14`, `--no-anim`, `NO_COLOR=1`, `BLOOD_TERM_GLYPHS=octant|block|ascii`, `--ascii`.

## Agent CLI & MCP

Powered by [incur](https://github.com/wevm/incur). The root `bloodbank` command is for interactive terminals; scripts and agents use `bloodbank scan` (read-only preview) and `bloodbank prune` (Tier 1 deletion only).

```sh
./bloodbank scan  --scope build --older 30d .
./bloodbank scan  --scope build --older 30d --json .
./bloodbank prune --scope build --older 30d --json .
./bloodbank --llms
./bloodbank skills add    # sync SKILL.md to detected agents
./bloodbank mcp add       # register `bloodbank --mcp` with agents
./bloodbank completions zsh
```

- Subcommands: `scan [PATH...]` (read-only preview) · `prune [PATH...]` (deletes eligible Tier 1 targets only) · `skills add|list` · `mcp add|doctor` · `completions <shell>`.
- Command options: `--no-worktrees`, `--ignore PATH` (repeatable), `--scope all|worktrees|build`, `--older 12h|14d|2w|3M|1y`.
- Global flags: `--help`/`-h`, `--version`, `--llms`, `--llms-full`, `--schema`, `--mcp`, `--format toon|json|yaml|md|jsonl`, `--json`, `--full-output`, `--filter-output`, `--token-count`, `--token-limit`, `--token-offset`.
- Exit codes: `0` ok (including skips; check `summary.incomplete` in `scan`) · `1` incomplete scan stopped pruning, deletion failed, or CLI parse/validation error · `2` invalid root/duration input, TTY required, or terminal error.

## Safety

- Tracked build outputs are skipped. Descriptor-relative `DirFd` traversal opens directories without following symlinks and checks `same_entry` (device, inode, type, mtime) before removal.
- Blood reads Git indexes, status and history in-process. Unsupported layouts and ambiguous status results use isolated Git checks or are blocked. Config includes are blocked. Removal rechecks identity, config and status before running `/usr/bin/git worktree remove` with hooks and fsmonitor disabled.
- `RECLAIMED` counts allocated bytes without double-counting nested builds; `DISK FREE` samples the first root's filesystem.

[MIT License](LICENSE)
