import QtQuick
import "../common"
import "../services"

// A menu bar title (logo, app name, Window, Go). Click opens its menu; hovering while another is open switches.
BarButton {
    id: root
    required property string menuId
    property alias text: label.text
    property bool bold: false
    property bool logo: false
    readonly property real menuX: root.mapToItem(null, 0, 0).x - 2
    active: Ui.open === "menu" && Ui.menu === menuId
    padding: logo ? 9 : 9

    onClicked: Ui.toggleMenu(menuId, menuX)
    onHoveredChanged: if (hovered) Ui.switchMenu(menuId, menuX)

    Icon {
        visible: root.logo
        anchors.verticalCenter: parent.verticalCenter
        name: "arch"
        size: 14
        bold: true
    }
    Label {
        id: label
        visible: !root.logo
        height: parent.height
        width: Math.min(implicitWidth, 240)
        elide: Text.ElideRight
        font.weight: root.bold ? Font.Bold : Font.Medium
        font.pixelSize: 13
    }
}
