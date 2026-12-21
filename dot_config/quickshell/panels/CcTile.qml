import QtQuick
import "../common"

// Control Center pill (macOS style). The round disc toggles; the rest of the pill opens its page.
// Without a page (`hasPage: false`) the whole pill toggles.
Item {
    id: root
    property string glyph
    property string title
    property string subtitle
    property bool on: false
    property bool available: true
    property bool hasPage: true
    property bool busy: false
    signal toggled()
    signal opened()
    implicitHeight: 62
    opacity: available ? 1 : 0.45

    Pressable {
        id: body
        anchors.fill: parent
        enabled: root.available
        pressScale: 0.98
        onClicked: root.hasPage ? root.opened() : root.toggled()
        Card { anchors.fill: parent; radius: 26; hovered: body.hovered }
    }

    Pressable {
        id: disc
        x: 11
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        height: 40
        enabled: root.available
        pressScale: 0.9
        onClicked: root.toggled()
        Rectangle {
            anchors.fill: parent
            radius: 20
            color: root.on ? Theme.primary : Theme.alpha(Theme.fg, disc.hovered && root.hasPage ? 0.26 : 0.18)
            Behavior on color { ColorAnimation { duration: 180 } }
        }
        Icon {
            anchors.centerIn: parent
            name: root.glyph
            size: 20
            filled: root.on
            color: root.on ? Theme.primaryFg : Theme.fg
        }
    }
    Column {
        anchors.left: disc.right
        anchors.leftMargin: 10
        anchors.right: chev.left
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0
        Label {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            font.weight: Font.DemiBold
            font.pixelSize: 13
        }
        Label {
            width: parent.width
            text: root.subtitle
            elide: Text.ElideRight
            color: Theme.fgDim
            font.pixelSize: 12
        }
    }
    Icon {
        id: chev
        visible: root.hasPage
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: visible ? 12 : 0
        name: "caret-right"
        size: 12
        bold: true
        color: Theme.fgDim
        opacity: body.hovered ? 1 : 0.55
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }
}
