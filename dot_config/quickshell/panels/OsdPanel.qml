import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// Volume / brightness / mic OSD: a frosted pill, centred low on the focused screen.
// Appears at once (response), fades out slowly, never takes input or focus.
PanelWindow {
    id: win

    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    readonly property bool active: Osd.shown && onThisScreen
    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: win.active ? 140 : 320
            easing.type: Easing.BezierSpline
            easing.bezierCurve: win.active ? Theme.easeOut : Theme.easeInOut
        }
    }

    visible: reveal > 0.001
    color: "transparent"
    anchors.bottom: true
    margins.bottom: 36
    implicitWidth: 396
    implicitHeight: 146
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "qs-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    readonly property bool off: Osd.muted
    readonly property string glyph: {
        if (Osd.kind === "brightness") return Osd.level < 0.4 ? "sun-dim" : "sun"
        if (Osd.kind === "mic") return Osd.muted ? "microphone-slash" : "microphone"
        if (Osd.muted || Osd.level <= 0.001) return "speaker-x"
        return Osd.level < 0.5 ? "speaker-low" : "speaker-high"
    }
    readonly property string caption: {
        if (Osd.kind === "mic") return Osd.muted ? "Mic Off" : "Mic On"
        if (Osd.muted) return "Mute"
        return Math.round(Osd.level * 100) + "%"
    }

    Item {
        id: pill
        x: 48
        y: 40
        width: 300
        height: 58
        opacity: win.reveal
        scale: 0.94 + 0.06 * (Theme.reduceMotion ? 1 : win.reveal)
        transformOrigin: Item.Bottom
        transform: Translate { y: Theme.reduceMotion ? 0 : 10 * (1 - win.reveal) }

        Glass {
            anchors.fill: parent
            radius: height / 2
            fill: Theme.glassHigh
            elevation: 1
        }

        Icon {
            id: ico
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            size: 22
            name: win.glyph
            color: win.off ? Theme.fgDim : Theme.fg
        }

        Rectangle {
            id: track
            anchors.left: ico.right
            anchors.leftMargin: 16
            anchors.right: label.left
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            height: 8
            radius: 4
            color: Theme.alpha(Theme.fg, 0.2)

            Rectangle {
                height: parent.height
                radius: 4
                width: Math.max(win.off ? 0 : height, parent.width * (win.off ? 0 : Osd.level))
                color: Theme.alpha(Theme.fg, 0.95)
                Behavior on width {
                    enabled: Osd.sameKind
                    NumberAnimation { duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                }
            }
        }

        Label {
            id: label
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            width: 44
            horizontalAlignment: Text.AlignRight
            text: win.caption
            font.pixelSize: 13
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
            color: win.off ? Theme.fgDim : Theme.fg
        }
    }
}
