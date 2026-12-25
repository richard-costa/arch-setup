#!/usr/bin/env bash

# Set workstation-wide user defaults for opening common files and web links.
#
# KWrite is the lightweight graphical editor for plain/empty files.
# Typora is the default Markdown editor. Micro remains EDITOR/VISUAL in Fish.
set -euo pipefail

if ! command -v xdg-mime >/dev/null 2>&1; then
    echo "error: xdg-mime is not installed (provided by xdg-utils)." >&2
    exit 1
fi

desktop_exists() {
    local desktop="$1"
    [[ -f "/usr/share/applications/$desktop" ||
       -f "${XDG_DATA_HOME:-$HOME/.local/share}/applications/$desktop" ]]
}

set_default() {
    local desktop="$1"
    shift

    local mime
    for mime in "$@"; do
        xdg-mime default "$desktop" "$mime"
    done
}

if desktop_exists org.kde.kwrite.desktop; then
    set_default org.kde.kwrite.desktop text/plain application/x-zerosize
else
    echo "warning: KWrite desktop entry not found; skipping plain-text defaults." >&2
fi

# The AUR package normally installs typora.desktop. Keep the Flatpak-style ID
# as a fallback so this remains useful if the packaging changes later.
typora_desktop=""
for candidate in typora.desktop io.typora.Typora.desktop; do
    if desktop_exists "$candidate"; then
        typora_desktop="$candidate"
        break
    fi
done

if [[ -n "$typora_desktop" ]]; then
    set_default "$typora_desktop" text/markdown text/x-markdown
else
    echo "warning: Typora desktop entry not found; skipping Markdown defaults." >&2
fi

# Restore the preferred browser and office handlers, including every ordinary
# MIME type advertised by ChatGPT on the workstation.
if desktop_exists firefox.desktop; then
    set_default firefox.desktop x-scheme-handler/http x-scheme-handler/https text/html
else
    echo "warning: Firefox desktop entry not found; skipping browser defaults." >&2
fi

if desktop_exists onlyoffice-desktopeditors.desktop; then
    set_default onlyoffice-desktopeditors.desktop \
        text/csv text/tab-separated-values \
        application/vnd.openxmlformats-officedocument.wordprocessingml.document \
        application/vnd.openxmlformats-officedocument.presentationml.presentation \
        application/vnd.ms-excel \
        application/vnd.ms-excel.sheet.macroEnabled.12 \
        application/vnd.openxmlformats-officedocument.spreadsheetml.sheet \
        application/msword application/vnd.ms-powerpoint
else
    echo "warning: ONLYOFFICE desktop entry not found; skipping office defaults." >&2
fi

# Firefox and other apps use FileManager1 rather than the directory MIME
# association for "Show in Folder". Prefer the packaged Thunar service at
# user scope; do not change Nautilus's own service or any system portal.
set_thunar_filemanager_service() {
    local source="/usr/share/dbus-1/services/org.xfce.Thunar.FileManager1.service"
    local destination="${XDG_DATA_HOME:-$HOME/.local/share}/dbus-1/services/org.freedesktop.FileManager1.service"

    if [[ ! -r "$source" ]] || ! grep -Fxq 'Name=org.freedesktop.FileManager1' "$source"; then
        echo "warning: Thunar FileManager1 service not found; skipping D-Bus default." >&2
        return 0
    fi

    if [[ -e "$destination" || -L "$destination" ]]; then
        if ! cmp -s -- "$source" "$destination"; then
            echo "warning: Existing D-Bus file manager override at $destination differs; leaving it unchanged." >&2
        fi
        return 0
    fi

    install -Dm644 -- "$source" "$destination"
    echo "Thunar selected for D-Bus FileManager1 requests (takes effect when the current owner releases the name)."
}

if desktop_exists thunar.desktop; then
    set_default thunar.desktop inode/directory
    set_thunar_filemanager_service
else
    echo "warning: Thunar desktop entry not found; leaving the directory default unchanged." >&2
fi

# Keep the existing Nautilus launcher override for the fallback file manager.
# Use Nautilus's Exec command instead of D-Bus activation, so launching Files
# from Noctalia opens a fresh window on the current workspace.
nautilus_desktop="/usr/share/applications/org.gnome.Nautilus.desktop"
if [[ -f "$nautilus_desktop" ]]; then
    applications_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
    nautilus_desktop_override="$applications_dir/org.gnome.Nautilus.desktop"
    mkdir -p "$applications_dir"
    if [[ ! -e "$nautilus_desktop_override" ]]; then
        cp "$nautilus_desktop" "$nautilus_desktop_override"
    fi
    sed -i 's/^DBusActivatable=true$/DBusActivatable=false/' "$nautilus_desktop_override"
else
    echo "warning: Nautilus desktop entry not found; skipping launcher override." >&2
fi

echo "Default application associations configured."
