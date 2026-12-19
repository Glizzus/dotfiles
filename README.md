# dotfiles

WSL environment as code, managed by [chezmoi](https://www.chezmoi.io) with tools from [mise](https://mise.jdx.dev).

chezmoi's naming applies: `dot_config/...` lands at `~/.config/...`.

| File | Purpose |
|---|---|
| `dot_config/mise/config.toml` | Tools on the path: xdiffy, delta, node, pi |
| `dot_config/worktrunk/config.toml` | Worktrees go in `../<repo>.worktrees/<branch>` |
| `dot_config/git/config` | xdiffy driver, delta pager, git behavior ([docs/git-config.md](docs/git-config.md)) |
| `dot_config/git/attributes` | Routes Excel and Word files to xdiffy |
| `dot_config/tmux/tmux.conf` | Extended keys, tmux-sensible via TPM ([docs/tmux.md](docs/tmux.md)) |
| `.chezmoiexternal.toml` | Clones TPM to `~/.tmux/plugins/tpm`; fetches the agent skills i-have-adhd and ponytail to `~/.agents/skills` |
| `.chezmoidata/mcp.toml` | MCP servers shared by pi and Copilot CLI: Playwright, pinned |
| `dot_pi/agent/mcp.json.tmpl`, `dot_copilot/mcp-config.json.tmpl` | Render that list in each tool's format |
| `dot_local/bin/executable_pi-run-queue` | `pi-run-queue`: runs a directory of prompts through pi, one fresh process each |
| `run_onchange_after_install-tmux-plugins.sh.tmpl` | Installs the tmux plugins when `tmux.conf` changes |
| `run_onchange_after_install-playwright-browser.sh.tmpl` | Downloads the Chromium build the pinned Playwright MCP needs |
| `apt.sh` | apt packages: git, tmux, Chromium's libraries |
| `install.sh` | Installs chezmoi, which applies this repo |

## Apply on a fresh box

```sh
base=https://raw.githubusercontent.com/Glizzus/dotfiles/main
curl -fsSL -o apt.sh "$base/apt.sh"
curl -fsSL -o install.sh "$base/install.sh"
less apt.sh install.sh   # read them first
bash apt.sh              # chezmoi needs git and tmux to set up the tmux plugins
sh install.sh
mise install
chezmoi apply            # again, now that mise is there: downloads Playwright's Chromium
```

## Open items

- xdiffy installs once its first GitHub release is published.
- Add worktrunk itself to mise's tools.
