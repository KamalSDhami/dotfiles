-- Shape lives here. Colors come from generated/colors.lua (loaded after this file).
-- The border colors below are the fallback used when no generated file exists.

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 3,   -- per side: 6 px between windows, the same as to the screen edge
        gaps_out = 6,

        border_size = 1,

        col = {
            active_border   = "rgba(ffffff2e)",
            inactive_border = "rgba(ffffff14)",
        },

        -- Drag window edges, corners and the gaps between tiled windows to resize.
        -- 6px = the gap between two tiled windows, so the handle never reaches into window content.
        resize_on_border        = true,
        extend_border_grab_area = 6,
        hover_icon_on_border    = true,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 12,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_inactive     = true,
        dim_strength     = 0.05,

        shadow = {
            enabled      = true,
            range          = 40,
            render_power   = 3,
            offset         = "0 6",
            color          = "rgba(00000066)",
            color_inactive = "rgba(00000033)",
        },

        blur = {
            enabled           = true,
            size              = 10,
            passes            = 3,
            noise             = 0.012,
            contrast          = 1.0,
            brightness        = 0.90,
            vibrancy          = 0.30,
            vibrancy_darkness = 0.20,
        },
    },

    animations = {
        enabled = true,
    },
})

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})
