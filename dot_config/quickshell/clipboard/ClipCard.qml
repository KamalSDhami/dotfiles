import QtQuick
import Quickshell
import Quickshell.Widgets
import "../common"

// One history entry: a thumbnail card for images, a short preview for everything else.
Item {
    id: root
    property var item
    property bool selected: false
    signal hovered()
    signal clicked()
    readonly property int corner: Theme.radiusSheet - 18

    // ordinary shapes are cropped to the card; very wide or tall pictures are shown whole
    readonly property real ratio: {
        const d = item.size.split(" × ")
        return d.length === 2 ? d[0] / d[1] : 1.5
    }
    readonly property bool picture: item.thumb !== "" && img.status !== Image.Error
    readonly property string app: {
        if (!item.source) return ""
        const e = DesktopEntries.applications.values.length > 0 ? DesktopEntries.heuristicLookup(item.source) : null
        return e ? e.name : item.source.split(".").pop()
    }
    readonly property string host: item.kind === "link" ? (item.text.match(/^[a-z]+:\/\/(?:www\.)?([^\/?#\s]+)/i) || ["", ""])[1] : ""

    function age(seconds) {
        const s = Date.now() / 1000 - seconds
        if (s < 60) return "now"
        if (s < 3600) return Math.floor(s / 60) + " min"
        if (s < 86400) return Math.floor(s / 3600) + " h"
        if (s < 7 * 86400) return Math.floor(s / 86400) + " d"
        return Qt.formatDate(new Date(seconds * 1000), "d MMM")
    }

    Item {
        anchors.fill: parent
        anchors.margins: 6
        scale: area.pressed && !Theme.reduceMotion ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }

        ClippingRectangle {
            anchors.fill: parent
            radius: root.corner
            color: root.selected ? Theme.cardHover : Theme.card

            Image {
                id: img
                anchors.fill: parent
                visible: root.picture
                source: root.item.thumb ? "file://" + encodeURI(root.item.thumb).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""
                sourceSize: Qt.size(440, 280)
                fillMode: root.ratio > 0.9 && root.ratio < 2.4 ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }

            // caption over a picture
            Rectangle {
                visible: root.picture
                anchors.bottom: parent.bottom
                width: parent.width
                height: 40
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.72) }
                }
                Label {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 9
                    text: (root.item.size || root.item.text) + "  ·  " + root.age(root.item.time)
                    width: parent.width - 18
                    elide: Text.ElideMiddle
                    color: "white"
                    font.pixelSize: 11
                    font.weight: Font.Medium
                }
            }

            Item {
                visible: !root.picture
                anchors.fill: parent
                anchors.margins: 11
                Label {
                    id: title
                    visible: root.host !== ""
                    width: parent.width - (root.item.pinned ? 18 : 0)
                    text: root.host
                    elide: Text.ElideRight
                    font.weight: Font.DemiBold
                }
                Text {
                    y: title.visible ? title.height + 4 : 0
                    width: parent.width - (root.item.pinned && !title.visible ? 18 : 0)
                    height: parent.height - y - 20
                    text: root.item.text.slice(0, 400) || root.item.size
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    elide: Text.ElideRight
                    maximumLineCount: title.visible ? 4 : 5
                    color: title.visible ? Theme.fgDim : Theme.fg
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
                Label {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    text: (root.app ? root.app + "  ·  " : "") + root.age(root.item.time)
                    elide: Text.ElideRight
                    color: Theme.fgDim
                    font.pixelSize: 11
                }
            }

            Rectangle {
                visible: root.item.pinned
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 7
                width: 20; height: 20; radius: 10
                color: Theme.alpha(Theme.surface, 0.8)
                Icon { anchors.centerIn: parent; name: "push-pin"; filled: true; size: 11 }
            }
        }

        // ring drawn above the clipped content; no animation, keys move it many times a second
        Rectangle {
            anchors.fill: parent
            radius: root.corner
            color: "transparent"
            border.width: root.selected ? 2.5 : 1
            border.color: root.selected ? Theme.accent : Theme.hairline
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: root.hovered()
        onClicked: root.clicked()
    }
}
