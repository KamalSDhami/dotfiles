import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// Top-right banners. Newest on top. Auto-dismiss pauses while hovered.
PanelWindow {
    id: win
    readonly property bool onThisScreen: !Hyprland.focusedMonitor || !screen || Hyprland.focusedMonitor.name === screen.name
    visible: onThisScreen && (Notifs.toasts.count > 0 || lingering) && Ui.open !== "notifications"
    color: "transparent"
    anchors { top: true; right: true }
    margins { top: Theme.barHeight + 6; right: 8 }
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 376
    implicitHeight: Math.min(screen ? screen.height - 60 : 700, 700)
    WlrLayershell.namespace: "qs-toast"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    // only the cards take input; the rest of this tall transparent window is click-through
    mask: Region { x: 0; y: 0; width: win.width; height: Math.max(1, list.contentHeight + 12) }

    property bool lingering: false
    Timer { id: linger; interval: 500; onTriggered: win.lingering = false }
    Connections { target: Notifs.toasts; function onCountChanged() { win.lingering = true; linger.restart() } }

    ListView {
        id: list
        x: 8
        y: 4
        width: 360
        height: parent.height - 8
        interactive: false
        spacing: 8
        model: Notifs.toasts

        add: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                NumberAnimation { property: "x"; from: 90; duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                NumberAnimation { property: "scale"; from: 0.96; to: 1; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            }
        }
        remove: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; to: 0; duration: 220; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
                NumberAnimation { property: "x"; to: 120; duration: 260; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            }
        }
        displaced: Transition {
            NumberAnimation { properties: "y"; duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
            NumberAnimation { properties: "opacity,scale"; to: 1; duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut }
        }

        delegate: Item {
            id: row
            required property var model
            width: 360
            height: card.implicitHeight

            readonly property real seconds: {
                if (model.urgency === 2) return 0
                const t = model.timeout
                return t > 0 ? Math.min(t, 15) : 6
            }
            Timer {
                interval: Math.max(500, row.seconds * 1000)
                running: row.seconds > 0 && !card.hovered
                repeat: false
                onTriggered: Notifs.hideToast(row.model.uid)
            }
            NotificationCard {
                id: card
                n: row.model
                onDismissed: Notifs.hideToast(row.model.uid)
            }
        }
    }
}
