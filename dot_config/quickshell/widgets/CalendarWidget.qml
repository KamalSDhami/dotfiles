import QtQuick
import Quickshell
import "../common"

// Small: month. Medium: today plus month. Large: a month you can page through.
// No calendar account or .ics source exists on this machine, so there are no events to list.
Item {
    id: root
    required property var host
    property int page: 0
    readonly property date now: clock.date
    readonly property date shown: new Date(now.getFullYear(), now.getMonth() + (host.size === "l" ? page : 0), 1)

    SystemClock { id: clock; precision: SystemClock.Hours; enabled: root.host.live }

    // small
    Item {
        anchors.fill: parent
        visible: root.host.size === "s"
        Column {
            anchors.centerIn: parent
            spacing: 4
            Label { x: 3; height: 18; text: Qt.formatDate(root.now, "MMMM").toUpperCase(); color: Theme.accent; font.pixelSize: 11; font.weight: Font.Bold }
            MonthGrid { today: root.now; shown: root.shown; cellWidth: Math.floor((root.width - 26) / 7); cellHeight: Math.floor((root.height - 46) / 7) }
        }
    }

    // medium
    Item {
        anchors.fill: parent
        visible: root.host.size === "m"
        Column {
            x: 20; anchors.verticalCenter: parent.verticalCenter
            Label { text: Qt.formatDate(root.now, "dddd").toUpperCase(); color: Theme.accent; font.pixelSize: 12; font.weight: Font.Bold }
            Label { text: root.now.getDate(); font.pixelSize: 60; font.weight: Font.Light; renderType: Text.QtRendering }
            Label { text: Qt.formatDate(root.now, "MMMM yyyy"); color: Theme.fgDim; font.pixelSize: 12 }
        }
        MonthGrid { x: parent.width - width - 14; anchors.verticalCenter: parent.verticalCenter; today: root.now; shown: root.shown; cellWidth: 22; cellHeight: 18 }
    }

    // large
    Item {
        anchors.fill: parent
        visible: root.host.size === "l"
        Label { x: 20; y: 16; height: 26; text: Qt.formatDate(root.shown, "MMMM yyyy"); font.pixelSize: 18; font.weight: Font.DemiBold }
        Row {
            x: parent.width - width - 12; y: 16
            spacing: 2
            Repeater {
                model: [{ i: "caret-left", d: -1 }, { i: "caret-right", d: 1 }]
                Pressable {
                    id: nav
                    required property var modelData
                    width: 26; height: 26
                    pressScale: 0.88
                    onClicked: root.page += modelData.d
                    Rectangle { anchors.fill: parent; radius: 13; color: nav.hovered ? Theme.hoverFill : "transparent" }
                    Icon { anchors.centerIn: parent; name: nav.modelData.i; size: 13; bold: true }
                }
            }
        }
        MonthGrid { x: (parent.width - width) / 2; y: 56; today: root.now; shown: root.shown; cellWidth: Math.floor((root.width - 36) / 7); cellHeight: Math.floor((root.height - 70) / 7); fontSize: 13 }
    }
}
