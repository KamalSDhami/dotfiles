import QtQuick
import Quickshell
import Quickshell.Io
import "../common"
import "../services"
import "../ui"

Page {
    id: page
    property var info: []
    property string name: ""
    Process {
        running: true
        command: ["sh", "-c",
            'echo "name=$(cat /etc/hostname)"\n' +
            'echo "Model=$(cat /sys/class/dmi/id/sys_vendor) $(cat /sys/class/dmi/id/product_version)"\n' +
            'echo "Processor=$(awk -F": " \'/model name/{print $2; exit}\' /proc/cpuinfo)"\n' +
            'echo "Memory=$(awk \'/MemTotal/{printf "%.0f GB", $2/1048576}\' /proc/meminfo)"\n' +
            'echo "Storage=$(df -h --output=avail,size / | awk \'NR==2{print $1 " free of " $2}\')"\n' +
            'echo "System=$(. /etc/os-release; echo $PRETTY_NAME)"\n' +
            'echo "Kernel=$(uname -r)"\n' +
            'echo "Compositor=Hyprland $(hyprctl version -j | sed -n \'s/.*"version": *"\\([^"]*\\)".*/\\1/p\')"\n' +
            'echo "Uptime=$(uptime -p | sed \'s/^up //\')"']
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const line of text.trim().split("\n")) {
                    const i = line.indexOf("=")
                    const k = line.slice(0, i), v = line.slice(i + 1)
                    if (k === "name") page.name = v
                    else if (v) out.push({ label: k, value: v })
                }
                page.info = out
            }
        }
    }
    Column {
        width: parent.width
        spacing: 6
        topPadding: 8
        Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "laptop"; size: 64; color: Theme.fg }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: page.name; font.pixelSize: 22; font.weight: Font.DemiBold }
    }
    Group {
        Repeater {
            model: page.info
            delegate: SettingRow {
                required property var modelData
                label: modelData.label
                Label { anchors.verticalCenter: parent.verticalCenter; text: modelData.value; color: Theme.fgDim; font.pixelSize: 12 }
            }
        }
    }
}
