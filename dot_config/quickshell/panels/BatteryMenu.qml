import QtQuick
import "../common"
import "../services"

// Battery popover: charge, time left, Power Mode selector.
PanelOverlay {
    id: win
    name: "battery"
    panelWidth: 300
    panelHeight: col.implicitHeight + Theme.pad * 2
    onActiveChanged: if (active) { anchorX = Ui.batteryAnchor(); Profiles.refresh(); Sys.refreshPacks() }

    Glass { anchors.fill: parent; radius: Theme.radiusSheet }

    Column {
        id: col
        x: Theme.pad
        y: Theme.pad
        width: parent.width - Theme.pad * 2
        spacing: Theme.gap

        Card {
            width: parent.width
            height: 76
            radius: Theme.radiusCard
            Icon { x: 16; y: 16; name: Sys.batteryGlyph; size: 26; bold: true; color: Sys.batteryPercent <= 15 && !Sys.charging ? Theme.error : Theme.fg }
            Label { x: 54; y: 12; text: Math.round(Sys.batteryPercent) + "%"; font.pixelSize: 20; font.weight: Font.DemiBold; font.features: ({ "tnum": 1 }) }
            Label { x: 54; y: 40; width: parent.width - 66; text: Sys.batteryDetail; color: Theme.fgDim; font.pixelSize: 12; elide: Text.ElideRight }
        }

        Card {
            visible: Sys.packs.length > 0
            width: parent.width
            height: healthCol.implicitHeight + 16
            radius: Theme.radiusCard
            Column {
                id: healthCol
                x: 14
                y: 8
                width: parent.width - 28
                spacing: 8
                Repeater {
                    model: Sys.packs
                    delegate: Item {
                        required property var modelData
                        width: parent.width
                        height: 28
                        Label {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: Sys.packs.length > 1 ? "Battery Health · " + modelData.name : "Battery Health"
                            font.weight: Font.Medium
                        }
                        Label {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.health + "%" + (modelData.cycles > 0 ? " · " + modelData.cycles + " cycles" : "")
                            color: Theme.fgDim
                            font.pixelSize: 12
                            font.features: ({ "tnum": 1 })
                        }
                    }
                }
                Item {
                    visible: Sys.limitSupported
                    width: parent.width
                    height: 40
                    Column {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 64
                        Label { width: parent.width; text: "Limit Charge to 80%"; font.weight: Font.Medium; elide: Text.ElideRight }
                        Label { width: parent.width; text: "Stops at 80% to slow aging"; color: Theme.fgDim; font.pixelSize: 12; elide: Text.ElideRight }
                    }
                    Switch {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        checked: Sys.limitOn
                        onToggled: Sys.setChargeLimit(!Sys.limitOn)
                    }
                }
            }
        }

        Label { x: 6; text: "Power Mode"; color: Theme.fgDim; font.pixelSize: 12; font.weight: Font.DemiBold }

        Card {
            width: parent.width
            height: Profiles.available ? Profiles.modes.length * 40 + 8 : 44
            radius: Theme.radiusCard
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
                        Rectangle { anchors.fill: parent; radius: Theme.radiusCard - 4; color: opt.pressed ? Theme.pressFill : opt.hovered ? Theme.hoverFill : "transparent" }
                        Rectangle {
                            x: 8; anchors.verticalCenter: parent.verticalCenter
                            width: 26; height: 26; radius: 13
                            color: opt.sel ? "#ffffff" : Theme.alpha(Theme.fg, 0.13)
                            Icon { anchors.centerIn: parent; name: opt.modelData.icon; size: 14; filled: opt.sel; color: opt.sel ? Theme.accent : Theme.fg }
                        }
                        Label { x: 44; anchors.verticalCenter: parent.verticalCenter; text: opt.modelData.label; font.weight: opt.sel ? Font.DemiBold : Font.Normal }
                        Icon { visible: opt.sel; anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; name: "check"; size: 14; bold: true }
                    }
                }
            }
        }

        Card {
            id: awake
            width: parent.width
            height: 56
            radius: Theme.radiusCard
            hovered: awakeArea.hovered
            Pressable {
                id: awakeArea
                anchors.fill: parent
                pressScale: 0.98
                onClicked: KeepAwake.toggle()
            }
            Rectangle {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                width: 32; height: 32; radius: 16
                color: KeepAwake.on ? "#ffffff" : Theme.alpha(Theme.fg, 0.13)
                Behavior on color { ColorAnimation { duration: 180 } }
                Icon { anchors.centerIn: parent; name: "coffee"; size: 17; filled: KeepAwake.on; color: KeepAwake.on ? Theme.accent : Theme.fg }
            }
            Column {
                x: 54
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 54 - 70
                Label { width: parent.width; text: "Keep Awake"; font.weight: Font.Medium; elide: Text.ElideRight }
                Label { width: parent.width; text: KeepAwake.on ? "Screen stays on" : "No dim, lock or sleep"; color: Theme.fgDim; font.pixelSize: 12; elide: Text.ElideRight }
            }
            Switch {
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                checked: KeepAwake.on
                onToggled: KeepAwake.toggle()
            }
        }
    }
}
