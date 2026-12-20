#!/usr/bin/env bash
# Sets up a fresh box with the README's steps, then tests how it behaves.
# Runs as the user inside test/Dockerfile's image, with this repo at /src.
#
# install.sh clones github.com/Glizzus/dotfiles, so chezmoi's source directory
# is seeded with /src first: chezmoi init then uses it and clones nothing,
# which tests this checkout, not main.
set -euo pipefail

echo "--- apt.sh"
bash /src/apt.sh

echo "--- install.sh"
mkdir -p ~/.local/share
cp -a /src ~/.local/share/chezmoi
sh /src/install.sh

echo "--- tests"
/opt/bats/bin/bats --print-output-on-failure /src/test/behavior.bats
