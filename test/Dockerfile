# A fresh Debian 13 box, like a new WSL install: one user with sudo, and the
# packages the README's first commands need (curl to download the scripts).
FROM debian:trixie
RUN apt-get update \
 && apt-get install -y --no-install-recommends sudo ca-certificates curl \
 && rm -rf /var/lib/apt/lists/*
RUN useradd --create-home --shell /bin/bash --groups sudo cal \
 && echo 'cal ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/cal

# The test runner only, kept outside the user's home and PATH.
ADD https://github.com/bats-core/bats-core.git#v1.14.0 /opt/bats

USER cal
WORKDIR /home/cal
