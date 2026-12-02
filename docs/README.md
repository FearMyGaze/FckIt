# F#ckIt! — Arch Linux + Hyprland + Nothing rice + Limine

A minimal, performant Arch Linux setup for the ThinkPad T480s (Intel UHD 620), built around the
[Nothing rice](https://github.com/Adhil-ka/nothing-rice) by Adhil-ka:

- **Hyprland** + the light Nothing look (Waybar, Rofi, Hyprlock, Hyprpaper, SwayNC)
- **Ghostty** terminal with the Nothing light palette
- **Fastfetch** with the Nothing ASCII logo
- **Limine** bootloader (fast, simple UEFI)
- **Wine + Bottles** for Windows apps
- **Doom Emacs** + **Zed** editors
- **Vulkan / Intel GPU** optimizations
- Full **performance tuning** (kernel, CPU, memory, SSD, battery)

The old Minflair/Quickshell desktop and Kitty terminal have been removed.

---

## Requirements

- ThinkPad T480s (or similar Intel 8th gen UHD 620)
- UEFI boot mode
- Secure Boot **disabled** in BIOS
- No disk encryption (ext4 root)
- Internet connection (ethernet recommended for install)
- 8GB+ RAM recommended

---

## BIOS Settings (ThinkPad T480s)

Before installing, configure BIOS (F1 on boot):

```
Security → Secure Boot → Disabled
Security → Intel SGX → Disabled
Config → Power → Intel SpeedStep → Enabled
Config → Power → CPU Power Management → Enabled
Config → Thunderbolt → Security Level → No Security (if using TB)
Startup → UEFI/Legacy Boot → UEFI Only
```

---

## Installation

The supported path is **archinstall**. There is one post-install script,
`bootstrap.sh`, which installs the desktop, stows the configs, and applies the
hardware tuning. The old manual-base install path has been removed.

### 1. Boot the Arch ISO

Write the ISO to a USB stick, boot the ThinkPad in UEFI mode, and connect to the
network:

```bash
# UEFI check (must print output)
ls /sys/firmware/efi/efivars

# Wired networking is usually automatic.
# Wi-Fi:
iwctl
# inside iwctl:
#   device list
#   station wlan0 scan
#   station wlan0 connect "<SSID>"
#   exit
```

> Secure Boot must be disabled in BIOS before booting the ISO.

### 2. Run archinstall

```bash
archinstall
```

Use the selections below. Menu labels move between archinstall releases; the
**value** column is what matters.

| Menu | Selection |
|---|---|
| **Disk configuration** | Select `/dev/nvme0n1` → **Manual partitioning** |
| **Partition 1** | `512M`, `FAT32`, mountpoint `/boot`, flag **bootable / ESP** |
| **Partition 2** | `100%` (remaining), `ext4`, mountpoint `/` |
| **Bootloader** | **Limine** (recommended). If your ISO does not offer it, pick `systemd-boot` or `GRUB`; `bootstrap.sh` installs Limine afterwards. |
| **Swap** | **No swap** (zram is configured by the repo) |
| **Hostname** | `t480s` |
| **Locale** | `en_US.UTF-8` |
| **Keyboard** | `us` |
| **Timezone** | `Europe/Athens` |
| **Mirrors** | Closest region / auto |
| **Audio** | **PipeWire** |
| **Kernels** | `linux` |
| **Additional packages** | Leave empty (the bootstrap installs everything else) |
| **Network configuration** | **NetworkManager** |
| **Profile** | **Minimal** (no desktop) |
| **User account** | `giorgos`; groups `wheel`, `video`, `docker`, `seat`; shell `/bin/zsh`; set a password |

The bootstrap enables `bluetooth`, `power-profiles-daemon`, `thermald`, and `tlp`
after the first boot, so you do not need to hunt for them in the archinstall menu.

If you picked `systemd-boot` or `GRUB` because your ISO did not offer Limine,
`bootstrap.sh` installs Limine anyway. Set **Limine** first in the firmware boot
order (F12 on the ThinkPad) after the first reboot.

Notes:

- Do **not** create a separate `/home` partition.
- Do **not** enable encryption; the repo targets an unencrypted ext4 root.
- Do **not** select a desktop profile; the rice is installed by `bootstrap.sh`.
- `docker` and `seat` groups may not exist yet during archinstall. Add them after
  the first boot if archinstall skips them:

  ```bash
  sudo groupadd -f docker
  sudo groupadd -f seat
  sudo usermod -aG wheel,video,docker,seat giorgos
  ```

### 3. Optional: use the profile

`archinstall-profile.json` is a convenience profile for the same selections:

```bash
# On the ISO, fetch the repo first
git clone https://github.com/youruser/FckIt.git /tmp/FckIt
archinstall --config /tmp/FckIt/archinstall-profile.json
```

The profile is pinned to archinstall **v2.6**. If your ISO ships a newer schema
and rejects it, use the interactive selections above instead.

### 4. First boot and post-install

Log in as `giorgos`, then:

```bash
sudo pacman -S --needed git
git clone https://github.com/youruser/FckIt.git ~/FckIt
cd ~/FckIt
./bootstrap.sh
sudo reboot
```

`bootstrap.sh` is safe to re-run; package installs use `--needed` and stow links
are idempotent.

---

## What the Bootstrap Does

`bootstrap.sh` is the only install script. It assumes archinstall already created
the base system.

1. **Installs prerequisites** (`base-devel`, `git`, `linux-headers`, `curl`, `sudo`, `zsh`)
2. **Installs yay** (AUR helper)
3. **Installs packages** from `packages/` (desktop, Wine, Vulkan, editors, ThinkPad, performance)
4. **Installs Bottles** (Flatpak)
5. **Installs Zed** (official script)
6. **Installs Doom Emacs** (git clone + `doom install`)
7. **Installs Limine** to the ESP and copies `config/limine/limine.conf`
8. **Stows user configs** (`hypr ghostty waybar rofi fastfetch swaync emacs zed user`)
9. **Stows system configs** (`system`, via sudo)
10. **Refreshes the font cache** and creates `~/Pictures/Screenshots`
11. **Runs setup scripts** (ThinkPad, performance, gaming, editors)
12. **Enables services** (SDDM, Docker, zram, earlyoom, fstrim, battery thresholds, preload, cpupower)
13. **Rebuilds initramfs**
14. **Updates Limine**

SDDM is enabled but not started during the install, so the script finishes cleanly
in the TTY. After rebooting, pick **Hyprland** in the SDDM session menu.

---

## Post-Install Verification

```bash
# Hyprland / desktop
hyprctl version
hyprctl monitors
hyprctl hyprpaper listactive
waybar --version
swaync --version

# Terminal + fonts
ghostty --version
fc-list | grep -i "Nothing Font"

# Nothing fetch
fastfetch

# Display manager + services
systemctl status sddm
systemctl status docker
systemctl status earlyoom
zramctl

# Bootloader
limine-install --info /dev/nvme0n1

# Vulkan / Intel GPU
vulkaninfo --summary
intel_gpu_top

# Battery thresholds (should show 75 / 80)
cat /sys/class/power_supply/BAT0/charge_start_threshold
cat /sys/class/power_supply/BAT0/charge_stop_threshold

# ThinkPad sensors
sensors
```

---

## Theme

The desktop uses a light Nothing palette:

| Token | Value | Use |
|---|---|---|
| Background | `#f7f7f5` | Ghostty / base off-white |
| Surface | `#ffffff` | Waybar, SwayNC, Rofi |
| Surface soft | `#e8e8e8` | Pills, inputs |
| Text | `#1a1a1a` | Primary text |
| Muted | `#666666` | Secondary text |
| Accent | `#ff003c` | Nothing red |
| On accent | `#ffffff` | Text/icons on red |

- **Ghostty**: `config/ghostty/config`
- **Waybar**: `config/waybar/style.css`
- **SwayNC**: `config/swaync/style.css`
- **Rofi**: `config/rofi/colors/nothing-light.rasi` (launcher + power menu)
- **Hyprlock**: `config/hypr/hyprlock.conf`; a soft white `shape` veil keeps the
  light wallpaper calm and the dark text readable.
- **Starship**: `config/user/.config/starship.toml`
- **Editors**: Zed and Doom Emacs use Catppuccin Latte.

The single Nothing wallpaper is now a light abstract composition
(`nothing-light-abstract-2560x1440.jpg`); no second wallpaper is added.

---

## Shell

`config/user/.zshrc` is stowed to `~/.zshrc`. It is Arch-first but keeps a guarded
macOS fallback:

- **Plugins**: `zsh-autosuggestions` and `zsh-syntax-highlighting` from
  `/usr/share/zsh/plugins/...`, with Homebrew paths as a fallback.
- **Prompt**: Starship (Nothing light palette).
- **Tools**: `lsd` (`ls`, `ll`, `la`, `lt`), `bat` (`cat`), `tldr` (`man`), `tokei`
  (`loc`, `wc`), `zoxide`, `fzf`, `direnv`, `lazygit`, `yazi`, `gh`.
- **Editors**: `e` = Zed, `em` = Emacs client, `vim` = Neovim, `emacs` = terminal
  Emacs; `ds` / `du` / `dc` are Doom sync / upgrade / config.
- **Git**: `gs`, `gf`, `gm`, `gpu`, `gpl`, `gbl`, `gbc`, `lg`, `gdiff`, `gd` (`gh dash`).
- **Video**: `downloadVideo`, `downloadSong`, `downloadPlaylist`, `mp4_to_mp3`,
  `mov_to_mp4`, `webm_to_mp4`, `vcompress` (uses `yt-dlp` and `ffmpeg`).
- **macOS-only aliases** (Homebrew, `defaults`, `duti`) are guarded by `$OSTYPE`
  and do nothing on Arch.

Package lists already include `lsd`, `bat`, `zoxide`, `fzf`, `direnv`, `tealdeer`,
`tokei`, the zsh plugins, `yt-dlp`, `ffmpeg`, `opencode`, `android-tools`,
`git-delta`, `wmctrl`, `unrar`, `unzip`, `7zip`, `net-tools`, `which`, and
`pacman-contrib`. `hunk` and `posting` are AUR packages installed best-effort;
`gh-dash` is installed as a `gh` extension.

---

## Key Bindings

| Key | Action |
|-----|--------|
| `Super + Return` | Ghostty terminal |
| `Super + Shift + Return` | Ghostty dropdown (50% height, pinned) |
| `Super + E` | Yazi file manager in Ghostty |
| `Super + I` | Firefox |
| `Super + C` | Edit `hyprland.lua` in nano |
| `Super + Space` | Rofi launcher (Nothing style) |
| `Super + Delete` | Power menu |
| `Super + Escape` | Lock with Hyprlock |
| `Ctrl + Shift + 1` | Fastfetch with the Nothing logo |
| `Print` | Screenshot region → clipboard |
| `Shift + Print` | Screenshot region → `~/Pictures/Screenshots` |
| `Super + Backspace` | Close window |
| `Super + V` | Toggle floating |
| `Super + P` | Pseudo-tile (dwindle) |
| `Super + J` | Toggle split (dwindle) |
| `Super + F` | Fullscreen |
| `Super + S` | Toggle special workspace |
| `Super + Shift + S` | Move window to special workspace |
| `Super + Arrows` | Move focus |
| `Super + 1..0` | Switch workspace |
| `Super + Shift + 1..0` | Move window to workspace |
| `Super + Scroll` | Cycle workspaces |
| `Super + Drag` | Move / resize window |
| `Super + G` | Gaming mode ON |
| `Super + Shift + G` | Gaming mode OFF |
| `Super + Shift + R` | Reload Hyprland |
| Media keys | Volume, brightness, media playback |

The full config lives in `~/.config/hypr/` after stowing. Hyprland 0.57+ reads
`hyprland.lua`; the other modules (`env.lua`, `keybinds.lua`, `windowrules.lua`)
are loaded with `require()`.

---

## Maintenance

```bash
# Full system update
yay -Syu

# Update dotfiles
cd ~/FckIt && git pull
stow --no-folding -d stow -t ~ hypr ghostty waybar rofi fastfetch swaync emacs zed user
sudo stow --no-folding -d stow -t / system
fc-cache -f

# Compare with the upstream Nothing rice
# https://github.com/Adhil-ka/nothing-rice

# After a kernel update
sudo mkinitcpio -P
sudo limine-install /dev/nvme0n1

# Cleanup
yay -Sc
paccache -r
journalctl --vacuum-time=2weeks
```

---

## Troubleshooting

### Hyprland won't start

```bash
# From a TTY, start Hyprland with logs
Hyprland

# Check the config and version
hyprctl version
hyprctl configerrors
hyprctl reload
```

Logs are in `$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.log`.
The config is `~/.config/hypr/hyprland.lua`; Lua errors are also shown in the
on-screen error overlay.

### Waybar is missing or broken

```bash
pkill waybar
waybar &
```

Validate the JSON config with `python3 -m json.tool ~/.config/waybar/config`.
The style is in `~/.config/waybar/style.css`.

### Ghostty issues

```bash
ghostty +show-config
ghostty +list-fonts | grep -i nothing
```

Ghostty's transparency and blur need a compositor that supports them; Hyprland does.
If the Nothing font is missing, run `fc-cache -f` and reopen Ghostty.

### Rofi launcher or power menu

```bash
~/.config/rofi/launchers/type-1/launcher.sh
~/.config/rofi/powermenu.sh
```

The launcher uses `~/.config/rofi/launchers/type-1/style-5.rasi` and the shared
`colors.rasi` / `fonts.rasi` files.

### Wallpaper not showing

```bash
hyprctl hyprpaper listactive
hyprctl hyprpaper wallpaper ', ~/Pictures/Wallpapers/nothing/nothing-light-abstract-2560x1440.jpg, cover'
```

Make sure `hyprpaper` is running (`pgrep hyprpaper`). It is started by the
`hyprland.start` event in `~/.config/hypr/hyprland.lua`.

### SDDM

```bash
systemctl status sddm
journalctl -u sddm -b
```

If Hyprland does not appear in the session menu, check that
`/usr/share/wayland-sessions/hyprland.desktop` exists (installed by the `hyprland` package).

### Limine not booting

```bash
# From live USB
mount /dev/nvme0n1p2 /mnt
mount /dev/nvme0n1p1 /mnt/boot
arch-chroot /mnt
limine-install /dev/nvme0n1
```

### Battery thresholds not working

```bash
lsmod | grep thinkpad
echo 75 | sudo tee /sys/class/power_supply/BAT0/charge_start_threshold
echo 80 | sudo tee /sys/class/power_supply/BAT0/charge_stop_threshold
```

### Vulkan not working

```bash
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.x86_64.json vulkaninfo
cat /sys/module/i915/parameters/enable_guc
cat /sys/module/i915/parameters/enable_psr
```

### Audio issues

```bash
systemctl --user restart pipewire wireplumber
```

---

## Structure

```
FckIt/
├── archinstall-profile.json       # optional archinstall profile (v2.6)
├── bootstrap.sh                   # post-archinstall setup (run this)
├── packages/                      # Package lists
│   ├── desktop.txt
│   ├── editors.txt
│   ├── performance.txt
│   ├── thinkpad.txt
│   ├── vulkan-intel.txt
│   └── wine-bottles.txt
├── config/                        # Real dotfiles
│   ├── fastfetch/                 # Nothing ASCII + fastfetch config
│   ├── ghostty/                   # Ghostty theme
│   ├── hypr/                      # Hyprland (Lua), Hyprlock, Hyprpaper, Hypridle
│   ├── limine/limine.conf         # Limine config
│   ├── rofi/                      # Launcher, power menu, shared theme
│   ├── swaync/                    # Notification daemon
│   ├── emacs/                     # Doom Emacs config
│   ├── zed/settings.json          # Zed settings
│   ├── system/                    # /etc configs
│   └── user/                      # ~ configs, Starship, font, wallpaper
├── scripts/                       # Setup scripts
├── stow/                          # Symlink farm mirroring config/
└── docs/README.md
```

`config/` holds the real files. `stow/` mirrors them as symlinks so GNU Stow can install
everything into `$HOME` (and `/` for `system`).

---

## Credits

- Nothing rice: [Adhil-ka/nothing-rice](https://github.com/Adhil-ka/nothing-rice)
- Nothing Font: included in the rice, with its license in `config/user/.local/share/fonts/NothingFont/`

---

## License

MIT — Do whatever the fuck you want.
