pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours come from ~/.config/quickshell/colors.json, written by matugen
// (~/.local/bin/wallpaper runs it). The file is watched, so the shell
// recolours itself the moment the wallpaper changes.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string bin: home + "/.local/bin"
    
    // ---- design tokens ----
    readonly property string fontFamily: "Inter"
    readonly property int barHeight: 26

    // Radius system, concentric: outer = inner + padding. Control Center panel 40 = capsule tile 28 + padding 12.
    readonly property int pad: 12
    readonly property int gap: 10
    readonly property int tileHeight: 56
    readonly property int radiusTile: 28
    readonly property int radiusPanel: radiusTile + pad
    readonly property int radiusCard: 22
    readonly property int radiusSheet: radiusCard + pad
    readonly property int radiusMenu: 11
    readonly property int radiusMenuRow: 6
    readonly property int radiusControl: 10
    readonly property int radiusRow: 8

    // Reduce Motion (gentle: opacity only) and Reduce Transparency (solid surfaces).
    // The Settings app's choice (prefs, from hypr-settings/settings.json) wins over gsettings and the flag file.
    property var prefs: ({})
    property var bar: ({})   // menu bar choices from the Settings app
    property bool systemReduceMotion: false
    property bool systemSolid: false
    readonly property bool reduceMotion: prefs.reduceMotion !== undefined ? prefs.reduceMotion === true : systemReduceMotion
    readonly property bool solidSurfaces: prefs.reduceTransparency !== undefined ? prefs.reduceTransparency === true : systemSolid
    readonly property real tint: typeof prefs.glass === "number" ? Math.max(0.2, Math.min(0.85, prefs.glass)) : 0.42
    readonly property real motionScale: reduceMotion ? 0 : 1
    readonly property var easeOut: [0.23, 1, 0.32, 1, 1, 1]
    readonly property var easeDrawer: [0.32, 0.72, 0, 1, 1, 1]
    readonly property var easeInOut: [0.77, 0, 0.175, 1, 1, 1]

    // ---- matugen palette (dark fallback until the file loads) ----
    property color primary: "#b6c4ff"
    Behavior on primary { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color primaryFg: "#1d2d61"
    Behavior on primaryFg { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color primaryContainer: "#354479"
    Behavior on primaryContainer { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color primaryContainerFg: "#dce1ff"
    Behavior on primaryContainerFg { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color secondary: "#c2c5dd"
    Behavior on secondary { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color secondaryContainer: "#424659"
    Behavior on secondaryContainer { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color secondaryContainerFg: "#dee1f9"
    Behavior on secondaryContainerFg { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color tertiary: "#e3bada"
    Behavior on tertiary { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color surface: "#121318"
    Behavior on surface { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color surfaceContainerLowest: "#0d0e13"
    Behavior on surfaceContainerLowest { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color surfaceContainerLow: "#1a1b21"
    Behavior on surfaceContainerLow { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color surfaceContainer: "#1e1f25"
    Behavior on surfaceContainer { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color surfaceContainerHigh: "#292a2f"
    Behavior on surfaceContainerHigh { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color surfaceContainerHighest: "#34343a"
    Behavior on surfaceContainerHighest { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color outline: "#8f909a"
    Behavior on outline { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color outlineVariant: "#44464f"
    Behavior on outlineVariant { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color shadow: "#000000"
    Behavior on shadow { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color scrim: "#000000"
    Behavior on scrim { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }

    // ---- neutral material: text is white, glass is a neutral grey over the blurred wallpaper ----
    // The wallpaper colour reaches the UI through the compositor blur; only `accent` comes from matugen.
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    readonly property color fg: "#ffffff"
    readonly property color fgDim: alpha(fg, 0.62)
    readonly property color fgFaint: alpha(fg, 0.36)
    readonly property color glassBase: "#1c1c1e"
    readonly property color barFill: alpha(glassBase, bar.background === false ? 0 : solidSurfaces ? 0.96 : tint + 0.04)
    readonly property color glass: alpha(glassBase, solidSurfaces ? 0.96 : tint)
    readonly property color glassHigh: alpha(glassBase, solidSurfaces ? 0.96 : Math.min(0.96, tint + 0.16))
    readonly property color card: alpha(fg, 0.10)
    readonly property color cardTop: alpha(fg, 0.13)
    readonly property color cardHover: alpha(fg, 0.16)
    readonly property color hairline: alpha(fg, 0.10)
    readonly property color hairlineStrong: alpha(fg, 0.16)
    readonly property color hoverFill: alpha(fg, 0.12)
    readonly property color pressFill: alpha(fg, 0.18)

    // one accent, from the wallpaper (matugen primary re-saturated, see quickshell-colors.json); used for active glyphs, switches, selection
    property color accent: "#0a84ff"
    Behavior on accent { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    readonly property color accentFg: "#ffffff"
    readonly property color destructive: "#ff453a"
    readonly property color error: destructive
    readonly property color errorFg: "#ffffff"

    // colors.json keys use Material names; "on*" cannot be QML property names.
    readonly property var renames: ({
        onPrimary: "primaryFg", onPrimaryContainer: "primaryContainerFg", onSecondaryContainer: "secondaryContainerFg"
    })
    function apply(o) {
        for (const k in o) {
            const name = renames[k] || k
            if (name !== "error" && name in root && typeof o[k] === "string" && /^#[0-9a-fA-F]{6,8}$/.test(o[k]))
                root[name] = o[k]
        }
    }

    FileView {
        path: root.home + "/.config/hypr-settings/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const s = JSON.parse(text())
                root.prefs = s.shell || {}
                root.bar = s.bar || {}
            } catch (e) { console.warn("settings.json: " + e) }
            system.running = true
        }
    }

    Process {
        id: system
        running: true
        command: ["sh", "-c", "gsettings get org.gnome.desktop.interface enable-animations 2>/dev/null; [ -e \"$HOME/.config/quickshell/reduce-transparency\" ] && echo solid"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.systemReduceMotion = text.indexOf("false") >= 0
                root.systemSolid = text.indexOf("solid") >= 0
            }
        }
    }

    FileView {
        path: root.home + "/.config/quickshell/colors.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { root.apply(JSON.parse(text())) } catch (e) { console.warn("colors.json: " + e) }
        }
    }
}
