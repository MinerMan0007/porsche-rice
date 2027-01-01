// Icons of programs that run in the background. Left click opens the program,
// right click its menu. Takes no space while there are none.
import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.styles

Row {
    id: root
    visible: SystemTray.items.values.length > 0
    spacing: 4

    TrayMenu { id: menu }
    Repeater {
        model: SystemTray.items
        Rectangle {
            id: tile
            required property SystemTrayItem modelData
            width: 28; height: 28
            radius: width / 2
            color: area.containsMouse || (menu.visible && menu.anchor.item === tile) ? Theme.cardHover : Theme.alpha(Theme.cardHover, 0)
            scale: area.pressed ? 0.9 : 1
            Behavior on color { ColorAnimation { duration: Theme.fast } }
            Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }

            IconImage {
                id: icon
                anchors.centerIn: parent
                implicitSize: 17
                source: tile.modelData.icon
                visible: status === Image.Ready
            }
            Label {   // a program without a usable icon: its first letter
                anchors.centerIn: parent
                visible: !icon.visible
                text: (tile.modelData.title || tile.modelData.id || "?").charAt(0).toUpperCase()
                font.weight: Font.Bold
                color: Theme.purple
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => {
                    // Some programs have nothing but a menu.
                    if (e.button === Qt.LeftButton && !tile.modelData.onlyMenu) tile.modelData.activate();
                    else if (tile.modelData.hasMenu) menu.show(tile, tile.modelData.menu);
                }
            }
        }
    }
}
