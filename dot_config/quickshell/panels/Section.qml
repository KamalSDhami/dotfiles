import QtQuick
import "../common"

Item {
    property string text
    height: 28
    Label {
        x: 16
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        text: parent.text
        color: Theme.fgDim
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
}
