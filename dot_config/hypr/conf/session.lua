-- Lock and sleep safety.
hl.config({
    misc = {
        -- a new hyprlock may take over if the running one died, instead of a dead lock screen
        allow_session_lock_restore = true,
        -- a key or the mouse wakes a screen that hypridle turned off
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
    },
})
