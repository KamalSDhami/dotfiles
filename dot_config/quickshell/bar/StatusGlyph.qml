import QtQuick
import "../common"
import "../services"

// One status icon in the bar. Opens Control Center on `page`.
BarButton {
    id: b
    property string page: ""
    property string glyph: ""
    property bool dimmed: false
    padding: 7
    active: Ui.open === "control" && Ui.ccPage === page
    onClicked: Ui.showControl(page)
    onWheeled: w => { if (page === "sound") Audio.step(w.angleDelta.y > 0 ? 0.03 : -0.03) }
    Icon {
        anchors.verticalCenter: parent.verticalCenter
        name: b.glyph
        size: 16
        bold: true
        opacity: b.dimmed ? 0.5 : 1
    }
}
