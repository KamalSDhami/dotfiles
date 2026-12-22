import QtQuick
import "../common"
import "."

// A row bound to one numeric setting. Applies on release.
SettingRow {
    id: root
    property string key
    property real from: 0
    property real to: 1
    property real step: 1
    property var format: v => Math.round(v)
    property real sliderWidth: 180
    Label {
        anchors.verticalCenter: parent.verticalCenter
        width: 48
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 12
        color: Theme.fgDim
        text: root.format(slider.shown)
    }
    Slide {
        id: slider
        width: root.sliderWidth
        from: root.from
        to: root.to
        step: root.step
        value: Number(Store.get(root.key, root.from))
        onCommitted: v => Store.set(root.key, v)
    }
}
