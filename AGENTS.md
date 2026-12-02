# AGENTS.md

Guidance for AI coding agents working on **F#ckIt!**.

Last reviewed: **2026-12-02**

Read this before changing desktop configs, packages, bootstrap scripts, or docs.
When this file and the code disagree, **the code and `git status` are the source of truth**;
update this file if you change project conventions.

---

## 1. What this project is

F#ckIt! is a personal, minimal Arch Linux installer and dotfiles repository for a
**ThinkPad T480s** (8th-gen Intel, Intel UHD 620). It is not a general-purpose distro
or a reusable desktop framework.

The desktop is a **Nothing-OS-inspired rice** adapted from
[Adhil-ka/nothing-rice](https://github.com/Adhil-ka/nothing-rice):

- **Hyprland** with a Lua configuration
- **Waybar** status bar
- **Rofi** launcher and power menu
- **Ghostty** terminal
- **SwayNC** notifications
- **Hyprlock**, **Hyprpaper**, **Hypridle**
- **Fastfetch** with the Nothing ASCII logo
- **Starship** prompt
- **Nothing Font** and one Nothing wallpaper
- **SDDM** display manager
- **Limine** bootloader

It also carries hardware and performance tuning for the T480s: Intel GPU options,
TLP, thermald, zram, earlyoom, fstrim, battery thresholds, TrackPoint settings,
ThinkFan, Docker, Wine/Bottles, Vulkan, and Doom Emacs + Zed.

**License:** MIT. See `LICENSE`.

---

## 2. Non-negotiable design decisions

These are deliberate choices from the current migration. Do not undo them casually.

1. **Lean over complete.** Remove unused customization instead of carrying it forward.
2. **Ghostty, not Kitty.** Kitty was removed with the old rice.
3. **Hyprland Lua config, not hyprlang `.conf`.** Hyprland 0.57.2 is Lua-config-only.
4. **One wallpaper.** Keep
   `nothing-light-abstract-2560x1440.jpg`; do not add a wallpaper collection.
5. **One Rofi launcher style.** Keep `launchers/type-1/style-5` plus the custom power menu.
   Do not restore the old 15-style Rofi theme collection.
6. **No Minflair, Quickshell, Eww, Conky, Fish, Neofetch, or old Kitty config.**
7. **Use real files under `config/` and relative symlinks under `stow/`.**
8. **Use `stow --no-folding`.** The repo intentionally keeps file-level symlinks.
9. **Keep the T480s target.** Do not generalize paths, device names, or hardware tuning
   to other machines unless the user explicitly asks.
10. **Do not commit unless the user asks.** Leave changes in the working tree.
11. **Do not add secrets, personal tokens, or generated transcripts to the repo.**

If a change adds a second terminal, a second bar, a theme switcher, a plugin system,
or a large unused asset collection, it is probably against the project direction.

---

## 3. Target environment and assumptions

| Item | Value |
|---|---|
| OS | Arch Linux |
| Machine | Lenovo ThinkPad T480s |
| GPU | Intel UHD 620 (Gen9) |
| Boot | UEFI, Secure Boot disabled |
| Disk | `/dev/nvme0n1` |
| ESP | 512 MiB FAT32, mounted at `/boot` |
| Root | ext4, remaining space, no encryption |
| Bootloader | Limine |
| Hostname | `t480s` |
| User | `giorgos` |
| Groups | `wheel`, `video`, `docker`, `seat` |
| Shell | zsh |
| Timezone | `Europe/Athens` |
| Locale | `en_US.UTF-8`, keyboard `us` |
| Display manager | SDDM |
| Session | Hyprland (Wayland) |

The repository is often edited on **macOS** at
`/Users/giorgos/Documents/Github/FckIt`, but it **targets Arch Linux**. Do not try to
run `pacman`, `yay`, `systemctl`, `hyprctl`, or Arch-only install steps on the macOS
host. Use static validation there and reserve runtime checks for the Arch machine.

The expected install location on the target is `~/FckIt`. Several scripts and
symlinks assume the repo lives there. Moving the repo after stowing system configs
will break `/etc` symlinks.

---

## 4. Repository layout

```text
FckIt/
├── AGENTS.md                       # this file
├── README.md                       # short human-facing overview
├── LICENSE
├── archinstall-profile.json        # optional archinstall v2.6 profile
├── bootstrap.sh                    # post-archinstall setup (the only install script)
├── packages/                       # package lists consumed by bootstrap.sh
│   ├── desktop.txt
│   ├── editors.txt
│   ├── performance.txt
│   ├── thinkpad.txt
│   ├── vulkan-intel.txt
│   └── wine-bottles.txt
├── config/                         # real dotfiles and system files
│   ├── emacs/                      # Doom Emacs init/config/packages
│   ├── fastfetch/                  # config.jsonc + nothing.txt
│   ├── ghostty/                    # Ghostty config
│   ├── hypr/                       # Hyprland Lua + Hyprlock/Hyprpaper/Hypridle
│   ├── limine/limine.conf          # Limine config copied to the ESP
│   ├── rofi/                       # launcher, power menu, shared colors/fonts
│   ├── swaync/                     # notification daemon config + CSS
│   ├── system/                     # files destined for /etc
│   ├── user/                       # zsh, git, Starship, font, wallpaper
│   └── zed/settings.json           # Zed settings
├── scripts/                        # hardware, bootloader, editor, gaming setup
├── stow/                           # symlink farm mirroring config/
└── docs/README.md                  # full install/keybind/troubleshooting docs
```

### Key files

| Path | Purpose |
|---|---|
| `config/hypr/hyprland.lua` | Main Hyprland config: monitor, autostart, look, animations, module loading |
| `config/hypr/env.lua` | Wayland, Qt, Intel, Firefox, Electron, Java environment variables |
| `config/hypr/keybinds.lua` | Keybinds, mouse binds, media keys, gaming mode |
| `config/hypr/windowrules.lua` | Window rules, including the Ghostty dropdown |
| `config/hypr/hyprpaper.conf` | Hyprpaper 0.8.5 wallpaper syntax |
| `config/hypr/hyprlock.conf` | Hyprlock background, clock, password, media |
| `config/hypr/hypridle.conf` | Dim/lock/DPMS/suspend listeners |
| `config/waybar/config` | Waybar modules and workspace IPC |
| `config/waybar/style.css` | Nothing-style bar CSS |
| `config/rofi/config.rasi` | Rofi launcher defaults and `ghostty` terminal |
| `config/rofi/powermenu.sh` | Custom lock/suspend/logout/reboot/shutdown menu |
| `config/ghostty/config` | Ghostty Nothing palette and window behavior |
| `config/swaync/config.json` | SwayNC behavior |
| `config/swaync/style.css` | SwayNC Nothing styling |
| `config/fastfetch/config.jsonc` | Fastfetch layout |
| `config/fastfetch/nothing.txt` | Nothing ASCII logo |
| `config/user/.zshrc` | zsh aliases, completion, prompt, optional tool hooks |
| `config/user/.config/starship.toml` | Starship prompt |
| `config/user/.gitconfig` | Git config and aliases |
| `config/limine/limine.conf` | Limine entries and kernel cmdline |
| `scripts/install-limine.sh` | Installs Limine and replaces `ROOT_PARTUUID` |
| `bootstrap.sh` | Post-archinstall setup: packages, stow, hardware tuning, services |

---

## 5. The Stow model (read this before adding configs)

`config/` contains the **real files**. `stow/` contains only **relative symlinks**
pointing back to `config/`. GNU Stow is then pointed at `stow/` and a target directory.

Example:

```text
config/hypr/hyprland.lua                         # real file
stow/hypr/.config/hypr/hyprland.lua
    -> ../../../../config/hypr/hyprland.lua       # relative symlink
```

After stowing:

```text
~/.config/hypr/hyprland.lua -> ~/FckIt/config/hypr/hyprland.lua
```

### Install / refresh commands

```bash
# User configs
stow --no-folding -d stow -t ~ hypr ghostty waybar rofi fastfetch swaync emacs zed user

# System configs (requires sudo)
sudo stow --no-folding -d stow -t / system
```

The bootstrap script uses exactly these package lists:

```text
hypr ghostty waybar rofi fastfetch swaync emacs zed user
```

### Rules

- **Never edit a file under `stow/` directly.** It is a symlink; edit the real file in
  `config/`.
- **Always use relative symlinks** inside `stow/`. Do not use absolute paths.
- **Always use `stow --no-folding`** so directories are not collapsed into a single
  symlink. The repo intentionally keeps per-file links.
- **Do not add `stow/<pkg>` to the repo without adding it to `bootstrap.sh`**
  and the structure docs.
- **System configs are symlinked into `/etc`.** They point back into the repo. Do not
  move or rename the repo after stowing system files without re-stowing/cleaning up.
- **Back up existing files before stowing.** Stow refuses to overwrite existing
  non-symlink files. On an existing install, remove stale old-rice symlinks first
  (for example `~/.config/hypr/*.conf`, `~/.config/quickshell`, `~/.config/kitty`).

### Adding a new user config file

1. Create the real file under `config/<app>/...`.
2. Create the matching directory under `stow/<pkg>/.config/<app>/...`.
3. Create a relative symlink from the `stow/` path to the `config/` path.
4. Add `<pkg>` to the stow list in `bootstrap.sh` if it is a new package.
5. Add it to the `docs/README.md` structure section.
6. Run a stow simulation and, if possible, a real stow test in a temporary `$HOME`.

### Adding a new system config file

1. Create the real file under `config/system/...`.
2. Mirror it under `stow/system/etc/...` with a relative symlink.
3. Test with `stow --simulate --no-folding -d stow -t / system`.
4. Remember that `sudo stow` will create root-owned symlinks pointing into the user's
   repository.

---

## 6. Bootstrap and install flow

There is one entry point: `bootstrap.sh`. It runs **after `archinstall`** has
created the base system and the machine has rebooted.

### `bootstrap.sh`

1. `base-devel`, `git`, `linux-headers`, `curl`, `sudo`, and `zsh` (prerequisites)
2. `yay` (AUR helper)
3. Desktop, Wine, Vulkan, editor, ThinkPad, and performance package lists
4. Bottles via Flatpak (adds Flathub remote first)
5. Zed via the official install script
6. Doom Emacs via git clone + `doom install`
7. Limine via `scripts/install-limine.sh`
8. User configs via stow
9. System configs via `sudo stow`
10. Font cache refresh and screenshot directory creation
11. ThinkPad, performance, gaming, and editor setup scripts
12. Services: SDDM, Docker, zram, earlyoom, fstrim, battery thresholds, preload,
    cpupower
13. Initramfs rebuild and Limine update

### Important install ordering details

- **Doom Emacs is installed before stowing.** The script clones Doom to
  `~/.config/emacs`, runs `doom install`, then moves a generated `~/.config/doom`
  aside to `~/.config/doom.bak.<timestamp>` before the repo's Doom config is stowed.
- **SDDM is enabled but not started during bootstrap.** This keeps the install script
  from starting a graphical session while it is still running in a TTY. After reboot,
  choose **Hyprland** in the SDDM session menu.
- **Limine is installed before the final reboot.** `scripts/install-limine.sh` copies
  `config/limine/limine.conf` to the ESP and replaces `ROOT_PARTUUID`.
- **Base packages come from archinstall.** `bootstrap.sh` installs `base-devel`,
  `git`, and `linux-headers` explicitly; everything else comes from archinstall or
  the `packages/` lists.
- **Existing installs can conflict with stow.** Back up or remove old configs first.
  Stow will not overwrite regular files.

### archinstall profile

`archinstall-profile.json` is an optional archinstall **v2.6** profile:

- Disk: `/dev/nvme0n1`
- 512 MiB ESP at `/boot`, FAT32, `esp` flag
- Remaining space at `/`, ext4
- **Bootloader: `limine`**
- Hostname: `t480s`
- User: `giorgos`, groups `wheel`, `video`, `docker`, `seat`, shell `/bin/zsh`
- No swap, `graphical: false`
- Services: NetworkManager, bluetooth, power-profiles-daemon, thermald, TLP
- Base packages: `base`, `linux`, `linux-firmware`, `intel-ucode`, NetworkManager,
  sudo, git, base-devel, vim, man pages, zsh, PipeWire, BlueZ, power/thermal tools,
  portals, polkit-gnome, gnome-keyring, libsecret

The profile is a shortcut; the interactive selection table in `docs/README.md` is the
primary path. If your archinstall version rejects the v2.6 schema, use the interactive
table instead. The profile now selects **Limine**, so a fresh install boots without a
manual chroot step.

### Package-list helper

`bootstrap.sh` defines:

```bash
install_list() {
    local file="$1"
    [[ -f "$file" ]] || error "Package list not found: $file"
    log "Installing packages from $file..."
    (grep -vE '^[[:space:]]*(#|$)' "$file" || true) |
        xargs -r yay -S --needed --noconfirm
}
```

Package lists may contain comments and blank lines. Keep one package per line.
`yay` handles both official-repo and AUR packages.

---

## 7. Package management

| File | Contents / purpose |
|---|---|
| `packages/desktop.txt` | Nothing desktop: Hyprland, Waybar, Rofi, Ghostty, SwayNC, SDDM, fonts, screenshot tools, Stow, Firefox, Flatpak, Docker |
| `packages/editors.txt` | Emacs, Neovim, git, ripgrep, fd, Starship |
| `packages/performance.txt` | btop, powertop, iotop, nvtop, Intel/Vulkan tools, preload, earlyoom, zram, cpupower |
| `packages/thinkpad.txt` | `tpacpi-bat`, `acpi_call`, `thinkfan`, `nct6775-dkms`, lm_sensors, bolt |
| `packages/vulkan-intel.txt` | Intel Vulkan/VA-API, Mesa, DXVK, VKD3D |
| `packages/wine-bottles.txt` | Wine and 32-bit runtime libraries; Bottles is Flatpak |

### Adding a package

1. Prefer the official Arch repositories.
2. Put it in the most specific list, not automatically in `desktop.txt`.
3. If it is needed by an installed config, make sure the corresponding config file is
   also updated (for example `adwaita-icon-theme` for Rofi's Adwaita icons).
4. Re-check the package name against Arch (or AUR) before committing.
5. Do not add a package for an unused feature.

### Known optional/missing tools

- `hunk` and `posting` are AUR packages installed best-effort by `bootstrap.sh`;
  their aliases are guarded by `command -v`.
- `gh-dash` is a `gh` extension installed best-effort; the `gd` alias needs it.
- Everything else the zsh config references (`lsd`, `bat`, `zoxide`, `fzf`, `direnv`,
  `tldr`, `tokei`, `git-delta`, `wmctrl`, `unrar`, `unzip`, `7zip`, `net-tools`,
  `which`, `pacman-contrib`, `yt-dlp`, `ffmpeg`, `opencode`, `android-tools`) is in
  `packages/desktop.txt`.

If you use those features, add the packages or remove the references. Do not add
them just to make the config look complete.

---

## 8. Desktop stack details

### 8.1 Hyprland: Lua-only configuration

Hyprland 0.57.2 uses Lua configuration. The old `hyprland.conf`, `env.conf`,
`keybinds.conf`, and `windowrules.conf` files were removed. Do not add them back.

`config/hypr/hyprland.lua` is the entry point:

```lua
hl.monitor({ ... })
hl.on("hyprland.start", function() ... end)
require("env")
hl.config({ ... })
hl.curve(...)
hl.animation(...)
require("keybinds")
require("windowrules")
```

Load order matters:

1. monitor setup
2. autostart
3. environment variables
4. look/feel
5. animations
6. keybinds
7. window rules

`require("env")`, `require("keybinds")`, and `require("windowrules")` resolve relative
to `~/.config/hypr/` after stowing. If you add a Lua module, add its stow symlink and a
`require()` call.

#### Hyprland Lua gotchas

- Use `hl.on("hyprland.start", function() ... end)` instead of `exec-once`.
- Use `hl.exec_cmd("...")` for shell commands.
- Use `hl.env("NAME", "value")` for environment variables.
- Use `hl.bind("SUPER + Return", hl.dsp.exec_cmd("ghostty"))`.
- Use `hl.dsp.window.close()`, `hl.dsp.window.float()`, `hl.dsp.window.pseudo()`,
  `hl.dsp.window.fullscreen()`, `hl.dsp.window.drag()`, `hl.dsp.window.resize()`.
- Use `hl.dsp.layout("togglesplit")`.
- Use `hl.dsp.focus({ direction = "left" })` and
  `hl.dsp.focus({ workspace = "1" })`.
- Use `hl.dsp.window.move({ workspace = "2" })` and
  `hl.dsp.window.move({ workspace = "special:magic" })`.
- Use `hl.dsp.workspace.toggle_special("magic")`.
- Use `hl.dsp.reload_config()`.
- Use `hl.dsp.exit()` for logout.
- Use `hl.dsp.dpms({ action = "enable" })` / `"disable"` for display power.
- Use `hl.notification.create({ text = "...", timeout = 3000, icon = "ok" })` for
  in-session notifications.
- Use `hl.window_rule({ match = { ... }, ... })` for window rules.
- Config keys normalize `:` to `.` and `-` to `_`. For example, `debug.vfr` is valid;
  `misc.vfr` is not.
- `hl.config` accepts nested tables or dotted keys. Gaming mode uses dotted keys such
  as `"animations.enabled"` and `"decoration.blur.enabled"`.
- Keybind modifiers are uppercase strings: `SUPER`, `SHIFT`, `CTRL`, `ALT`.
- Mouse buttons use `mouse:272` / `mouse:273`; scroll uses `mouse_down` / `mouse_up`.
- For mouse drag/resize binds, pass `{ mouse = true }`.
- For repeating/locked media keys, pass `{ repeating = true, locked = true }`.
- Hyprland config errors are surfaced in the on-screen overlay and by
  `hyprctl configerrors`.

#### Runtime commands

```bash
# From a TTY if Hyprland fails to start
Hyprland

# Check config and version
hyprctl version
hyprctl configerrors
hyprctl reload

# Logs
$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.log
```

#### Hyprland shell dispatch shorthand

Waybar, Hypridle, and the Rofi power menu call Hyprland through:

```bash
hyprctl dispatch 'hl.dsp.focus({ workspace = "1" })'
hyprctl dispatch 'hl.dsp.dpms({ action = "disable" })'
hyprctl dispatch 'hl.dsp.exit()'
```

This is valid shorthand for `hyprctl eval 'hl.dispatch(...)'`. Do not switch these
back to old hyprlang dispatchers such as `hyprctl dispatch workspace 1` unless the
Lua API changes and you have verified it.

### 8.2 Waybar

- Config: `config/waybar/config` (JSON; no comments allowed).
- Style: `config/waybar/style.css`.
- Started by the `hyprland.start` event, not by a separate systemd service.
- Uses `hyprland/workspaces` and calls Hyprland via Lua dispatch:

```json
"on-click": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"{}\" })'"
```

- Modules: workspaces, clock, pulseaudio, bluetooth, network, battery, launcher,
  power.
- The launcher opens `~/.config/rofi/launchers/type-1/launcher.sh`.
- The power button opens `~/.config/rofi/powermenu.sh`.
- Validate with:

```bash
python3 -m json.tool ~/.config/waybar/config
pkill waybar; waybar &
```

Keep the single quotes around the Lua dispatch string; the nested `{}` is Waybar's
workspace placeholder.

### 8.3 Rofi

- Launcher: `config/rofi/launchers/type-1/launcher.sh`
  - Uses `style-5.rasi`.
  - `-show drun`.
  - Imports `shared/colors.rasi` and `shared/fonts.rasi`.
  - `shared/colors.rasi` imports `~/.config/rofi/colors/nothing-light.rasi`.
- Power menu: `config/rofi/powermenu.sh`
  - Lock, suspend, logout, reboot, shutdown.
  - Confirmation for logout/reboot/shutdown.
  - Logout uses `hyprctl dispatch 'hl.dsp.exit()'`.
- Main config: `config/rofi/config.rasi`
  - `icon-theme: "Adwaita"`; requires `adwaita-icon-theme`.
  - `terminal: "ghostty"`.
  - `show-icons: true`.
- Fonts: `JetBrainsMono Nerd Font` in the launcher shared font file; `Nothing Font`
  in the power menu.
- Do **not** restore the old large `rofi` theme collection. Only the used launcher
  style, its shared files, the color file, and the power menu belong in the repo.

### 8.4 Ghostty

- Config: `config/ghostty/config`.
- Replaces Kitty. Do not reintroduce Kitty configs or references.
- Nothing light palette: off-white background, dark foreground, `#ff003c` accent.
- Transparency/blur: `background-opacity = 0.92`, `background-blur = true`.
- Font fallback order: `Nothing Font`, `JetBrainsMono Nerd Font`, `JetBrains Mono`.
- Borderless window, 12px padding, quiet bell, no close confirmation.
- `Super + Return` opens Ghostty.
- `Super + E` opens `ghostty -e yazi`.
- `Super + Shift + Return` opens a dropdown Ghostty with `--class=dropdown`.
- `Ctrl + Shift + 1` opens Ghostty running `fastfetch` and then zsh.
- Validate with:

```bash
ghostty +show-config
ghostty +list-fonts | grep -i nothing
```

### 8.5 SwayNC

- Config: `config/swaync/config.json` (JSON).
- Style: `config/swaync/style.css`.
- Started by the `hyprland.start` event.
- Right/top overlay control center, 380px wide, 600px tall, 6s default timeout.
- Nothing light styling with red accents; `Nothing Font` first in the font stack.
- No separate systemd user service is required; Hyprland starts it.

### 8.6 Fastfetch

- Config: `config/fastfetch/config.jsonc` (JSONC; comments are allowed).
- Logo: `config/fastfetch/nothing.txt` (the `NOTHING` ASCII art).
- Logo source is referenced as `~/.config/fastfetch/nothing.txt`.
- `Ctrl + Shift + 1` runs Fastfetch in Ghostty and drops into zsh.
- Fastfetch replaced Neofetch. Do not add Neofetch back.
- The config includes OS, host, kernel, uptime, packages, shell, DE, WM, terminal,
  CPU, GPU, memory, disk, battery, local IP, and colors.

### 8.7 Hyprlock

- Config: `config/hypr/hyprlock.conf`.
- Background and labels use the one light Nothing wallpaper, with a soft full-screen
  white `shape` veil (`rgba(255, 255, 255, 0.45)`) to keep the lock screen calm and
  legible. The background `color` fallback is `#f7f7f5`.
- **Use `~` in image paths, not `$HOME`.** Hyprlock expands `~` but not `$HOME` in
  this configuration.
- Font variable: `$font = Nothing Font`.
- Colors: `#ff003c` accent, light grey surfaces, dark text.
- Clock uses `$TIME12`; date uses `date +"%A, %d %B %Y"`.
- Password field shows the current user and failure/attempt text.
- Media label uses `playerctl metadata`.
- `Super + Escape` locks; Hypridle also invokes `hyprlock`.

### 8.8 Hyprpaper

- Config: `config/hypr/hyprpaper.conf`.
- Hyprpaper 0.8.5 uses anonymous `wallpaper { ... }` special categories, not the old
  `preload` + `wallpaper = monitor,path` form.
- Current config:

```conf
splash = false

wallpaper {
    monitor =
    path = ~/Pictures/Wallpapers/nothing/nothing-light-abstract-2560x1440.jpg
    fit_mode = cover
}
```

- Empty `monitor` means fallback for all outputs.
- `~` is expanded by Hyprpaper.
- `preload` and `reload` are obsolete for this version.
- Runtime commands:

```bash
hyprctl hyprpaper listactive
hyprctl hyprpaper wallpaper ', ~/Pictures/Wallpapers/nothing/nothing-light-abstract-2560x1440.jpg, cover'
```

The IPC form is `hyprctl hyprpaper wallpaper '<monitor>, <path>, <fit_mode>'`; leave
the monitor empty before the first comma for the fallback output.

### 8.9 Hypridle

- Config: `config/hypr/hypridle.conf`.
- Uses hyprlang syntax (this file is still a `.conf`; only Hyprland's main config is
  Lua).
- Timeouts:
  - 300s: dim to 10% with `brightnessctl -s set 10%`; restore on resume.
  - 600s: lock with `hyprlock`.
  - 900s: DPMS off; DPMS on on resume.
  - 1800s: `systemctl suspend`.
- `lock_cmd = pidof hyprlock || hyprlock`.
- `before_sleep_cmd = pidof hyprlock || hyprlock`.
- `after_sleep_cmd` uses
  `hyprctl dispatch 'hl.dsp.dpms({ action = "enable" })'`.

### 8.10 Starship and zsh

- `config/user/.config/starship.toml` is stowed to `~/.config/starship.toml`.
- Nothing light palette: off-white/light grey/red (`#ff003c`), Nerd Font symbols,
  right-side time.
- `config/user/.zshrc`:
  - Initializes Starship, zoxide, fzf, and direnv only when installed.
  - Sources `zsh-autosuggestions` and `zsh-syntax-highlighting` from Arch paths,
    with macOS Homebrew fallbacks.
  - Sets history, completion, keybindings, `auto_cd`, `extended_glob`, `correct`,
    and `interactivecomments`.
  - Uses `lsd` (`ls`, `ll`, `la`, `lt`), `bat` (`cat`), `tldr` (`man`), and `tokei`
    (`loc`, `wc`) when present, with plain fallbacks.
  - Aliases include `vim='nvim'`, `e='zed'`, `em='emacsclient -c -a emacs'`,
    `dots='cd ~/FckIt && git status'`, `hyprconf='zed ~/.config/hypr/'`,
    `emacsconf='zed ~/.config/doom/'`.
  - `du` is `doom upgrade`, `dc` is `zed ~/.config/doom`, and `gd` is `gh dash`;
    disk usage is `duh`, docker-compose is `dcompose`, and git diff is `gdiff`.
  - macOS-only aliases (Homebrew, `defaults`, `duti`) are guarded by `$OSTYPE`.
  - `extract()` supports common archives; `.rar` needs `unrar`.
  - Video helpers use `yt-dlp` and `ffmpeg`; `vcompress` picks `libx264` on Linux
    and `h264_videotoolbox` on macOS.
- Do not assume optional zsh plugins are installed.

### 8.11 Fonts and wallpaper

- Nothing Font:
  - `config/user/.local/share/fonts/NothingFont/nothing-font.ttf`
  - License and readme are alongside it.
  - Stowed to `~/.local/share/fonts/NothingFont/`.
  - Refresh with `fc-cache -f`.
- JetBrains Mono / Nerd Font fallback from `ttf-jetbrains-mono` and
  `ttf-jetbrains-mono-nerd`.
- One wallpaper:
  - `config/user/Pictures/Wallpapers/nothing/nothing-light-abstract-2560x1440.jpg`
  - Stowed to `~/Pictures/Wallpapers/nothing/`.
  - Referenced by Hyprpaper and Hyprlock.
- Do not add extra wallpapers or font families without a clear need.

### 8.12 Light theme palette

| Token | Value | Use |
|---|---|---|
| Background | `#f7f7f5` | Terminal / base off-white |
| Surface | `#ffffff` | Bars, menus, cards |
| Surface soft | `#e8e8e8` | Pills, inputs, secondary surfaces |
| Surface muted | `#d8d8d8` | Deeper secondary surfaces |
| Text | `#1a1a1a` | Primary text |
| Muted | `#666666` | Secondary text |
| Border | `rgba(0, 0, 0, 0.10)` | Hairlines |
| Accent | `#ff003c` | Nothing red |
| On accent | `#ffffff` | Text/icons on red |

Use these values consistently when changing Waybar, Rofi, SwayNC, Ghostty, Hyprlock,
or Starship. The single Nothing wallpaper is light (`nothing-light-abstract-2560x1440.jpg`);
the Hyprlock veil is a soft 45% white wash, not a second wallpaper.

### 8.13 Editor themes

- Zed: `"theme": "Catppuccin Latte"` in `config/zed/settings.json`.
- Doom Emacs: `(setq doom-theme 'catppuccin-latte)` in `config/emacs/config.el`.
- `scripts/setup-editors.sh` reports the Zed theme; it does not copy over the stowed
  Zed config.

---

## 9. Keybindings

| Key | Action |
|---|---|
| `Super + Return` | Ghostty terminal |
| `Super + Shift + Return` | Ghostty dropdown (50% height, pinned, class `dropdown`) |
| `Super + E` | Yazi in Ghostty |
| `Super + I` | Firefox |
| `Super + C` | Edit `~/.config/hypr/hyprland.lua` in nano |
| `Super + Space` | Rofi launcher |
| `Super + Delete` | Rofi power menu |
| `Super + Escape` | Hyprlock |
| `Ctrl + Shift + 1` | Fastfetch with Nothing logo |
| `Print` | Screenshot region to clipboard (`grim` + `slurp` + `wl-copy`) |
| `Shift + Print` | Screenshot region to `~/Pictures/Screenshots/<timestamp>.png` |
| `Super + Backspace` | Close window |
| `Super + V` | Toggle floating |
| `Super + P` | Pseudo-tile (dwindle) |
| `Super + J` | Toggle split (dwindle) |
| `Super + F` | Fullscreen |
| `Super + S` | Toggle special workspace `magic` |
| `Super + Shift + S` | Move window to special workspace `magic` |
| `Super + Arrows` | Move focus |
| `Super + 1..0` | Switch workspace 1..10 |
| `Super + Shift + 1..0` | Move window to workspace 1..10 |
| `Super + Scroll` | Cycle workspaces |
| `Super + Drag` | Move/resize window |
| `Super + G` | Gaming mode ON (disable animations/blur, allow tearing) |
| `Super + Shift + G` | Gaming mode OFF |
| `Super + Shift + R` | Reload Hyprland |
| Media keys | Volume, brightness, playback |

Keep this table in sync with `config/hypr/keybinds.lua` and `docs/README.md`.

---

## 10. System, hardware, and services

### Limine

- `config/limine/limine.conf` is **not stowed**. `scripts/install-limine.sh` copies it
  to the ESP and replaces `ROOT_PARTUUID` with the actual root partition UUID.
- Default disk: `/dev/nvme0n1`; ESP mounted at `/boot`.
- Entries: Arch Linux, Arch Linux fallback, UEFI Shell, Reboot.
- Kernel cmdline includes Intel i915 options, NVMe, hugepages, and some sysctl-like
  networking options. The latter are redundant with `sysctl.d`; do not add more
  sysctl keys to the kernel cmdline.
- After a kernel update:

```bash
sudo mkinitcpio -P
sudo limine-install /dev/nvme0n1
```

- `scripts/install-limine.sh` installs `limine` via `yay` if missing, finds the ESP,
  installs Limine, copies `limine.conf`, and substitutes `ROOT_PARTUUID`.

### Systemd and performance

Stowed system units live under `config/system/systemd/` and are linked into
`/etc/systemd/system/`:

- `battery-threshold.service` — sets BAT0 thresholds to 75/80.
- `earlyoom.service` — protects `emacs`, `firefox`, `zed`, `ghostty`, `hyprland`,
  `waybar`, `Xwayland`; `-m 1024 -r 30`.
- `fstrim.service` / `fstrim.timer` — weekly TRIM.
- `zram-generator.conf` — zram at half RAM, zstd, priority 100.

Other stowed `/etc` files:

- `mkinitcpio.conf` — i915/nvme/intel_agp modules, Intel GuC/HuC firmware, zstd.
- `modprobe.d/intel.conf` and `modprobe.d/nvme.conf` — i915 and NVMe options.
- `sysctl.d/99-performance.conf` — VM, network, and I/O tuning.
- `tlp.conf` — TLP battery/AC settings, battery thresholds.
- `thermald/thermal-conf.xml` — T480s thermal zones and fan/CPU trip points.
- `udev/rules.d/99-trackpoint.rules` — TrackPoint sensitivity/speed.

Services enabled by the bootstrap:

```text
sddm (enabled, not started)
docker
systemd-zram-setup@zram0.service
earlyoom.service
fstrim.timer
battery-threshold.service
preload.service
cpupower.service
```

### ThinkPad setup

`scripts/setup-thinkpad.sh`:

- Loads `thinkpad_acpi`, `nct6775`, `acpi_call`.
- Enables fan control and brightness mode.
- Sets battery thresholds to 75/80.
- Sets TrackPoint sensitivity/speed.
- Writes `/etc/thinkfan.conf` and enables `thinkfan.service`.
- Runs `sensors-detect --auto`.

### Intel GPU / Vulkan

- `config/hypr/env.lua` sets `LIBVA_DRIVER_NAME=iHD`, Intel Vulkan pipeline cache,
  Qt Wayland, Firefox Wayland/WebRender, Electron Ozone, and Java AWT settings.
- `packages/vulkan-intel.txt` installs `vulkan-intel`, `lib32-vulkan-intel`,
  `intel-media-driver`, `libva-intel-driver`, Mesa, DXVK, VKD3D.
- `config/system/modprobe.d/intel.conf` enables GuC, PSR, FBC, DC, and power wells.
- `config/system/mkinitcpio.conf` includes i915 and Intel firmware files.
- Verify with:

```bash
vulkaninfo --summary
intel_gpu_top
cat /sys/module/i915/parameters/enable_guc
```

### Power management caveat

Both **TLP** and **power-profiles-daemon** are installed and enabled. They can
conflict over CPU/power settings. Decide which one owns power management and disable
the other; do not blindly add more tuning on top of both.

---

## 11. Validation and testing

Run these before reporting a change complete. Use what is available on the host; do
not install Arch-only tools on macOS just for a syntax check.

### Shell

```bash
bash -n bootstrap.sh
bash -n config/rofi/powermenu.sh
bash -n config/rofi/launchers/type-1/launcher.sh
bash -n scripts/setup-editors.sh
zsh -n config/user/.zshrc
```

### JSON / JSONC

```bash
python3 -m json.tool config/waybar/config >/dev/null
python3 -m json.tool config/swaync/config.json >/dev/null
python3 -m json.tool config/fastfetch/config.jsonc >/dev/null
python3 -m json.tool config/zed/settings.json >/dev/null
```

`config/fastfetch/config.jsonc` is JSONC; `python3 -m json.tool` accepts it if there
are no comments. If comments are added, use a JSONC-aware parser or keep it
comment-free for validation.

### Hyprland Lua

If Lua is available:

```bash
luac -p config/hypr/hyprland.lua
luac -p config/hypr/env.lua
luac -p config/hypr/keybinds.lua
luac -p config/hypr/windowrules.lua
```

If not, `luaparse` (Node) or another Lua parser is acceptable for syntax-only checks.
On Arch, always finish with:

```bash
hyprctl configerrors
hyprctl reload
```

### Stow

Simulate before touching the real home:

```bash
stow --simulate --no-folding -d stow -t ~ hypr ghostty waybar rofi fastfetch swaync emacs zed user
sudo stow --simulate --no-folding -d stow -t / system
```

A safe real test is to use a temporary `$HOME` and target root, then inspect all
symlinks:

```bash
tmp=$(mktemp -d)
stow --no-folding -d stow -t "$tmp" hypr ghostty waybar rofi fastfetch swaync emacs zed user
find "$tmp" -type l -print
```

Check for:

- absolute symlinks (should be none)
- broken symlinks
- folded directories (should be none because of `--no-folding`)

### Git

```bash
git diff --check
git status --short
```

Do not commit unless the user asks. Do not add unrelated untracked files such as
`session-*.md` transcripts or generated backups.

---

## 12. Editing conventions

- Match the existing style: small files, simple shell helpers, concise comments.
- Prefer dedicated tools for file edits; avoid rewriting whole files for a small fix.
- Keep shell scripts `set -euo pipefail` and use the existing `log` / `warn` / `error` /
  `info` helpers.
- Keep package lists one package per line; comments start with `#`.
- Keep JSON valid; no comments in Waybar/SwayNC/Zed JSON.
- Keep Rofi `.rasi` imports relative to `~/.config/rofi/` as they are.
- Do not hardcode `/Users/giorgos/...` in configs or scripts. Use `$HOME`, `~`, or
  repo-relative paths.
- Do not add a dependency without adding it to the correct `packages/*.txt` list.
- Do not add a config file without a corresponding stow symlink and, if it is a new
  stow package, bootstrap-script entry.
- Update `docs/README.md` and `README.md` when behavior, keybindings, installation, or
  troubleshooting changes.
- Keep the Nothing light visual language: off-white/light grey surfaces with dark
  text and a `#ff003c` accent, rounded corners, Nothing Font, JetBrains Mono fallback.
- Avoid broad refactors and unrelated cleanup. This repo values a small, legible diff.
- Check `git status` before and after; leave unrelated user work untouched.

### Common task recipes

**Change a keybind**

1. Edit `config/hypr/keybinds.lua`.
2. Update the table in `docs/README.md` and this file if the public shortcut changes.
3. Syntax-check the Lua.
4. On Arch: `hyprctl reload && hyprctl configerrors`.

**Change the wallpaper**

1. Replace the single image under `config/user/Pictures/Wallpapers/nothing/` or update
   the path in both `config/hypr/hyprpaper.conf` and `config/hypr/hyprlock.conf`.
2. Keep the `stow/user` symlink in sync.
3. Update docs if the filename changes.
4. On Arch: `hyprctl hyprpaper listactive` and reload/restart Hyprpaper.

**Add a new app config**

1. Add real files under `config/<app>/`.
2. Add relative symlinks under `stow/<pkg>/.config/<app>/`.
3. Add `<pkg>` to the `bootstrap.sh` stow list if new.
4. Add the app to `packages/desktop.txt` if it is a desktop dependency.
5. Update `docs/README.md` structure.
6. Simulate stow.

**Add a package**

1. Choose the right list.
2. Add one package per line.
3. Verify the name in Arch/AUR.
4. Check whether a config or service needs updating.
5. Update docs only if the install surface changes.

**Update after a kernel change**

```bash
sudo mkinitcpio -P
sudo limine-install /dev/nvme0n1
```

**Troubleshoot Hyprland**

```bash
Hyprland
hyprctl version
hyprctl configerrors
hyprctl reload
```

Check `$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.log`.

---

## 13. Known rough edges

These are real issues or version-sensitive areas. Fix them deliberately, not by
accident.

1. **archinstall profile is version-pinned.** `archinstall-profile.json` targets
   v2.6. Newer archinstall releases may reject the schema; use the interactive
   selection table in `docs/README.md` in that case.
2. **Doom Emacs config is non-standard.** `config/emacs/init.el` sets a
   `doom-packages` variable rather than the usual `(doom! ...)` module list, and
   `config/emacs/config.el` defines `my/packages` but never calls it. Treat the Doom
   setup as suspect; run `doom sync` / `doom doctor` and fix it before relying on it.
3. **TLP and power-profiles-daemon are both enabled.** They can conflict. Pick one
   owner for power management.
4. **Shell tooling is installed from `packages/desktop.txt`.** `git-delta`,
   `wmctrl`, `unrar`, `unzip`, and `7zip` back the delta pager, Rofi window mode,
   and `extract()`. If you remove one, also remove the config branch that uses it.
5. **`bootstrap.sh` does not install the full base set.** It installs `base-devel`,
   `git`, `linux-headers`, `curl`, `sudo`, and `zsh`; `nano` and similar base tools
   are expected from archinstall. Add anything else a step needs to the right package
   list.
6. **`scripts/fix-gpg-keys.sh` uses `pacman -Sy`.** That can create a partial upgrade;
   prefer `pacman -Syu` when updating `archlinux-keyring`.
7. **System stow symlinks point into the repo.** Moving `~/FckIt` breaks `/etc`
   configs. Re-stow or clean up after moving.
8. **Hyprland/Hyprpaper/Hyprlock APIs are version-sensitive.** This file documents
   0.57.2 / 0.8.5 behavior. Re-check the upstream source or `hyprctl` if package
   versions move.
9. **Waybar dispatch quoting is fragile.** Keep the single quotes around the
   `hyprctl dispatch 'hl.dsp...'` string and the JSON-escaped inner quotes.
10. **No `.gitignore`.** Generated files and `session-*.md` transcripts can appear as
    untracked. Do not add them to commits.
11. **Existing-install stow conflicts.** Old `~/.config/hypr/*.conf`,
    `~/.config/quickshell`, or `~/.config/kitty` files may still exist. Stow will not
    overwrite them; back up/remove them first.
12. **The Limine kernel cmdline contains sysctl-style networking options.** They are
    redundant with `sysctl.d`; do not treat the cmdline as the primary place for
    sysctl tuning.
13. **`config/user/.gitconfig` contains placeholder identity values.** Do not assume
    the email/name are the user's real public identity.

---

## 14. Current migration state

At the time this file was written, the repository is in the middle of the
**Nothing rice migration**:

- The old Minflair/Quickshell/Kitty/Neofetch configuration has been removed.
- The new Nothing configs, stow symlinks, package lists, and bootstrap changes are
  present in the working tree.
- The desktop theme has been converted from dark to light: off-white surfaces, dark
  text, light grey secondary surfaces, and the `#ff003c` accent.
- The install path is a single `bootstrap.sh` after `archinstall`; the old manual-base
  script and `packages/base.txt` were removed.
- The migration is **uncommitted**. Check `git status`; do not commit unless asked.
- Untracked `session-*.md` transcripts are not part of the project. Leave them out of
  commits.
- If a future change completes or commits the migration, update this section or remove
  the stale state note.

---

## 15. Sources of truth and credits

- Human-facing install, keybindings, maintenance, troubleshooting, and structure:
  `docs/README.md`.
- Quick project overview: `README.md`.
- Upstream Nothing rice: <https://github.com/Adhil-ka/nothing-rice>.
- Nothing Font license/readme:
  `config/user/.local/share/fonts/NothingFont/license.txt` and `readme.txt`.
- License: MIT (`LICENSE`).

When in doubt, prefer the smallest change that keeps the Nothing look, the Lua
Hyprland config, the stow model, and the T480s target intact.
