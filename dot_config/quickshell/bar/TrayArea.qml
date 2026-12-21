import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "../common"
import "../services"

Row {
    id: root
    spacing: 4
    // nm-applet stays running (it is the Wi-Fi password agent) but its icon is hidden:
    // the bar has its own network item.
    property var hidden: ["nm-applet", "nm-tray"]

    Repeater {
        model: SystemTray.items
        delegate: Pressable {
            id: slot
            required property var modelData
            visible: root.hidden.indexOf(String(modelData.id).toLowerCase()) < 0
            width: visible ? 24 : 0
            height: 22
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            pressScale: 0.9

            function menu() {
                if (modelData.hasMenu) Ui.openTray(modelData, slot.mapToItem(null, slot.width, 0).x)
            }
            onClicked: modelData.onlyMenu ? menu() : modelData.activate()
            onRightClicked: menu()

            Rectangle {
                anchors.fill: parent
                radius: 6
                color: slot.pressed ? Theme.pressFill : slot.hovered ? Theme.hoverFill : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }
            }
            Image {
                anchors.centerIn: parent
                width: 16
                height: 16
                source: slot.modelData.icon
                sourceSize: Qt.size(32, 32)
                smooth: true
                asynchronous: true
            }
        }
    }
}
