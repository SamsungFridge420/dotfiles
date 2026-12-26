# dotfiles

Full backup of my Arch Linux Hyprland desktop setup. Includes window manager, bar, terminal, launcher, wallpapers, shell config, and package lists.

## What's included

| Category | Contents |
|---|---|
| **Window manager** | `config/hypr/` — Hyprland 0.56.2 Lua config (`hyprland.lua`, `keybinds.lua`, `rules.lua`, `hyprlock.conf`, `scripts/`, `lua/`) |
| **Wallpaper engine** | `config/hyprlax/` — Hyprlax 4-layer parallax config, sets, presets, `switch_wallpaper.sh` |
| **Bar** | `config/waybar/` — `config.jsonc`, `style.css`, `scripts/` |
| **Terminal** | `config/kitty/` — `kitty.conf` |
| **Launcher** | `config/rofi/` — `config.rasi`, `colors.rasi`, `themes/` |
| **Notifications** | `config/dunst/` — `dunstrc` |
| **Shell** | `home/` — `.bashrc`, `.bash_profile`, `.zshrc`, `.profile`, `.local/bin/env`, `.hyprlax_reload_wrapper.sh` |
| **Other** | `config/btop/`, `cava/`, `fastfetch/`, `gtk-3.0/`, `gtk-4.0/`, `nwg-look/`, `quickshell/`, `hyprexpose/`, `wlogout/`, `systemd/`, `opencode/`, `spicetify/` |
| **Wallpapers** | `wallpapers/` — ~59 images across `Wallpapers/`, `WallpaperPresets/`, `Non-themed wallpapaers/` |
| **bin** | `bin/` — Spicetify custom apps, extensions, themes, JS helpers |
| **Packages** | `packages/` — `pacman.txt`, `aur.txt`, `flatpak.txt`, `pip.txt` |

## Hardware-specific items (review before using on another machine)

- `config/hypr/hyprland.lua` — monitor name `eDP-1` (laptop display)
- `config/waybar/config.jsonc` — `hwmon-path` for temperature, `interface: "wlp0s20f3"` for network
- `config/fastfetch/config.jsonc` — references `/home/icarus/Pictures/fastfetch-ascii-art.png` (update path if your username differs)
- Absolute paths throughout (`/home/icarus/...`) — replace with your actual username

## Installation

```bash
# Clone this repo
git clone https://github.com/<your-username>/dotfiles.git ~/dotfiles
cd ~/dotfiles

# Run the installer (interactive — asks before each section)
chmod +x install.sh
./install.sh

# Or run everything non-interactively
./install.sh --all
```

What the installer does:
1. Backs up any existing config files to `~/.dotfiles-backup-<timestamp>/`
2. Symlinks `~/dotfiles/config/*` into `~/.config/`
3. Symlinks `~/dotfiles/home/*` into `~`
4. Copies wallpapers to `~/Pictures/`
5. Symlinks `~/dotfiles/bin/*` into `~/bin/`
6. Optionally installs packages from `packages/` lists

Nothing is deleted — existing files are renamed out of the way first.

## Packages

Install everything manually (or via the installer):

```bash
# Official repos
sudo pacman -S --needed - < packages/pacman.txt

# AUR (requires yay)
yay -S --needed - < packages/aur.txt

# Flatpaks — see packages/flatpak.txt

# pip
pip install --user -r packages/pip.txt
```

## GitHub setup

```bash
cd ~/dotfiles
git init
git add .
git commit -m "Initial dotfiles backup"
git remote add origin https://github.com/<your-username>/dotfiles.git
git branch -M main
git push -u origin main
```

## What's NOT included

- **Spicetify binary** (~11 MB) — reinstall via `spicetify-cli` package
- **Private keys / certs** — `~/.gnupg/`, `~/.pki/`, `*.key`, `certificate.crt`, `private.key` were excluded
- **Cache / AppImages / build artifacts** — `.cache/`, `.var/`, `*.AppImage`, `squashfs-root/`, `node_modules/`, `*.o` files
- **`~/hyprlax/` source repo** — that's the hyprlax project itself, not your personal config

## License

Personal config backup. Use at your own risk.
