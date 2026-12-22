import QtQuick
import Quickshell
import "../common"
import "../services"
import "../ui"

Page {
    Component.onCompleted: { Profiles.refresh(); Sys.refreshPacks() }
    Group {
        SettingRow {
            visible: Sys.hasBattery
            icon: Sys.batteryGlyph
            iconOn: Sys.charging
            label: Sys.level + "%"
            detail: Sys.batteryDetail
        }
        SettingRow { visible: !Sys.hasBattery; label: "No battery found" }
    }
    Group {
        visible: Sys.packs.length > 0
        title: "Health"
        footer: Sys.limitSupported ? "Stopping at 80% makes an always-plugged battery age more slowly." : ""
        Repeater {
            model: Sys.packs
            delegate: SettingRow {
                required property var modelData
                label: Sys.packs.length > 1 ? "Battery " + modelData.name : "Battery health"
                detail: modelData.cycles > 0 ? modelData.cycles + " charge cycles" : ""
                Label { anchors.verticalCenter: parent.verticalCenter; text: modelData.health + "%"; color: Theme.fgDim }
            }
        }
        SettingRow {
            visible: Sys.limitSupported
            label: "Limit charge to 80%"
            Toggle { checked: Sys.limitOn; onToggled: Sys.setChargeLimit(!Sys.limitOn) }
        }
    }
    Group {
        title: "Power Mode"
        footer: Profiles.available ? "Saver lasts longer. Performance runs hotter. Saver turns on by itself at 20%." : "Power modes need tuned-ppd running."
        SettingRow {
            label: "Mode"
            Segmented {
                segment: 100
                opacity: Profiles.available ? 1 : 0.4
                options: Profiles.modes
                current: Profiles.current
                onPicked: id => Profiles.set(id)
            }
        }
    }
}
