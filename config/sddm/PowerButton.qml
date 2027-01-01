// Round button. With `confirm` it acts on the second press, within four seconds.
import QtQuick
import "."

Rectangle {
    id: root
    property string icon
    property string label
    property bool confirm: false
    property bool armed: false
    signal triggered()

    width: 48 * Look.size
    height: width
    radius: width / 2
    color: armed ? Look.secondary : Look.alpha(area.containsMouse || activeFocus ? Look.hover : Look.background, 0.82)
    border.width: activeFocus ? 1.5 : 1
    border.color: activeFocus ? Look.primary : Look.hairline
    activeFocusOnTab: true
    Behavior on color { ColorAnimation { duration: Look.fast } }

    function press(): void {
        if (confirm && !armed) { armed = true; return; }
        armed = false;
        triggered();
    }
    onActiveFocusChanged: if (!activeFocus) armed = false
    Timer { interval: 4000; running: root.armed; onTriggered: root.armed = false }
    Keys.onPressed: event => {
        if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) { if (!event.isAutoRepeat) press(); }
        else { armed = false; return; }   // any other key calls it off
        event.accepted = true;
    }

    Glyph { anchors.centerIn: parent; text: root.icon; font.pixelSize: 20 * Look.size; color: root.armed ? Look.background : Look.text }
    Rectangle {
        visible: area.containsMouse || root.activeFocus || root.armed
        anchors { right: parent.right; bottom: parent.top; bottomMargin: 10 * Look.size }
        width: hint.implicitWidth + 24 * Look.size; height: 30 * Look.size
        radius: Look.radiusSmall * Look.size
        color: Look.alpha(Look.background, 0.92)
        border.width: 1; border.color: root.armed ? Look.secondary : Look.hairline
        Label { id: hint; anchors.centerIn: parent; text: root.armed ? "Press again: " + root.label.toLowerCase() : root.label; font.pixelSize: 13 * Look.size }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: { root.forceActiveFocus(); root.press(); }
    }
}
