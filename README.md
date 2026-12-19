# dotfiles

WSL environment as configuration as code, managed by [chezmoi](https://www.chezmoi.io) with tools from [mise](https://mise.jdx.dev).

Layout follows chezmoi's source-state naming: `dot_config/...` becomes `~/.config/...`.

| File | Lands at | Purpose |
|---|---|---|
| `dot_config/mise/config.toml` | `~/.config/mise/config.toml` | Tools on the path (xdiffy, more to come) |
| `dot_config/worktrunk/config.toml` | `~/.config/worktrunk/config.toml` | Worktrees go in `../<repo>.worktrees/<branch>` |
| `dot_config/git/config` | `~/.config/git/config` | xdiffy driver, delta pager, and non-default git behavior (see `docs/git-config.md`) |
| `dot_config/git/attributes` | `~/.config/git/attributes` | Routes Excel and Word files to xdiffy |
| `apt.sh` | (run once) | apt packages only, currently git |

## Apply on a fresh box

```sh
chezmoi init --apply <this repo>
mise install
```

## Open items

- xdiffy installs once its first GitHub release is published.
- Add worktrunk itself to mise's tools.
