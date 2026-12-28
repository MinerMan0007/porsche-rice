// Rounded single-line text field.
import QtQuick
import qs.styles

Rectangle {
    id: root
    property alias input: input
    property alias text: input.text
    property string placeholder
    property bool invalid: false
    signal accepted()

    implicitHeight: 40
    radius: Theme.radiusSmall
    color: Theme.card
    border.width: 1
    border.color: invalid ? Theme.red : input.activeFocus ? Theme.alpha(Theme.pink, 0.55) : Theme.hairline
    TextInput {
        id: input
        anchors { left: parent.left; right: parent.right; margins: 14; verticalCenter: parent.verticalCenter }
        clip: true
        color: Theme.text
        selectionColor: Theme.purple
        font { family: Theme.ui; pixelSize: 14 }
        onAccepted: root.accepted()
        Label { visible: !input.text; text: root.placeholder; color: Theme.muted; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
    }
}
