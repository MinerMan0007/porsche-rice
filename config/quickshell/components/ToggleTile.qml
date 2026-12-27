// Control-centre tile: icon, title, status line; lit when active.
import QtQuick
import qs.styles

Rectangle {
    id: root
    property string icon
    property string title
    property string status
    property bool active: false
    property bool interactive: true
    signal clicked()

    implicitHeight: 62
    radius: Theme.radius
    border.width: 1
    border.color: active ? "transparent" : Theme.hairline
    color: area.containsMouse && interactive ? Theme.cardHover : Theme.card
    scale: area.pressed && interactive ? 0.97 : 1
    Behavior on color { ColorAnimation { duration: Theme.fast } }
    Behavior on scale { NumberAnimation { duration: Theme.fast } }

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        opacity: root.active ? (area.containsMouse && root.interactive ? 1 : 0.92) : 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.red }
            GradientStop { position: 1; color: Theme.pink }
        }
        Behavior on opacity { NumberAnimation { duration: Theme.normal } }
    }
    Glyph {
        id: glyph
        x: 16
        width: 22
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        font.pixelSize: 21
        color: root.active ? Theme.background : Theme.muted
    }
    Column {
        anchors { left: glyph.right; leftMargin: 12; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 2
        Label { width: parent.width; text: root.title; font.weight: Font.DemiBold; color: root.active ? Theme.background : Theme.text }
        Label { width: parent.width; text: root.status; font.pixelSize: 11; color: root.active ? Theme.alpha(Theme.background, 0.75) : Theme.muted }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
