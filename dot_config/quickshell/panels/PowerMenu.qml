import QtQuick
import "../common"
import "../services"

// Power menu overlay (SUPER+SHIFT+E). Arrow keys / Tab / 1-5 choose, Enter picks, Escape backs out.
// Restart, Shut Down and Log Out ask for a second confirmation.
ModalOverlay {
    id: win
    name: "power"
    dim: 0.5

    property int index: 2
    readonly property var actions: Power.actions
    readonly property var pending: Power.pending !== "" ? Power.find(Power.pending) : null
    property int confirmIndex: 1

    escapeAction: () => { if (pending) Power.pending = ""; else Ui.close() }

    onActiveChanged: if (active) { index = Power.pending !== "" ? actions.findIndex(a => a.id === Power.pending) : 0; confirmIndex = 1 }
    onPendingChanged: confirmIndex = 1

    function pick(i) {
        const a = actions[i]
        if (a.confirm) Power.pending = a.id
        else Power.run(a.id)
    }

    onKeyPressed: e => {
        const n = actions.length
        if (pending) {
            if (e.key === Qt.Key_Left || e.key === Qt.Key_Right || e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) confirmIndex = confirmIndex === 0 ? 1 : 0
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) { if (confirmIndex === 1) Power.run(pending.id); else Power.pending = "" }
            else return
            e.accepted = true
            return
        }
        if (e.key === Qt.Key_Right || e.key === Qt.Key_Down || (e.key === Qt.Key_Tab && !(e.modifiers & Qt.ShiftModifier))) index = (index + 1) % n
        else if (e.key === Qt.Key_Left || e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) index = (index + n - 1) % n
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) pick(index)
        else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_5) { index = e.key - Qt.Key_1; pick(index) }
        else if (e.key === Qt.Key_Home) index = 0
        else if (e.key === Qt.Key_End) index = n - 1
        else return
        e.accepted = true
    }

    // ---------------- the five buttons ----------------
    Item {
        id: grid
        anchors.centerIn: parent
        width: row.width
        height: row.height + 40
        opacity: win.pending ? 0 : 1
        visible: opacity > 0.01
        scale: win.pending ? 0.96 : 1
        Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

        Row {
            id: row
            spacing: 18
            Repeater {
                model: win.actions
                delegate: Item {
                    id: btn
                    required property var modelData
                    required property int index
                    readonly property bool sel: win.index === index
                    width: 112
                    height: 138

                    // staggered entrance, each button a little after the last
                    property real enter: win.reveal
                    opacity: Math.max(0, Math.min(1, (win.reveal * 1.4 - index * 0.06)))
                    scale: 0.92 + 0.08 * opacity

                    Rectangle {
                        id: face
                        width: 112
                        height: 112
                        radius: 30
                        color: btn.sel ? Theme.alpha(Theme.fg, area.pressed ? 0.3 : 0.24) : Theme.alpha(Theme.fg, 0.13)
                        border.width: 1
                        border.color: btn.sel ? Theme.alpha(Theme.fg, 0.4) : Theme.alpha(Theme.fg, 0.14)
                        scale: area.pressed ? 0.95 : btn.sel ? 1.04 : 1
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Behavior on border.color { ColorAnimation { duration: 120 } }
                        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            gradient: Gradient {
                                GradientStop { position: 0; color: Theme.alpha(Theme.fg, 0.1) }
                                GradientStop { position: 0.6; color: Theme.alpha(Theme.fg, 0) }
                            }
                        }
                        Icon {
                            anchors.centerIn: parent
                            name: btn.modelData.icon
                            size: 42
                            filled: btn.sel
                            color: btn.modelData.confirm && btn.sel ? Theme.fg : Theme.fg
                        }
                    }
                    Label {
                        y: 120
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: btn.modelData.label
                        font.pixelSize: 14
                        font.weight: btn.sel ? Font.DemiBold : Font.Medium
                        color: btn.sel ? Theme.fg : Theme.alpha(Theme.fg, 0.75)
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: win.index = btn.index
                        onClicked: { win.index = btn.index; win.pick(btn.index) }
                    }
                }
            }
        }
        Label {
            anchors.top: row.bottom
            anchors.topMargin: 18
            anchors.horizontalCenter: parent.horizontalCenter
            text: "←  →  to choose      ⏎  to select      esc  to cancel"
            font.pixelSize: 12
            color: Theme.alpha(Theme.fg, 0.45)
        }
    }

    // ---------------- confirm step ----------------
    Glass {
        id: dialog
        anchors.centerIn: parent
        width: 340
        height: 214
        radius: 26
        fill: Theme.glassHigh
        opacity: win.pending ? 1 : 0
        visible: opacity > 0.01
        scale: win.pending ? 1 : 0.94
        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

        readonly property var a: win.pending || Power.find("shutdown")

        Rectangle {
            id: badge
            anchors.horizontalCenter: parent.horizontalCenter
            y: 22
            width: 52; height: 52; radius: 26
            color: Theme.alpha(Theme.fg, 0.14)
            Icon { anchors.centerIn: parent; name: dialog.a.icon; size: 26; filled: true }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 86
            text: dialog.a.ask || ""
            font.pixelSize: 17
            font.weight: Font.Bold
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 111
            text: "Unsaved work in open apps will be lost."
            font.pixelSize: 12
            color: Theme.fgDim
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 152
            spacing: 10
            Repeater {
                model: [{ t: "Cancel", danger: false }, { t: dialog.a.verb || "", danger: true }]
                delegate: Pressable {
                    id: cb
                    required property var modelData
                    required property int index
                    readonly property bool sel: win.confirmIndex === index
                    width: 140; height: 38
                    pressScale: 0.96
                    onHoveredChanged: if (hovered) win.confirmIndex = index
                    onClicked: index === 1 ? Power.run(win.pending.id) : (Power.pending = "")
                    Rectangle {
                        anchors.fill: parent
                        radius: 19
                        color: modelData.danger ? (cb.pressed ? Qt.darker(Theme.error, 1.2) : Theme.error)
                             : cb.pressed ? Theme.alpha(Theme.fg, 0.3) : Theme.alpha(Theme.fg, cb.sel ? 0.22 : 0.14)
                        border.width: cb.sel ? 2 : 0
                        border.color: Theme.alpha(Theme.fg, 0.55)
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }
                    Label {
                        anchors.centerIn: parent
                        text: modelData.t
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: modelData.danger ? Theme.errorFg : Theme.fg
                    }
                }
            }
        }
    }
}
