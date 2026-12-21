import QtQuick
import Quickshell
import "../common"
import "../services"

BarButton {
    id: root
    active: Ui.open === "notifications"
    padding: 9
    onClicked: Ui.toggle("notifications")

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Row {
        spacing: 6
        height: root.height
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.dnd
            name: "status/weather-clear-night-symbolic"
            size: 13
            color: Theme.fgDim
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.unread > 0 && !Notifs.dnd
            width: 6; height: 6; radius: 3
            color: Theme.primary
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd d MMM  h:mm AP")
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
        }
    }
}
