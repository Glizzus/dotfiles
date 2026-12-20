#!/usr/bin/env bash
# Installs the apt packages. Target: Debian 13 (trixie), versions not pinned.
set -euo pipefail

PACKAGES=(
  git
  tmux
  # Node.js needs it, and mise installs Node.
  libatomic1
  # Libraries and fonts Playwright's Chromium needs on Debian 13
  # (the list in `npx playwright install-deps chromium`).
  libasound2t64 libatk-bridge2.0-0t64 libatk1.0-0t64 libatspi2.0-0t64
  libcairo2 libcups2t64 libdbus-1-3 libdrm2 libgbm1 libglib2.0-0t64
  libnspr4 libnss3 libpango-1.0-0 libx11-6 libxcb1 libxcomposite1
  libxdamage1 libxext6 libxfixes3 libxkbcommon0 libxrandr2
  xvfb libfontconfig1 libfreetype6 xfonts-scalable
  fonts-noto-color-emoji fonts-unifont fonts-liberation fonts-ipafont-gothic
  fonts-wqy-zenhei fonts-tlwg-loma-otf fonts-freefont-ttf
)

sudo apt-get update
sudo apt-get install -y --no-install-recommends "${PACKAGES[@]}"
