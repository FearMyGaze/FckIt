#!/bin/bash
# fix-gpg-keys.sh - Refresh expired GPG keys for pacman
# Run when you haven't updated in a while and get key errors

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

log "Fixing GPG keys for pacman..."

# 1. Initialize pacman keyring if needed
log "Initializing pacman keyring..."
sudo pacman-key --init

# 2. Populate with Arch Linux keys
log "Populating Arch Linux keys..."
sudo pacman-key --populate archlinux

# 3. Refresh keys from keyservers (fall back if the default fails)
log "Refreshing keys from keyservers..."
if ! sudo pacman-key --refresh-keys; then
    warn "Key refresh failed, trying alternative keyservers..."
    for keyserver in hkps://keys.openpgp.org hkps://keyserver.ubuntu.com hkps://pgp.mit.edu; do
        sudo pacman-key --keyserver "$keyserver" --refresh-keys && break
    done
fi

# 5. Update archlinux-keyring package first (often fixes key issues)
log "Updating archlinux-keyring..."
sudo pacman -Sy --noconfirm archlinux-keyring

# 6. Re-populate after keyring update
log "Re-populating keys after keyring update..."
sudo pacman-key --populate archlinux

# 7. Verify
log "Verifying keyring..."
pacman-key --list-keys 2>/dev/null | head -20

log "GPG keys fixed! You can now run: yay -Syu"