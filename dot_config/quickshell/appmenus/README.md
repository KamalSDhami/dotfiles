# App menu profiles

The menu bar changes with the focused window. Each app gets one file here, named after its window class.

Find the class: `hyprctl clients | grep class` (or `hyprctl activewindow`). Matching ignores case.
`_generic.json` is used when no file matches.
`_desktop.json` is the Finder menu shown when no window is on screen.

## Add a profile for a new app

1. `hyprctl clients | grep class` and note the class of the app.
2. `cp ~/.config/quickshell/appmenus/_generic.json ~/.config/quickshell/appmenus/<class>.json`
3. Edit it. The bar picks it up the next time you open a menu or change focus. No restart.

If the class has a different name in XWayland, add `"match": ["otherclass"]`.

## File format

```json
{
  "name": "Brave",
  "match": ["brave-browser"],
  "about":    { "run": ["brave-origin", "brave://settings/help"] },
  "settings": { "keys": "CTRL+comma" },
  "menus": [
    { "title": "File", "items": [
      { "label": "New Tab", "keys": "CTRL+T" },
      "-",
      { "label": "Open Downloads", "run": "dolphin ~/Downloads" },
      { "label": "More", "sub": [ { "label": "Zoom In", "keys": "CTRL+plus" } ] }
    ] },
    { "title": "Window", "items": [ { "builtin": "window" } ] }
  ]
}
```

- `name`: text of the bold app menu (optional; default comes from the .desktop file).
- `about`, `settings`: what "About X" and "Settings…" do. Same item rules as below. Without `about`, a notification is shown.
- `title`: menu name on the bar. Any number of menus.
- Item, one of:
  - `"keys": "CTRL+SHIFT+T"` sends that shortcut to the focused window (Hyprland send_shortcut), only when you click it.
    Mods: CTRL, ALT, SHIFT, SUPER. Key: xkb name (`T`, `F5`, `Left`, `comma`, `period`, `plus`, `minus`, `equal`, `bracketleft`, `Return`, `Tab`, `Escape`, `BackSpace`, `Delete`).
  - `"run": "shell command"` or `"run": ["cmd", "arg"]`.
  - `"dispatch": "hl.dsp.window.close()"` is a raw Hyprland Lua dispatch.
- `"-"` is a separator. `"sub": [...]` is a flyout.
- `"hint": "⌘T"` overrides the right-hand text. Default is made from `keys` (⌃⌥⇧⌘ glyphs).
- `"disabled": true` greys an item out.
- `{ "builtin": "window" }` inserts the window-manager items (Minimize, Fullscreen, Floating, Move to Workspace…). `{ "builtin": "go" }` inserts workspaces.

## Real menus

XWayland apps (Qt/GTK with dbusmenu) register with `scripts/appmenu-bridge.py`, which quickshell runs.
If an XWayland window has a real menu, it replaces the profile. Start the app after quickshell is up.
Native Wayland apps cannot export one on Hyprland (no org_kde_kwin_appmenu), so they use these profiles.
