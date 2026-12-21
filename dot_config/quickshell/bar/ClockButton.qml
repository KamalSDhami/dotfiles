import QtQuick
import Quickshell
import "../common"
import "../services"

BarButton {
    id: root
    active: Ui.open === "notifications"
    padding: 8
    onClicked: Ui.toggle("notifications")

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Row {
        spacing: 6
        height: root.height
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.dnd
            name: "moon"
            filled: true
            size: 12
            color: Theme.fgDim
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.unread > 0 && !Notifs.dnd
            width: 6; height: 6; radius: 3
            color: Theme.primary
        }
        Label {
            height: parent.height
            text: Qt.formatDateTime(clock.date, "ddd d MMM") + "   " + Qt.formatDateTime(clock.date, "h:mm AP")
            font.weight: Font.Medium
            font.features: ({ "tnum": 1 })
        }
    }
}
