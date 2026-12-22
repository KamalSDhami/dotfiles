-- SUPER+SHIFT+V: clipboard grid with thumbnails (~/.config/quickshell/clipboard).
-- History comes from Vicinae. SUPER+V stays Vicinae's own list.
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd("qs ipc call clipboard toggle"), { description = "Shell: clipboard grid" })
