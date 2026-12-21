import QtQuick
import Quickshell
import "../common"
import "../services"

// Notification Center: notifications grouped by app on top, a month calendar at the bottom.
PanelOverlay {
    id: win
    name: "notifications"
    panelWidth: 392
    panelHeight: (screen ? screen.height : 768) - Theme.barHeight - 14

    onActiveChanged: if (active) Notifs.markSeen()
    Connections {
        target: Notifs.history
        function onCountChanged() { if (win.active) Notifs.markSeen() }
    }

    Glass { anchors.fill: parent }

    Item {
        id: header
        x: 18
        y: 14
        width: parent.width - 36
        height: 30

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            font.pixelSize: 16
            font.weight: Font.Bold
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Pressable {
                id: dndBtn
                width: 28; height: 28
                pressScale: 0.9
                onClicked: Notifs.toggleDnd()
                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: Notifs.dnd ? Theme.primary : dndBtn.pressed ? Theme.alpha(Theme.fg, 0.26) : dndBtn.hovered ? Theme.alpha(Theme.fg, 0.2) : Theme.alpha(Theme.fg, 0.13)
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Icon { anchors.centerIn: parent; name: "moon"; size: 15; filled: Notifs.dnd; color: Notifs.dnd ? Theme.primaryFg : Theme.fg }
            }
            Pressable {
                id: clearBtn
                width: clearLabel.implicitWidth + 24
                height: 28
                opacity: Notifs.count > 0 ? 1 : 0.4
                enabled: Notifs.count > 0
                pressScale: 0.94
                onClicked: Notifs.clearAll()
                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: clearBtn.pressed ? Theme.alpha(Theme.fg, 0.26) : clearBtn.hovered ? Theme.alpha(Theme.fg, 0.2) : Theme.alpha(Theme.fg, 0.13)
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Label {
                    id: clearLabel
                    anchors.centerIn: parent
                    text: "Clear All"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }
    }

    Calendar {
        id: cal
        x: 14
        y: parent.height - height - 14
        width: parent.width - 28
        height: implicitHeight
    }

    Flickable {
        id: view
        x: 14
        y: header.y + header.height + 10
        width: parent.width - 28
        height: cal.y - 12 - y
        contentWidth: width
        contentHeight: list.implicitHeight + 4
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: list
            x: 3
            width: 360
            spacing: 14
            Repeater {
                model: Notifs.groups
                delegate: NotificationGroup {
                    required property var modelData
                    group: modelData
                    cardWidth: 360
                }
            }
        }

        Column {
            anchors.centerIn: parent
            visible: Notifs.count === 0
            spacing: 8
            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "bell-slash"; size: 32; color: Theme.fgFaint }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "No Notifications"; color: Theme.fgDim; font.weight: Font.Medium }
        }
    }
}
