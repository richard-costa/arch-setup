#!/usr/bin/env bash
# Install the upstream Oh My Pi binary for the current user.
set -euo pipefail

if (( EUID == 0 )); then
    echo "Run as your normal user, without sudo." >&2
    exit 1
fi

bin_dir="$HOME/.local/bin"
if [[ ! -x "$bin_dir/omp" ]]; then
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf -- "$tmp_dir"' EXIT
    curl --proto '=https' --proto-redir '=https' -fsSL \
        -o "$tmp_dir/install.sh" https://omp.sh/install
    PI_INSTALL_DIR="$bin_dir" sh "$tmp_dir/install.sh" --binary
fi

"$bin_dir/omp" --version
echo "Run omp from a project directory to sign in. See README.md for setup."
