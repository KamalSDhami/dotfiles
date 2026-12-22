import QtQuick
import Quickshell.Hyprland
import "../common"

// Subtle workspace dots: the focused one stretches into a pill.
Row {
    id: root
    spacing: 0

    readonly property int focusedId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
    readonly property var ids: {
        const set = {}
        for (const w of Hyprland.workspaces.values) if (w.id > 0) set[w.id] = true
        set[focusedId] = true
        return Object.keys(set).map(Number).sort((a, b) => a - b)
    }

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
