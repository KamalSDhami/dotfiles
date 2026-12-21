-- See https://wiki.hypr.land/configuring/core/environment-variables/
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Qt theming: hyprqt6engine (Qt6, KColorScheme aware, config: ~/.config/hypr/hyprqt6engine.conf)
-- then qt5ct (Qt5 apps). Qt picks the first platform theme it can load.
hl.env("QT_QPA_PLATFORMTHEME", "hyprqt6engine:qt5ct")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XCURSOR_THEME", "MacTahoe-cursors")
hl.env("HYPRCURSOR_THEME", "MacTahoe-cursors")
