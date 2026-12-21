import QtQuick

// Text with the shell defaults: Inter, native (hinted) rendering for crisp small sizes.
Text {
    color: Theme.fg
    font.family: Theme.fontFamily
    font.pixelSize: 13
    font.weight: Font.Normal
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
}
