import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "../common"
import "../services"

// Control Center: glass tiles on the main page, Wi-Fi / Bluetooth / Sound sub-pages that push in from the right.
PanelOverlay {
    id: win
    name: "control"
    panelWidth: 360
    panelHeight: Ui.ccPage === "wifi" ? wifi.implicitHeight : Ui.ccPage === "bluetooth" ? bt.implicitHeight : Ui.ccPage === "sound" ? sound.implicitHeight : mainCol.implicitHeight + Theme.pad * 2
    escapeAction: () => { if (Ui.ccPage !== "") Ui.ccPage = ""; else Ui.close() }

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

    component Slide: Item {
        id: sl
        property string page
        readonly property bool on: Ui.ccPage === page
        width: parent.width
        x: on ? 0 : (page === "" ? -48 : width)
        opacity: on ? 1 : 0
        visible: opacity > 0.01
        Behavior on x { enabled: win.active; NumberAnimation { duration: Theme.reduceMotion ? 0 : 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeDrawer } }
        Behavior on opacity { enabled: win.active; NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
    }

    Item {
        anchors.fill: parent
        clip: true

        // ---------------- main page ----------------
        Slide {
            page: ""
            height: parent.height
            Item {
                id: mainCol
                x: Theme.pad
                y: Theme.pad
                width: parent.width - Theme.pad * 2
                implicitHeight: sliders.y + sliders.height
                readonly property real colW: width - Theme.tileHeight * 2 - Theme.gap * 2
                readonly property real rowH: Theme.tileHeight

                CcTile {
                    x: 0; y: 0
                    width: mainCol.colW
                    glyph: Sys.wifiOn ? Sys.netGlyph : "wifi-slash"
                    title: "Wi-Fi"
                    subtitle: Sys.hasWifi ? Sys.netLabel : "Unavailable"
                    on: Sys.wifiOn
                    available: Sys.hasWifi
                    onToggled: Sys.toggleWifi()
                    onOpened: Ui.ccPage = "wifi"
                }
                CcTile {
                    x: 0; y: mainCol.rowH + Theme.gap
                    width: mainCol.colW
                    glyph: Sys.btGlyph
                    title: "Bluetooth"
                    subtitle: Sys.btPresent ? Sys.btLabel : "Unavailable"
                    on: Sys.btOn
                    available: Sys.btPresent
                    onToggled: Sys.toggleBluetooth()
                    onOpened: Ui.ccPage = "bluetooth"
                }

                Card {
                    id: media
                    x: mainCol.colW + Theme.gap
                    y: 0
                    width: parent.width - x
                    height: mainCol.rowH * 2 + Theme.gap
                    radius: Theme.radiusCard

                    Rectangle {
                        id: art
                        x: 12; y: 12
                        width: 40; height: 40; radius: 10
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
                            name: "music-notes"
                            size: 20
                            filled: true
                            color: Theme.fgDim
                            visible: !win.player || !win.player.trackArtUrl
                        }
                    }
                    Column {
                        x: 12; y: 58
                        width: parent.width - 24
                        Label {
                            width: parent.width
                            text: win.player ? (win.player.trackTitle || win.player.identity) : "Not Playing"
                            elide: Text.ElideRight
                            font.weight: Font.DemiBold
                            color: win.player ? Theme.fg : Theme.fgDim
                        }
                        Label {
                            width: parent.width
                            visible: !!win.player
                            text: win.player ? (win.player.trackArtist || win.player.identity) : ""
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: Theme.fgDim
                        }
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height - 34
                        spacing: 2
                        Repeater {
                            model: [
                                { icon: "skip-back", act: "previous" },
                                { icon: "toggle", act: "toggle" },
                                { icon: "skip-forward", act: "next" }
                            ]
                            delegate: Pressable {
                                id: mb
                                required property var modelData
                                readonly property bool ok: !!win.player && (modelData.act === "previous" ? win.player.canGoPrevious : modelData.act === "next" ? win.player.canGoNext : win.player.canTogglePlaying)
                                width: 32; height: 28
                                enabled: ok
                                opacity: ok ? 1 : 0.35
                                pressScale: 0.88
                                onClicked: {
                                    if (modelData.act === "previous") win.player.previous()
                                    else if (modelData.act === "next") win.player.next()
                                    else win.player.togglePlaying()
                                }
                                Icon {
                                    anchors.centerIn: parent
                                    size: 19
                                    filled: true
                                    name: mb.modelData.icon === "toggle" ? (win.player && win.player.isPlaying ? "pause" : "play") : mb.modelData.icon
                                }
                            }
                        }
                    }
                }

                CcTile {
                    x: 0; y: (mainCol.rowH + Theme.gap) * 2
                    width: mainCol.colW
                    glyph: "moon"
                    title: "Focus"
                    subtitle: Notifs.dnd ? "Do Not Disturb" : "Off"
                    on: Notifs.dnd
                    hasPage: false
                    onToggled: Notifs.toggleDnd()
                }
                CcButton { x: mainCol.colW + Theme.gap; y: (mainCol.rowH + Theme.gap) * 2; glyph: "image"; onClicked: Ui.show("wallpaper") }
                CcButton { x: parent.width - width; y: (mainCol.rowH + Theme.gap) * 2; glyph: "power"; onClicked: Power.openMenu() }

                Column {
                    id: sliders
                    y: (mainCol.rowH + Theme.gap) * 3
                    width: parent.width
                    spacing: Theme.gap

                    Card {
                        width: parent.width
                        height: 72
                        radius: Theme.radiusCard
                        Label { x: 16; y: 10; text: "Display"; font.weight: Font.DemiBold }
                        PillSlider {
                            x: 14; y: 36
                            width: parent.width - 28
                            leftIcon: "sun-dim"
                            rightIcon: "sun"
                            value: Brightness.value
                            onMoved: v => Brightness.set(v)
                        }
                    }

                    Card {
                        width: parent.width
                        height: 72
                        radius: Theme.radiusCard
                        Label {
                            x: 16; y: 10
                            text: "Sound"
                            font.weight: Font.DemiBold
                        }
                        Label {
                            anchors.right: parent.right
                            anchors.rightMargin: 16
                            y: 10
                            width: Math.min(implicitWidth, parent.width - 120)
                            horizontalAlignment: Text.AlignRight
                            text: Audio.deviceName
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: Theme.fgDim
                        }
                        PillSlider {
                            x: 14; y: 36
                            width: parent.width - 28 - 38
                            leftIcon: Audio.muted ? "speaker-x" : "speaker-none"
                            rightIcon: "speaker-high"
                            dim: Audio.muted
                            value: Audio.volume
                            onMoved: v => Audio.setVolume(v)
                            onLeftClicked: Audio.toggleMute()
                        }
                        Pressable {
                            id: outBtn
                            x: parent.width - 14 - 28
                            y: 36
                            width: 28; height: 28
                            pressScale: 0.9
                            onClicked: Ui.ccPage = "sound"
                            Rectangle {
                                anchors.fill: parent
                                radius: 14
                                color: outBtn.pressed ? Theme.alpha(Theme.fg, 0.3) : outBtn.hovered ? Theme.alpha(Theme.fg, 0.24) : Theme.alpha(Theme.fg, 0.16)
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }
                            Icon {
                                anchors.centerIn: parent
                                name: Sound.glyph(Audio.sink || ({}))
                                size: 15
                            }
                        }
                    }

                    Pressable {
                        id: settingsBtn
                        width: parent.width
                        height: 36
                        onClicked: { Ui.close(); Quickshell.execDetached([Theme.bin + "/hypr-settings", "open"]) }
                        Card { anchors.fill: parent; radius: height / 2; hovered: settingsBtn.hovered }
                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Icon { anchors.verticalCenter: parent.verticalCenter; name: "gear"; size: 15 }
                            Label { text: "System Settings…"; font.pixelSize: 12; font.weight: Font.Medium }
                        }
                    }
                }
            }
        }

        Slide { id: wifiSlide; page: "wifi"; height: parent.height; WifiPage { id: wifi; width: parent.width } }
        Slide { id: btSlide; page: "bluetooth"; height: parent.height; BluetoothPage { id: bt; width: parent.width } }
        Slide { id: soundSlide; page: "sound"; height: parent.height; SoundPage { id: sound; width: parent.width } }
    }
}
