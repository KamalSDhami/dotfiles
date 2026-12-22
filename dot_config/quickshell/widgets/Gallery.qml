import QtQuick
import "../common"

// Edit mode's widget gallery: add a widget by size, set the weather city, finish.
Glass {
    id: gallery
    property string screenName: ""
    property bool shown: false
    property string note: ""
    readonly property var names: ({ s: "S", m: "M", l: "L" })

    width: tiles.width + 2 * Theme.pad
    height: 156
    radius: Theme.radiusSheet
    // sits over other widgets inside one surface, where the compositor blur cannot help
    fill: Theme.alpha(Theme.glassBase, 0.94)
    z: 20
    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 160 } }
    Behavior on y { enabled: !Theme.reduceMotion; NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeDrawer } }

    function add(type, size) {
        note = Store.add(type, size) ? "" : "No free space. Remove a widget first."
    }
    onShownChanged: if (!shown) note = ""

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Store.menu = null }

    Row {
        id: tiles
        x: Theme.pad; y: Theme.pad
        spacing: 8
        Repeater {
            model: Store.catalog
            Card {
                id: tile
                required property var modelData
                width: 100; height: 92
                radius: Theme.radiusCard
                Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 12; name: tile.modelData.icon; size: 22; filled: true }
                Label { width: parent.width; y: 39; horizontalAlignment: Text.AlignHCenter; text: tile.modelData.name; font.pixelSize: 12 }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 62
                    spacing: 4
                    Repeater {
                        model: tile.modelData.sizes
                        Pressable {
                            id: chip
                            required property string modelData
                            width: 26; height: 22
                            onClicked: gallery.add(tile.modelData.type, modelData)
                            Rectangle { anchors.fill: parent; radius: 11; color: chip.hovered ? Theme.accent : Theme.alpha(Theme.fg, 0.14) }
                            Label { anchors.centerIn: parent; text: gallery.names[chip.modelData]; font.pixelSize: 11; font.weight: Font.DemiBold }
                        }
                    }
                }
            }
        }
    }

    Label { x: Theme.pad + 4; y: 116; height: 28; text: "Weather city"; color: Theme.fgDim; font.pixelSize: 12 }
    Rectangle {
        x: Theme.pad + 86; y: 116
        width: 180; height: 28; radius: 14
        color: Theme.alpha(Theme.fg, 0.10)
        border.width: 1
        border.color: input.activeFocus ? Theme.accent : Theme.hairline
        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 12
            selectionColor: Theme.accent
            onAccepted: { Weather.search(text); text = "" }
            Keys.onEscapePressed: Store.editing = false
        }
        Label {
            visible: input.text === ""
            x: 12; height: parent.height
            text: Weather.searching ? "Searching…" : Store.location.name
            color: Theme.fgFaint
            font.pixelSize: 12
        }
    }
    Label {
        x: Theme.pad + 278; y: 116; height: 28
        text: gallery.note || Weather.searchError || "Drag to move. Right-click to resize."
        color: gallery.note || Weather.searchError ? Theme.destructive : Theme.fgFaint
        font.pixelSize: 12
    }
    Pressable {
        id: done
        x: parent.width - width - Theme.pad; y: 116
        width: 72; height: 28
        onClicked: Store.editing = false
        Rectangle { anchors.fill: parent; radius: 14; color: Theme.accent }
        Label { anchors.centerIn: parent; text: "Done"; font.weight: Font.DemiBold; color: Theme.accentFg }
    }
}
