import QtQuick
import Quickshell
import "../common"
import "../services"

PanelOverlay {
    id: win
    name: "notifications"
    panelWidth: 392
    panelHeight: (screen ? screen.height : 768) - Theme.barHeight - 14

    onActiveChanged: if (active) Notifs.markSeen()
    Connections {
        target: Notifs.history
        function onCountChanged() { if (win.active) Notifs.markSeen() }
    }

    Glass { anchors.fill: parent }

    // ---------------- calendar ----------------
    Item {
        id: cal
        x: 16
        y: 14
        width: parent.width - 32
        height: 24 + 6 + 18 + 6 * 29 + 4

        property date shown: new Date()
        readonly property var today: new Date()
        readonly property var cells: {
            const y = shown.getFullYear(), m = shown.getMonth()
            const lead = (new Date(y, m, 1).getDay() + 6) % 7
            const out = []
            for (let i = 0; i < 42; i++) {
                const d = new Date(y, m, 1 - lead + i)
                out.push({ day: d.getDate(), inMonth: d.getMonth() === m,
                           today: d.getFullYear() === today.getFullYear() && d.getMonth() === today.getMonth() && d.getDate() === today.getDate() })
            }
            return out
        }
        function shift(by) { shown = new Date(shown.getFullYear(), shown.getMonth() + by, 1) }

        Text {
            text: Qt.formatDateTime(cal.shown, "MMMM yyyy")
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.weight: Font.Bold
            font.letterSpacing: -0.2
        }
        Row {
            anchors.right: parent.right
            spacing: 2
            Repeater {
                model: [{ i: "actions/go-previous-symbolic", d: -1 }, { i: "actions/go-next-symbolic", d: 1 }]
                delegate: Pressable {
                    id: nav
                    required property var modelData
                    width: 26; height: 24
                    onClicked: cal.shift(modelData.d)
                    Rectangle { anchors.fill: parent; radius: 7; color: nav.pressed ? Theme.pressFill : nav.hovered ? Theme.hoverFill : "transparent" }
                    Icon { anchors.centerIn: parent; name: nav.modelData.i; size: 13 }
                }
            }
        }
        Row {
            y: 30
            Repeater {
                model: ["M", "T", "W", "T", "F", "S", "S"]
                Text {
                    required property string modelData
                    width: cal.width / 7
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Theme.alpha(Theme.fgDim, 0.8)
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }
        Grid {
            y: 52
            columns: 7
            Repeater {
                model: cal.cells
                Item {
                    required property var modelData
                    width: cal.width / 7
                    height: 29
                    Rectangle {
                        anchors.centerIn: parent
                        width: 25; height: 25; radius: 12.5
                        color: modelData.today ? Theme.primary : "transparent"
                    }
                    Text {
                        anchors.centerIn: parent
                        text: modelData.day
                        color: modelData.today ? Theme.primaryFg : modelData.inMonth ? Theme.fg : Theme.alpha(Theme.fgDim, 0.4)
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.weight: modelData.today ? Font.Bold : Font.Normal
                    }
                }
            }
        }
    }

    Rectangle {
        id: sep
        x: 16
        y: cal.y + cal.height + 8
        width: parent.width - 32
        height: 1
        color: Theme.hairline
    }

    // ---------------- header ----------------
    Item {
        id: header
        x: 16
        y: sep.y + 12
        width: parent.width - 32
        height: 28

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.weight: Font.Bold
            font.letterSpacing: -0.2
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Pressable {
                id: dndBtn
                width: 28; height: 26
                onClicked: Notifs.toggleDnd()
                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: Notifs.dnd ? Theme.primary : dndBtn.pressed ? Theme.pressFill : dndBtn.hovered ? Theme.hoverFill : Theme.alpha(Theme.fg, 0.08)
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Icon { anchors.centerIn: parent; name: "status/weather-clear-night-symbolic"; size: 14; color: Notifs.dnd ? Theme.primaryFg : Theme.fg }
            }
            Pressable {
                id: clearBtn
                width: clearLabel.implicitWidth + 22
                height: 26
                opacity: Notifs.count > 0 ? 1 : 0.4
                enabled: Notifs.count > 0
                onClicked: Notifs.clearAll()
                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: clearBtn.pressed ? Theme.pressFill : clearBtn.hovered ? Theme.hoverFill : Theme.alpha(Theme.fg, 0.08)
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Text {
                    id: clearLabel
                    anchors.centerIn: parent
                    text: "Clear All"
                    color: Theme.fg
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }
    }

    // ---------------- list ----------------
    ListView {
        id: list
        x: 16
        y: header.y + header.height + 10
        width: parent.width - 32
        height: parent.height - y - 14
        clip: true
        spacing: 8
        model: Notifs.history
        boundsBehavior: Flickable.StopAtBounds

        add: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                NumberAnimation { property: "x"; from: 40; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            }
        }
        remove: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; to: 0; duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                NumberAnimation { property: "x"; to: 100; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            }
        }
        displaced: Transition {
            NumberAnimation { properties: "y"; duration: 280; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { properties: "opacity,scale"; to: 1; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        }

        delegate: Item {
            id: row
            required property var model
            width: 360
            height: card.implicitHeight
            NotificationCard {
                id: card
                n: row.model
                inCenter: true
                onDismissed: Notifs.forget(row.model.uid, false)
            }
        }

        Column {
            anchors.centerIn: parent
            visible: Notifs.count === 0
            spacing: 8
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "legacy/preferences-system-notifications-symbolic"
                size: 34
                color: Theme.alpha(Theme.fgDim, 0.5)
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "No Notifications"
                color: Theme.fgDim
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }
    }
}
