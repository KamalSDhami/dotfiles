-- Start hook runs once per login. It does NOT re-run on `hyprctl reload`.
-- Errors inside it do NOT show in `hyprctl configerrors`. Relogin to test.
--
-- Not started here (uwsm + systemd already handle them):
--   hyprpolkitagent  systemd user unit, enabled: systemctl --user enable hyprpolkitagent
--   vicinae          systemd user unit, enabled: systemctl --user enable vicinae
--   nm-applet        XDG autostart, run by uwsm from /etc/xdg/autostart
--   dunst            D-Bus activated

local v = require("conf.vars")

hl.on("hyprland.start", function()
    -- wallpaper daemon, then restore last wallpaper and colors
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd(v.bin .. "/wallpaper restore")

    -- bar
    hl.exec_cmd("quickshell")
end)
