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
    Behavior on progress { NumberAnimation { duration: root.open ? Theme.slow : Theme.fast; easing.type: root.open ? Theme.enter : Easing.InQuad } }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }

    Card {
        id: card
        width: root.panelWidth
        height: Math.min(root.panelHeight, root.height - 80)
        // Side panels race in from the edge, except in a holographic theme.
        x: root.centered || root.topCenter ? (root.width - width) / 2 : root.width - width - 12 + (Theme.holographic ? 0 : (1 - root.progress) * 56)
        y: (root.centered ? Math.max(70, root.height * 0.2) : 62) - (1 - root.progress) * (Theme.holographic ? 10 : root.centered || root.topCenter ? 24 : 0)
        opacity: root.progress
        scale: Theme.holographic ? 0.985 + 0.015 * root.progress : 0.97 + 0.03 * root.progress
        transformOrigin: root.centered ? Item.Center : root.topCenter ? Item.Top : Item.TopRight
        Behavior on height { enabled: root.progress === 1; NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

        // Swallow clicks so they do not reach the click-away area.
        MouseArea { anchors.fill: parent }
        FocusScope {
            id: holder
            anchors.fill: parent
            anchors.margins: 18
            focus: true
            Keys.onEscapePressed: Ui.close()
        }
        // One pass of light while opening: down the panel, or along its top edge.
        Rectangle {
            visible: root.open && root.progress < 1
            x: Theme.holographic ? 1 : (card.width - width) * root.progress
            y: Theme.holographic ? (card.height - 2) * root.progress : 0
            width: Theme.holographic ? card.width - 2 : card.width * 0.4
            height: 2
            opacity: Math.sin(Math.PI * root.progress)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.alpha(Theme.pink, 0) }
                GradientStop { position: 0.5; color: Theme.pink }
                GradientStop { position: 1; color: Theme.alpha(Theme.pink, 0) }
            }
        }
    }
}
