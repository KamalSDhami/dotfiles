import QtQuick
import Quickshell
import Quickshell.Io

// Desktop widgets (macOS style). Load with `Widgets {}` in shell.qml.
// Right-click the desktop, or `qs ipc call widgets edit`, to edit.
Scope {
    id: root
    // tests point this at a throwaway headless output; empty = every screen
    property string onlyScreen: ""
    property bool noKeyboard: false

    Variants {
        model: Quickshell.screens.filter(s => root.onlyScreen === "" || s.name === root.onlyScreen)
        DesktopLayer {
            required property var modelData
            screen: modelData
            noKeyboard: root.noKeyboard
        }
    }

    IpcHandler {
        target: "widgets"
        function edit(): void { Store.menu = null; Store.editing = true }
        function done(): void { Store.editing = false }
        function toggle(): void { Store.menu = null; Store.editing = !Store.editing }
        function add(type: string, size: string): int { return Store.add(type, size) }
        function remove(uid: int): void { Store.remove(uid) }
        function move(uid: int, col: int, row: int): bool { return Store.move(uid, col, row) }
        function resize(uid: int, size: string): bool { return Store.resize(uid, size) }
        function city(name: string): void { Weather.search(name) }
        function list(): string {
            const out = []
            for (let i = 0; i < Store.items.count; i++) {
                const o = Store.items.get(i)
                out.push(o.uid + " " + o.type + " " + o.size + " " + o.col + "," + o.row)
            }
            return out.join("\n")
        }
    }
}
