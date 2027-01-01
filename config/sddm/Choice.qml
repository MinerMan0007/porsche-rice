// A pill that shows a choice and opens a list of the others.
import QtQuick
import "."

Rectangle {
    id: root
    property string icon
    property string title
    property var options: []
    property int index: 0
    property real most: 10000      // room for the whole pill
    readonly property bool several: options.length > 1
    signal chosen(int index)

    width: row.width + 32 * Look.size
    height: 42 * Look.size
    radius: height / 2
    color: Look.alpha(several && (area.containsMouse || activeFocus) ? Look.hover : Look.background, 0.82)
    border.width: activeFocus ? 1.5 : 1
    border.color: activeFocus ? Look.primary : Look.hairline
    activeFocusOnTab: several
    Behavior on color { ColorAnimation { duration: Look.fast } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 9 * Look.size
        Glyph { anchors.verticalCenter: parent.verticalCenter; text: root.icon; color: Look.tertiary }
        Label { anchors.verticalCenter: parent.verticalCenter; text: root.title; width: Math.min(implicitWidth, 190 * Look.size, root.most - 62 * Look.size) }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.several
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.open()
    }
    function open(): void { menu.show(root, options, index, i => root.chosen(i)); }
    Keys.enabled: several
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Down || event.key === Qt.Key_Up)
            chosen((index + (event.key === Qt.Key_Down ? 1 : options.length - 1)) % options.length);
        else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) open();
        else return;
        event.accepted = true;
    }
}
