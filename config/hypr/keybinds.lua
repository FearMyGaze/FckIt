-- Keybindings — Nothing rice
-- Hyprland 0.57+ Lua config.

local terminal = "ghostty"
local fileManager = "ghostty -e yazi"
local menu = "~/.config/rofi/launchers/type-1/launcher.sh"
local pmenu = "~/.config/rofi/powermenu.sh"

-- Core apps
hl.bind("SUPER + Return", hl.dsp.exec_cmd(terminal))
hl.bind("SUPER + SHIFT + Return", hl.dsp.exec_cmd("ghostty --class=dropdown"))
hl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager))
hl.bind("SUPER + I", hl.dsp.exec_cmd("firefox"))
hl.bind("SUPER + C", hl.dsp.exec_cmd("ghostty -e nano ~/.config/hypr/hyprland.lua"))

-- Launcher / power / lock
hl.bind("SUPER + space", hl.dsp.exec_cmd(menu))
hl.bind("SUPER + Delete", hl.dsp.exec_cmd(pmenu))
hl.bind("SUPER + Escape", hl.dsp.exec_cmd("hyprlock"))

-- Nothing fetch
hl.bind("CTRL + SHIFT + 1", hl.dsp.exec_cmd("ghostty -e bash -c 'fastfetch; exec zsh'"))

-- Screenshots
hl.bind("Print", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +%Y%m%d_%H%M%S).png"))

-- Window management
hl.bind("SUPER + BackSpace", hl.dsp.window.close())
hl.bind("SUPER + V", hl.dsp.window.float())
hl.bind("SUPER + P", hl.dsp.window.pseudo())
hl.bind("SUPER + J", hl.dsp.layout("togglesplit"))
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Focus
hl.bind("SUPER + Left", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + Right", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + Up", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + Down", hl.dsp.focus({ direction = "down" }))

-- Workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = tostring(i) }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = tostring(i) }))
end

-- Scroll workspaces
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move / resize windows
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { repeating = true, locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { repeating = true, locked = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Gaming mode
local function set_gaming(enabled)
    hl.config({
        ["animations.enabled"] = enabled,
        ["decoration.blur.enabled"] = enabled,
        ["general.allow_tearing"] = not enabled,
    })

    hl.notification.create({
        text = "Gaming Mode " .. (enabled and "ON" or "OFF"),
        timeout = 3000,
        icon = enabled and "ok" or "info",
    })
end

hl.bind("SUPER + G", function() set_gaming(true) end)
hl.bind("SUPER + SHIFT + G", function() set_gaming(false) end)

-- Reload
hl.bind("SUPER + SHIFT + R", hl.dsp.reload_config())
