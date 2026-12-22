import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"
import Quickshell.Widgets

Item {
    id: page
    property string mood: ""
    readonly property var shown: Wallpapers.items.filter(w => mood === "" || w.mood === mood)
    Component.onCompleted: Wallpapers.reload()

    Item {
        id: bar
        x: 22; y: 6
        width: parent.width - 44
        height: 30
        Segmented {
            segment: Math.min(84, (bar.width - 100) / Math.max(1, options.length))
            options: [{ id: "", label: "All" }].concat(Wallpapers.moods.map(m => ({ id: m, label: m.charAt(0).toUpperCase() + m.slice(1) })))
            current: page.mood
            onPicked: id => page.mood = id
        }
        Row {
            anchors.right: parent.right
            height: parent.height
            Btn { text: "Random"; primary: true; onClicked: Wallpapers.random(page.mood) }
        }
    }

    GridView {
        id: grid
        x: 17
        anchors.top: bar.bottom
        anchors.topMargin: 10
        anchors.bottom: parent.bottom
        width: parent.width - 34
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        readonly property int columns: 3
        cellWidth: Math.floor(width / columns)
        cellHeight: Math.round(cellWidth * 0.5625) + 14
        model: page.shown
        delegate: Item {
            id: cell
            required property var modelData
            readonly property bool on: Wallpapers.current === modelData.path
            width: grid.cellWidth
            height: grid.cellHeight
            Pressable {
                anchors.fill: parent
                anchors.margins: 5
                onClicked: Wallpapers.apply(cell.modelData.path)
                ClippingRectangle {
                    anchors.fill: parent
                    radius: 12
                    color: Theme.alpha(Theme.fg, 0.08)
                    Image { anchors.fill: parent; source: "file://" + encodeURI(cell.modelData.thumb); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: 15
                    color: "transparent"
                    border.width: cell.on ? 3 : 1
                    border.color: cell.on ? Theme.accent : Theme.alpha(Theme.fg, parent.hovered ? 0.4 : 0)
                }
            }
        }
    }
    Label {
        anchors.centerIn: parent
        visible: page.shown.length === 0
        text: Wallpapers.loading ? "Loading…" : "No pictures in ~/Pictures/Wallpapers"
        color: Theme.fgDim
    }
}
