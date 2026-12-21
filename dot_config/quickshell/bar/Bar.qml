import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "qs-bar"

    readonly property string appName: {
        const t = Hyprland.activeToplevel
        if (!t) return "Desktop"
        const cls = (t.lastIpcObject && t.lastIpcObject.class) || (t.wayland ? t.wayland.appId : "")
        if (!cls) return t.title || "Desktop"
        const ready = DesktopEntries.applications.values.length
        const e = ready > 0 ? DesktopEntries.heuristicLookup(cls) : null
        if (e) return e.name
        const last = cls.split(".").pop()
        return last.charAt(0).toUpperCase() + last.slice(1)
    }

    Rectangle { anchors.fill: parent; color: Theme.barFill }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.hairline
    }
    MouseArea { anchors.fill: parent; onPressed: Ui.close() }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        BarButton {
            anchors.verticalCenter: parent.verticalCenter
            padding: 7
            onClicked: Quickshell.execDetached(["vicinae", "toggle"])
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "actions/view-app-grid-symbolic"; size: 15 }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 260)
            text: bar.appName
            elide: Text.ElideRight
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.Bold
            leftPadding: 2
            rightPadding: 10
        }
        Workspaces { anchors.verticalCenter: parent.verticalCenter }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        TrayArea { anchors.verticalCenter: parent.verticalCenter }
        StatusCluster { anchors.verticalCenter: parent.verticalCenter }
        ClockButton { anchors.verticalCenter: parent.verticalCenter }
    }
}
