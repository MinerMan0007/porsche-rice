// One notification, used by both the history panel and the popups.
import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.styles
import qs.services

Rectangle {
    id: root
    required property var notification
    property bool popup: false
    readonly property var n: notification
    readonly property string picture: n?.image || (n?.appIcon ? Quickshell.iconPath(n.appIcon, true) : "")
    readonly property alias hovered: hover.hovered
    property real arrival: 1       // popups run it from 0 to 1, and back when they leave

    implicitHeight: Math.max(64, content.implicitHeight + 26)
    radius: Theme.radius
    color: popup ? Theme.panel : Theme.card
    border.width: 1
    border.color: n?.urgency === NotificationUrgency.Critical ? Theme.red : hover.hovered ? Theme.alpha(Theme.pink, 0.45) : Theme.hairline
    Behavior on border.color { ColorAnimation { duration: Theme.fast } }
    opacity: arrival
    transform: Translate { x: (1 - root.arrival) * (Theme.holographic ? 16 : 70) }
    HoverHandler { id: hover }

    ClippingRectangle {
        id: pic
        x: 13; y: 13
        width: 38; height: 38; radius: Theme.radiusSmall
        color: Theme.surfaceAlt
        Glyph { visible: !root.picture; anchors.centerIn: parent; text: Icons.bell; font.pixelSize: 18; color: Theme.pink }
        Image { anchors.fill: parent; source: root.picture; asynchronous: true; fillMode: Image.PreserveAspectCrop; sourceSize { width: 76; height: 76 } }
    }
    Column {
        id: content
        anchors { left: pic.right; leftMargin: 12; right: parent.right; rightMargin: 44; top: parent.top; topMargin: 12 }
        spacing: 3
        Label { width: parent.width; font.pixelSize: 11; color: Theme.muted; text: (root.n?.appName || "Notification") + "  ·  " + Notifications.age(root.n?.id ?? 0, Time.now.getTime()) }
        Label { width: parent.width; font.weight: Font.DemiBold; text: root.n?.summary ?? "" }
        Label { width: parent.width; visible: text !== ""; color: Theme.alpha(Theme.text, 0.75); wrapMode: Text.Wrap; maximumLineCount: root.popup ? 3 : 6; text: root.n?.body ?? "" }
        Flow {
            width: parent.width
            topPadding: 5
            spacing: 6
            visible: actions.count > 0
            Repeater {
                id: actions
                model: root.n?.actions ?? []
                Rectangle {
                    id: chip
                    required property var modelData
                    width: Math.min(text.implicitWidth + 24, 220); height: 28; radius: 14
                    color: press.containsMouse ? Theme.pink : Theme.track
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                    Label { id: text; anchors.centerIn: parent; width: Math.min(implicitWidth, 200); text: chip.modelData.text || "Open"; font.pixelSize: 12; color: press.containsMouse ? Theme.background : Theme.text }
                    MouseArea { id: press; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: chip.modelData.invoke() }
                }
            }
        }
    }
    IconButton { anchors { right: parent.right; top: parent.top; margins: 9 } size: 28; iconSize: 15; icon: Icons.close; accent: Theme.red; onClicked: root.n.dismiss() }
}
