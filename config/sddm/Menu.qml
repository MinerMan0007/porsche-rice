// The one list of choices, opened above the item that asks for it.
import QtQuick
import "."

FocusScope {
    id: root
    property Item origin
    property var options: []
    property int current: 0
    property var done: null

    function show(item: Item, list: var, index: int, callback: var): void {
        origin = item; options = list; current = index; done = callback;
        const p = item.mapToItem(root, 0, 0);
        panel.x = Math.max(12, Math.min(width - panel.width - 12, p.x + (item.width > panel.width ? (item.width - panel.width) / 2 : 0)));
        panel.y = Math.max(12, p.y - panel.height - 8 * Look.size);
        visible = true;
        list_.currentIndex = index;
        forceActiveFocus();
    }
    function close(index: int): void {
        visible = false;
        origin.forceActiveFocus();
        if (index >= 0) done(index);
    }

    visible: false
    anchors.fill: parent
    Keys.onPressed: event => {
        const n = options.length;
        if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) list_.currentIndex = (list_.currentIndex + 1) % n;
        else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) list_.currentIndex = (list_.currentIndex + n - 1) % n;
        else if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) close(list_.currentIndex);
        else if (event.key === Qt.Key_Escape) close(-1);
        event.accepted = true;
    }
    MouseArea { anchors.fill: parent; onClicked: root.close(-1) }
    Rectangle {
        id: panel
        readonly property real line: 38 * Look.size
        width: 250 * Look.size
        height: Math.min(root.options.length, 7) * line + 12
        radius: Look.radius * Look.size
        color: Look.alpha(Look.background, 0.96)
        border.width: 1; border.color: Look.alpha(Look.primary, 0.45)
        ListView {
            id: list_
            anchors { fill: parent; margins: 6 }
            clip: true
            interactive: root.options.length > 7
            boundsBehavior: Flickable.StopAtBounds
            model: root.options
            highlightMoveDuration: 0
            delegate: Rectangle {
                id: entry
                required property int index
                required property string modelData
                width: ListView.view.width; height: panel.line
                radius: Look.radiusSmall * Look.size
                color: ListView.isCurrentItem ? Look.hover : "transparent"
                Label {
                    anchors { fill: parent; leftMargin: 12 * Look.size; rightMargin: 34 * Look.size }
                    text: entry.modelData
                    font.weight: entry.index === root.current ? Font.DemiBold : Font.Normal
                }
                Glyph {
                    visible: entry.index === root.current
                    anchors { right: parent.right; rightMargin: 12 * Look.size; verticalCenter: parent.verticalCenter }
                    text: "\u{F012C}"; color: Look.primary
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; onEntered: list_.currentIndex = entry.index; onClicked: root.close(entry.index) }
            }
        }
    }
}
