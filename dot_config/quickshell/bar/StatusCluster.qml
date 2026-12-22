import QtQuick
import "../common"
import "../services"

// Wi-Fi, Bluetooth, volume, battery: each its own hover pill, each opens Control Center on its page; battery has its own popover.
// The Control Center glyph sits last, like the macOS menu bar.
Row {
    id: root
    spacing: 0

    StatusGlyph { anchors.verticalCenter: parent.verticalCenter; page: "wifi"; glyph: Sys.netGlyph; dimmed: !Sys.wifiOn && !Sys.wiredUp }
    StatusGlyph { anchors.verticalCenter: parent.verticalCenter; visible: Sys.btPresent && Sys.btOn; page: "bluetooth"; glyph: Sys.btConnected.length > 0 ? "bluetooth-connected" : "bluetooth" }
    StatusGlyph { anchors.verticalCenter: parent.verticalCenter; page: "sound"; glyph: Audio.glyph; dimmed: Audio.muted }

    BarButton {
        anchors.verticalCenter: parent.verticalCenter
        visible: KeepAwake.on
        padding: 6
        onClicked: KeepAwake.toggle()
        Icon { anchors.verticalCenter: parent.verticalCenter; name: "coffee"; size: 16; bold: true }
    }
    BarButton {
        anchors.verticalCenter: parent.verticalCenter
        visible: Sys.hasBattery
        padding: 7
        active: Ui.open === "battery"
        onClicked: Ui.toggleBattery()
        Component.onCompleted: Ui.batteryButton = this
        Row {
            height: parent.height
            spacing: 3
            Label {
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height
                text: Math.round(Sys.batteryPercent) + "%"
                font.pixelSize: 12
                font.weight: Font.Medium
                font.features: ({ "tnum": 1 })
                color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: Sys.batteryGlyph
                size: 18
                bold: true
                color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg
            }
        }
    }
    BarButton {
        anchors.verticalCenter: parent.verticalCenter
        padding: 7
        active: Ui.open === "control" && Ui.ccPage === ""
        onClicked: Ui.showControl("")
        Icon { anchors.verticalCenter: parent.verticalCenter; name: "control-center"; size: 16; bold: true }
    }
}
