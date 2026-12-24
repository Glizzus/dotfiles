#!/usr/bin/env bash
# Installs 1Password's CLI on Windows, for ~/.local/bin/op. Does nothing outside
# WSL. chezmoi runs this until it succeeds once. Runs after the other scripts
# (they run in name order), so a failed or declined install doesn't stop them.
set -euo pipefail

[ -n "${WSL_DISTRO_NAME:-}" ] || exit 0
if command -v op.exe >/dev/null; then exit 0; fi

if ! command -v winget.exe >/dev/null; then
  echo "winget.exe is not on the path: install App Installer on Windows, then chezmoi apply" >&2
  exit 1
fi

package=(--exact --id AgileBits.1Password.CLI --source winget --accept-source-agreements)

# Installed already, but this WSL session started before op.exe was on the path.
if ! winget.exe list "${package[@]}" >/dev/null; then
  winget.exe install "${package[@]}" --accept-package-agreements
fi

echo "op.exe is installed. To put it on WSL's path, run: wsl.exe --shutdown, then open a new terminal." >&2
