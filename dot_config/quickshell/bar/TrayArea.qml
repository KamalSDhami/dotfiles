import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.SystemTray
import "../common"
import "../services"

// Tray icons, desaturated so the bar stays monochrome like macOS menu extras.
Row {
    id: root
    spacing: 2
    // nm-applet stays running (it is the Wi-Fi password agent) but its icon is hidden:
    // the bar has its own network item.
    property var hidden: ["nm-applet", "nm-tray"]

    Repeater {
        model: SystemTray.items
        delegate: Pressable {
            id: slot
            required property var modelData
            visible: root.hidden.indexOf(String(modelData.id).toLowerCase()) < 0
            width: visible ? 26 : 0
            height: Theme.barHeight
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            pressScale: 0.92

            function menu() {
                if (modelData.hasMenu) Ui.openTray(modelData, slot.mapToItem(null, slot.width, 0).x)
            }
            onClicked: modelData.onlyMenu ? menu() : modelData.activate()
            onRightClicked: menu()

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 3
                anchors.bottomMargin: 4
                radius: 6
                color: slot.pressed ? Theme.pressFill : slot.hovered ? Theme.hoverFill : "transparent"
                Behavior on color { ColorAnimation { duration: 110 } }
            }
            Image {
                id: img
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -0.5
                width: 15
                height: 15
                source: slot.modelData.icon
                sourceSize: Qt.size(30, 30)
                smooth: true
                asynchronous: true
                visible: false
            }
            MultiEffect {
                anchors.fill: img
                source: img
                saturation: -1
                brightness: 0.15
                contrast: 0.1
                opacity: slot.hovered ? 1 : 0.85
            }
        }
    }
}
