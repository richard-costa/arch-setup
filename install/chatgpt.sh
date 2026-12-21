#!/usr/bin/env bash

# Optional ChatGPT desktop installer. Adds OpenAI's signed Pacman repository.
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run this script as your normal user, not with sudo." >&2
    exit 1
fi

if pacman -Q chatgpt >/dev/null 2>&1; then
    echo "ChatGPT is already installed; update it with sudo pacman -Syu if using the official repository."
else

# Download to a private temporary directory rather than piping into a shell.
# Official instructions: https://learn.chatgpt.com/docs/linux/linux-app
tmp_dir="$(mktemp -d)"
trap 'rm -rf -- "$tmp_dir"' EXIT
curl --proto '=https' --tlsv1.2 -fL -o "$tmp_dir/install-arch.sh" \
    https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh
sudo bash "$tmp_dir/install-arch.sh"
fi

# Restrict the desktop entry to Codex deep links, leaving package files intact.
applications_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
source_desktop="/usr/share/applications/chatgpt.desktop"
override="$applications_dir/chatgpt.desktop"
if [[ ! -f "$source_desktop" ]]; then
    echo "error: ChatGPT desktop entry not found." >&2
    exit 1
fi
mkdir -p "$applications_dir"
if [[ ! -e "$override" ]]; then
    cp "$source_desktop" "$override"
fi
if grep -q '^MimeType=' "$override"; then
    sed -i 's/^MimeType=.*/MimeType=x-scheme-handler\/codex;/' "$override"
else
    sed -i '/^\[Desktop Entry\]$/a MimeType=x-scheme-handler/codex;' "$override"
fi
update-desktop-database "$applications_dir"
xdg-mime default chatgpt.desktop x-scheme-handler/codex
