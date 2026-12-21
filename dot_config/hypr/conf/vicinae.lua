-- Vicinae launcher (SUPER+Space) and clipboard history (SUPER+V).
-- Vicinae draws inside a transparent full-area layer surface called "vicinae-zone" and has no
-- click-outside-to-close for it. So while that surface exists, an invisible full-screen click
-- catcher (~/.config/vicinae/backdrop, a tiny quickshell config) sits one layer below it.
-- A click anywhere outside the launcher hits the catcher, which runs `vicinae close`.

local BACKDROP = os.getenv("HOME") .. "/.config/vicinae/backdrop/shell.qml"

hl.layer_rule({
    name    = "vicinae-no-anim",
    match   = { namespace = "vicinae-zone" },
    no_anim = true,
})

hl.on("layer.opened", function(layer)
    if layer and layer.namespace == "vicinae-zone" then
        hl.exec_cmd("quickshell -p " .. BACKDROP)
    end
end)

hl.on("layer.closed", function(layer)
    if layer and layer.namespace == "vicinae-zone" then
        hl.exec_cmd("pkill -f '[v]icinae/backdrop/shell.qml'")
    end
end)
