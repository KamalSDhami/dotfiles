import QtQuick
import Quickshell.Wayland

// A window capture that survives the window being resized: Hyprland ends the session, so capture again
// once the new size settles, and keep looking until a frame arrives. Capture only runs while `enabled`.
Item {
    id: root
    property var source: null
    property bool enabled: true
    property bool live: true
    property string key: ""
    readonly property bool hasContent: view.hasContent

    property bool on: true
    property int tries: 0

    onKeyChanged: restart()
    function restart() { on = false; settle.restart() }

    ScreencopyView {
        id: view
        anchors.fill: parent
        captureSource: root.enabled && root.on ? root.source : null
        live: root.live
        onStopped: root.restart()
        onHasContentChanged: if (hasContent) root.tries = 0
    }
    Timer { id: settle; interval: 380; onTriggered: { root.on = true; verify.restart() } }
    Timer {
        id: verify
        interval: 600
        onTriggered: {
            if (view.hasContent) root.tries = 0
            else if (root.enabled && root.source && root.tries < 8) { root.tries++; root.restart() }
        }
    }
}
