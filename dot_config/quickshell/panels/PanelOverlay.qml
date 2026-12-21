import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// Full-screen (below the bar) transparent overlay that hosts one popover panel.
// A click outside the panel closes it; Escape closes it; it grows out of its trigger.
PanelWindow {
    id: win
    required property string name
    property real panelWidth: 340
    property real panelHeight: 400
    property real panelMargin: 8
    default property alias content: panel.data

    readonly property bool active: Ui.open === name && onThisScreen
    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: win.active ? 240 : 130
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.easeOut
        }
    }

    visible: active || reveal > 0.001
    color: "transparent"
    anchors { top: true; left: true; right: true; bottom: true }
    margins.top: Theme.barHeight
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-popover"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: Ui.close()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.close()
    }

    Item {
        id: panel
        width: win.panelWidth
        height: win.panelHeight
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 6
        anchors.rightMargin: win.panelMargin
        opacity: win.reveal
        scale: 0.96 + 0.04 * win.reveal
        transform: Translate { y: -8 * (1 - win.reveal) }
        transformOrigin: Item.TopRight
        // swallow clicks so they do not reach the closing area behind
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    }
}
