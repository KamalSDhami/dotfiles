pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Audio outputs and inputs for the Sound page.
Singleton {
    id: root

    readonly property var outputs: Pipewire.nodes.values.filter(n => !n.isStream && n.isSink && n.audio)
    readonly property var inputs: Pipewire.nodes.values.filter(n => !n.isStream && !n.isSink && n.audio)

    PwObjectTracker { objects: Pipewire.nodes.values }

    function label(n) { return n ? (n.description || n.nickname || n.name) : "" }
    function glyph(n) {
        const t = ((n.description || "") + " " + (n.name || "") + " " + ((n.properties && n.properties["device.form-factor"]) || "")).toLowerCase()
        if (t.indexOf("headphone") >= 0 || t.indexOf("headset") >= 0 || t.indexOf("bluez") >= 0) return "headphones"
        if (t.indexOf("hdmi") >= 0 || t.indexOf("displayport") >= 0) return "television-simple"
        if (t.indexOf("speaker") >= 0) return "speaker-hifi"
        return "speaker-high"
    }
    function setOutput(n) { Pipewire.preferredDefaultAudioSink = n }
    function setInput(n) { Pipewire.preferredDefaultAudioSource = n }
}
