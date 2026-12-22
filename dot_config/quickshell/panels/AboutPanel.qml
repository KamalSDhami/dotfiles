import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"

// "About This PC": hostname, OS, hardware, from /proc, /etc and hyprctl.
ModalOverlay {
    id: win
    name: "about"
    dim: 0.28

    property var info: ({})
    onActiveChanged: if (active) { probe.running = true }

    Process {
        id: probe
        command: ["sh", "-c", "echo host=$(cat /etc/hostname 2>/dev/null || uname -n); echo os=$(. /etc/os-release; echo $PRETTY_NAME); echo kernel=$(uname -r); echo cpu=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/(R)//g;s/(TM)//g;s/  */ /g;s/^ //'); echo mem=$(awk '/MemTotal/ {printf \"%.0f GB\", $2/1048576}' /proc/meminfo); echo model=$(cat /sys/devices/virtual/dmi/id/product_version 2>/dev/null); echo up=$(uptime -p | sed 's/^up //'); echo wm=$(hyprctl version -j 2>/dev/null | sed -n 's/.*\"version\": \"\\([^\"]*\\)\".*/\\1/p'); echo res=$(hyprctl monitors -j 2>/dev/null | grep -m1 -o '\"width\": [0-9]*' | grep -o '[0-9]*')x$(hyprctl monitors -j 2>/dev/null | grep -m1 -o '\"height\": [0-9]*' | grep -o '[0-9]*')"]
        stdout: StdioCollector {
            onStreamFinished: {
                const o = {}
                for (const l of text.split("\n")) { const i = l.indexOf("="); if (i > 0) o[l.substring(0, i)] = l.substring(i + 1) }
                win.info = o
            }
        }
    }

    Glass {
        anchors.centerIn: parent
        width: 380
        height: col.implicitHeight + 40
        radius: Theme.radiusSheet
        fill: Theme.glassHigh
        scale: 0.96 + 0.04 * (Theme.reduceMotion ? 1 : win.reveal)

        Column {
            id: col
            x: 24
            y: 28
            width: parent.width - 48
            spacing: 4
            Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "arch"; size: 64; bold: true; color: Theme.fg }
            Item { width: 1; height: 8 }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: win.info.host || "…"; font.pixelSize: 22; font.weight: Font.DemiBold }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: win.info.model || ""; visible: text !== ""; color: Theme.fgDim; font.pixelSize: 13 }
            Item { width: 1; height: 14 }
            Repeater {
                model: [
                    { k: "Chip", v: win.info.cpu },
                    { k: "Memory", v: win.info.mem },
                    { k: "Display", v: win.info.res },
                    { k: "System", v: win.info.os },
                    { k: "Kernel", v: win.info.kernel },
                    { k: "Hyprland", v: win.info.wm },
                    { k: "Uptime", v: win.info.up }
                ]
                delegate: Item {
                    required property var modelData
                    width: col.width
                    height: 24
                    Label { text: modelData.k; color: Theme.fgDim; font.pixelSize: 13; font.weight: Font.Medium; height: parent.height }
                    Label {
                        anchors.right: parent.right
                        width: parent.width - 90
                        height: parent.height
                        horizontalAlignment: Text.AlignRight
                        text: modelData.v || "…"
                        elide: Text.ElideRight
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
