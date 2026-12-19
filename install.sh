#!/bin/sh
set -eu
BIN_DIR="${HOME}/.local/bin"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
curl -fsSL -o "$tmp" https://get.chezmoi.io
if [ "${INSPECT:-0}" = "1" ]; then
  echo "Installer saved to $tmp; read it, then re-run without INSPECT." >&2
  trap - EXIT
  exit 0
fi
sh "$tmp" -b "$BIN_DIR" -- init --apply Glizzus
