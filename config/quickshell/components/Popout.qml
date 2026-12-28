// Full-screen transparent overlay holding one animated panel.
// Clicking outside or pressing Escape closes it.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.styles
import qs.services

PanelWindow {
    id: root
    required property string name                 // matches Ui.panel
    property bool centered: false                 // centre, or top right below the bar
    property bool topCenter: false                // centred just below the bar
    property real panelWidth: 400
    property real panelHeight: 500
    readonly property bool open: Ui.panel === name
    property real progress: open ? 1 : 0
    default property alias content: holder.data
    signal opened()

    screen: Ui.screen
    visible: progress > 0
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "porsche-" + name
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: if (open) opened()
    Behavior on progress { NumberAnimation { duration: root.open ? Theme.normal : Theme.fast; easing.type: Easing.OutCubic } }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }

    Card {
        id: card
        width: root.panelWidth
        height: Math.min(root.panelHeight, root.height - 80)
        x: root.centered || root.topCenter ? (root.width - width) / 2 : root.width - width - 12
        y: (root.centered ? Math.max(70, root.height * 0.2) : 62) - (1 - root.progress) * 24
        opacity: root.progress
        scale: 0.97 + 0.03 * root.progress
        transformOrigin: root.centered ? Item.Center : root.topCenter ? Item.Top : Item.TopRight
        Behavior on height { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

        // Swallow clicks so they do not reach the click-away area.
        MouseArea { anchors.fill: parent }
        FocusScope {
            id: holder
            anchors.fill: parent
            anchors.margins: 18
            focus: true
            Keys.onEscapePressed: Ui.close()
        }
    }
}
