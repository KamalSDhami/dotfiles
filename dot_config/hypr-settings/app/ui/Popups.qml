pragma Singleton
import QtQuick
import Quickshell

// One drop-down menu and one sheet at a time, drawn above the pages by SettingsView.
Singleton {
    id: root
    property var menu: null    // { anchor, options: [{id,label}], current, pick(id) }
    property var sheet: null   // Component
    property var args: ({})

    function openMenu(m) { menu = m }
    function open(component, a) { menu = null; args = a || {}; sheet = component }
    function close() { menu = null; sheet = null; args = {} }
}
