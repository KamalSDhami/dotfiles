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
    exclusionMode: Theme.bar.autohide === true ? ExclusionMode.Ignore : ExclusionMode.Auto
    WlrLayershell.namespace: "qs-bar"
    WlrLayershell.layer: WlrLayer.Overlay

    AutoHide {}

    Rectangle { anchors.fill: parent; color: Theme.barFill }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        visible: Theme.bar.background !== false
        color: Theme.alpha(Theme.fg, 0.05)
    }
    MouseArea { anchors.fill: parent; onPressed: Ui.close() }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        MenuTitle { anchors.verticalCenter: parent.verticalCenter; menuId: "logo"; logo: true }
        Repeater {
            model: Menus.titles.filter(t => t.id === "app" || (t.id !== "logo" && Theme.bar.appMenus !== false))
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
        visible: Theme.bar.workspaces !== false
    }

    StatusCluster {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
    }
}
