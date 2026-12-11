#!/usr/bin/env bash

# Optional multi-console RetroArch setup after workstation bootstrap.
set -euo pipefail

source "$(dirname "$0")/_lib.sh"

# Keep Arch fully updated, avoiding a partial upgrade.
sudo pacman -Syu
install_manifest "$ROOT/packages/retroarch.txt"
