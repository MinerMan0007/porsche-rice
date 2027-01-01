import QtQuick
import "."

Rectangle {
    id: root
    property alias text: input.text
    property alias input: input
    property bool failed: false
    property bool busy: false
    signal submitted()
    signal step(int by)     // arrow keys: another user

    width: 328 * Look.size
    height: 45 * Look.size
    radius: Look.holographic ? Look.radius * Look.size : height / 2
    color: Look.alpha(Look.surface, 0.94)
    border.width: 2 * Look.size
    border.color: failed ? Look.secondary : Look.alpha(Look.primary, input.activeFocus ? 0.85 : 0.4)
    Behavior on border.color { ColorAnimation { duration: Look.fast } }

    TextInput {
        id: input
        anchors { left: parent.left; right: go.left; leftMargin: 23 * Look.size; verticalCenter: parent.verticalCenter }
        focus: true
        activeFocusOnTab: true
        clip: true
        readOnly: root.busy
        echoMode: TextInput.Password
        passwordCharacter: "\u25CF"
        color: root.busy ? Look.muted : Look.text
        selectionColor: Look.alpha(Look.primary, 0.5)
        font { family: Look.ui; pixelSize: 11 * Look.size; letterSpacing: 5 * Look.size }
        inputMethodHints: Qt.ImhHiddenText | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText | Qt.ImhSensitiveData
        onAccepted: root.submitted()
        Keys.onUpPressed: root.step(-1)
        Keys.onDownPressed: root.step(1)
        cursorDelegate: Rectangle {
            id: cursor
            width: 2; radius: 1
            color: Look.primary
            visible: input.activeFocus && !root.busy
            SequentialAnimation on opacity {
                running: cursor.visible && !Look.still
                loops: Animation.Infinite
                PropertyAction { value: 1 }
                PauseAnimation { duration: 600 }
                PropertyAction { value: 0 }
                PauseAnimation { duration: 500 }
            }
        }
        Label {
            visible: input.text === ""
            anchors.verticalCenter: parent.verticalCenter
            x: 6
            text: "Password"
            color: Look.muted
        }
    }
    MouseArea {
        id: go
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: height
        enabled: !root.busy
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { input.forceActiveFocus(); root.submitted(); }
        Glyph {
            anchors.centerIn: parent
            text: "\u{F0142}"
            color: root.failed ? Look.secondary : go.containsMouse ? Look.text : Look.primary
            font.pixelSize: 20 * Look.size
            opacity: root.busy ? 0.35 : 1
        }
    }
}
