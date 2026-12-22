import QtQuick
import "."

// A row bound to one boolean setting.
SettingRow {
    id: root
    property string key
    Toggle { checked: Store.get(root.key, false); onToggled: Store.set(root.key, !checked) }
}
