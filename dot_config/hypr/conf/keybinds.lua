-- KEYBIND CHEAT SHEET (SUPER = Windows key)
--
-- APPS
--   SUPER + Return          terminal (kitty)
--   SUPER + E               file manager (dolphin)
--   SUPER + Space           launcher (Vicinae)
--   SUPER + V               clipboard history (Vicinae)
--   SUPER + W               wallpaper picker (thumbnail grid, quickshell)
--   SUPER + SHIFT + W       random wallpaper
--   SUPER + SHIFT + E       power menu (logout / reboot / shutdown)
--   SUPER + L               lock screen
--
-- SHELL (quickshell)
--   SUPER + N               Notification Center (history, clear all)
--   SUPER + SHIFT + N       toggle Do Not Disturb
--   SUPER + C               Control Center (wifi, bluetooth, volume, brightness, media)
--   SUPER + D               show / hide desktop widgets
--   Click the clock for the Notification Center, the status icons for the Control Center.
--   In the wallpaper picker (SUPER + W):
--     arrows move, Enter apply, Tab / SHIFT+Tab switch mood, R random, Escape close
--
-- WINDOWS
--   SUPER + Q               close window
--   SUPER + F               fullscreen, app keeps its tabs/toolbar (press again to leave)
--   SUPER + M               maximize to the work area under the bar (press again to restore)
--   SUPER + ALT + F         true fullscreen (app hides its own UI); the app's own F11 does the same
--   SUPER + SHIFT + F       toggle floating
--   SUPER + P               pseudo-tile
--   SUPER + J               toggle split direction
--   SUPER + arrows          focus left/right/up/down
--   SUPER + SHIFT + arrows  move window left/right/up/down
--   SUPER + CTRL + arrows   resize window (hold to repeat)
--   SUPER + LMB drag        move window
--   SUPER + RMB drag        resize window
--   Drag any window edge, corner or the gap between two tiled windows to resize
--   A lone window fills the area under the bar (no gaps, square corners)
--   Fullscreen hides the top bar; push the pointer to the top edge to slide it in
--
-- MISSION CONTROL (quickshell overview: desktops on top, every window of this desktop below)
--   SUPER + Tab             open / close
--   F3 key (XF86LaunchA)    open / close on keyboards that have the Mission Control key
--   3-finger swipe up/down  open / close (3-finger left/right still switches desktops)
--   Hover a desktop: see its windows below. Click it: go there. Drag desktops to reorder them.
--   + adds a desktop, x (on hover) removes one.
--   Click a window: focus it. Drag it onto a desktop (or onto +) to move it there.
--   Right-click a window: move it, "Always open this app here", close. Middle-click closes.
--   Arrows move, Enter picks, 1-9 jump, Esc or empty space closes.
--
-- DESKTOPS (workspaces; they stay until you remove them, see conf/desktops.lua)
--   SUPER + 1..0            go to desktop 1..10 (past the last one: one new desktop at the end)
--   SUPER + SHIFT + 1..0    move window to desktop 1..10 and follow it
--   SUPER + ALT + left/right          previous / next desktop
--   SUPER + ALT + SHIFT + left/right  take the window to the previous / next desktop
--   SUPER + CTRL + D        new desktop and go there
--   SUPER + CTRL + Q        remove this desktop (its windows move to the one on the left)
--   SUPER + scroll          next/previous desktop
--   3-finger left/right     slide between desktops
--   SUPER + S               toggle scratchpad
--   SUPER + ALT + S         move window to scratchpad
--
-- SCREENSHOTS (saved to ~/Pictures/Screenshots + copied to clipboard)
--   SUPER + SHIFT + S       area (drag to select, Esc cancels)
--   Print                   area
--   SHIFT + Print           full screen
--   CTRL + Print            active window
--   Notification has Edit (satty) and Open folder buttons.
--
-- MEDIA KEYS (work on lock screen too)
--   Volume up/down/mute     wpctl
--   Mic mute                wpctl
--   Brightness up/down      brightnessctl
--   Play/pause/next/prev    playerctl
--
-- Changed from the old stock layout: Q was terminal (now close), C was close,
-- M was instant exit (removed, use the power menu), R was launcher (now Space),
-- SHIFT+V was float (now SHIFT+F).

local v = require("conf.vars")
local desk = require("conf.desktops")
local mod = v.mainMod

local function bind(keys, dispatcher, desc, opts)
    opts = opts or {}
    opts.description = desc
    return hl.bind(keys, dispatcher, opts)
end

---- Apps ----
bind(mod .. " + Return",      hl.dsp.exec_cmd(v.terminal),                 "Apps: terminal")
bind(mod .. " + E",           hl.dsp.exec_cmd(v.fileManager),              "Apps: file manager")
bind(mod .. " + Space",       hl.dsp.exec_cmd(v.menu),                     "Apps: launcher")
bind(mod .. " + V",           hl.dsp.exec_cmd(v.clipboard),                "Apps: clipboard history")
bind(mod .. " + W",           hl.dsp.exec_cmd(v.bin .. "/wallpaper pick"),   "Tools: wallpaper picker")
bind(mod .. " + SHIFT + W",   hl.dsp.exec_cmd(v.bin .. "/wallpaper random"), "Tools: random wallpaper")
bind(mod .. " + L",           hl.dsp.exec_cmd("pidof hyprlock || hyprlock"),       "Tools: lock screen")
bind(mod .. " + SHIFT + E",   hl.dsp.exec_cmd(v.bin .. "/powermenu"),        "Tools: power menu")

