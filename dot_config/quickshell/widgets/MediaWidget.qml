import QtQuick
import Quickshell.Widgets
import Quickshell.Services.Mpris
import "../common"

// Now Playing over MPRIS.
Item {
    id: root
    required property var host
    readonly property bool small: host.size === "s"
    // medium: the art fills the card's height, the text column starts after it
    readonly property real textX: height - 2
    readonly property real textW: width - textX - 16
    readonly property real dy: (height - 152) / 2
    readonly property var player: {
        let first = null
        for (const p of Mpris.players.values) {
            if (p.isPlaying) return p
            if (!first && p.trackTitle) first = p
        }
        return first
    }

    // MPRIS does not signal the position; re-read it once a second while it moves and is on screen
    Timer {
        interval: 1000; repeat: true
        running: root.host.live && !root.small && !!root.player && root.player.isPlaying
        onTriggered: root.player.positionChanged()
    }

    component Control: Pressable {
        id: control
        property string icon
        property bool able: true
        width: 32; height: 32
        pressScale: 0.86
        enabled: able
        opacity: able ? 1 : 0.35
        Rectangle { anchors.fill: parent; radius: 16; color: control.hovered ? Theme.hoverFill : "transparent" }
        Icon { anchors.centerIn: parent; name: control.icon; size: 18; filled: true }
    }

    ClippingRectangle {
        id: art
        x: 16; y: 16
        width: root.small ? 56 : root.height - 32
        height: width
        radius: root.small ? 10 : 14
        color: Theme.alpha(Theme.fg, 0.10)
        Icon { anchors.centerIn: parent; visible: cover.status !== Image.Ready; name: "music-notes"; size: root.small ? 24 : 40; color: Theme.fgDim; filled: true }
        Image {
            id: cover
            anchors.fill: parent
            source: root.player ? root.player.trackArtUrl : ""
            sourceSize: Qt.size(240, 240)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    Column {
        x: root.small ? 16 : root.textX
        y: root.small ? parent.height - height - 16 : 22 + root.dy
        width: root.small ? parent.width - 32 : root.textW
        spacing: 2
        Label { width: parent.width; elide: Text.ElideRight; text: root.player ? (root.player.trackTitle || root.player.identity) : "Not Playing"; font.weight: Font.DemiBold; color: root.player ? Theme.fg : Theme.fgDim }
        Label { width: parent.width; elide: Text.ElideRight; text: root.player ? (root.player.trackArtist || root.player.identity) : "Play something to control it here"; font.pixelSize: 11; color: Theme.fgDim; wrapMode: Text.NoWrap }
    }

    Control {
        visible: root.small && !!root.player
        x: parent.width - width - 12; y: 28
        icon: root.player && root.player.isPlaying ? "pause" : "play"
        able: !!root.player && root.player.canTogglePlaying
        onClicked: root.player.togglePlaying()
    }

    Rectangle {
        visible: !root.small && !!root.player && root.player.lengthSupported && root.player.length > 0
        x: root.textX; y: 76 + root.dy
        width: root.textW; height: 4; radius: 2
        color: Theme.alpha(Theme.fg, 0.16)
        Rectangle {
            width: root.player && root.player.length > 0 ? parent.width * Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0
            height: 4; radius: 2
            color: Theme.alpha(Theme.fg, 0.85)
        }
    }

    Row {
        visible: !root.small
        x: root.textX + (root.textW - width) / 2; y: 94 + root.dy
        spacing: 14
        Control { icon: "skip-back"; able: !!root.player && root.player.canGoPrevious; onClicked: root.player.previous() }
        Control { icon: root.player && root.player.isPlaying ? "pause" : "play"; able: !!root.player && root.player.canTogglePlaying; onClicked: root.player.togglePlaying() }
        Control { icon: "skip-forward"; able: !!root.player && root.player.canGoNext; onClicked: root.player.next() }
    }
}
