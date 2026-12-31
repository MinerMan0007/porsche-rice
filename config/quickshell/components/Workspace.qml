// Workspace indicator: dots, with a neon pill that glides to the active one.
import QtQuick
import Quickshell.Hyprland
import qs
import qs.styles

Item {
    id: root
    property var screen
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int activeId: monitor?.activeWorkspace?.id ?? 1
    implicitWidth: dots.width
    implicitHeight: 28

    function go(id: int): void {
        // Hyprland's Lua configuration uses Lua dispatchers over IPC.
        Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = ${id} })` : `workspace ${id}`);
    }

    // The leading edge of the pill arrives first, so it stretches on the way.
    readonly property real target: (activeId - 1) * 20 + 2   // every dot before it is 16 wide, plus 4 spacing
    property real from: 2
    property real to: 36
    Component.onCompleted: { from = target; to = target + 34; }
    onTargetChanged: {
        const forward = target > from;
        left.duration = forward ? Theme.slow : Theme.normal;
        right.duration = forward ? Theme.normal : Theme.slow;
        glide.restart();
    }
    ParallelAnimation {
        id: glide
        NumberAnimation { id: left; target: root; property: "from"; to: root.target; easing.type: Easing.OutCubic }
        NumberAnimation { id: right; target: root; property: "to"; to: root.target + 34; easing.type: Easing.OutCubic }
    }

    Row {
        id: dots
        spacing: 4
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
                    width: hover.containsMouse && !slot.active ? 11 : 8
                    height: width
                    radius: height / 2
                    color: slot.ws?.urgent ? Theme.red : slot.occupied ? Theme.text : Theme.alpha(Theme.muted, 0.55)
                    opacity: slot.active ? 0 : 1
                    Behavior on width { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                    Behavior on opacity { NumberAnimation { duration: Theme.normal } }
                }
                MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(slot.wsId) }
            }
        }
    }
    Rectangle {
        x: root.from
        width: Math.max(10, root.to - root.from)
        height: 10; radius: 5
        anchors.verticalCenter: parent.verticalCenter
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.red }
            GradientStop { position: 1; color: Theme.pink }
        }
    }
}
