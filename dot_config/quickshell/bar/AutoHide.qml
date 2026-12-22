import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"
import "../services"

// Menu bar auto-hide while a window is fullscreen (macOS behaviour). Declare `AutoHide {}` inside the bar window.
//
// The bar window stays mapped on the Overlay layer (so its exclusive zone never changes and other
// workspaces never reflow). While a window on this monitor is internally fullscreen the bar content
// slides up out of view and the window's input region shrinks to a 2px strip at the top edge: that
// strip is the hot zone. Pointer dwells there 120 ms -> the bar slides in. Pointer leaves (and no menu or
// panel is open) -> 650 ms later it slides away. Not fullscreen -> nothing here does anything.
Item {
    id: root

    readonly property var win: QsWindow.window
    readonly property var monitor: win && win.screen ? Hyprland.monitorFor(win.screen) : null
    readonly property var workspace: monitor ? monitor.activeWorkspace : null

    // internal fullscreen state 2 (SUPER+F and the app's own F11 both land here); maximize (1) keeps the bar
    // Theme.bar.autohide: the Settings app's "always hide the menu bar"
    readonly property bool covering: {
        if (Theme.bar.autohide === true) return true
        if (!workspace) return false
        for (const t of workspace.toplevels.values) {
            const o = t.lastIpcObject
            if (o && o.fullscreen === 2) return true
        }
        return false
    }

    readonly property bool hold: hover.hovered || (Ui.open !== "")
    property bool peek: false
    readonly property bool hidden: covering && !peek
    property real shown: hidden ? 0 : 1
    Behavior on shown {
        NumberAnimation {
            duration: Motion.ms(root.hidden ? 200 : 260)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.easeOut
        }
    }

    // stay put while the content slides: root covers the whole window, content moves around it
    width: parent ? parent.width : 0
    height: parent ? parent.height : 0
    y: parent ? -parent.y : 0

    Binding {
        target: root.parent
        property: "y"
        value: -(1 - root.shown) * (root.parent ? root.parent.height : 0)
    }

    Region { id: strip; x: 0; y: 0; width: root.width; height: 2 }
    Binding {
        target: root.win
        property: "mask"
        value: strip
        when: root.covering && root.shown < 0.01
    }

    HoverHandler { id: hover }

    onHoldChanged: {
        if (hold) {
            hideT.stop()
            if (!peek && covering) revealT.restart()
        } else {
            revealT.stop()
            if (peek) hideT.restart()
        }
    }
    onCoveringChanged: {
        revealT.stop()
        hideT.stop()
        peek = false
        if (covering && hold) revealT.restart()
    }

    Timer { id: revealT; interval: 120; onTriggered: root.peek = true }
    Timer { id: hideT; interval: 650; onTriggered: root.peek = false }

    // Hyprland's toplevel data is a snapshot: refresh it when fullscreen state or focus changes
    Timer { id: refreshT; interval: 40; onTriggered: { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces() } }
    Connections {
        target: Hyprland
        function onRawEvent(e) {
            if (e.name === "fullscreen" || e.name === "activewindowv2" || e.name === "workspacev2" || e.name === "closewindow" || e.name === "openwindow" || e.name === "movewindowv2")
                refreshT.restart()
        }
    }
}
