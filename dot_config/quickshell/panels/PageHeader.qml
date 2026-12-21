import QtQuick
import "../common"
import "../services"

// Sub-page header: back chevron, title, optional right-hand content (switch, spinner).
Item {
    id: root
    property string title
    default property alias slot: rightSlot.data
    height: 50

    Pressable {
        id: back
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 30; height: 30
        pressScale: 0.9
        onClicked: Ui.ccPage = ""
        Rectangle { anchors.fill: parent; radius: 15; color: back.pressed ? Theme.pressFill : back.hovered ? Theme.hoverFill : "transparent"; Behavior on color { ColorAnimation { duration: 110 } } }
        Icon { anchors.centerIn: parent; name: "caret-left"; size: 15; bold: true }
    }
    Label {
        x: 46
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        font.pixelSize: 15
        font.weight: Font.DemiBold
    }
    Row {
        id: rightSlot
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
    }
}
