import QtQuick
import "."

SettingRow {
    id: root
    property string key
    property var options: []
    Select {
        options: {
            const v = Store.get(root.key, undefined)
            if (v === undefined || root.options.some(o => o.id === v)) return root.options
            return root.options.concat([{ id: v, label: String(v) }])
        }
        current: Store.get(root.key, undefined)
        onPicked: id => Store.set(root.key, id)
    }
}
