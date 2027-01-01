// Quick settings. Controls without matching hardware are hidden or say so.
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking as Nm   // qualified: it also exports a `Network` type
import qs.styles
import qs.services

Popout {
    id: root
    name: "control"
    panelWidth: 400
    panelHeight: body.implicitHeight + 36
    property string confirming: ""   // power action waiting for a second click

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connectedDevice: Bluetooth.devices.values.find(d => d.connected) ?? null

    onOpened: { Themes.refresh(); confirming = ""; Brightness.refresh(); }
    Timer { id: reset; interval: 3000; onTriggered: root.confirming = "" }

    function power(action: string, command: list<string>, confirm: bool): void {
        if (confirm && confirming !== action) { confirming = action; reset.restart(); return; }
        confirming = "";
        Ui.close();
        if (action === "Restart" || action === "Shut down") Power.begin(action, command);
        else Quickshell.execDetached(command);
    }

    Column {
        id: body
        width: parent.width
        spacing: 14

        Item {
            width: parent.width; height: 34
            Label { text: "Control center"; font.pixelSize: 18; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
            Label { text: "up " + SystemStats.uptime; mono: true; font.pixelSize: 12; color: Theme.muted; anchors { right: parent.right; verticalCenter: parent.verticalCenter } }
        }

        Grid {
            id: tiles
            readonly property real cell: (width - spacing) / 2
            width: parent.width
            columns: 2
            spacing: 10
            ToggleTile {
                width: tiles.cell
                icon: Network.wifi || !Network.wired ? (Nm.Networking.wifiEnabled && Network.wifi ? Icons.wifi : Icons.wifiOff) : Icons.ethernet
                title: Network.wifi || !Network.wired ? "Wi-Fi" : "Ethernet"
                status: Network.wifi ? (Nm.Networking.wifiEnabled ? Network.wifiNetwork?.name ?? "Not connected" : "Off")
                      : Network.wired ? "Connected" : "No adapter"
                active: Network.wifi ? Nm.Networking.wifiEnabled : Network.wired !== null
                interactive: Network.wifi !== null
                onClicked: Network.toggleWifi()
            }
            ToggleTile {
                width: tiles.cell
                icon: active ? Icons.bluetooth : Icons.bluetoothOff
                title: "Bluetooth"
                status: !root.adapter ? "No adapter" : !root.adapter.enabled ? "Off" : root.connectedDevice?.name ?? "On"
                active: root.adapter?.enabled ?? false
                interactive: root.adapter !== null
                onClicked: root.adapter.enabled = !root.adapter.enabled
            }
            ToggleTile {
                width: tiles.cell
                icon: Icons.night
                title: "Night light"
                status: !NightLight.available ? "hyprsunset missing" : NightLight.active ? "On" : "Off"
                active: NightLight.active
                interactive: NightLight.available
                onClicked: NightLight.toggle()
            }
            ToggleTile {
                width: tiles.cell
                icon: Notifications.silent ? Icons.bellOff : Icons.bell
                title: "Do not disturb"
                status: Notifications.silent ? "On" : "Off"
                active: Notifications.silent
                onClicked: Notifications.silent = !Notifications.silent
            }
        }

        NeonSlider { visible: Audio.available; width: parent.width; icon: Audio.icon; value: Audio.volume; dimmed: Audio.muted; onMoved: v => Audio.setVolume(v); onIconClicked: Audio.toggleMute() }
        NeonSlider { visible: Audio.micAvailable; width: parent.width; icon: Audio.micMuted ? Icons.micOff : Icons.mic; value: Audio.micVolume; dimmed: Audio.micMuted; onMoved: v => Audio.setMicVolume(v); onIconClicked: Audio.toggleMic() }
        NeonSlider { visible: Brightness.available; width: parent.width; icon: Icons.brightness; value: Brightness.value; onMoved: v => Brightness.apply(v) }

        Rectangle {
            visible: Battery.available
            width: parent.width; height: 50
            radius: Theme.radius
            color: Theme.card
            Glyph { id: bat; x: 16; anchors.verticalCenter: parent.verticalCenter; text: Battery.icon; font.pixelSize: 20; color: Theme.purple }
            Label { anchors { left: bat.right; leftMargin: 12; verticalCenter: parent.verticalCenter } text: Battery.status }
            Label { mono: true; anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } text: Math.round(Battery.level * 100) + "%"; font.weight: Font.Bold }
        }

        // --- Themes: one tile per file in themes/ ---
        Grid {
            id: themes
            visible: Themes.list.length > 1
            width: parent.width
            columns: 2
            spacing: 10
            Repeater {
                model: Themes.list
                Rectangle {
                    id: tile
                    required property var modelData
                    readonly property bool active: Theme.current === modelData.id
                    width: (themes.width - themes.spacing) / 2; height: 50
                    radius: Theme.radius
                    color: tileArea.containsMouse ? Theme.cardHover : Theme.card
                    border.width: active ? 2 : 1
                    border.color: active ? Theme.pink : Theme.hairline
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                    Rectangle {
                        id: swatch
                        x: 14; width: 22; height: 22; radius: 11
                        anchors.verticalCenter: parent.verticalCenter
                        gradient: Gradient {
                            GradientStop { position: 0; color: tile.modelData.colors.secondary }
                            GradientStop { position: 0.5; color: tile.modelData.colors.primary }
                            GradientStop { position: 1; color: tile.modelData.colors.tertiary }
                        }
                    }
                    Label {
                        anchors { left: swatch.right; leftMargin: 10; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                        text: tile.modelData.name
                        font.pixelSize: 12; font.weight: Font.DemiBold
                        color: tile.active ? Theme.text : Theme.muted
                    }
                    MouseArea { id: tileArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Themes.apply(tile.modelData.id) }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.hairline }

        Column {
            width: parent.width
            spacing: 8
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 20
                IconButton { size: 48; iconSize: 21; icon: Icons.lock; onClicked: root.power("Lock", ["hyprlock"], false) }
                IconButton { size: 48; iconSize: 21; icon: Icons.sleep; onClicked: root.power("Suspend", ["systemctl", "suspend"], false) }
                IconButton { size: 48; iconSize: 21; icon: Icons.logout; accent: Theme.red; active: root.confirming === "Log out"; onClicked: root.power("Log out", ["sh", "-c", "if uwsm check is-active >/dev/null 2>&1; then uwsm stop; else hyprctl dispatch 'hl.dsp.exit()'; fi"], true) }
                IconButton { size: 48; iconSize: 21; icon: Icons.restart; accent: Theme.red; active: root.confirming === "Restart"; onClicked: root.power("Restart", ["systemctl", "reboot"], true) }
                IconButton { size: 48; iconSize: 21; icon: Icons.power; accent: Theme.red; active: root.confirming === "Shut down"; onClicked: root.power("Shut down", ["systemctl", "poweroff"], true) }
            }
            Label { anchors.horizontalCenter: parent.horizontalCenter; height: 16; font.pixelSize: 12; color: Theme.red; text: root.confirming ? root.confirming + "? Click again to confirm" : "" }
        }
    }
}
