#!/usr/bin/env bash
#
# dotfiles install script
# =======================
# Installs this dotfiles repo onto a machine by symlinking configs into place.
#
# USAGE:
#   cd ~/dotfiles
#   chmod +x install.sh
#   ./install.sh          # interactive (asks before each section)
#   ./install.sh --all    # non-interactive, do everything
#   ./install.sh --help   # show help
#
# SAFETY:
#   * Existing files/dirs are backed up to ~/.dotfiles-backup-<timestamp>/
#     before anything is overwritten.
#   * Nothing is deleted — only renamed out of the way, then symlinked.
#   * This script only reads from ~/dotfiles and writes to ~ and ~/.config.
#   * Review the script before running it on a machine that isn't yours.
#

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
NONINTERACTIVE=0

# --- helpers ----------------------------------------------------------------

log()   { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
ok()    { printf '  \033[1;32m[ok]\033[0m %s\n' "$*"; }
warn()  { printf '  \033[1;33m[!]\033[0m %s\n' "$*"; }
err()   { printf '  \033[1;31m[x]\033[0m %s\n' "$*" >&2; }

ask_yn() {
    # $1 = prompt, returns 0 (yes) or 1 (no)
    if [[ "$NONINTERACTIVE" -eq 1 ]]; then
        return 0
    fi
    local ans
    read -rp "$1 [y/N] " ans
    [[ "$ans" =~ ^[Yy]$ ]]
}

# Back up an existing path if it exists and isn't already a symlink into dotfiles.
backup_if_needed() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
        # If it's already a symlink pointing at our dotfiles, nothing to do.
        if [[ -L "$target" && "$(readlink "$target")" == "$DOTFILES_DIR"* ]]; then
            return 0
        fi
        mkdir -p "$BACKUP_DIR"
        local rel="${target#$HOME/}"
        local dest="$BACKUP_DIR/$rel"
        mkdir -p "$(dirname "$dest")"
        mv "$target" "$dest"
        warn "backed up existing $target -> $dest"
    fi
}

# Symlink a source (inside dotfiles) into a target location.
symlink_file() {
    local source_rel="$1"   # relative to DOTFILES_DIR
    local target="$2"       # absolute path
    local source="$DOTFILES_DIR/$source_rel"

    if [[ ! -e "$source" ]]; then
        err "source not found: $source"
        return 1
    fi

    backup_if_needed "$target"
    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
    ok "linked $target -> $source_rel"
}

