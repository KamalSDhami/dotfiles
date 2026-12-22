import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "qs-bar"

    Rectangle { anchors.fill: parent; color: Theme.barFill }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.alpha(Theme.fg, 0.08)
    }
    MouseArea { anchors.fill: parent; onPressed: Ui.close() }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -0.5
        spacing: 0

        MenuTitle { anchors.verticalCenter: parent.verticalCenter; menuId: "logo"; logo: true }
        Repeater {
            model: Menus.titles.filter(t => t.id !== "logo")
            delegate: MenuTitle {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                menuId: modelData.id
                bold: modelData.id === "app"
                text: modelData.id === "app" ? Win.appName : (modelData.text || "")
            }
        }
    }

    Workspaces {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -0.5
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -0.5
        spacing: 0
        TrayArea { anchors.verticalCenter: parent.verticalCenter }
        BarButton {
            anchors.verticalCenter: parent.verticalCenter
            padding: 7
            onClicked: { Ui.close(); Quickshell.execDetached(["vicinae", "toggle"]) }
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "magnifying-glass"; size: 16; bold: true }
        }
        StatusCluster { anchors.verticalCenter: parent.verticalCenter }
        ClockButton { anchors.verticalCenter: parent.verticalCenter }
    }
}
