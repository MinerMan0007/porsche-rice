// Toasts in the top right corner. Hovering one keeps it on screen.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs
import qs.styles
import qs.services

PanelWindow {
    id: root
    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null
    visible: Notifications.popups.length > 0 && (Ui.panel === "" || Ui.panel === "launcher")
    anchors { top: true; right: true }
    margins { top: 10; right: 12 }
    implicitWidth: 380
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "porsche-popups"

    Column {
        id: column
        width: parent.width
        spacing: 8
        move: Transition { NumberAnimation { property: "y"; duration: Theme.normal; easing.type: Easing.OutCubic } }
        Repeater {
            model: ScriptModel { values: Notifications.popups }
            NotificationItem {
                id: item
                required property var modelData
                notification: modelData
                popup: true
                width: column.width
                NumberAnimation on arrival { from: 0; to: 1; duration: Theme.slow; easing.type: Theme.enter }
                SequentialAnimation {
                    id: leave
                    NumberAnimation { target: item; property: "arrival"; to: 0; duration: Theme.normal; easing.type: Easing.InCubic }
                    ScriptAction { script: item.modelData.transient ? item.modelData.expire() : Notifications.hidePopup(item.modelData) }
                }
                Timer {
                    // Critical notifications stay until dismissed. The spec's
                    // timeout (ms) is honoured when an application sets one.
                    interval: item.modelData.expireTimeout > 0 ? item.modelData.expireTimeout : Config.popupTimeout
                    running: item.modelData.urgency !== NotificationUrgency.Critical && !item.hovered
                    onTriggered: leave.start()
                }
            }
        }
    }
}
