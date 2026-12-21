import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// Transparent overlay (below the bar) that hosts one popover panel.
// Any click outside the panel closes it; Escape closes it (or steps back, see escapeAction).
// `quick` panels (menus) only fade, because they open dozens of times a day; the rest grow out of their trigger.
PanelWindow {
    id: win
    required property string name
    property real panelWidth: 340
    property real panelHeight: 400
    property real panelMargin: 8
    property bool fromLeft: false
    property real panelX: 0
    property bool quick: false
    property var escapeAction: () => Ui.close()
    signal keyPressed(var event)
    default property alias content: panel.data

    readonly property bool active: Ui.open === name && onThisScreen
    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: win.quick ? (win.active ? 90 : 70) : (win.active ? 240 : 130)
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

    // FocusScope: when a text field inside is hidden, keys fall back here, so Escape keeps working
    FocusScope {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: win.escapeAction()
        Keys.onPressed: e => win.keyPressed(e)

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: Ui.close()
        }
        Item {
            id: panel
            width: win.panelWidth
            height: win.panelHeight
            y: 6
            x: win.fromLeft ? Math.max(8, Math.min(win.width - width - 8, win.panelX)) : win.width - width - win.panelMargin
            opacity: win.reveal
            scale: win.quick ? 1 : 0.96 + 0.04 * win.reveal
            transform: Translate { y: win.quick ? -3 * (1 - win.reveal) : -8 * (1 - win.reveal) }
            transformOrigin: win.fromLeft ? Item.TopLeft : Item.TopRight
            Behavior on height { enabled: !win.quick && win.reveal > 0.99; NumberAnimation { duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeDrawer } }
            // swallow clicks so they do not reach the closing area behind
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        }
    }
    onActiveChanged: if (active) keys.forceActiveFocus()
}
