# dotfiles

WSL environment as code, managed by [chezmoi](https://www.chezmoi.io) with tools from [mise](https://mise.jdx.dev).

chezmoi's naming applies: `dot_config/...` lands at `~/.config/...`.

| File | Purpose |
|---|---|
| `dot_bashrc` | Debian's default `.bashrc`, plus `mise activate`, so mise's tools are on the path |
| `dot_config/mise/config.toml` | Tools on the path: xdiffy, delta, node, pi, worktrunk (`wt`) |
| `dot_config/worktrunk/config.toml` | Worktrees go in `../<repo>.worktrees/<branch>` |
| `dot_config/git/config` | xdiffy driver, delta pager, git behavior ([docs/git-config.md](docs/git-config.md)) |
| `dot_config/git/attributes` | Routes Excel and Word files to xdiffy |
| `dot_config/tmux/tmux.conf` | Extended keys, tmux-sensible via TPM ([docs/tmux.md](docs/tmux.md)) |
| `.chezmoiexternal.toml` | Downloads mise (pinned, checksum checked) to `~/.local/bin`; clones TPM to `~/.tmux/plugins/tpm`; fetches the agent skills i-have-adhd and ponytail to `~/.agents/skills` |
| `.chezmoidata/mcp.toml` | MCP servers shared by pi and Copilot CLI: Playwright, pinned |
| `dot_pi/agent/mcp.json.tmpl`, `dot_copilot/mcp-config.json.tmpl` | Render that list in each tool's format |
| `dot_local/bin/executable_pi-run-queue` | `pi-run-queue`: runs a directory of prompts through pi, one fresh process each |
| `dot_local/bin/executable_op` | `op`: runs 1Password's CLI for Windows (`op.exe`) from WSL |
| `run_onchange_after_install-mise-tools.sh.tmpl` | Runs `mise install` when mise's config changes |
| `run_onchange_after_install-tmux-plugins.sh.tmpl` | Installs the tmux plugins when `tmux.conf` changes |
| `run_onchange_after_install-playwright-browser.sh.tmpl` | Downloads the Chromium build the pinned Playwright MCP needs |
| `run_once_after_install-windows-op.sh` | In WSL, installs 1Password's CLI on Windows with winget, unless it is there |
| `apt.sh` | apt packages: git, tmux, Node's libatomic1, Chromium's libraries |
| `install.sh` | Installs chezmoi, which applies this repo |
| `test/` | A fresh Debian 13 box in Docker, and tests of how it behaves ([.github/workflows/fresh-box.yml](.github/workflows/fresh-box.yml)) |

## Apply on a fresh box

```sh
base=https://raw.githubusercontent.com/Glizzus/dotfiles/main
curl -fsSL -o apt.sh "$base/apt.sh"
curl -fsSL -o install.sh "$base/install.sh"
less apt.sh install.sh   # read them first
bash apt.sh              # chezmoi needs git and tmux to set up the tmux plugins
sh install.sh            # chezmoi, then mise and its tools
exec bash -l             # a new shell, with mise turned on
```

That also installs 1Password's CLI on Windows. Before `op` works:

1. In 1Password for Windows, turn on Settings > Developer > Integrate with 1Password CLI.
2. Run `wsl.exe --shutdown`, then open a new terminal, so that WSL finds `op.exe`.

## Test

CI sets up a fresh Debian 13 container with the steps above, then runs
`test/behavior.bats` against it: the shell turns on mise, every tool runs, git
diffs through delta and xdiffy, tmux loads its plugins, Chromium starts, and
`pi-run-queue` behaves, `op` calls `op.exe`, winget installs it (a stand-in for winget, as CI has no Windows), and `wt` puts worktrees where its config says. The same, locally:

```sh
docker build -t fresh-box test
docker run --rm -v "$PWD:/src:ro" fresh-box bash /src/test/fresh-box.sh
```
