import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

Page {
    Group {
        title: "Windows"
        footer: "A window alone on a desktop always fills it, with no gap, border or rounding."
        KeySlider { key: "desktop.gaps_in"; label: "Gap between windows"; from: 0; to: 30; format: v => v + " px" }
        KeySlider { key: "desktop.gaps_out"; label: "Gap to screen edges"; from: 0; to: 60; format: v => v + " px" }
        KeySlider { key: "desktop.border_size"; label: "Border width"; from: 0; to: 8; format: v => v + " px" }
        KeySlider { key: "desktop.rounding"; label: "Corner radius"; from: 0; to: 30; format: v => v + " px" }
        KeyToggle { key: "desktop.resize_on_border"; label: "Resize by dragging edges" }
    }
    Group {
        title: "Shadows and focus"
        KeyToggle { key: "desktop.shadow"; label: "Window shadows" }
        KeySlider { key: "desktop.shadow_range"; label: "Shadow size"; from: 4; to: 100; format: v => v + " px" }
        KeyToggle { key: "desktop.dim_inactive"; label: "Dim inactive windows" }
        KeySlider { key: "desktop.dim_strength"; label: "Dim strength"; from: 0; to: 0.5; step: 0.01; format: v => Math.round(v * 100) + "%" }
        KeySlider { key: "desktop.inactive_opacity"; label: "Inactive window opacity"; from: 0.6; to: 1; step: 0.01; format: v => Math.round(v * 100) + "%" }
    }
    Group {
        title: "Animations"
        KeyToggle { key: "animations.enabled"; label: "Window animations" }
        KeySlider { key: "animations.speed"; label: "Speed"; from: 0.5; to: 2; step: 0.25; format: v => v + "×" }
        KeySelect {
            key: "animations.windows"
            label: "Open and close windows"
            options: [{ id: "popin", label: "Pop" }, { id: "slide", label: "Slide" }, { id: "fade", label: "Fade" }]
        }
        KeySelect {
            key: "animations.workspaces"
            label: "Switch desktops"
            options: [{ id: "fade", label: "Fade" }, { id: "slide", label: "Slide" }, { id: "slidefade", label: "Slide and fade" }]
        }
    }
    ResetRow { sections: ["desktop", "animations"] }
}
