// The menu of a tray icon, in the colours of the theme. Submenus open in place.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.styles

PopupWindow {
    id: root
    property var path: []   // the menu and the submenus opened in it, innermost last
    readonly property real contentWidth: Math.min(320, Math.max(150, ...column.children.map(c => c.natural ?? 0)))

    function show(item: Item, menu: QsMenuHandle): void {
        visible = false;
        anchor.item = item;
        path = [menu];
        visible = true;
    }

    grabFocus: true   // a click elsewhere closes it
    anchor { edges: Edges.Bottom; gravity: Edges.Bottom; margins.bottom: -12 }   // clear of the bar
    implicitWidth: contentWidth + 12
    implicitHeight: column.height + 12
    color: "transparent"

    // One for each level: a submenu loses its entries once the menu above it is let go.
    Instantiator {
        id: levels
        model: 5
        QsMenuOpener { required property int index; menu: root.path[index] ?? null }
    }

    component Entry: Rectangle {
        id: row
        property string icon
        property string glyph
        property string text
        property bool more: false
        readonly property real natural: label.implicitWidth + label.x + (more ? 34 : 14)
        signal clicked()
        width: root.contentWidth; height: 30
        radius: Theme.radiusSmall
        opacity: enabled ? 1 : 0.4
        color: area.containsMouse ? Theme.cardHover : Theme.alpha(Theme.cardHover, 0)
        Behavior on color { ColorAnimation { duration: Theme.fast } }
        IconImage { x: 9; anchors.verticalCenter: parent.verticalCenter; implicitSize: 15; visible: row.icon !== "" && row.glyph === ""; source: row.icon }
        Glyph { x: 9; width: 15; anchors.verticalCenter: parent.verticalCenter; text: row.glyph; font.pixelSize: 15; color: Theme.pink }
        Label {
            id: label
            x: 33
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - (row.more ? 30 : 10)
            text: row.text
        }
        Glyph { visible: row.more; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: Icons.right; color: Theme.muted }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.clicked() }
    }

    Card {
        anchors.fill: parent
        radius: Theme.radius
        tone: Theme.alpha(Theme.background, 0.96)
        focus: true
        Keys.onEscapePressed: root.visible = false
        Column {
            id: column
            x: 6; y: 6
            width: root.contentWidth
            Entry {
                visible: root.path.length > 1
                glyph: Icons.left
                text: root.path[root.path.length - 1]?.text ?? ""
                onClicked: root.path = root.path.slice(0, -1)
            }
            Repeater {
                model: levels.objectAt(root.path.length - 1)?.children ?? null
                Loader {
                    id: slot
                    required property QsMenuEntry modelData
                    readonly property real natural: item?.natural ?? 0
                    sourceComponent: modelData.isSeparator ? line : entry
                    Component { id: line; Item { width: root.contentWidth; height: 9; Rectangle { anchors.centerIn: parent; width: parent.width - 16; height: 1; color: Theme.hairline } } }
                    Component {
                        id: entry
                        Entry {
                            readonly property bool marked: slot.modelData.buttonType !== QsMenuButtonType.None && slot.modelData.checkState === Qt.Checked
                            enabled: slot.modelData.enabled
                            icon: slot.modelData.icon
                            glyph: marked ? Icons.check : ""
                            text: slot.modelData.text
                            more: slot.modelData.hasChildren
                            onClicked: {
                                if (more) { root.path = [...root.path, slot.modelData]; return; }
                                slot.modelData.triggered();
                                root.visible = false;
                            }
                        }
                    }
                }
            }
        }
    }
}
