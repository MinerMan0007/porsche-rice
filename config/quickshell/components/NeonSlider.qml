// Slider with a neon gradient fill. Emits `moved` while dragging or scrolling.
import QtQuick
import qs.styles

Item {
    id: root
    property real value: 0           // 0..1
    property string icon
    property bool dimmed: false
    signal moved(real value)
    signal iconClicked()

    implicitHeight: 38

    function fromX(x: real): real { return Math.max(0, Math.min(1, x / track.width)); }

    Rectangle {
        id: track
        anchors { left: parent.left; right: percent.left; rightMargin: 10; top: parent.top; bottom: parent.bottom }
        radius: height / 2
        color: Theme.track

        Rectangle {
            height: parent.height
            width: Math.max(height, parent.width * Math.min(1, root.value))
            radius: height / 2
            opacity: root.dimmed ? 0.35 : 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.purple }
                GradientStop { position: 0.6; color: Theme.pink }
                GradientStop { position: 1; color: Theme.red }
            }
            Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: Theme.fast } }
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }
        MouseArea {
            id: drag
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            onPressed: e => root.moved(root.fromX(e.x))
            onPositionChanged: e => { if (pressed) root.moved(root.fromX(e.x)); }
            onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
        Glyph {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.pixelSize: 17
            color: Theme.background
            MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: root.iconClicked() }
        }
    }
    Label {
        id: percent
        mono: true
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: 38
        horizontalAlignment: Text.AlignRight
        color: Theme.muted
        text: Math.round(root.value * 100) + "%"
    }
}
