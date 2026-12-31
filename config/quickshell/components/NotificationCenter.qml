// Notification history with dismiss, clear-all and do-not-disturb.
import QtQuick
import Quickshell
import qs.styles
import qs.services

Popout {
    id: root
    name: "notifications"
    panelWidth: 420
    panelHeight: 36 + 48 + (list.count ? Math.min(list.contentHeight, 640) : 150)

    Item {
        id: header
        width: parent.width; height: 34
        Label { text: "Notifications"; font.pixelSize: 18; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 4
            IconButton { icon: Notifications.silent ? Icons.bellOff : Icons.bell; active: Notifications.silent; onClicked: Notifications.silent = !Notifications.silent }
            IconButton { icon: Icons.clear; accent: Theme.red; enabled: Notifications.count > 0; onClicked: Notifications.clear() }
        }
    }
    Column {
        visible: list.count === 0
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 20
        spacing: 8
        Glyph { anchors.horizontalCenter: parent.horizontalCenter; text: Icons.bell; font.pixelSize: 32; color: Theme.alpha(Theme.muted, 0.6) }
        Label { text: "No notifications"; color: Theme.muted }
    }
    ListView {
        id: list
        anchors { top: header.bottom; topMargin: 14; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Notifications.history }
        delegate: NotificationItem { required property var modelData; notification: modelData; width: list.width }
        add: Transition { NumberAnimation { property: "arrival"; from: 0; to: 1; duration: Theme.slow; easing.type: Theme.enter } }
        remove: Transition { NumberAnimation { properties: "opacity"; to: 0; duration: Theme.fast } }
        displaced: Transition { NumberAnimation { properties: "y"; duration: Theme.normal; easing.type: Easing.OutCubic } }
    }
}
