import QtQuick
import "../common"
import "../services"

// Battery popover: charge, time left, Power Mode selector.
PanelOverlay {
    id: win
    name: "battery"
    panelWidth: 300
    panelHeight: col.implicitHeight + 24
    onActiveChanged: if (active) Profiles.refresh()

    Glass { anchors.fill: parent }

    Column {
        id: col
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 10

        Card {
            width: parent.width
            height: 76
            radius: 22
            Icon { x: 16; y: 16; name: Sys.batteryGlyph; size: 26; bold: true; color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg }
            Label { x: 54; y: 12; text: Math.round(Sys.batteryPercent) + "%"; font.pixelSize: 20; font.weight: Font.Bold; font.features: ({ "tnum": 1 }) }
            Label { x: 54; y: 40; width: parent.width - 66; text: Sys.batteryDetail; color: Theme.fgDim; font.pixelSize: 12; elide: Text.ElideRight }
        }

        Label { x: 6; text: "Power Mode"; color: Theme.fgDim; font.pixelSize: 12; font.weight: Font.DemiBold }

        Card {
            width: parent.width
            height: Profiles.available ? Profiles.modes.length * 40 + 8 : 44
            radius: 22
            Label {
                visible: !Profiles.available
                anchors.centerIn: parent
                text: "Power profiles unavailable"
                color: Theme.fgDim
                font.pixelSize: 12
            }
            Column {
                visible: Profiles.available
                x: 4; y: 4
                width: parent.width - 8
                Repeater {
                    model: Profiles.modes
                    delegate: Pressable {
                        id: opt
                        required property var modelData
                        readonly property bool sel: Profiles.current === modelData.id
                        width: parent.width
                        height: 40
                        pressScale: 0.98
                        onClicked: Profiles.set(modelData.id)
                        Rectangle { anchors.fill: parent; radius: 18; color: opt.pressed ? Theme.pressFill : opt.hovered ? Theme.hoverFill : "transparent" }
                        Rectangle {
                            x: 8; anchors.verticalCenter: parent.verticalCenter
                            width: 26; height: 26; radius: 13
                            color: opt.sel ? Theme.primary : Theme.alpha(Theme.fg, 0.13)
                            Icon { anchors.centerIn: parent; name: opt.modelData.icon; size: 14; filled: opt.sel; color: opt.sel ? Theme.primaryFg : Theme.fg }
                        }
                        Label { x: 44; anchors.verticalCenter: parent.verticalCenter; text: opt.modelData.label; font.weight: opt.sel ? Font.DemiBold : Font.Normal }
                        Icon { visible: opt.sel; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; name: "check"; size: 14; bold: true }
                    }
                }
            }
        }
    }
}
