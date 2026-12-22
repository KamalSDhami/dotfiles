import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// Full-screen modal: blurred dim backdrop (Hyprland blurs the "qs-" layer), content centred.
// A click on the backdrop or Escape closes it.
PanelWindow {
    id: win
    required property string name
    property real dim: 0.42
    property var escapeAction: () => Ui.close()
    signal keyPressed(var event)
    default property alias content: center.data

    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    readonly property bool active: Ui.open === name && onThisScreen
    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation { duration: Theme.reduceMotion ? 120 : win.active ? 200 : 120; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    }

    visible: active || reveal > 0.001
    color: "transparent"
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-modal"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    FocusScope {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: win.escapeAction()
        Keys.onPressed: e => win.keyPressed(e)

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, win.dim * win.reveal)
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Ui.close() }
        }

        Item {
            id: center
            anchors.fill: parent
            opacity: win.reveal
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton }
        }
    }
    onActiveChanged: if (active) keys.forceActiveFocus()
}
