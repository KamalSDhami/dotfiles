import QtQuick
import QtQuick.Effects

// Floating glass surface. Hyprland blurs what is behind it (layer rule on "qs-.*"); this draws the rest:
// a soft key + ambient shadow outside the shape, a neutral fill, and a 1px inner rim that is lighter on top.
// elevation 2 = panel, 1 = menu / toast / pill, 0 = none (surface inside another surface).
Item {
    id: root
    property real radius: Theme.radiusPanel
    property color fill: Theme.glass
    property int elevation: 2
    property bool highlight: true
    default property alias content: inner.data

    readonly property real reach: elevation >= 2 ? 56 : 32

    Item {
        id: shadowSrc
        visible: false
        layer.enabled: root.elevation > 0
        x: -root.reach; y: -root.reach
        width: root.width + root.reach * 2
        height: root.height + root.reach * 2
        RectangularShadow {
            x: root.reach; y: root.reach + (root.elevation >= 2 ? 12 : 6)
            width: root.width; height: root.height
            radius: root.radius
            blur: root.elevation >= 2 ? 40 : 20
            color: Qt.rgba(0, 0, 0, root.elevation >= 2 ? 0.22 : 0.20)
        }
        RectangularShadow {
            x: root.reach; y: root.reach + 1
            width: root.width; height: root.height
            radius: root.radius
            blur: 3
            color: Qt.rgba(0, 0, 0, root.elevation >= 2 ? 0.12 : 0.10)
        }
    }
    Item {
        id: shadowCut
        visible: false
        layer.enabled: root.elevation > 0
        x: -root.reach; y: -root.reach
        width: root.width + root.reach * 2
        height: root.height + root.reach * 2
        Rectangle { x: root.reach; y: root.reach; width: root.width; height: root.height; radius: root.radius }
    }
    MultiEffect {
        visible: root.elevation > 0
        x: -root.reach; y: -root.reach
        width: root.width + root.reach * 2
        height: root.height + root.reach * 2
        source: shadowSrc
        maskEnabled: true
        maskInverted: true
        maskSource: shadowCut
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.fill
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.alpha(Theme.fg, 0.07) }
            GradientStop { position: 0.45; color: Theme.alpha(Theme.fg, 0) }
        }
    }

    Item {
        id: rimSrc
        visible: false
        layer.enabled: root.highlight
        anchors.fill: parent
        Rectangle {
            anchors.fill: parent
            radius: root.radius
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.alpha(Theme.fg, 0.30) }
                GradientStop { position: 0.5; color: Theme.alpha(Theme.fg, 0.07) }
                GradientStop { position: 1; color: Theme.alpha(Theme.fg, 0.15) }
            }
        }
    }
    Item {
        id: rimCut
        visible: false
        layer.enabled: root.highlight
        anchors.fill: parent
        Rectangle { anchors.fill: parent; anchors.margins: 1; radius: Math.max(0, root.radius - 1) }
    }
    MultiEffect {
        visible: root.highlight
        anchors.fill: parent
        source: rimSrc
        maskEnabled: true
        maskInverted: true
        maskSource: rimCut
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }

    Item { id: inner; anchors.fill: parent }
}
