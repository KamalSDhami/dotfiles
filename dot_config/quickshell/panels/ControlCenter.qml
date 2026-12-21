import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "../common"
import "../services"

PanelOverlay {
    id: win
    name: "control"
    panelWidth: 344
    panelHeight: col.implicitHeight + 24

    onActiveChanged: Brightness.watch = active

    readonly property var player: {
        let first = null
        for (const p of Mpris.players.values) {
            if (p.isPlaying) return p
            if (!first) first = p
        }
        return first
    }

    Glass { anchors.fill: parent }

    Column {
        id: col
        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        Row {
            width: parent.width
            spacing: 8
            Tile {
                width: (parent.width - 8) / 2
                iconName: Sys.netIcon
                title: "Wi-Fi"
                subtitle: Sys.hasWifi ? Sys.netLabel : "Unavailable"
                on: Sys.wifiOn
                available: Sys.hasWifi
                onClicked: Sys.toggleWifi()
            }
            Tile {
                width: (parent.width - 8) / 2
                iconName: Sys.btIcon
                title: "Bluetooth"
                subtitle: Sys.btPresent ? Sys.btLabel : "Unavailable"
                on: Sys.btOn
                available: Sys.btPresent
                onClicked: Sys.toggleBluetooth()
            }
        }

        Row {
            width: parent.width
            spacing: 8
            Tile {
                width: (parent.width - 8) / 2
                iconName: "status/weather-clear-night-symbolic"
                title: "Do Not Disturb"
                subtitle: Notifs.dnd ? "On" : "Off"
                on: Notifs.dnd
                onClicked: Notifs.toggleDnd()
            }
            Tile {
                width: (parent.width - 8) / 2
                iconName: "legacy/preferences-desktop-wallpaper-symbolic"
                title: "Wallpaper"
                subtitle: "Choose…"
                onClicked: Ui.show("wallpaper")
            }
        }

        Rectangle {
            width: parent.width
            height: 66
            radius: Theme.radiusCard
            color: Theme.card
            Text {
                x: 14; y: 9
                text: "Display"
                color: Theme.fg
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            PillSlider {
                x: 12; y: 28
                width: parent.width - 24
                iconName: "status/display-brightness-symbolic"
                value: Brightness.value
                onMoved: v => Brightness.set(v)
            }
        }

        Rectangle {
            width: parent.width
            height: 66
            radius: Theme.radiusCard
            color: Theme.card
            Text {
                x: 14; y: 9
                width: parent.width - 28
                text: Audio.deviceName ? "Sound  ·  " + Audio.deviceName : "Sound"
                elide: Text.ElideRight
                color: Theme.fg
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            PillSlider {
                x: 12; y: 28
                width: parent.width - 24
                iconName: Audio.iconName
                dim: Audio.muted
                value: Audio.volume
                onMoved: v => Audio.setVolume(v)
                onIconClicked: Audio.toggleMute()
            }
        }

        Rectangle {
            width: parent.width
            height: 78
            radius: Theme.radiusCard
            color: Theme.card

            Rectangle {
                id: art
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 54
                height: 54
                radius: 10
                color: Theme.alpha(Theme.fg, 0.12)
                clip: true
                Image {
                    anchors.fill: parent
                    source: win.player ? win.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                Icon {
                    anchors.centerIn: parent
                    name: "mimetypes/audio-x-generic-symbolic"
                    size: 22
                    color: Theme.fgDim
                    visible: !win.player || !win.player.trackArtUrl
                }
            }
            Column {
                anchors.left: art.right
                anchors.leftMargin: 11
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.top: parent.top
                anchors.topMargin: 11
                spacing: 1
                Text {
                    width: parent.width
                    text: win.player ? (win.player.trackTitle || win.player.identity) : "Not Playing"
                    elide: Text.ElideRight
                    color: win.player ? Theme.fg : Theme.fgDim
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: win.player ? (win.player.trackArtist || win.player.identity) : "Open a music or video app"
                    elide: Text.ElideRight
                    color: Theme.fgDim
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
            }
            Row {
                anchors.left: art.right
                anchors.leftMargin: 8
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 6
                spacing: 4
                Repeater {
                    model: [
                        { icon: "actions/media-skip-backward-symbolic", act: "previous" },
                        { icon: "toggle", act: "toggle" },
                        { icon: "actions/media-skip-forward-symbolic", act: "next" }
                    ]
                    delegate: Pressable {
                        id: mb
                        required property var modelData
                        readonly property bool ok: !!win.player && (modelData.act === "previous" ? win.player.canGoPrevious : modelData.act === "next" ? win.player.canGoNext : win.player.canTogglePlaying)
                        width: 34
                        height: 28
                        enabled: ok
                        opacity: ok ? 1 : 0.35
                        onClicked: {
                            if (modelData.act === "previous") win.player.previous()
                            else if (modelData.act === "next") win.player.next()
                            else win.player.togglePlaying()
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: mb.pressed ? Theme.pressFill : mb.hovered ? Theme.hoverFill : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }
                        Icon {
                            anchors.centerIn: parent
                            size: 16
                            name: mb.modelData.icon === "toggle"
                                ? (win.player && win.player.isPlaying ? "actions/media-playback-pause-symbolic" : "actions/media-playback-start-symbolic")
                                : mb.modelData.icon
                        }
                    }
                }
            }
        }

        Row {
            visible: Sys.hasBattery
            spacing: 6
            leftPadding: 4
            height: visible ? 18 : 0
            Icon { anchors.verticalCenter: parent.verticalCenter; name: Sys.batteryIcon; size: 14; color: Theme.fgDim }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Sys.batteryLabel
                color: Theme.fgDim
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }
        }
    }
}
