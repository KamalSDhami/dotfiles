import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"
import "../services"

// One dot per desktop on this screen, empty ones included; the current one stretches into a pill.
// The list is Hyprland's own workspace list (desktops are persistent workspaces, see conf/desktops.lua).
Row {
    id: root
    spacing: 0

    readonly property var screen: QsWindow.window ? QsWindow.window.screen : null
    readonly property var monitor: screen ? Hyprland.monitorFor(screen) : null
    readonly property int focusedId: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : 1
    readonly property var ids: Mc.desktopIds(monitor)

    Repeater {
        model: root.ids
        delegate: Pressable {
            id: dot
            required property int modelData
            readonly property bool focused: modelData === root.focusedId
            width: (focused ? 16 : 6) + 10
            height: Theme.barHeight
            pressScale: 0.9
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + modelData + " })")

            Rectangle {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -0.5
                width: dot.focused ? 16 : 6
                height: 6
                radius: 3
                color: dot.focused ? Theme.alpha(Theme.fg, 0.9) : Theme.alpha(Theme.fg, dot.hovered ? 0.6 : 0.32)
                Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                Behavior on color { ColorAnimation { duration: 140 } }
            }
        }
    }
}
