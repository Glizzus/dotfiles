# tmux

`dot_config/tmux/tmux.conf` sets extended keys and loads
[tmux-sensible](https://github.com/tmux-plugins/tmux-sensible) through
[TPM](https://github.com/tmux-plugins/tpm).

## Plugins

chezmoi clones TPM to `~/.tmux/plugins/tpm` (`.chezmoiexternal.toml`). A chezmoi
script, `run_onchange_after_install-tmux-plugins.sh.tmpl`, then runs TPM's
`bin/install_plugins`, on the first apply and again whenever `tmux.conf`
changes. It needs tmux installed, so run `apt.sh` first.

Because the config is at `~/.config/tmux/tmux.conf`, TPM puts the plugins in
`~/.config/tmux/plugins/`, not next to itself.

## What tmux-sensible changes

Options. Most are set only while the option still has the value sensible
expects as tmux's default, so anything set in `tmux.conf` wins.

| Option | Value | Set when |
|---|---|---|
| `escape-time` | `0` | still `500`. tmux 3.5 lowered its default to `10`, so there it stays `10`. |
| `history-limit` | `50000` | still `2000` |
| `display-time` | `4000` (ms) | still `750` |
| `status-interval` | `5` (s) | still `15` |
| `default-terminal` | `screen-256color` | still `screen`. Builds that default to `tmux-256color` keep that. |
| `status-keys` | `emacs` | always, overriding `tmux.conf` |
| `focus-events` | `on` | always, overriding `tmux.conf` |
| `aggressive-resize` | `on` | always, except in iTerm |

`tmux show -s escape-time` and `tmux show -s default-terminal` show what a box ended up with.

Key bindings, each added only if the key is unbound:

| Key | Action |
|---|---|
| `prefix + C-p` | previous window |
| `prefix + C-n` | next window |
| `prefix + R` | reload `tmux.conf` |
| `prefix + b` | last window (the prefix key without Ctrl) |
| `prefix + prefix` | send the prefix to the program. Only when the prefix is not `C-b`; with `C-b`, tmux binds this already. |
