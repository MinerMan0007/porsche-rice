// Workspace indicator: dots, with the active one stretched into a neon pill.
import QtQuick
import Quickshell.Hyprland
import qs
import qs.styles

Row {
    id: root
    property var screen
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int activeId: monitor?.activeWorkspace?.id ?? 1
    spacing: 4

    function go(id: int): void {
        // Hyprland's Lua configuration uses Lua dispatchers over IPC.
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = ${id} })` : `workspace ${id}`);
    }

    Repeater {
        model: Math.max(Config.workspaceCount, root.activeId)
        Item {
            id: slot
            required property int index
            readonly property int wsId: index + 1
            readonly property bool active: root.activeId === wsId
            readonly property var ws: Hyprland.workspaces.values.find(w => w.id === wsId) ?? null
            readonly property bool occupied: (ws?.toplevels.values.length ?? 0) > 0

            width: active ? 38 : 16
            height: 28
            Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }

            Rectangle {
                anchors.centerIn: parent
                width: slot.active ? parent.width - 4 : hover.containsMouse ? 11 : 8
                height: slot.active ? 10 : width
                radius: height / 2
                color: slot.ws?.urgent ? Theme.red : slot.occupied ? Theme.text : Theme.alpha(Theme.muted, 0.55)
                Behavior on color { ColorAnimation { duration: Theme.fast } }
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    opacity: slot.active ? 1 : 0
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Theme.red }
                        GradientStop { position: 1; color: Theme.pink }
                    }
                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                }
            }
            MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(slot.wsId) }
        }
    }
}
