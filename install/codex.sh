#!/usr/bin/env bash

# Install the user-level Codex CLI and, unless --cli-only is supplied, the
# official ChatGPT desktop app. The desktop installer adds a signed Pacman
# repository and prompts for a full system upgrade.
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as your normal user, not with sudo." >&2
    exit 1
fi

case "${1:-}" in
    ""|--cli-only) ;;
    *) echo "Usage: bash install/codex.sh [--cli-only]" >&2; exit 2 ;;
esac

if ! pacman -Q nodejs npm curl >/dev/null 2>&1; then
    sudo pacman -Syu --needed nodejs npm curl
fi

mkdir -p "$HOME/.npm-global/bin"
npm config set prefix "$HOME/.npm-global"
export PATH="$HOME/.npm-global/bin:$PATH"

if command -v fish >/dev/null 2>&1; then
    fish -c 'fish_add_path ~/.npm-global/bin'
fi

if [[ ! -x "$HOME/.npm-global/bin/codex" ]]; then
    npm install -g @openai/codex
fi
"$HOME/.npm-global/bin/codex" --version

if [[ "${1:-}" == --cli-only ]]; then
    exit 0
fi

if pacman -Q chatgpt >/dev/null 2>&1; then
    echo "ChatGPT is already installed; update it with sudo pacman -Syu if using the official repository."
    exit 0
fi

# Download to a private temporary directory rather than piping into a shell.
# Official instructions: https://learn.chatgpt.com/docs/linux/linux-app
tmp_dir="$(mktemp -d)"
trap 'rm -rf -- "$tmp_dir"' EXIT
curl --proto '=https' --tlsv1.2 -fL -o "$tmp_dir/install-arch.sh" \
    https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh
sudo bash "$tmp_dir/install-arch.sh"
