# arch-setup

Executable workstation setup for **vanilla Arch + linux-zen + Niri + Noctalia**. Configuration lives here; explanations and troubleshooting belong in [llm-wiki](https://github.com/richard-costa/llm-wiki).

## Before installing

This laptop requires `nvme_core.default_ps_max_latency_us=5500`. See [Arch installation](https://github.com/richard-costa/llm-wiki/blob/main/topics/linux/arch-install.md) for Wi-Fi, Archinstall and persistent NVMe configuration. Enable `[multilib]` for Steam and the 32-bit graphics packages.

## Bootstrap

```bash
sudo pacman -Syu git
git clone https://github.com/richard-costa/arch-setup.git
cd arch-setup
bash install.sh
```

Installs packages, yay, Noctalia Greeter, services, default app associations, wallpapers, dotfiles, first-run preferences, and the [curated VS Code extensions](packages/vscode-extensions.txt).

- Swap: default ZRAM plus an 8 GiB Btrfs swapfile at `/swap/swapfile`, priority 10 (below ZRAM). Its subvolume excludes it from root snapshots. `install/swap.sh` refuses non-Btrfs roots or non-`single` data profiles.
- Lid: `system/systemd/logind.conf.d/90-clamshell.conf` keeps the laptop awake on external power or when docked; battery behavior is unchanged.

Optional utilities, diagnostics, Btrfs Assistant and Snapper:

```bash
bash install/extras.sh
sudo tailscale up  # optional authentication
```

## Codex CLI and ChatGPT desktop

Bootstrap installs Node.js and npm through Pacman, configures the user-level npm prefix at `~/.npm-global`, adds its `bin` directory to Fish, and installs Codex CLI without sudo.

To install the official ChatGPT desktop app as well, run from the checkout:

```bash
bash install/codex.sh
```

The script also installs Codex CLI if missing. The official desktop installer adds OpenAI's signed Pacman repository and prompts for a full system upgrade; this step is intentionally separate from the core bootstrap. If ChatGPT is already installed, the script skips its installer. Sign in manually after installation.

Update the official desktop package with `sudo pacman -Syu` and the npm CLI with `npm install -g @openai/codex@latest`.

See the [npm, Codex and ChatGPT guide](https://github.com/richard-costa/llm-wiki/blob/main/topics/linux/nodejs-npm-codex.md) and [official Linux app installation instructions](https://learn.chatgpt.com/docs/linux/linux-app).

## Python command-line applications

The desktop package list includes `uv` and `python-pipx`. Fish already adds `~/.local/bin` to PATH. For installing a local Python project as a command (such as ROM Atlas), see the [Python CLI guide](https://github.com/richard-costa/llm-wiki/blob/main/topics/programming/python/python-cli-with-pipx.md). Optional extras include `aria2` and `mame-tools` (provides `chdman`) for selective transfers and CHD verification; `libarchive` is already a Pacman dependency.

## Optional RetroArch

For retro gaming on the Ryzen 7 3700U / Vega 10 workstation with the 2560×1080 display and DualShock 4:

```bash
sudo pacman -Syu --needed retroarch retroarch-assets-ozone libretro-core-info libretro-beetle-psx-hw
retroarch
```

To install the full recommended multi-console selection instead (PS1, PSP, Dreamcast, Saturn, Sega MD/CD/MS/GG, NES, SNES, N64, GB/GBC, GBA, DS and GameCube/Wii), run from the checkout:

```bash
bash install/retroarch.sh
```

The [optional RetroArch package manifest](packages/retroarch.txt) is separate from the normal desktop bootstrap. To install only selected cores, use Pacman directly:

```bash
sudo pacman -Syu --needed \
    libretro-beetle-psx-hw \
    libretro-ppsspp \
    libretro-flycast \
    libretro-kronos \
    libretro-genesis-plus-gx \
    libretro-mesen \
    libretro-snes9x \
    libretro-mupen64plus-next \
    libretro-gambatte \
    libretro-mgba \
    libretro-melonds \
    libretro-dolphin
```

`libretro-play` (PS2) and `libretro-mame` (arcade) are optional separately; dedicated PCSX2 is preferred for PS2. List the available and installed cores with:

```bash
pacman -Sg libretro
pacman -Q | grep '^libretro-'
```

The existing desktop packages provide `vulkan-radeon` and `bluez`; bootstrap enables Bluetooth. Install `bluez-utils` (also in extras) for CLI pairing if necessary.

- Pair the controller in Noctalia (SHARE + PS); RetroArch: Settings → Input → RetroPad Binds → Port 1 Controls → Wireless Controller (Device Index). Keep `udev`, save the controller profile after mapping.
- Settings → Drivers → Video: prefer Vulkan, save and restart. Start with Core Provided aspect ratio; optionally use 3:2 or 16:10 for less empty space (stretches 4:3 content).
- PS1: load Beetle PSX HW and a `.cue` or `.chd` from your own games. Set System/BIOS to `~/.config/retroarch/system` and keep BIOS/game files outside the repository.
- Save through Main Menu → Configuration File → Save Current Configuration.

See the [RetroArch guide](https://github.com/richard-costa/llm-wiki/blob/main/topics/linux/retroarch.md) for controller bindings, BIOS requirements, graphics/core settings, troubleshooting and additional console cores.

## Dotfiles and first-run preferences

[GNU Stow deployment](install/dotfiles.sh) links Niri, Fish, Kitty, Noctalia, Yazi, and PipeWire configuration and applies GTK appearance through `gsettings`. First-run preferences are copied only when the destination is absent.

| Seed in `defaults/` | Default destination |
|---|---|
| `niri-portals.conf` | `~/.config/xdg-desktop-portal/niri-portals.conf` |
| `gtk3-settings.ini` | `~/.config/gtk-3.0/settings.ini` |
| `noctalia-settings.toml` | `~/.local/state/noctalia/settings.toml` |
| `qt6ct.conf` | `~/.config/qt6ct/qt6ct.conf` |
| `fastfetch-config.jsonc` | `~/.config/fastfetch/config.jsonc` |

### GTK file picker

The Niri portal seed selects GTK for file/folder dialogs, avoiding a confirmed Nautilus crash when ChatGPT requests a project folder. Nautilus remains the file manager; other portal preferences are preserved in the seed. The GTK3 seed provides the dark base theme, and Niri has a window rule to avoid blur and outlines around GTK dialog margins. Noctalia still owns generated wallpaper-derived colors.

On an existing session, after deploying the seeds (existing files are not overwritten), close open portal dialogs and run:

```bash
systemctl --user restart xdg-desktop-portal-gtk.service
systemctl --user restart xdg-desktop-portal.service
niri validate
```

See [the troubleshooting guide](https://github.com/richard-costa/llm-wiki/blob/main/topics/linux/nodejs-npm-codex.md) for merging the override into an existing configuration. Rename the Firefox ChatGPT PWA through its extension if both launcher entries have the same name.

## Wallpaper media

Sync `~/Pictures/Wallpapers/` and `~/Videos/` to `wallpapers/` and `video-wallpapers/`:

```bash
./scripts/sync-media.sh
```

Sync never deletes repository files. Wallhaven filenames `wallhaven-<id>.<ext>` imply `https://wallhaven.cc/w/<id>`; record other source URLs in `media-sources.toml` for website media preparation.

## Manual follow-up

- Select **noctalia (KColorScheme)** in `qt6ct`.
- Install browser extensions (Pywalfox/PWAsForFirefox) and configure VS Code extensions as needed.
- Manage snapshots with Btrfs Assistant; enter secrets manually.

Reference: [Noctalia](https://github.com/richard-costa/llm-wiki/blob/main/topics/desktop/noctalia.md), [apps](https://github.com/richard-costa/llm-wiki/blob/main/topics/linux/apps.md), [VS Code](https://github.com/richard-costa/llm-wiki/blob/main/topics/editor/vscode.md), [Btrfs/Snapper](https://github.com/richard-costa/llm-wiki/blob/main/topics/linux/btrfs-snapper.md), [Git LFS](https://github.com/richard-costa/llm-wiki/blob/main/topics/git/lfs.md), [diagnostics](https://github.com/richard-costa/llm-wiki/blob/main/topics/linux/diagnostics.md).

## Repository layout

| Path | Purpose |
|---|---|
| `packages/` | Package lists |
| `defaults/` | First-run preference seeds |
| `install/` | Bootstrap scripts |
| `dotfiles/` | User configuration |
| `system/` | Files installed under /etc |
| `scripts/` | Migration/debugging helpers |
| `wallpapers/`, `video-wallpapers/` | Media collections |
| `media-sources.toml` | Non-Wallhaven source URLs |

Do not commit generated themes, secrets, keyrings or runtime state.

## Symlink

Link `~/arch-setup` to `~/Documents/projects/arch-setup` (or the actual checkout).
