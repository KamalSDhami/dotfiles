import QtQuick

Icon {
    id: root
    property bool running: true
    name: "circle-notch"
    size: 14
    color: Theme.fgDim
    visible: running
    RotationAnimator on rotation { from: 0; to: 360; duration: 800; loops: Animation.Infinite; running: root.running }
}
