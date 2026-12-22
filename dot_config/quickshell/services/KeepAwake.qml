pragma Singleton
import QtQuick
import Quickshell

// Keep Awake: while on, a Wayland idle inhibitor (panels/IdleGuard.qml) stops hypridle's
// dim, lock, screen-off and suspend timers. Lives only as long as the shell, so a relogin turns it off.
Singleton {
    id: root
    property bool on: false
    function toggle() { on = !on }
}
