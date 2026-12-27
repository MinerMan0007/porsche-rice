// Application launcher with ranked search and full keyboard control.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.styles
import qs.services

Popout {
    id: root
    name: "launcher"
    centered: true
    panelWidth: 620
    panelHeight: 36 + 48 + 14 + (list.count ? Math.min(7, list.count) * 58 : 80)

    // Lower is better; -1 means no match.
    function rank(e: var, q: string): int {
        const n = e.name.toLowerCase();
        if (n.startsWith(q)) return 0;
        if (n.split(/[\s-]+/).some(w => w.startsWith(q))) return 1;
        if (n.includes(q)) return 2;
        if ([e.genericName, e.comment, ...e.keywords].some(s => (s ?? "").toLowerCase().includes(q))) return 3;
        return -1;
    }
    function launch(e: var): void {
        if (!e) return;
        Ui.close();
        // execute() ignores Terminal=true, so wrap those entries ourselves.
        if (e.runInTerminal) Quickshell.execDetached({ command: [Config.terminal, "-e", ...e.command], workingDirectory: e.workingDirectory || Quickshell.env("HOME") });
        else e.execute();
    }
    onOpened: { input.text = ""; list.currentIndex = 0; input.forceActiveFocus(); }

    Rectangle {
        id: field
        width: parent.width; height: 48
        radius: Theme.radius
        color: Theme.card
        border.width: 1
        border.color: Theme.alpha(Theme.pink, 0.55)
        Glyph { id: glass; x: 16; anchors.verticalCenter: parent.verticalCenter; text: Icons.search; font.pixelSize: 19; color: Theme.pink }
        TextInput {
            id: input
            anchors { left: glass.right; leftMargin: 12; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            focus: true
            clip: true
            color: Theme.text
            selectionColor: Theme.purple
            font { family: Theme.ui; pixelSize: 17 }
            onTextChanged: list.currentIndex = 0
            Keys.onPressed: e => {
                const ctrl = e.modifiers & Qt.ControlModifier;
                if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab || (ctrl && e.key === Qt.Key_N)) list.incrementCurrentIndex();
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab || (ctrl && e.key === Qt.Key_P)) list.decrementCurrentIndex();
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.launch(list.currentItem?.modelData);
                else return;
                e.accepted = true;
            }
            Label { visible: !input.text; text: "Search applications"; color: Theme.muted; font.pixelSize: 17; anchors.verticalCenter: parent.verticalCenter }
        }
    }
    Label { visible: list.count === 0; anchors { top: field.bottom; topMargin: 42; horizontalCenter: parent.horizontalCenter } text: "No applications match “" + input.text + "”"; color: Theme.muted }
    ListView {
        id: list
        anchors { top: field.bottom; topMargin: 14; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        keyNavigationWraps: true
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Theme.fast
        model: ScriptModel {
            values: {
                const q = input.text.trim().toLowerCase();
                const apps = [...DesktopEntries.applications.values].filter(e => !e.noDisplay);
                const byName = (a, b) => a.name.localeCompare(b.name);
                if (!q) return apps.sort(byName);
                return apps.map(e => ({ e: e, r: root.rank(e, q) })).filter(x => x.r >= 0)
                    .sort((a, b) => a.r - b.r || byName(a.e, b.e)).map(x => x.e);
            }
        }
        highlight: Rectangle {
            radius: Theme.radius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.alpha(Theme.red, 0.30) }
                GradientStop { position: 1; color: Theme.alpha(Theme.purple, 0.16) }
            }
            Rectangle { width: 3; height: 24; radius: 2; color: Theme.red; anchors.verticalCenter: parent.verticalCenter }
        }
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            width: list.width; height: 58
            IconImage { id: icon; x: 16; anchors.verticalCenter: parent.verticalCenter; implicitSize: 34; asynchronous: true; source: Quickshell.iconPath(row.modelData.icon, "application-x-executable") }
            Column {
                anchors { left: icon.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                spacing: 2
                Label { width: parent.width; text: row.modelData.name; font.pixelSize: 15; font.weight: Font.DemiBold }
                Label { width: parent.width; visible: text !== ""; text: row.modelData.comment || row.modelData.genericName; font.pixelSize: 12; color: Theme.muted }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: list.currentIndex = row.index
                onClicked: root.launch(row.modelData)
            }
        }
    }
}