---- Shell (quickshell IPC) ----
bind(mod .. " + N",           hl.dsp.exec_cmd("qs ipc call notifications toggle"), "Shell: Notification Center")
bind(mod .. " + SHIFT + N",   hl.dsp.exec_cmd("qs ipc call notifications dnd"),    "Shell: toggle Do Not Disturb")
bind(mod .. " + C",           hl.dsp.exec_cmd("qs ipc call control toggle"),       "Shell: Control Center")
bind(mod .. " + D",           hl.dsp.exec_cmd("qs ipc call widgets toggle"),       "Shell: show / hide desktop widgets")
bind(mod .. " + Tab",         hl.dsp.exec_cmd("qs ipc call overview toggle"),      "Shell: Mission Control")
bind("XF86LaunchA",           hl.dsp.exec_cmd("qs ipc call overview toggle"),      "Shell: Mission Control (F3 key on Apple-style keyboards)")

---- Windows ----
bind(mod .. " + Q",         hl.dsp.window.close(),                          "Window: close")
-- internal = 2, client = 0: the window fills the whole screen but the app is told it is NOT fullscreen,
-- so Brave/Chromium keep their tabs and toolbar. The app's own F11 still goes to real fullscreen (2/2).
bind(mod .. " + F",         hl.dsp.window.fullscreen_state({ internal = 2, client = 0, action = "toggle" }), "Window: fullscreen (app UI stays)")
bind(mod .. " + M",         hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),            "Window: maximize under the bar")
bind(mod .. " + ALT + F",   hl.dsp.window.fullscreen_state({ internal = 2, client = 2, action = "toggle" }), "Window: true fullscreen (app hides its UI)")
bind(mod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }),     "Window: toggle floating")
bind(mod .. " + P",         hl.dsp.window.pseudo(),                         "Window: pseudo-tile")
bind(mod .. " + J",         hl.dsp.layout("togglesplit"),                   "Window: toggle split (dwindle)")

local dirs = { left = "left", right = "right", up = "up", down = "down" }
for key, dir in pairs(dirs) do
    bind(mod .. " + " .. key,             hl.dsp.focus({ direction = dir }),         "Focus: " .. dir)
    bind(mod .. " + SHIFT + " .. key,     hl.dsp.window.swap({ direction = dir }),   "Window: move " .. dir)
end

local resize = {
    left  = { x = -40, y = 0 },
    right = { x = 40,  y = 0 },
    up    = { x = 0,   y = -40 },
    down  = { x = 0,   y = 40 },
}
for key, d in pairs(resize) do
    bind(mod .. " + CTRL + " .. key, hl.dsp.window.resize({ x = d.x, y = d.y, relative = true }), "Window: resize " .. key, { repeating = true })
end

-- Move/resize windows with mod + LMB/RMB and dragging
bind(mod .. " + mouse:272", hl.dsp.window.drag(),   "Window: drag",   { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), "Window: resize", { mouse = true })

---- Desktops ----
-- Switch with mod + [0-9], move active window with mod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    bind(mod .. " + " .. key,         function() desk.go(i) end,   "Desktop: go to " .. i)
    bind(mod .. " + SHIFT + " .. key, function() desk.send(i) end, "Desktop: move window to " .. i)
end

for key, dir in pairs({ left = -1, right = 1 }) do
    bind(mod .. " + ALT + " .. key,         function() desk.step(dir) end,  "Desktop: " .. (dir < 0 and "previous" or "next"))
    bind(mod .. " + ALT + SHIFT + " .. key, function() desk.carry(dir) end, "Desktop: take window " .. key)
end
bind(mod .. " + CTRL + D", function() local id = desk.add() if id then desk.go(id) end end, "Desktop: new")
bind(mod .. " + CTRL + Q", function()
    local ws = hl.get_active_workspace()
    if ws then desk.remove(ws.id) end
end, "Desktop: remove")

bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"),            "Scratchpad: toggle")
bind(mod .. " + ALT + S",   hl.dsp.window.move({ workspace = "special:magic" }), "Scratchpad: move window")

---- Screenshots ----
bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(v.bin .. "/screenshot area"),   "Screenshot: area")
bind("Print",               hl.dsp.exec_cmd(v.bin .. "/screenshot area"),   "Screenshot: area")
bind("SHIFT + Print",       hl.dsp.exec_cmd(v.bin .. "/screenshot full"),   "Screenshot: full screen")
bind("CTRL + Print",        hl.dsp.exec_cmd(v.bin .. "/screenshot window"), "Screenshot: active window")

bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Workspace: next")
bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), "Workspace: previous")

---- Media keys (volume, brightness, playback) ----
local media = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), "Media: volume up",   media)
bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      "Media: volume down", media)
bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     "Media: mute",        media)
bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   "Media: mic mute",    media)
bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  "Media: brightness up",   media)
bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  "Media: brightness down", media)

bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       "Media: next",       { locked = true })
bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), "Media: play/pause", { locked = true })
bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), "Media: play/pause", { locked = true })
bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   "Media: previous",   { locked = true })
