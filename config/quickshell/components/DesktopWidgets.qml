// Everything that sits on the wallpaper, below windows.
import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "porsche-widgets"

    // Laid out on a 1920-wide canvas, then scaled to the real screen.
    Item {
        readonly property real factor: Math.min(root.width / 1920, root.height / 1000)
        width: root.width / factor
        height: root.height / factor
        scale: factor
        transformOrigin: Item.TopLeft

        Clock { x: 56; y: 78 }
        MusicPlayer { id: music; anchors { left: parent.left; leftMargin: 36; verticalCenter: cluster.verticalCenter } }
        // ThemeVisualWindow draws here; the cards line up with it.
        Item { id: cluster; width: 930; height: 262; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 28 } }
        NetworkMonitor { anchors { right: parent.right; rightMargin: 36; verticalCenter: cluster.verticalCenter } }
    }
}
