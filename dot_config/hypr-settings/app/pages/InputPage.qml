import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

Page {
    Group {
        title: "Keyboard"
        KeySlider { key: "input.repeat_rate"; label: "Key repeat rate"; from: 10; to: 60; format: v => v + "/s" }
        KeySlider { key: "input.repeat_delay"; label: "Delay until repeat"; from: 150; to: 1000; step: 50; format: v => v + " ms" }
        KeySelect {
            key: "input.kb_layout"
            label: "Layout"
            options: [
                { id: "us", label: "English (US)" }, { id: "gb", label: "English (UK)" }, { id: "in", label: "India" },
                { id: "us,in", label: "US + India" }, { id: "de", label: "German" }, { id: "fr", label: "French" }, { id: "es", label: "Spanish" }
            ]
        }
    }
    Group {
        title: "Touchpad"
        KeyToggle { key: "input.natural_scroll"; label: "Natural scrolling"; detail: "Content follows your fingers" }
        KeyToggle { key: "input.tap_to_click"; label: "Tap to click" }
        KeyToggle { key: "input.disable_while_typing"; label: "Ignore touchpad while typing" }
        KeySlider { key: "input.scroll_factor"; label: "Scroll speed"; from: 0.2; to: 3; step: 0.1; format: v => v.toFixed(1) + "×" }
    }
    Group {
        title: "Pointer"
        KeySlider { key: "input.sensitivity"; label: "Pointer speed"; detail: "Touchpad, TrackPoint and mouse"; from: -1; to: 1; step: 0.05; format: v => (v > 0 ? "+" : "") + Math.round(v * 100) }
    }
    ResetRow { sections: ["input"] }
}
