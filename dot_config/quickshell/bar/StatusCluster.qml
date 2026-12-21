import QtQuick
import "../common"
import "../services"

// Network, Bluetooth, volume, battery and the Control Center glyph. One click target.
BarButton {
    id: root
    active: Ui.open === "control"
    padding: 9
    onClicked: Ui.toggle("control")
    onWheeled: w => Audio.step(w.angleDelta.y > 0 ? 0.03 : -0.03)

    Row {
        spacing: 11
        height: root.height
        Icon { anchors.verticalCenter: parent.verticalCenter; name: Sys.netIcon; size: 15; opacity: Sys.wifiOn || Sys.wiredUp ? 1 : 0.55 }
        Icon { anchors.verticalCenter: parent.verticalCenter; visible: Sys.btPresent; name: Sys.btIcon; size: 15; opacity: Sys.btOn ? 1 : 0.55 }
        Icon { anchors.verticalCenter: parent.verticalCenter; name: Audio.iconName; size: 15; opacity: Audio.muted ? 0.55 : 1 }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: Sys.hasBattery
            spacing: 4
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: Sys.batteryIcon
                size: 16
                color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Sys.batteryPercent) + "%"
                color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
        // Control Center glyph: two switches, like macOS
        Item {
            width: 15
            height: 15
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: 2
                Rectangle {
                    required property int index
                    y: index * 8
                    width: 15
                    height: 7
                    radius: 3.5
                    color: "transparent"
                    border.width: 1.2
                    border.color: Theme.fg
                    Rectangle {
                        width: 3.4; height: 3.4; radius: 1.7
                        y: 1.6
                        x: index === 0 ? parent.width - width - 1.8 : 1.8
                        color: Theme.fg
                    }
                }
            }
        }
    }
}
