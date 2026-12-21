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
    readonly property int radiusPanel: 26
    readonly property int radiusCard: 18
    readonly property int radiusControl: 10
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
    property color error: "#ffb4ab"
    Behavior on error { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color errorFg: "#690005"
    Behavior on errorFg { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color surface: "#121318"
    Behavior on surface { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color fg: "#e3e1e9"
    Behavior on fg { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
    property color fgDim: "#c5c6d0"
    Behavior on fgDim { ColorAnimation { duration: 500; easing.type: Easing.OutCubic } }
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

    // ---- derived surfaces (translucent, blurred by Hyprland layer rules) ----
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    readonly property color barFill: alpha(surface, 0.62)
    readonly property color glass: alpha(surfaceContainerLow, 0.66)
    readonly property color glassHigh: alpha(surfaceContainer, 0.74)
    readonly property color card: alpha(fg, 0.085)
    readonly property color cardTop: alpha(fg, 0.125)
    readonly property color cardHover: alpha(fg, 0.15)
    readonly property color hairline: alpha(fg, 0.10)
    readonly property color hairlineStrong: alpha(fg, 0.16)
    readonly property color hoverFill: alpha(fg, 0.11)
    readonly property color pressFill: alpha(fg, 0.18)
    readonly property color fgFaint: alpha(fg, 0.5)

    // colors.json keys use Material names; "on*" cannot be QML property names.
    readonly property var renames: ({
        onPrimary: "primaryFg", onPrimaryContainer: "primaryContainerFg", onSecondaryContainer: "secondaryContainerFg",
        onError: "errorFg", onSurface: "fg", onSurfaceVariant: "fgDim"
    })
    function apply(o) {
        for (const k in o) {
            const name = renames[k] || k
            if (name in root && typeof o[k] === "string" && /^#[0-9a-fA-F]{6,8}$/.test(o[k]))
                root[name] = o[k]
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
