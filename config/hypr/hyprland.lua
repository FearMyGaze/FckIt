-- Hyprland — Nothing light rice
-- Based on https://github.com/Adhil-ka/nothing-rice
-- Adapted for the ThinkPad T480s and Ghostty.
--
-- Hyprland 0.57+ uses Lua for its configuration.
-- The old hyprlang .conf files are no longer loaded.

----------------
---- MONITORS ----
----------------

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("mkdir -p ~/Pictures/Screenshots")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

require("env")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        border_size = 2,
        gaps_in = 10,
        gaps_out = 10,
        col = {
            active_border = "rgb(ff003c)",
            inactive_border = "rgb(cccccc)",
        },
        resize_on_border = true,
        allow_tearing = false,
    },

    decoration = {
        rounding = 16,
        active_opacity = 1.0,
        inactive_opacity = 1.0,

        blur = {
            enabled = true,
            size = 10,
            passes = 3,
            ignore_opacity = true,
            brightness = 1.0,
            contrast = 0.9,
            noise = 0.01,
        },

        shadow = {
            enabled = true,
            color = "rgba(0000001f)",
            offset = { 0, 8 },
            range = 15,
            render_power = 3,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
            disable_while_typing = true,
        },
    },

    misc = {
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
    },

    debug = {
        vfr = true,
    },
})

--------------------
---- ANIMATIONS ----
--------------------

hl.curve("smoothfast", {
    type = "bezier",
    points = { { 0.7, 0.05 }, { 0.3, 1 } },
})

-- Snappy Nothing-style motion
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "smoothfast" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "smoothfast", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 4, bezier = "smoothfast" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "smoothfast" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "smoothfast" })

-------------------
---- MODULES ----
-------------------

require("keybinds")
require("windowrules")
