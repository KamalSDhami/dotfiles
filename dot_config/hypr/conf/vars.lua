local home = os.getenv("HOME")

return {
    home        = home,
    mainMod     = "SUPER",
    terminal    = "kitty",
    fileManager = "dolphin",
    menu        = "vicinae toggle",
    clipboard   = "vicinae vicinae://launch/clipboard/history",
    bin         = home .. "/.local/bin",
}
