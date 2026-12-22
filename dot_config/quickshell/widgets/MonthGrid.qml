import QtQuick
import "../common"

// Monday-first month grid with today in the accent colour.
Column {
    id: root
    property date shown: new Date()
    property date today: new Date()
    property real cellWidth: 18
    property real cellHeight: 17
    property int fontSize: 10

    readonly property var cells: {
        const y = shown.getFullYear(), m = shown.getMonth()
        const lead = (new Date(y, m, 1).getDay() + 6) % 7
        const days = new Date(y, m + 1, 0).getDate()
        const out = []
        for (let i = 0; i < Math.ceil((lead + days) / 7) * 7; i++) {
            const d = i - lead + 1
            out.push(d < 1 || d > days ? 0 : d)
        }
        return out
    }
    readonly property bool thisMonth: shown.getFullYear() === today.getFullYear() && shown.getMonth() === today.getMonth()

    Row {
        Repeater {
            model: ["M", "T", "W", "T", "F", "S", "S"]
            Label {
                required property string modelData
                width: root.cellWidth; height: root.cellHeight
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.fgFaint
                font.pixelSize: root.fontSize
                font.weight: Font.DemiBold
            }
        }
    }
    Grid {
        columns: 7
        Repeater {
            model: root.cells
            Item {
                required property int modelData
                required property int index
                readonly property bool isToday: root.thisMonth && modelData === root.today.getDate()
                width: root.cellWidth; height: root.cellHeight
                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(root.cellWidth, root.cellHeight) + (root.fontSize > 11 ? -4 : 0)
                    height: width; radius: width / 2
                    color: parent.isToday ? Theme.accent : "transparent"
                }
                Label {
                    anchors.centerIn: parent
                    text: parent.modelData || ""
                    color: parent.isToday ? Theme.accentFg : parent.index % 7 > 4 ? Theme.fgDim : Theme.fg
                    font.pixelSize: root.fontSize
                    font.weight: parent.isToday ? Font.Bold : Font.Medium
                    font.features: ({ "tnum": 1 })
                }
            }
        }
    }
}
