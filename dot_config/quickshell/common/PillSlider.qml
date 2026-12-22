import QtQuick
import QtQuick.Effects

// Control Center slider (macOS Tahoe): thin rail, white fill, a small knob that appears on hover or drag.
// Tracks the pointer 1:1 and keeps the offset from where the knob was grabbed. The mouse wheel steps 5%.
Item {
    id: root
    property real value: 0
    property string leftIcon
    property string rightIcon
    property bool dim: false
    signal moved(real v)
    signal leftClicked()
    implicitHeight: 28

    property real shown: value
    Binding { target: root; property: "shown"; value: root.value; when: !area.pressed }

    readonly property real trackX: leftIcon ? 30 : 0
    readonly property real trackW: width - trackX - (rightIcon ? 30 : 0)
    readonly property real knobW: 20

    Pressable {
        id: left
        visible: root.leftIcon !== ""
        width: 26; height: parent.height
        pressScale: 0.88
        onClicked: root.leftClicked()
        Icon { anchors.centerIn: parent; name: root.leftIcon; size: 16; color: Theme.fgDim; filled: false }
    }
    Icon {
        visible: root.rightIcon !== ""
        x: parent.width - 22
        anchors.verticalCenter: parent.verticalCenter
        name: root.rightIcon
        size: 16
        color: Theme.fgDim
    }

    Item {
        id: track
        x: root.trackX
        width: root.trackW
        height: parent.height
        Rectangle {
            id: rail
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: Theme.alpha(Theme.fg, 0.2)
            Rectangle {
                height: parent.height
                width: Math.max(height, (parent.width - root.knobW) * Math.max(0, Math.min(1, root.shown)) + root.knobW / 2)
                radius: 3
                color: root.dim ? Theme.alpha(Theme.fg, 0.4) : Theme.alpha(Theme.fg, 0.95)
                Behavior on width { enabled: !area.pressed; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
        }
        Rectangle {
            id: knob
            width: area.pressed ? 24 : root.knobW
            height: 14
            radius: 7
            anchors.verticalCenter: parent.verticalCenter
            x: (track.width - root.knobW) * Math.max(0, Math.min(1, root.shown)) - (width - root.knobW) / 2
            color: "#ffffff"
            opacity: area.pressed || area.containsMouse ? 1 : 0
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Qt.rgba(0, 0, 0, 0.30)
                shadowBlur: 0.3
                shadowVerticalOffset: 1
            }
            Behavior on opacity { NumberAnimation { duration: 120 } }
            Behavior on width { NumberAnimation { duration: 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Behavior on x { enabled: !area.pressed; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            property real grab: 0
            function set(mx) {
                const v = Math.max(0, Math.min(1, (mx - grab - root.knobW / 2) / (track.width - root.knobW)))
                root.shown = v
                root.moved(v)
            }
            onPressed: m => {
                const kc = knob.x + knob.width / 2
                grab = Math.abs(m.x - kc) <= 14 ? m.x - kc : 0
                set(m.x)
            }
            onPositionChanged: m => { if (pressed) set(m.x) }
            onWheel: w => {
                const v = Math.max(0, Math.min(1, root.shown + (w.angleDelta.y > 0 ? 0.05 : -0.05)))
                root.shown = v
                root.moved(v)
            }
        }
    }
}