# Symlink an entire directory's contents (not the dir itself).
sync_dir() {
    local source_dir="$DOTFILES_DIR/$1"
    local target_dir="$2"
    mkdir -p "$target_dir"
    for item in "$source_dir"/*; do
        local name
        name="$(basename "$item")"
        symlink_file "$1/$name" "$target_dir/$name"
    done
}

parse_args() {
    for arg in "$@"; do
        case "$arg" in
            --all|-a) NONINTERACTIVE=1 ;;
            --help|-h)
                echo "Usage: $0 [--all|--help]"
                exit 0
                ;;
        esac
    done
}

# --- main ------------------------------------------------------------------

parse_args "$@"

log "dotfiles installer"
log "dotfiles dir: $DOTFILES_DIR"
log "backup dir:   $BACKUP_DIR"

main() {
    # 1. Configs under ~/.config ------------------------------------------------
    if ask_yn "Symlink ~/.config/* from dotfiles?"; then
        log "Linking configs..."
        for cfg in "$DOTFILES_DIR/config"/*; do
            name="$(basename "$cfg")"
            # Skip empty glob
            [[ -e "$cfg" ]] || continue
            symlink_file "config/$name" "$HOME/.config/$name"
        done
    fi

    # Special case: hyprlax/config.toml is a symlink to sets/default.toml
    if [[ -d "$DOTFILES_DIR/config/hyprlax" ]]; then
        if ask_yn "Create hyprlax config.toml symlink -> sets/default.toml?"; then
            backup_if_needed "$HOME/.config/hyprlax/config.toml"
            ln -sf "sets/default.toml" "$HOME/.config/hyprlax/config.toml"
            ok "linked ~/.config/hyprlax/config.toml -> sets/default.toml"
        fi
    fi

    # 2. Home dotfiles ----------------------------------------------------------
    if ask_yn "Symlink home dotfiles (.bashrc, .bash_profile, etc.)?"; then
        log "Linking home files..."
        for f in "$DOTFILES_DIR/home"/.[!.]* "$DOTFILES_DIR/home"/*; do
            [[ -e "$f" ]] || continue
            name="$(basename "$f")"
            # Skip . and ..
            [[ "$name" == "." || "$name" == ".." ]] && continue
            symlink_file "home/$name" "$HOME/$name"
        done
    fi

    # 3. Wallpapers -------------------------------------------------------------
    if ask_yn "Copy wallpapers to ~/Pictures/?"; then
        log "Copying wallpapers..."
        for wset in Wallpapers WallpaperPresets "Non-themed wallpapaers"; do
            mkdir -p "$HOME/Pictures/$wset"
            cp -rn "$DOTFILES_DIR/wallpapers/$wset/." "$HOME/Pictures/$wset/"
            ok "copied $wset/"
        done
    fi

    # 4. bin/ -------------------------------------------------------------------
    if ask_yn "Link ~/bin from dotfiles?"; then
        log "Linking bin..."
        mkdir -p "$HOME/bin"
        for item in "$DOTFILES_DIR/bin"/*; do
            [[ -e "$item" ]] || continue
            name="$(basename "$item")"
            symlink_file "bin/$name" "$HOME/bin/$name"
        done
    fi

    # 5. Packages ---------------------------------------------------------------
    install_packages
}

install_packages() {
    if ask_yn "Install packages from package lists? (pacman, yay/AUR, flatpak, pip)"; then
        log "Installing packages..."

        # pacman (official repos)
        if [[ -f "$DOTFILES_DIR/packages/pacman.txt" ]]; then
            if ask_yn "Install pacman packages from packages/pacman.txt?"; then
                # Extract package names (strip versions)
                mapfile -t pkgs < <(awk '{print $1}' "$DOTFILES_DIR/packages/pacman.txt")
                if command -v sudo >/dev/null 2>&1; then
                    sudo pacman -S --needed --noconfirm "${pkgs[@]}" 2>/dev/null || \
                        warn "Some pacman packages may already be installed or unavailable."
                else
                    pacman -S --needed --noconfirm "${pkgs[@]}" 2>/dev/null || \
                        warn "Some pacman packages may already be installed or unavailable."
                fi
                ok "pacman packages processed"
            fi
        fi

        # AUR via yay
        if [[ -f "$DOTFILES_DIR/packages/aur.txt" ]] && command -v yay >/dev/null 2>&1; then
            if ask_yn "Install AUR packages from packages/aur.txt with yay?"; then
                mapfile -t aur_pkgs < <(awk '{print $1}' "$DOTFILES_DIR/packages/aur.txt")
                yay -S --needed --noconfirm "${aur_pkgs[@]}" 2>/dev/null || \
                    warn "Some AUR packages may already be installed or unavailable."
                ok "AUR packages processed"
            fi
        fi

        # Flatpak
        if [[ -f "$DOTFILES_DIR/packages/flatpak.txt" ]] && command -v flatpak >/dev/null 2>&1; then
            if ask_yn "Install flatpaks from packages/flatpak.txt?"; then
                warn "Flatpak installs must be done manually — see packages/flatpak.txt"
            fi
        fi

        # pip
        if [[ -f "$DOTFILES_DIR/packages/pip.txt" ]]; then
            if ask_yn "Install pip packages from packages/pip.txt?"; then
                mapfile -t pip_pkgs < <(awk 'NR>1 && NF>1 {print $1}' "$DOTFILES_DIR/packages/pip.txt")
                pip install --user "${pip_pkgs[@]}" 2>/dev/null || \
                    warn "Some pip packages may already be installed or unavailable."
                ok "pip packages processed"
            fi
        fi
    fi
}

main

# 6. Finished ---------------------------------------------------------------
log "Done!"
ok "Backups stored at: $BACKUP_DIR"
echo
echo "Next steps:"
echo "  1. Log out and back in (or restart Hyprland) for changes to take effect."
echo "  2. Check ~/.config/hypr/hyprland.lua — monitor name 'eDP-1' is hardware-specific."
echo "  3. Check ~/.config/waybar/config.jsonc — hwmon path and interface name may differ."
echo "  4. fastfetch config references ~/Pictures/fastfetch-ascii-art.png — confirm it exists."
echo "  5. Spicetify binary (~11MB) was NOT included — reinstall from spicetify-cli."
echo
echo "To push this repo to GitHub:"
echo "  cd ~/dotfiles"
echo "  git init"
echo "  git add ."
echo "  git commit -m 'Initial dotfiles backup'"
echo "  git remote add origin https://github.com/<your-username>/dotfiles.git"
echo "  git push -u origin main"
