import QtQuick
import Quickshell
import "../common"
import "../services"

BarButton {
    id: root
    active: Ui.open === "notifications"
    padding: 8
    onClicked: Ui.toggle("notifications")

    readonly property bool seconds: Theme.bar.clockSeconds === true
    readonly property string timeFormat: (Theme.bar.clock24 === true ? "HH:mm" : "h:mm") + (seconds ? ":ss" : "") + (Theme.bar.clock24 === true ? "" : " AP")
    SystemClock { id: clock; precision: root.seconds ? SystemClock.Seconds : SystemClock.Minutes }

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
            color: Theme.accent
        }
        Label {
            height: parent.height
            text: (Theme.bar.clockDate !== false ? Qt.formatDateTime(clock.date, "ddd d MMM") + "   " : "") + Qt.formatDateTime(clock.date, root.timeFormat)
            font.weight: Font.Medium
            font.features: ({ "tnum": 1 })
        }
    }
}
