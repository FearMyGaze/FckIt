#!/bin/bash
# setup-editors.sh - Doom Emacs and Zed configuration

set -euo pipefail

log() { echo -e "\033[0;32m[+]\033[0m $*"; }
warn() { echo -e "\033[1;33m[!]\033[0m $*"; }
info() { echo -e "\033[0;34m[i]\033[0m $*"; }

log "Setting up editors..."

# Doom Emacs sync
log "Syncing Doom Emacs..."
if [[ -d ~/.config/emacs ]]; then
    ~/.config/emacs/bin/doom sync 2>/dev/null || warn "Doom sync failed"
    ~/.config/emacs/bin/doom doctor 2>/dev/null || warn "Doom doctor found issues"
else
    warn "Doom Emacs not installed"
fi

# Zed config (stowed by the bootstrap scripts)
log "Checking Zed config..."
if [[ -f ~/.config/zed/settings.json ]]; then
    log "Zed settings already in place"
else
    warn "Zed settings.json not found; run stow from the repo root"
fi

# Zed themes
log "Zed uses the built-in Catppuccin Latte theme"

log "Editors setup complete!"
info "Doom Emacs: run 'doom sync' after config changes"
info "Zed: restart to apply settings"