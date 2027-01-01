// Floating top bar: three islands over the wallpaper.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.styles
import qs.services

PanelWindow {
    id: root
    anchors { top: true; left: true; right: true }
    margins { top: 10; left: 12; right: 12 }
    implicitHeight: 42
    color: "transparent"
    WlrLayershell.namespace: "porsche-bar"

    // Icon + value, coloured red when the value needs attention.
    component Stat: Item {
        id: stat
        property string icon
        property string value
        property bool hot: false
        property bool interactive: false
        signal clicked()
        signal scrolled(real step)
        implicitWidth: statRow.width
        implicitHeight: 28
        anchors.verticalCenter: parent?.verticalCenter
        Row {
            id: statRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Glyph { text: stat.icon; font.pixelSize: 15; color: stat.hot ? Theme.red : Theme.purple; anchors.verticalCenter: parent.verticalCenter }
            Label { text: stat.value; mono: true; font.pixelSize: 12; color: stat.hot ? Theme.red : Theme.text; anchors.verticalCenter: parent.verticalCenter }
        }
        MouseArea {
            anchors.fill: parent
            enabled: stat.interactive
            cursorShape: Qt.PointingHandCursor
            onClicked: stat.clicked()
            onWheel: w => stat.scrolled(w.angleDelta.y > 0 ? 0.05 : -0.05)
        }
    }
    component Divider: Rectangle { width: 1; height: 16; color: Theme.hairline; anchors.verticalCenter: parent?.verticalCenter }

    // --- Left: launcher, workspaces, window title ---
    Card {
        id: left
        height: parent.height
        radius: height / 2
        width: leftRow.width + 22
        Row {
            id: leftRow
            x: 6
            height: parent.height
            spacing: 8
            IconButton { anchors.verticalCenter: parent.verticalCenter; size: 32; iconSize: 17; icon: Icons.arch; accent: Theme.red; onClicked: Ui.toggle("launcher") }
            Workspace { anchors.verticalCenter: parent.verticalCenter; screen: root.screen }
            Divider { visible: title.visible }
            Label {
                id: title
                readonly property var toplevel: Hyprland.activeToplevel
                anchors.verticalCenter: parent.verticalCenter
                visible: text !== ""
                text: toplevel?.workspace?.active ? toplevel.title : ""
                color: Theme.muted
                width: Math.min(implicitWidth, Math.max(0, (root.width - center.width) / 2 - 330))
            }
        }
    }

    // --- Centre: date and time ---
    Card {
        id: center
        lively: true
        pressed: centerArea.pressed
        anchors.horizontalCenter: parent.horizontalCenter
        height: parent.height
        radius: height / 2
        width: clockRow.width + 36
        Row {
            id: clockRow
            anchors.centerIn: parent
            spacing: 10
            Label { text: Qt.formatDateTime(Time.now, "ddd d MMM"); color: Theme.muted; anchors.verticalCenter: parent.verticalCenter }
            LiveLabel { value: Qt.formatDateTime(Time.now, "HH:mm"); font.pixelSize: 15; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
        }
        MouseArea { id: centerArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggle("calendar") }
    }

    // --- Weather, next to the date; only icon and temperature when space is short ---
    Card {
        id: weather
        lively: true
        pressed: weatherArea.pressed
        readonly property bool roomy: shot.x - center.x - center.width > weatherRow.fullWidth + 44
        visible: Weather.ready
        anchors { left: center.right; leftMargin: 8 }
        height: parent.height
        radius: height / 2
        width: weatherRow.width + 28
        Row {
            id: weatherRow
            readonly property real fullWidth: glyph.width + degrees.width + summary.implicitWidth + 2 * spacing
            anchors.centerIn: parent
            spacing: 8
            Glyph { id: glyph; text: Weather.icon; font.pixelSize: 17; color: Theme.pink; anchors.verticalCenter: parent.verticalCenter }
            Label { id: degrees; text: Math.round(Weather.temperature) + "°"; font.pixelSize: 15; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
            Label { id: summary; visible: weather.roomy; text: (Weather.city?.name ?? "") + " · " + Weather.description; color: Theme.muted; anchors.verticalCenter: parent.verticalCenter }
        }
        MouseArea { id: weatherArea; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggle("weather") }
    }

    // --- Screenshot ---
    Card {
        id: shot
        anchors { right: right.left; rightMargin: 8 }
        width: height; height: parent.height
        radius: height / 2
        IconButton { anchors.centerIn: parent; size: 32; iconSize: 17; icon: Icons.camera; onClicked: Ui.toggle("screenshot") }
    }

    // --- Right: system state and panel buttons ---
    Card {
        id: right
        anchors.right: parent.right
        height: parent.height
        radius: height / 2
        width: rightRow.width + 24
        Row {
            id: rightRow
            x: 18
            height: parent.height
            spacing: 14
            Tray { id: tray; anchors.verticalCenter: parent.verticalCenter }
            Divider { visible: tray.visible }
            Stat { icon: Icons.cpu; value: Math.round(SystemStats.cpu * 100) + "%"; hot: SystemStats.cpu > 0.85 }
            Stat { icon: Icons.memory; value: Math.round(SystemStats.memory * 100) + "%"; hot: SystemStats.memory > 0.85 }
            Stat { visible: SystemStats.hasTemperature; icon: Icons.temperature; value: Math.round(SystemStats.temperature) + "°"; hot: SystemStats.temperature > 80 }
            Divider {}
            Stat { icon: Network.icon; value: Network.label; hot: !Network.connected }
            Stat {
                visible: Audio.available
                icon: Audio.icon
                value: Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%"
                interactive: true
                onClicked: Audio.toggleMute()
                onScrolled: step => Audio.setVolume(Audio.volume + step)
            }
            Stat { visible: Battery.available; icon: Battery.icon; value: Math.round(Battery.level * 100) + "%"; hot: Battery.level < 0.15 && !Battery.charging }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                IconButton {
                    size: 32; iconSize: 17
                    icon: Notifications.silent ? Icons.bellOff : Icons.bell
                    onClicked: Ui.toggle("notifications")
                    Rectangle {
                        scale: Notifications.count > 0 ? 1 : 0
                        Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
                        anchors { right: parent.right; top: parent.top; rightMargin: 6; topMargin: 6 }
                        width: 7; height: 7; radius: 4
                        color: Theme.red
                    }
                }
                IconButton { size: 32; iconSize: 17; icon: Icons.keyboard; onClicked: Ui.toggle("keybinds") }
                IconButton { size: 32; iconSize: 17; icon: Icons.settings; onClicked: Ui.toggle("control") }
            }
        }
    }
}
