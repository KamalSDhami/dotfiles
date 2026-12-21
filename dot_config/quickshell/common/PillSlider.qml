import QtQuick

// Control Center slider: slim track, knob, small icon at each end. Tracks the pointer 1:1.
Item {
    id: root
    property real value: 0
    property string leftIcon
    property string rightIcon
    property bool dim: false
    signal moved(real v)
    signal leftClicked()
    implicitHeight: 26

    property real shown: value
    Binding { target: root; property: "shown"; value: root.value; when: !area.pressed }

    readonly property real trackX: leftIcon ? 28 : 0
    readonly property real trackW: width - trackX - (rightIcon ? 28 : 0)

    Pressable {
        id: left
        visible: root.leftIcon !== ""
        width: 24; height: parent.height
        pressScale: 0.88
        onClicked: root.leftClicked()
        Icon { anchors.centerIn: parent; name: root.leftIcon; size: 16; color: Theme.fgDim; filled: false }
    }
    Icon {
        visible: root.rightIcon !== ""
        x: parent.width - 20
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
                width: Math.max(height, (parent.width - knob.width) * Math.max(0, Math.min(1, root.shown)) + knob.width / 2)
                radius: 3
                color: root.dim ? Theme.alpha(Theme.fg, 0.4) : Theme.fg
                Behavior on width { enabled: !area.pressed; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            }
        }
        Rectangle {
            id: knob
            width: area.pressed ? 22 : 20
            height: width
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: (track.width - 20) * Math.max(0, Math.min(1, root.shown)) - (width - 20) / 2
            color: "#ffffff"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.16)
            Behavior on width { NumberAnimation { duration: 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Behavior on x { enabled: !area.pressed; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function set(mx) {
                const v = Math.max(0, Math.min(1, (mx - 10) / (track.width - 20)))
                root.shown = v
                root.moved(v)
            }
            onPressed: m => set(m.x)
            onPositionChanged: m => { if (pressed) set(m.x) }
        }
    }
}
