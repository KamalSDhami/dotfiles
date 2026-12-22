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
    property real anchorX: -1
    property bool fromLeft: false
    property real panelX: 0
    property real topGap: 6
    property bool quick: false
    property var escapeAction: () => Ui.close()
    signal keyPressed(var event)
    default property alias content: panel.data

    readonly property bool active: Ui.open === name && onThisScreen
    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: Theme.reduceMotion ? 120 : win.quick ? (win.active ? 90 : 70) : (win.active ? 240 : 170)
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
            y: win.topGap
            x: win.anchorX >= 0 ? Math.max(8, Math.min(win.width - width - 8, win.anchorX - width / 2))
             : win.fromLeft ? Math.max(6, Math.min(win.width - width - 8, win.panelX)) : win.width - width - win.panelMargin
            opacity: win.reveal
            readonly property real grow: win.quick || Theme.reduceMotion ? 1 : 0.96 + 0.04 * win.reveal
            transform: [
                Scale {
                    origin.x: win.anchorX >= 0 ? win.anchorX - panel.x : win.fromLeft ? 0 : panel.width
                    origin.y: 0
                    xScale: panel.grow
                    yScale: panel.grow
                },
                Translate { y: Theme.reduceMotion ? 0 : win.quick ? -3 * (1 - win.reveal) : -8 * (1 - win.reveal) }
            ]
            Behavior on height { enabled: !win.quick && win.reveal > 0.99 && !Theme.reduceMotion; NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeDrawer } }
            // swallow clicks so they do not reach the closing area behind
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        }
    }
    onActiveChanged: if (active) keys.forceActiveFocus()
}
