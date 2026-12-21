import QtQuick

Item {
    id: root
    width: 1366
    height: 768

    readonly property real u: height / 768
    readonly property string sans: "Inter"
    readonly property string display: "Inter Display"
    readonly property string icons: "Symbols Nerd Font"
    readonly property color ink: Qt.rgba(1, 1, 1, 0.9)
    readonly property color inkSoft: Qt.rgba(1, 1, 1, 0.55)
    readonly property color danger: "#ff6b61"

    property int userIndex: Math.max(0, userModel.lastIndex)
    property string userName: ""
    property string displayName: ""
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property string sessionName: ""
    property bool busy: false
    property bool failed: false
    property bool menuOpen: false
    property string hint: ""
    property var now: new Date()

    property string layoutName: ""
    property string batteryText: ""
    property string batteryGlyph: ""
    property string wifiGlyph: ""

    Component.onCompleted: {
        password.forceActiveFocus()
        applyUser()
        pollStatus()
        statusTimer.start()
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#2a3350" }
            GradientStop { position: 1.0; color: "#10131c" }
        }
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background ? "file://" + config.background : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        smooth: true
        sourceSize.width: root.width
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: parent.height * 0.34
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.38) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0) }
        }
    }
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: parent.height * 0.5
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.55) }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: { root.menuOpen = false; password.forceActiveFocus() }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0
        NumberAnimation on opacity { to: 1; duration: 700; easing.type: Easing.OutCubic; running: true }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * 0.14
            spacing: -14 * root.u

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(root.now, "ddd d MMM")
                color: root.ink
                font.family: root.display
                font.weight: Font.Medium
                font.pixelSize: 26 * root.u
            }
            Item {
                width: clock.width
                height: clock.height
                anchors.horizontalCenter: parent.horizontalCenter
                Text {
                    x: 0; y: 2 * root.u
                    text: clock.text
                    font: clock.font
                    color: Qt.rgba(0, 0, 0, 0.10)
                }
                Text {
                    id: clock
                    text: Qt.formatTime(root.now, "HH:mm")
                    color: Qt.rgba(1, 1, 1, 0.84)
                    font.family: root.display
                    font.weight: Font.ExtraBold
                    font.pixelSize: 160 * root.u
                    font.letterSpacing: -6 * root.u
                }
            }
        }

        Row {
            anchors { right: parent.right; top: parent.top; rightMargin: 22 * root.u; topMargin: 14 * root.u }
            spacing: 14 * root.u
            Text {
                visible: root.layoutName !== ""
                text: root.layoutName
                color: root.ink
                font.family: root.sans
                font.weight: Font.Medium
                font.pixelSize: 15 * root.u
                anchors.verticalCenter: parent.verticalCenter
            }
            Row {
                visible: root.batteryText !== ""
                spacing: 4 * root.u
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    text: root.batteryGlyph
                    color: root.ink
                    font.family: root.icons
                    font.pixelSize: 18 * root.u
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: root.batteryText
                    color: root.ink
                    font.family: root.sans
                    font.weight: Font.Medium
                    font.pixelSize: 15 * root.u
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Text {
                visible: root.wifiGlyph !== ""
                text: root.wifiGlyph
                color: root.ink
                font.family: root.icons
                font.pixelSize: 18 * root.u
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Column {
            id: login
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height * 0.753
            spacing: 7 * root.u

            Rectangle {
                id: avatar
                width: 44 * root.u
                height: width
                radius: width / 2
                anchors.horizontalCenter: parent.horizontalCenter
                color: Qt.rgba(0.47, 0.47, 0.5, 0.78)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.18)
                clip: true
                Text {
                    anchors.centerIn: parent
                    text: root.displayName.charAt(0).toUpperCase()
                    color: Qt.rgba(1, 1, 1, 0.92)
                    font.family: root.display
                    font.weight: Font.DemiBold
                    font.pixelSize: 22 * root.u
                }
                Image {
                    id: face
                    anchors.fill: parent
                    source: root.userName ? "file:///usr/share/sddm/faces/" + root.userName + ".face.icon" : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: userModel.count > 1 && !root.busy
                    onClicked: root.userIndex = (root.userIndex + 1) % userModel.count
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.displayName
                color: root.ink
                font.family: root.display
                font.weight: Font.DemiBold
                font.pixelSize: 18 * root.u
            }

            Item {
                id: fieldBox
                width: 184 * root.u
                height: 31 * root.u
                anchors.horizontalCenter: parent.horizontalCenter

                transform: Translate { id: shake; x: 0 }
                SequentialAnimation {
                    id: shakeAnim
                    NumberAnimation { target: shake; property: "x"; to: -14 * root.u; duration: 55; easing.type: Easing.OutQuad }
                    NumberAnimation { target: shake; property: "x"; to: 11 * root.u; duration: 80; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: shake; property: "x"; to: -7 * root.u; duration: 80; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: shake; property: "x"; to: 4 * root.u; duration: 70; easing.type: Easing.InOutQuad }
                    NumberAnimation { target: shake; property: "x"; to: 0; duration: 70; easing.type: Easing.OutQuad }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: height / 2
                    color: root.failed ? Qt.rgba(0.45, 0.08, 0.06, 0.55) : Qt.rgba(0.07, 0.07, 0.1, 0.5)
                    border.width: 1
                    border.color: root.failed ? Qt.rgba(1, 0.42, 0.38, 0.7)
                                  : password.activeFocus ? Qt.rgba(1, 1, 1, 0.32) : Qt.rgba(1, 1, 1, 0.14)
                    Behavior on color { ColorAnimation { duration: 180 } }
                    Behavior on border.color { ColorAnimation { duration: 180 } }
                }

                Text {
                    anchors.centerIn: parent
                    visible: password.text.length === 0
                    text: root.busy ? "Signing in" : "Enter Password"
                    color: root.inkSoft
                    font.family: root.sans
                    font.pixelSize: 13 * root.u
                }

                TextInput {
                    id: password
                    anchors { left: parent.left; right: go.left; verticalCenter: parent.verticalCenter; leftMargin: 14 * root.u; rightMargin: 4 * root.u }
                    horizontalAlignment: TextInput.AlignHCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "\u25CF"
                    passwordMaskDelay: 0
                    color: root.ink
                    opacity: root.busy ? 0.5 : 1
                    font.family: root.sans
                    font.pixelSize: 9 * root.u
                    font.letterSpacing: 2 * root.u
                    enabled: !root.busy
                    clip: true
                    selectByMouse: false
                    onTextChanged: if (root.failed && text.length > 0) { root.failed = false; root.hint = "" }
                    onAccepted: root.attempt()
                    Keys.onEscapePressed: { text = ""; root.menuOpen = false }
                }

                Rectangle {
                    id: go
                    width: 21 * root.u
                    height: width
                    radius: width / 2
                    anchors { right: parent.right; rightMargin: 5 * root.u; verticalCenter: parent.verticalCenter }
                    color: Qt.rgba(1, 1, 1, 0.22)
                    opacity: password.text.length > 0 && !root.busy ? 1 : 0
                    scale: opacity > 0 ? 1 : 0.7
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 140 } }
                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                    Text {
                        anchors.centerIn: parent
                        text: "\u2192"
                        color: "white"
                        font.family: root.sans
                        font.weight: Font.DemiBold
                        font.pixelSize: 13 * root.u
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.attempt() }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.hint !== "" ? root.hint
                      : (typeof keyboard !== "undefined" && keyboard.capsLock) ? "Caps Lock is on"
                      : "Your password is required to log in"
                color: root.failed ? root.danger : Qt.rgba(1, 1, 1, 0.5)
                font.family: root.sans
                font.pixelSize: 13 * root.u
            }
        }

        Row {
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: 24 * root.u; bottomMargin: 20 * root.u }
            spacing: 8 * root.u
            GlyphButton {
                glyph: "\udb80\udd9d"
                tip: "Session"
                onTriggered: root.menuOpen = !root.menuOpen
            }
            Text {
                text: root.sessionName
                color: root.inkSoft
                font.family: root.sans
                font.pixelSize: 13 * root.u
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Rectangle {
            id: sessionMenu
            visible: opacity > 0
            opacity: root.menuOpen ? 1 : 0
            scale: root.menuOpen ? 1 : 0.96
            transformOrigin: Item.BottomLeft
            Behavior on opacity { NumberAnimation { duration: 140 } }
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            anchors { left: parent.left; bottom: parent.bottom; leftMargin: 20 * root.u; bottomMargin: 56 * root.u }
            width: 236 * root.u
            height: menuColumn.height + 12 * root.u
            radius: 10 * root.u
            color: Qt.rgba(0.08, 0.08, 0.11, 0.82)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            Column {
                id: menuColumn
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 6 * root.u }
                Repeater {
                    model: sessionModel
                    delegate: Rectangle {
                        width: menuColumn.width
                        height: 28 * root.u
                        radius: 6 * root.u
                        color: hover.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
                        Text {
                            anchors { left: parent.left; leftMargin: 10 * root.u; verticalCenter: parent.verticalCenter }
                            text: model.name
                            color: root.ink
                            font.family: root.sans
                            font.pixelSize: 12.5 * root.u
                        }
                        Text {
                            anchors { right: parent.right; rightMargin: 10 * root.u; verticalCenter: parent.verticalCenter }
                            visible: index === root.sessionIndex
                            text: "\u2713"
                            color: root.ink
                            font.family: root.sans
                            font.pixelSize: 12 * root.u
                        }
                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: { root.sessionIndex = index; root.menuOpen = false; password.forceActiveFocus() }
                        }
                        Component.onCompleted: if (index === root.sessionIndex) root.sessionName = model.name
                        Connections {
                            target: root
                            function onSessionIndexChanged() { if (index === root.sessionIndex) root.sessionName = model.name }
                        }
                    }
                }
            }
        }

        Row {
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: 24 * root.u; bottomMargin: 20 * root.u }
            spacing: 6 * root.u
            GlyphButton {
                visible: sddm.canSuspend || config.showPower === "true"
                glyph: "\udb81\udcb2"
                tip: "Sleep"
                onTriggered: sddm.suspend()
            }
            GlyphButton {
                visible: sddm.canReboot || config.showPower === "true"
                glyph: "\udb81\udf09"
                tip: "Restart"
                onTriggered: sddm.reboot()
            }
            GlyphButton {
                visible: sddm.canPowerOff || config.showPower === "true"
                glyph: "\udb81\udc25"
                tip: "Shut Down"
                onTriggered: sddm.powerOff()
            }
        }
    }

    component GlyphButton: Item {
        id: btn
        property string glyph
        property string tip
        signal triggered()
        width: 30 * root.u
        height: 30 * root.u
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Qt.rgba(1, 1, 1, area.pressed ? 0.24 : area.containsMouse ? 0.14 : 0)
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        Text {
            anchors.centerIn: parent
            text: btn.glyph
            color: area.containsMouse ? "white" : root.ink
            font.family: root.icons
            font.pixelSize: 16 * root.u
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: btn.triggered()
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Repeater {
        model: keyboard.layouts
        delegate: Item {
            readonly property bool current: index === keyboard.currentLayout
            readonly property string short: modelData ? modelData.shortName : model.shortName
            onCurrentChanged: if (current) root.layoutName = String(short).toUpperCase()
            Component.onCompleted: if (current) root.layoutName = String(short).toUpperCase()
        }
    }

    Timer {
        id: statusTimer
        interval: 15000
        repeat: true
        onTriggered: root.pollStatus()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            root.failed = true
            root.hint = "Incorrect password. Try again."
            password.text = ""
            shakeAnim.restart()
            password.forceActiveFocus()
        }
        function onLoginSucceeded() { content.opacity = 0 }
    }

    onUserIndexChanged: applyUser()
    Connections {
        target: userModel
        function onCountChanged() { root.applyUser() }
    }

    function applyUser() {
        if (userModel.count === 0) return
        var i = Math.min(userIndex, userModel.count - 1)
        var idx = userModel.index(i, 0)
        userName = userModel.data(idx, Qt.UserRole + 1)
        var real = userModel.data(idx, Qt.UserRole + 2)
        var n = (real && real.length > 0) ? real.split(" ")[0] : userName
        displayName = n.charAt(0).toUpperCase() + n.slice(1)
    }

    function attempt() {
        if (busy || password.text.length === 0 || userName === "") return
        busy = true
        failed = false
        hint = "Signing in\u2026"
        sddm.login(userName, password.text, sessionIndex)
    }

    function readFile(path, cb) {
        var x = new XMLHttpRequest()
        x.onreadystatechange = function () {
            if (x.readyState === XMLHttpRequest.DONE)
                cb(x.status === 0 || x.status === 200 ? x.responseText : "")
        }
        try {
            x.open("GET", "file://" + path)
            x.send()
        } catch (e) { cb("") }
    }

    function pollStatus() {
        var bats = ["BAT1", "BAT0"]
        var found = false
        function tryBat(i) {
            if (i >= bats.length) { if (!found) { batteryText = ""; batteryGlyph = "" } return }
            var base = "/sys/class/power_supply/" + bats[i]
            readFile(base + "/capacity", function (cap) {
                var c = parseInt(cap)
                if (isNaN(c)) { tryBat(i + 1); return }
                found = true
                readFile(base + "/status", function (st) {
                    var charging = st.indexOf("Charging") === 0 || st.indexOf("Full") === 0
                    var glyphs = ["\udb80\udc8e", "\udb80\udc7a", "\udb80\udc7b", "\udb80\udc7c", "\udb80\udc7d", "\udb80\udc7e", "\udb80\udc7f", "\udb80\udc80", "\udb80\udc81", "\udb80\udc82", "\udb80\udc79"]
                    batteryGlyph = charging ? "\udb80\udc84" : glyphs[Math.min(10, Math.floor(c / 10))]
                    batteryText = c + "%"
                })
            })
        }
        tryBat(0)

        readFile("/proc/net/wireless", function (txt) {
            var lines = txt.split("\n").slice(2)
            var link = -1
            for (var i = 0; i < lines.length; i++) {
                var parts = lines[i].trim().split(/\s+/)
                if (parts.length > 3) { link = parseFloat(parts[2]); break }
            }
            if (link < 0) wifiGlyph = ""
            else if (link <= 0) wifiGlyph = "\udb82\udd2d"
            else if (link >= 55) wifiGlyph = "\udb82\udd28"
            else if (link >= 38) wifiGlyph = "\udb82\udd25"
            else if (link >= 20) wifiGlyph = "\udb82\udd22"
            else wifiGlyph = "\udb82\udd1f"
        })
    }
}
