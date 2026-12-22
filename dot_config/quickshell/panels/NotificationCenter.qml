import QtQuick
import Quickshell
import "../common"
import "../services"

// Notification Center: no slab. A header pill, notification cards grouped by app, and the calendar
// float over the desktop as separate glass cards; the panel is only as tall as its content.
PanelOverlay {
    id: win
    name: "notifications"
    panelWidth: 380
    panelHeight: col.implicitHeight
    readonly property real maxHeight: (screen ? screen.height : 768) - Theme.barHeight - 14

    onActiveChanged: if (active) Notifs.markSeen()
    Connections {
        target: Notifs.history
        function onCountChanged() { if (win.active) Notifs.markSeen() }
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.gap

        Glass {
            width: parent.width
            height: 48
            radius: height / 2
            fill: Theme.glassHigh
            elevation: 1

            Label {
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                text: "Notifications"
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Pressable {
                    id: dndBtn
                    width: 30; height: 30
                    pressScale: 0.9
                    onClicked: Notifs.toggleDnd()
                    Rectangle {
                        anchors.fill: parent
                        radius: 15
                        color: Notifs.dnd ? "#ffffff" : dndBtn.pressed ? Theme.alpha(Theme.fg, 0.26) : dndBtn.hovered ? Theme.alpha(Theme.fg, 0.2) : Theme.alpha(Theme.fg, 0.13)
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }
                    Icon { anchors.centerIn: parent; name: "moon"; size: 15; filled: Notifs.dnd; color: Notifs.dnd ? Theme.accent : Theme.fg }
                }
                Pressable {
                    id: clearBtn
                    width: clearLabel.implicitWidth + 26
                    height: 30
                    opacity: Notifs.count > 0 ? 1 : 0.4
                    enabled: Notifs.count > 0
                    pressScale: 0.94
                    onClicked: Notifs.clearAll()
                    Rectangle {
                        anchors.fill: parent
                        radius: 15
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

        Item {
            id: viewSlot
            width: parent.width
            height: Notifs.count === 0 ? 96 : Math.max(0, Math.min(list.implicitHeight, win.maxHeight - 48 - cal.height - Theme.gap * 2))

            Glass {
                visible: Notifs.count === 0
                anchors.fill: parent
                radius: Theme.radiusCard
                fill: Theme.glassHigh
                elevation: 1
                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "bell-slash"; size: 26; color: Theme.fgFaint }
                    Label { anchors.horizontalCenter: parent.horizontalCenter; text: "No Notifications"; color: Theme.fgDim; font.weight: Font.Medium }
                }
            }

            Flickable {
                id: view
                visible: Notifs.count > 0
                x: -28
                y: -18
                width: parent.width + 56
                height: parent.height + 36
                topMargin: 18
                bottomMargin: 18
                contentWidth: width
                contentHeight: list.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: list
                    x: 28
                    width: viewSlot.width
                    spacing: Theme.gap + 2
                    Repeater {
                        model: Notifs.groups
                        delegate: NotificationGroup {
                            required property var modelData
                            group: modelData
                            cardWidth: viewSlot.width
                        }
                    }
                }
            }
        }

        Calendar {
            id: cal
            width: parent.width
            height: implicitHeight
        }
    }
}
