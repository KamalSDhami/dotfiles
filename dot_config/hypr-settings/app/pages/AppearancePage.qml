import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

Page {
    id: page
    readonly property var swatches: [
        { color: "#0a84ff", name: "Blue" }, { color: "#bf5af2", name: "Purple" }, { color: "#ff375f", name: "Pink" }, { color: "#ff453a", name: "Red" },
        { color: "#ff9f0a", name: "Orange" }, { color: "#ffd60a", name: "Yellow" }, { color: "#32d74b", name: "Green" }, { color: "#8e8e93", name: "Graphite" }
    ]
    readonly property string accent: Store.get("theme.accent", "")

    Group {
        footer: "Light applies to apps (GTK, Qt, kitty). The menu bar and panels stay dark glass."
        SettingRow {
            label: "Appearance"
            busy: Store.busy
            Segmented {
                options: [{ id: "light", label: "Light" }, { id: "dark", label: "Dark" }]
                current: Store.get("theme.mode", "dark")
                onPicked: id => Store.set("theme.mode", id)
            }
        }
    }

    Group {
        title: "Color"
        footer: "Colors are built by matugen and reach the shell, apps and terminal together."
        SettingRow {
            label: "Accent color"
            detail: page.accent === "" ? "From wallpaper" : (page.swatches.find(s => s.color === page.accent) || { name: page.accent }).name
            Repeater {
                model: [{ color: "", name: "Wallpaper" }].concat(page.swatches)
                delegate: Item {
                    required property var modelData
                    readonly property bool on: page.accent === modelData.color
                    width: 22; height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle { anchors.fill: parent; anchors.margins: -3; radius: width / 2; color: "transparent"; border.width: 2; border.color: Theme.fg; visible: parent.on }
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: modelData.color || "#888888"
                        gradient: modelData.color ? null : rainbow
                    }
                    Gradient {
                        id: rainbow
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#ff453a" }
                        GradientStop { position: 0.35; color: "#ffd60a" }
                        GradientStop { position: 0.65; color: "#32d74b" }
                        GradientStop { position: 1; color: "#0a84ff" }
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Store.set("theme.accent", modelData.color) }
                }
            }
        }
        KeySelect {
            key: "theme.type"
            label: "Color style"
            options: [
                { id: "scheme-tonal-spot", label: "Tonal (default)" }, { id: "scheme-vibrant", label: "Vibrant" }, { id: "scheme-expressive", label: "Expressive" },
                { id: "scheme-content", label: "Content" }, { id: "scheme-fidelity", label: "Fidelity" }, { id: "scheme-fruit-salad", label: "Fruit salad" },
                { id: "scheme-rainbow", label: "Rainbow" }, { id: "scheme-neutral", label: "Neutral" }, { id: "scheme-monochrome", label: "Monochrome" }
            ]
        }
        KeySlider { key: "theme.contrast"; label: "Contrast"; from: -0.5; to: 1; step: 0.1; format: v => v.toFixed(1) }
    }

    Group {
        title: "Liquid Glass"
        KeyToggle { key: "appearance.blur"; label: "Blur behind windows and panels" }
        KeySlider { key: "appearance.blur_size"; label: "Blur strength"; from: 1; to: 20 }
        KeySlider { key: "appearance.blur_passes"; label: "Blur smoothness"; detail: "Higher costs more GPU"; from: 1; to: 4 }
        KeySlider { key: "appearance.vibrancy"; label: "Vibrancy"; from: 0; to: 1; step: 0.05; format: v => Math.round(v * 100) + "%" }
        KeySlider { key: "shell.glass"; label: "Panel tint"; detail: "Clear to solid"; from: 0.2; to: 0.85; step: 0.01; format: v => Math.round(v * 100) + "%" }
    }

    Group {
        title: "Accessibility"
        KeyToggle { key: "shell.reduceMotion"; label: "Reduce motion"; detail: "Fades instead of slides in the shell and apps" }
        KeyToggle { key: "shell.reduceTransparency"; label: "Reduce transparency"; detail: "Solid panels and bar" }
    }

    ResetRow { sections: ["theme", "appearance", "shell"] }
}
