-- Window rules — Nothing rice

-- Don't let apps force-maximize themselves
hl.window_rule({
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix dragging issues with XWayland
hl.window_rule({
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

-- Ghostty dropdown (Super+Shift+Return)
hl.window_rule({
    match = { class = "^dropdown$" },
    float = true,
    move = { 0, 0 },
    size = { "monitor_w", "monitor_h * 0.5" },
    pin = true,
    no_initial_focus = true,
})

-- Common settings / utility windows
hl.window_rule({ match = { class = "^(pavucontrol)$" }, float = true })
hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true })
hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ match = { class = "^(nwg-displays)$" }, float = true })
