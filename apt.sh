#!/usr/bin/env bash
# apt.sh: the only place apt packages are installed. Nothing else, just apt.
# Target: Debian 13 (trixie). Packages are not pinned: apt installs the
# current version from the distro's archive.
set -euo pipefail

PACKAGES=(
  git
)

sudo apt-get update
sudo apt-get install -y --no-install-recommends "${PACKAGES[@]}"
