#!/usr/bin/env bash

# Keep global npm packages writable by the normal user.
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as your normal user, not with sudo." >&2
    exit 1
fi

mkdir -p "$HOME/.npm-global/bin"
npm config set prefix "$HOME/.npm-global"
