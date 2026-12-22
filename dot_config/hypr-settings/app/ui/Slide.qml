import QtQuick
import QtQuick.Effects
import "../common"

// Settings slider: accent fill, white knob. moved() follows the pointer, committed() fires on release.
Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 1
    property real step: 0.01
    signal moved(real v)
    signal committed(real v)
    implicitWidth: 200
    implicitHeight: 26
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

    property real shown: value
    Binding { target: root; property: "shown"; value: root.value; when: !area.pressed && !wheelDone.running }
    readonly property real frac: Math.max(0, Math.min(1, (shown - from) / (to - from)))

    function snap(v) { return Number(Math.max(from, Math.min(to, Math.round(v / step) * step)).toFixed(4)) }

    Rectangle {
        id: rail
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 5
        radius: 3
        color: Theme.alpha(Theme.fg, 0.18)
        Rectangle { height: parent.height; radius: 3; width: 9 + (parent.width - 18) * root.frac; color: Theme.accent }
    }
    Rectangle {
        width: area.pressed ? 24 : 18
        height: 16
        radius: 8
        anchors.verticalCenter: parent.verticalCenter
        x: (root.width - 18) * root.frac - (width - 18) / 2
        color: "#ffffff"
        layer.enabled: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Qt.rgba(0, 0, 0, 0.30); shadowBlur: 0.3; shadowVerticalOffset: 1 }
        Behavior on width { NumberAnimation { duration: 110 } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function at(x) {
            const v = root.snap(root.from + (x - 9) / (width - 18) * (root.to - root.from))
            if (v !== root.shown) { root.shown = v; root.moved(v) }
        }
        onPressed: m => at(m.x)
        onPositionChanged: m => { if (pressed) at(m.x) }
        onReleased: root.committed(root.shown)
        onWheel: w => {
            if (!w.angleDelta.y) return
            root.shown = root.snap(root.shown + (w.angleDelta.y > 0 ? 1 : -1) * Math.max(root.step, (root.to - root.from) / 40))
            root.moved(root.shown)
            wheelDone.restart()
        }
    }
    Timer { id: wheelDone; interval: 350; onTriggered: root.committed(root.shown) }
}
