import QtQuick
import Quickshell.Services.Pipewire
import "../common"
import "../services"

Item {
    id: page
    implicitHeight: 50 + 56 + view.height + 8

    function row(kind, n) { return { kind: kind, n: n } }
    readonly property var rows: {
        const out = []
        if (Sound.outputs.length) { out.push({ type: "section", text: "Output" }); for (const n of Sound.outputs) out.push({ type: "node", out: true, n: n }) }
        if (Sound.inputs.length) { out.push({ type: "section", text: "Input" }); for (const n of Sound.inputs) out.push({ type: "node", out: false, n: n }) }
        return out
    }

    PageHeader { id: head; width: parent.width; title: "Sound" }

    Item {
        id: vol
        y: head.height
        width: parent.width
        height: 56
        PillSlider {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 36
            leftIcon: Audio.muted ? "speaker-x" : "speaker-none"
            rightIcon: "speaker-high"
            dim: Audio.muted
            value: Audio.volume
            onMoved: v => Audio.setVolume(v)
            onLeftClicked: Audio.toggleMute()
        }
    }

    Flickable {
        id: view
        y: head.height + vol.height
        width: parent.width
        height: Math.min(col.implicitHeight, 300)
        contentHeight: col.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: col
            width: view.width
            Repeater {
                model: page.rows
                delegate: Loader {
                    id: ld
                    required property var modelData
                    width: col.width
                    sourceComponent: modelData.type === "section" ? sec : node
                    Component { id: sec; Section { width: ld.width; text: ld.modelData.text } }
                    Component {
                        id: node
                        ListRow {
                            readonly property var n: ld.modelData.n
                            readonly property bool isDefault: ld.modelData.out ? Pipewire.defaultAudioSink === n : Pipewire.defaultAudioSource === n
                            width: ld.width
                            glyph: ld.modelData.out ? Sound.glyph(n) : "microphone"
                            glyphOn: isDefault
                            title: Sound.label(n)
                            checked: isDefault
                            onClicked: ld.modelData.out ? Sound.setOutput(n) : Sound.setInput(n)
                        }
                    }
                }
            }
        }
    }
}
