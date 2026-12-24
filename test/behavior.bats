#!/usr/bin/env bats
# How a box set up from these dotfiles behaves. test/fresh-box.sh runs this
# after the README's steps. Commands run in the shell a terminal opens:
# `bash -lic` for a login shell (WSL, tmux), `bash -ic` for others (VS Code).

bats_require_minimum_version 1.5.0

setup() {
  scratch=$(mktemp -d)
  cd "$scratch"
}

teardown() {
  rm -rf "$scratch"
}

# Runs a command in a new login shell, as a terminal would.
in_terminal() {
  run --separate-stderr bash -lic "$1"
}

# --- chezmoi -----------------------------------------------------------------

@test "chezmoi applied every file" {
  run ~/.local/bin/chezmoi verify
  [ "$status" -eq 0 ]
}

@test "a second chezmoi apply has nothing to change" {
  run ~/.local/bin/chezmoi diff
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

# --- shell and mise ----------------------------------------------------------

@test "mise is the pinned release" {
  run ~/.local/bin/mise --version
  [[ "$output" == 2026.12.14* ]]
}

@test "a login shell turns on mise" {
  in_terminal 'echo "$MISE_SHELL"; command -v node'
  [ "${lines[0]}" = bash ]
  [[ "${lines[1]}" == "$HOME"/.local/share/mise/installs/* ]]
}

@test "a non-login interactive shell turns on mise too" {
  run --separate-stderr bash -ic 'command -v node'
  [[ "$output" == "$HOME"/.local/share/mise/installs/* ]]
}

@test "scripts get no mise and no startup output" {
  run --separate-stderr bash -c 'echo "${MISE_SHELL:-none}"'
  [ "$output" = none ]
  [ -z "$stderr" ]
}

@test "every tool in mise's config is installed" {
  in_terminal 'mise ls --missing'
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "each mise tool runs" {
  for tool in delta node pi wt xdiffy; do
    in_terminal "$tool --version"
    echo "$tool: status $status, $output"
    [ "$status" -eq 0 ]
  done
}

# --- git ---------------------------------------------------------------------

new_repo() {
  git init -q repo && cd repo
  git config user.name Test && git config user.email test@example.com
}

@test "git init starts on main" {
  new_repo
  run git symbolic-ref --short HEAD
  [ "$output" = main ]
}

@test "git diff pages through delta, with navigate markers" {
  new_repo
  echo one > f.txt && git add f.txt && git commit -qm one
  echo two > f.txt
  # git starts its pager only on a terminal; script(1) gives it one.
  in_terminal 'DELTA_PAGER=cat script -qec "git diff" /dev/null'
  [ "$status" -eq 0 ]
  [[ "$output" == *Δ* ]]
}

@test "Excel and Word files diff with xdiffy" {
  new_repo
  for f in a.xlsx a.xlsm a.xltx a.xltm a.docx a.docm a.dotx a.dotm; do
    run git check-attr diff -- "$f"
    [ "$output" = "$f: diff: xdiffy" ]
  done
}

@test "git diff shows a changed workbook cell through xdiffy" {
  new_repo
  cp "$BATS_TEST_DIRNAME"/fixtures/old.xlsx book.xlsx && git add book.xlsx && git commit -qm one
  cp "$BATS_TEST_DIRNAME"/fixtures/new.xlsx book.xlsx
  in_terminal 'git diff'
  [ "$status" -eq 0 ]
  [[ "$output" == *'~ B2: "{{ customer }}" → "{{ client }}"'* ]]
}

@test "git diff shows a changed Word word through xdiffy" {
  new_repo
  cp "$BATS_TEST_DIRNAME"/fixtures/old.docx doc.docx && git add doc.docx && git commit -qm one
  cp "$BATS_TEST_DIRNAME"/fixtures/new.docx doc.docx
  in_terminal 'git diff'
  [ "$status" -eq 0 ]
  [[ "$output" == *'[-Friday-]{+Monday+}'* ]]
}

@test "a first push sets the upstream" {
  git init -q --bare remote.git
  new_repo
  git remote add origin ../remote.git
  git commit -q --allow-empty -m one
  git push -q
  run git rev-parse --abbrev-ref '@{upstream}'
  [ "$output" = origin/main ]
}

# --- tmux --------------------------------------------------------------------

@test "tmux turns on extended keys" {
  tmux -L bats new-session -d
  run tmux -L bats show -sv extended-keys
  tmux -L bats kill-server
  [ "$output" = on ]
}

@test "tmux loads tmux-sensible" {
  [ -d ~/.config/tmux/plugins/tmux-sensible ]
  tmux -L bats new-session -d
  # Plugins load as tmux.conf's last line runs; give that a moment.
  for _ in 1 2 3 4 5; do
    run tmux -L bats show -gv history-limit
    [ "$output" = 50000 ] && break
    sleep 1
  done
  tmux -L bats kill-server
  [ "$output" = 50000 ]
}

# --- agents ------------------------------------------------------------------

@test "pi and Copilot get the same MCP servers" {
  in_terminal 'node -e "
    const pi = require(process.env.HOME + \"/.pi/agent/mcp.json\").mcpServers;
    const co = require(process.env.HOME + \"/.copilot/mcp-config.json\").mcpServers;
    const ok = pi.playwright.command === \"npx\"
      && co.playwright.type === \"local\"
      && JSON.stringify(co.playwright.tools) === JSON.stringify([\"*\"])
      && JSON.stringify(Object.keys(pi)) === JSON.stringify(Object.keys(co));
    process.exit(ok ? 0 : 1);"'
  [ "$status" -eq 0 ]
}

@test "the agent skills are in ~/.agents/skills" {
  [ -f ~/.agents/skills/i-have-adhd/SKILL.md ]
  [ -f ~/.agents/skills/ponytail/SKILL.md ]
}

@test "Playwright's Chromium starts with apt.sh's libraries" {
  chrome=$(find ~/.cache/ms-playwright -path '*chrome-linux*' -name chrome -type f | head -n1)
  [ -n "$chrome" ]
  # No sandbox: containers don't allow it. The test is whether it starts.
  run timeout 60 "$chrome" --headless --no-sandbox --disable-gpu --disable-dev-shm-usage \
    --dump-dom 'data:text/html,<p>chromium-ok</p>'
  [[ "$output" == *chromium-ok* ]]
}

# --- pi-run-queue ------------------------------------------------------------

# A stand-in pi: prints its prompt, fails on one that says FAIL, and checks
# that stdin is closed.
fake_pi() {
  mkdir -p bin queue
  cat > bin/pi <<'PI'
#!/usr/bin/env bash
prompt="${@: -1}"
if [ -n "$(cat)" ]; then echo "stdin was not empty" >&2; exit 9; fi
echo "ran: $prompt"
[[ "$prompt" != *FAIL* ]]
PI
  chmod +x bin/pi
  PATH="$PWD/bin:$PATH"
}

@test "pi-run-queue runs each prompt in name order" {
  fake_pi
  echo second > queue/02-b.md
  echo first > queue/01-a.md
  run bash -c 'echo leftover | ~/.local/bin/pi-run-queue queue'
  [ "$status" -eq 0 ]
  [ "$(cat runs/*/01-a.out)" = "ran: first" ]
  [ "$(cat runs/*/02-b.out)" = "ran: second" ]
  [ "$(grep -c '^===' runs/*/index.log)" -eq 2 ]
  [[ "$(head -n1 runs/*/index.log)" == "=== 01-a"* ]]
}

@test "pi-run-queue stops at the first failing prompt" {
  fake_pi
  echo ok > queue/01-a.md
  echo FAIL > queue/02-b.md
  echo never > queue/03-c.md
  run ~/.local/bin/pi-run-queue queue
  [ "$status" -ne 0 ]
  [ ! -e runs/*/03-c.out ]
}

@test "pi-run-queue says so when there are no prompts" {
  mkdir queue
  run --separate-stderr ~/.local/bin/pi-run-queue queue
  [ "$status" -eq 1 ]
  [[ "$stderr" == *"no .md prompts"* ]]
}

# --- op ----------------------------------------------------------------------

@test "op passes its arguments and exit status through op.exe" {
  mkdir bin
  printf '#!/bin/sh\nprintf "[%%s]" "$@"\nexit 3\n' > bin/op.exe
  chmod +x bin/op.exe
  PATH="$PWD/bin:$PATH" run ~/.local/bin/op read "op://My Vault/item"
  [ "$status" -eq 3 ]
  [ "$output" = "[read][op://My Vault/item]" ]
}

# Runs the op.exe install script in a pretend WSL, where winget.exe logs its
# arguments and `winget.exe list` exits with $1.
install_op() {
  mkdir bin
  printf '#!/bin/sh\necho "$*" >> winget.log\n[ "$1" != list ] || exit %s\n' "$1" > bin/winget.exe
  chmod +x bin/winget.exe
  WSL_DISTRO_NAME=Debian PATH="$PWD/bin:$PATH" \
    run bash "$BATS_TEST_DIRNAME/../run_once_after_install-windows-op.sh"
}

@test "in WSL, op.exe is installed with winget" {
  install_op 1
  [ "$status" -eq 0 ]
  grep -q '^install .*--id AgileBits.1Password.CLI ' winget.log
}

@test "op.exe is not installed again when winget has it" {
  install_op 0
  [ "$status" -eq 0 ]
  ! grep '^install' winget.log || false
}

@test "outside WSL, the op.exe install does nothing" {
  run env -u WSL_DISTRO_NAME bash "$BATS_TEST_DIRNAME/../run_once_after_install-windows-op.sh"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

# --- worktrunk ---------------------------------------------------------------

@test "wt puts a new worktree in ../<repo>.worktrees/<branch>" {
  new_repo
  git commit -q --allow-empty -m one
  in_terminal 'wt switch --create feature/x'
  echo "status $status: $output $stderr"
  [ "$status" -eq 0 ]
  [ -d ../repo.worktrees/feature-x ]
  run git -C ../repo.worktrees/feature-x branch --show-current
  [ "$output" = feature/x ]
}
