import QtQuick
import "../common"

Label {
    x: 4
    width: (parent ? parent.width : 400) - 8
    wrapMode: Text.WordWrap
    font.pixelSize: 11
    color: Theme.fgDim
}
