import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// Right-click menu of a system tray icon, drawn in the shell's own style (dbusmenu).
PanelWindow {
    id: win
    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    readonly property bool active: Ui.open === "tray" && Ui.trayItem !== null && onThisScreen
    property var stack: []
    readonly property var current: stack.length > 0 ? stack[stack.length - 1] : (Ui.trayItem ? Ui.trayItem.menu : null)
    property real reveal: active ? 1 : 0
    Behavior on reveal {
        NumberAnimation { duration: win.active ? 180 : 110; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
    }
    onActiveChanged: if (!active) stack = []

    visible: active || reveal > 0.001
    color: "transparent"
    anchors { top: true; left: true; right: true; bottom: true }
    margins.top: Theme.barHeight
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "qs-popover"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: Ui.close() }
    Item { anchors.fill: parent; focus: true; Keys.onEscapePressed: win.stack.length > 0 ? win.stack = win.stack.slice(0, -1) : Ui.close() }

    QsMenuOpener { id: opener; menu: win.current }

    Item {
        id: panel
        width: 236
        height: Math.min(list.contentHeight + 10 + (win.stack.length > 0 ? 30 : 0), win.height - 20)
        x: Math.max(8, Math.min(win.width - width - 8, Ui.trayRight - width))
        y: 6
        opacity: win.reveal
        scale: 0.96 + 0.04 * (Theme.reduceMotion ? 1 : win.reveal)
        transformOrigin: Item.TopRight
        transform: Translate { y: -6 * (1 - win.reveal) }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        Glass { anchors.fill: parent; radius: Theme.radiusMenu; fill: Theme.glassHigh; elevation: 1 }

        Pressable {
            id: back
            visible: win.stack.length > 0
            x: 6; y: 6
            width: parent.width - 12
            height: 28
            onClicked: win.stack = win.stack.slice(0, -1)
            Rectangle { anchors.fill: parent; radius: 8; color: back.hovered ? Theme.hoverFill : "transparent" }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                x: 8
                spacing: 6
                Icon { anchors.verticalCenter: parent.verticalCenter; name: "caret-left"; size: 12 }
                Label { text: "Back"; color: Theme.fgDim; font.family: Theme.fontFamily; font.pixelSize: 13 }
            }
        }

        ListView {
            id: list
            x: 6
            y: 5 + (win.stack.length > 0 ? 30 : 0)
            width: parent.width - 12
            height: parent.height - y - 6
            clip: true
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            model: opener.children
            delegate: Item {
                id: entry
                required property var modelData
                width: list.width
                height: modelData.isSeparator ? 11 : 24

                Rectangle {
                    visible: entry.modelData.isSeparator
                    anchors.centerIn: parent
                    width: parent.width - 16
                    height: 1
                    color: Theme.hairline
                }
                Pressable {
                    id: row
                    visible: !entry.modelData.isSeparator
                    anchors.fill: parent
                    pressScale: 0.985
                    enabled: entry.modelData.enabled
                    opacity: enabled ? 1 : 0.4
                    onClicked: {
                        if (entry.modelData.hasChildren) win.stack = win.stack.concat([entry.modelData])
                        else { entry.modelData.triggered(); Ui.close() }
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 6
                        color: row.hovered && row.enabled ? Theme.accent : "transparent"
                        Behavior on color { ColorAnimation { duration: 80 } }
                    }
                    Item {
                        x: 8
                        width: 16
                        height: parent.height
                        Label {
                            anchors.centerIn: parent
                            visible: entry.modelData.buttonType !== 0 && entry.modelData.checkState === Qt.Checked
                            text: "✓"
                            color: row.hovered ? Theme.accentFg : Theme.fg
                            font.pixelSize: 12
                        }
                        Image {
                            anchors.centerIn: parent
                            visible: entry.modelData.buttonType === 0 && entry.modelData.icon !== ""
                            width: 16; height: 16
                            source: entry.modelData.icon
                            sourceSize: Qt.size(32, 32)
                        }
                    }
                    Label {
                        x: 32
                        width: parent.width - 32 - 24
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.modelData.text.replace(/_(.)/g, "$1")
                        elide: Text.ElideRight
                        color: row.hovered && row.enabled ? Theme.accentFg : Theme.fg
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                    }
                    Icon {
                        visible: entry.modelData.hasChildren
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        name: "caret-right"
                        size: 12
                        color: row.hovered ? Theme.accentFg : Theme.fgDim
                    }
                }
            }
        }
    }
}
