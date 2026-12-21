import QtQuick
import "../common"
import "../services"

// All notifications of one app. Collapsed: the newest card on top of a visible stack,
// "N more notifications" below. Click the stack to expand; swiping a collapsed stack clears the app.
Item {
    id: root
    required property var group
    property int cardWidth: 360
    readonly property bool multi: group.items.length > 1
    readonly property bool open: !!Notifs.expanded[group.key] || !multi
    width: cardWidth
    implicitHeight: col.implicitHeight

    Column {
        id: col
        width: parent.width
        spacing: 8

        // expanded header: app name, Show Less, Clear
        Item {
            visible: root.multi && root.open
            width: parent.width
            height: visible ? 26 : 0
            Label {
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                text: root.group.app
                color: Theme.fgDim
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Chip { text: "Show Less"; onClicked: Notifs.toggleExpanded(root.group.key) }
                Chip { text: "Clear"; onClicked: Notifs.clearGroup(root.group.key) }
            }
        }

        // collapsed stack
        Item {
            id: stack
            visible: !root.open
            width: parent.width
            height: visible ? top.implicitHeight + (root.group.items.length > 2 ? 14 : 8) : 0
            Rectangle {
                visible: root.group.items.length > 2
                x: 16; y: top.implicitHeight + 6
                width: parent.width - 32; height: 16; radius: 14
                color: Theme.alpha(Theme.fg, 0.07)
                border.width: 1; border.color: Theme.alpha(Theme.fg, 0.08)
            }
            Rectangle {
                x: 8; y: top.implicitHeight - 6
                width: parent.width - 16; height: 18; radius: 16
                color: Theme.alpha(Theme.fg, 0.11)
                border.width: 1; border.color: Theme.alpha(Theme.fg, 0.1)
            }
            NotificationCard {
                id: top
                n: root.group.items[0]
                inCenter: true
                cardWidth: root.cardWidth
                onActivated: Notifs.toggleExpanded(root.group.key)
                onDismissed: Notifs.clearGroup(root.group.key)
            }
        }
        Item {
            visible: !root.open
            width: parent.width
            height: visible ? 24 : 0
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: more.implicitWidth + 24; height: 22; radius: 11
                color: Theme.alpha(Theme.fg, 0.1)
                Label {
                    id: more
                    anchors.centerIn: parent
                    text: (root.group.items.length - 1) + " more notification" + (root.group.items.length > 2 ? "s" : "")
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.fgDim
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.toggleExpanded(root.group.key) }
            }
        }

        // expanded cards
        Repeater {
            model: root.open ? root.group.items : []
            delegate: NotificationCard {
                required property var modelData
                n: modelData
                inCenter: true
                cardWidth: root.cardWidth
                onDismissed: Notifs.forget(modelData.uid, false)
            }
        }
    }
}
