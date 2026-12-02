-- Environment variables for Hyprland / Wayland / Intel GPU
-- ThinkPad T480s — Intel UHD 620 (Gen9)

-- Intel VA-API
hl.env("LIBVA_DRIVER_NAME", "iHD")

-- Vulkan pipeline cache
hl.env("ANV_ENABLE_PIPELINE_CACHE", "1")

-- Wayland / Qt
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

-- Cursor
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Firefox / WebRender
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("MOZ_WEBRENDER", "1")
hl.env("MOZ_ACCELERATED", "1")

-- Electron apps
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Java
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")
