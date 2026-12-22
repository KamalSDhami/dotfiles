import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"
import Quickshell.Services.Pipewire

Page {
    Group {
        title: "Output"
        SettingRow {
            label: "Output volume"
            icon: Audio.glyph
            Label { anchors.verticalCenter: parent.verticalCenter; text: Math.round(Audio.volume * 100) + "%"; font.pixelSize: 12; color: Theme.fgDim }
            Slide { width: 200; value: Audio.volume; onMoved: v => Audio.setVolume(v) }
        }
        SettingRow {
            label: "Mute"
            Toggle { checked: Audio.muted; onToggled: Audio.toggleMute() }
        }
        Repeater {
            model: Sound.outputs
            delegate: SettingRow {
                required property var modelData
                icon: Sound.glyph(modelData)
                iconOn: Pipewire.defaultAudioSink === modelData
                label: Sound.label(modelData)
                checked: iconOn
                clickable: true
                onClicked: Sound.setOutput(modelData)
            }
        }
    }
    Group {
        title: "Input"
        SettingRow {
            label: "Input volume"
            icon: Audio.micMuted ? "microphone-slash" : "microphone"
            Label { anchors.verticalCenter: parent.verticalCenter; text: Math.round(Audio.micVolume * 100) + "%"; font.pixelSize: 12; color: Theme.fgDim }
            Slide { width: 200; value: Audio.micVolume; onMoved: v => { if (Audio.source && Audio.source.audio) Audio.source.audio.volume = v } }
        }
        SettingRow {
            label: "Mute microphone"
            Toggle { checked: Audio.micMuted; onToggled: if (Audio.source && Audio.source.audio) Audio.source.audio.muted = !checked }
        }
        Repeater {
            model: Sound.inputs
            delegate: SettingRow {
                required property var modelData
                icon: "microphone"
                iconOn: Pipewire.defaultAudioSource === modelData
                label: Sound.label(modelData)
                checked: iconOn
                clickable: true
                onClicked: Sound.setInput(modelData)
            }
        }
    }
}
