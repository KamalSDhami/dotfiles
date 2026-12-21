import Quickshell
import Quickshell.Wayland
import QtQuick

// Invisible click catcher shown only while Vicinae is open (started and stopped by
// ~/.config/hypr/conf/vicinae.lua). It sits one layer below Vicinae and covers the whole
// screen, so a click anywhere outside the launcher lands here and closes it.
ShellRoot {
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "vicinae-backdrop"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onPressed: Quickshell.execDetached(["vicinae", "close"])
            }
        }
    }
}
