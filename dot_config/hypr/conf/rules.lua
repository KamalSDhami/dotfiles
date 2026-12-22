-- See https://wiki.hypr.land/configuring/core/rules/

hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Smart gaps: a lone tiled window (or a maximized one) fills the work area under the bar:
-- no gaps, no border, square corners, no shadow. With 2+ windows the 4/8 card look comes back.
-- Special workspaces (scratchpad) are excluded so the scratchpad keeps its floating-card look.
-- Want rounded corners on a lone window? Delete `rounding = 0` below (wallpaper wedges show at the corners).
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]s[false]",   gaps_out = 0, gaps_in = 0 })
hl.window_rule({ name = "no-gaps-wtv1", match = { float = false, workspace = "w[tv1]s[false]" }, border_size = 0, rounding = 0, no_shadow = true })
hl.window_rule({ name = "no-gaps-f1",   match = { float = false, workspace = "f[1]s[false]" },   border_size = 0, rounding = 0, no_shadow = true })

-- Quickshell layers (bar, popovers, toasts, wallpaper picker): blur what is behind
-- the translucent surfaces. Quickshell animates them itself, so Hyprland's layer animation is off.
hl.layer_rule({
    name  = "quickshell-glass",
    match = { namespace = "qs-.*" },

    blur         = true,
    ignore_alpha = 0.25,
    no_anim      = true,
})
