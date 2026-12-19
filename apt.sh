#!/usr/bin/env bash
# Installs the apt packages. Target: Debian 13 (trixie), versions not pinned.
set -euo pipefail

PACKAGES=(
  git
  tmux
)

sudo apt-get update
sudo apt-get install -y --no-install-recommends "${PACKAGES[@]}"
