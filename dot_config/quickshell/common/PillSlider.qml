import QtQuick

// macOS Control Center slider: fat pill, icon inside the fill. Tracks the pointer 1:1.
Item {
    id: root
    property real value: 0
    property string iconName
    property bool dim: false
    signal moved(real v)
    signal iconClicked()
    implicitHeight: 34

    readonly property bool dragging: area.pressed
    property real shown: value
    Binding { target: root; property: "shown"; value: root.value; when: !area.pressed }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Theme.alpha(Theme.fg, 0.14)
        clip: true
        Rectangle {
            id: fill
            height: parent.height
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, root.shown)))
            radius: height / 2
            color: root.dim ? Theme.alpha(Theme.fg, 0.35) : Theme.primary
            Behavior on width { enabled: !area.pressed; NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Behavior on color { ColorAnimation { duration: 160 } }
        }
    }
    Icon {
        x: 9
        anchors.verticalCenter: parent.verticalCenter
        name: root.iconName
        size: 16
        color: root.shown > 0.08 && !root.dim ? Theme.primaryFg : Theme.fgDim
    }
    MouseArea {
        id: iconArea
        x: 0
        width: root.height
        height: root.height
        cursorShape: Qt.PointingHandCursor
        onClicked: root.iconClicked()
    }
    MouseArea {
        id: area
        x: root.height
        width: root.width - root.height
        height: root.height
        cursorShape: Qt.PointingHandCursor
        function set(mx) {
            const v = Math.max(0, Math.min(1, (mx + root.height) / root.width))
            root.shown = v
            root.moved(v)
        }
        onPressed: m => set(m.x)
        onPositionChanged: m => { if (pressed) set(m.x) }
    }
}
