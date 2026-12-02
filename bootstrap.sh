#!/bin/bash
# bootstrap.sh - F#ckIt! setup for a system installed with archinstall
# Run as your regular user (with sudo) after the first reboot.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${GREEN}[+]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
error() { echo -e "${RED}[-]${NC} $*"; exit 1; }
info() { echo -e "${BLUE}[i]${NC} $*"; }

# Install a package list, ignoring comments and blank lines.
install_list() {
    local file="$1"
    [[ -f "$file" ]] || error "Package list not found: $file"
    log "Installing packages from $file..."
    (grep -vE '^[[:space:]]*(#|$)' "$file" || true) |
        xargs -r yay -S --needed --noconfirm
}

if [[ $EUID -eq 0 ]]; then
    error "Don't run as root! Run as your regular user."
fi

sudo -v || error "Need sudo access"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

log "Starting F#ckIt! setup..."

# 0. Base prerequisites for yay and DKMS builds
log "Installing build prerequisites..."
sudo pacman -S --needed --noconfirm base-devel git linux-headers curl sudo zsh

# 1. Install yay (AUR helper)
log "Installing yay..."
if ! command -v yay &> /dev/null; then
    cd /tmp
    git clone https://aur.archlinux.org/yay-bin.git
    cd yay-bin
    makepkg -si --noconfirm
    cd "$SCRIPT_DIR"
else
    info "yay already installed"
fi

# 2. Install desktop + supporting packages (archinstall already installed base)
install_list packages/desktop.txt
install_list packages/wine-bottles.txt
install_list packages/vulkan-intel.txt
install_list packages/editors.txt
install_list packages/thinkpad.txt
install_list packages/performance.txt

# Optional AUR tools referenced by the shell config (best effort)
log "Installing optional AUR shell tools..."
yay -S --needed --noconfirm hunk posting || warn "Optional AUR tools failed; install hunk/posting manually"

# gh-dash extension for the 'gd' alias (best effort)
if command -v gh >/dev/null 2>&1; then
    gh extension list 2>/dev/null | grep -q 'dlvhdr/gh-dash' ||
        gh extension install dlvhdr/gh-dash 2>/dev/null ||
        warn "gh-dash extension not installed"
fi

# 3. Install Bottles via Flatpak
log "Installing Bottles (Flatpak)..."
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub com.usebottles.bottles || warn "Flatpak install failed, install manually later"

# 4. Install Zed Editor
log "Installing Zed Editor..."
if ! command -v zed &> /dev/null; then
    curl -f https://zed.dev/install.sh | sh
else
    info "Zed already installed"
fi

# 5. Install Doom Emacs
log "Installing Doom Emacs..."
if [[ ! -d ~/.config/emacs ]]; then
    git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
    ~/.config/emacs/bin/doom install
else
    info "Doom Emacs already installed"
fi

# The repo supplies ~/.config/doom; move the generated template aside.
if [[ -d ~/.config/doom && ! -L ~/.config/doom ]]; then
    mv ~/.config/doom "$HOME/.config/doom.bak.$(date +%s)"
    warn "Moved generated Doom config to ~/.config/doom.bak.*"
fi

# 6. Install Limine bootloader
log "Installing Limine bootloader..."
./scripts/install-limine.sh

# 7. Stow configs
log "Stowing Nothing rice configs..."
stow --no-folding -d stow -t ~ hypr ghostty waybar rofi fastfetch swaync emacs zed user

log "Stowing system configs (requires sudo)..."
sudo stow --no-folding -d stow -t / system

# 8. Refresh font cache and screenshot directory
log "Refreshing font cache..."
fc-cache -f
mkdir -p ~/Pictures/Screenshots

# 9. Run setup scripts
log "Running setup scripts..."
./scripts/setup-thinkpad.sh
./scripts/setup-performance.sh
./scripts/setup-gaming.sh
./scripts/setup-editors.sh

# 10. Enable systemd services
log "Enabling systemd services..."
sudo systemctl enable sddm
sudo systemctl enable --now docker
sudo systemctl enable --now systemd-zram-setup@zram0.service
sudo systemctl enable --now earlyoom.service
sudo systemctl enable --now fstrim.timer
sudo systemctl enable --now battery-threshold.service
sudo systemctl enable --now preload.service
sudo systemctl enable --now cpupower.service

# 11. Rebuild initramfs
log "Rebuilding initramfs..."
sudo mkinitcpio -P

# 12. Update Limine
log "Updating Limine..."
sudo limine-install /dev/nvme0n1 2>/dev/null || warn "Limine install failed, check ESP device"

log "F#ckIt! setup complete!"
warn "REBOOT REQUIRED: sudo reboot"
