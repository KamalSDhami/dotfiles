pragma Singleton
import QtQuick
import Quickshell

// Which overlay panel is open. Only one at a time; opening one closes the other.
Singleton {
    id: root
    property string open: ""
    property var trayItem: null
    property real trayRight: 0

    function toggle(name) { open = open === name ? "" : name }
    function show(name) { open = name }
    function close() { open = ""; trayItem = null }
    function openTray(item, right) { trayItem = item; trayRight = right; open = "tray" }
}
