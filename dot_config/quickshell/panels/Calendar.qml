import QtQuick
import "../common"

// Month grid card at the bottom of the Notification Center.
Glass {
    id: cal
    radius: Theme.radiusCard
    fill: Theme.glassHigh
    elevation: 1
    implicitHeight: 14 + 26 + 6 + 18 + 6 * 28 + 10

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

    Label {
        x: 16; y: 14
        height: 26
        text: Qt.formatDateTime(cal.shown, "MMMM yyyy")
        font.pixelSize: 15
        font.weight: Font.DemiBold
    }
    Row {
        x: parent.width - width - 10
        y: 14
        spacing: 2
        Repeater {
            model: [{ i: "caret-left", d: -1 }, { i: "caret-right", d: 1 }]
            delegate: Pressable {
                id: nav
                required property var modelData
                width: 26; height: 26
                pressScale: 0.88
                onClicked: cal.shift(modelData.d)
                Rectangle { anchors.fill: parent; radius: 13; color: nav.pressed ? Theme.pressFill : nav.hovered ? Theme.hoverFill : "transparent" }
                Icon { anchors.centerIn: parent; name: nav.modelData.i; size: 13; bold: true }
            }
        }
    }
    Row {
        x: 10
        y: 46
        Repeater {
            model: ["M", "T", "W", "T", "F", "S", "S"]
            Label {
                required property string modelData
                width: (cal.width - 20) / 7
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.fgFaint
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
    }
    Grid {
        x: 10
        y: 70
        columns: 7
        Repeater {
            model: cal.cells
            Item {
                required property var modelData
                width: (cal.width - 20) / 7
                height: 28
                Rectangle {
                    anchors.centerIn: parent
                    width: 24; height: 24; radius: 12
                    color: modelData.today ? Theme.accent : "transparent"
                }
                Label {
                    anchors.centerIn: parent
                    text: modelData.day
                    color: modelData.today ? Theme.accentFg : modelData.inMonth ? Theme.fg : Theme.alpha(Theme.fgDim, 0.4)
                    font.pixelSize: 12
                    font.weight: modelData.today ? Font.DemiBold : Font.Normal
                    font.features: ({ "tnum": 1 })
                }
            }
        }
    }
}
