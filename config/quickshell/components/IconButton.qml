// Round, hoverable icon button.
import QtQuick
import qs.styles

Rectangle {
    id: root
    property string icon
    property int size: 34
    property int iconSize: Math.round(size * 0.5)
    property color accent: Theme.pink
    property bool active: false
    property real hoverScale: 1
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    opacity: enabled ? 1 : 0.35
    color: active ? accent : area.containsMouse ? Theme.cardHover : Theme.alpha(Theme.cardHover, 0)
    scale: area.pressed ? 0.9 : area.containsMouse ? hoverScale : 1
    Behavior on color { ColorAnimation { duration: Theme.fast } }
    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }

    Glyph {
        anchors.centerIn: parent
        text: root.icon
        font.pixelSize: root.iconSize
        color: root.active ? Theme.background : area.containsMouse ? root.accent : Theme.text
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
