import QtQuick
import Quickshell.Hyprland
import "../common"

Row {
    id: root
    spacing: 3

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
            id: chip
            required property int modelData
            readonly property bool focused: modelData === root.focusedId
            width: focused ? 28 : 22
            height: 20
            pressScale: 0.92
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            Behavior on width { SpringAnimation { spring: 4.5; damping: 0.5; epsilon: 0.25 } }
            onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + modelData + " })")

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: chip.focused ? Theme.primary : chip.hovered ? Theme.hoverFill : "transparent"
                Behavior on color { ColorAnimation { duration: 180 } }
            }
            Text {
                anchors.centerIn: parent
                text: chip.modelData
                color: chip.focused ? Theme.primaryFg : Theme.fgDim
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: chip.focused ? Font.DemiBold : Font.Medium
                Behavior on color { ColorAnimation { duration: 180 } }
            }
        }
    }
}
