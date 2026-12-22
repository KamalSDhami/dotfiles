import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"

// A 1x1 invisible surface that carries the idle inhibitor for Keep Awake (the bar may hide, this never does).
PanelWindow {
    id: win
    implicitWidth: 1
    implicitHeight: 1
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "idleguard"
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    IdleInhibitor {
        window: win
        enabled: KeepAwake.on
    }
}
