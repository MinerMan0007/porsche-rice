// Shortcuts viewer. Asks Hyprland for the binds in use each time it opens.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.styles
import qs.services

Popout {
    id: root
    name: "keybinds"
    centered: true
    panelWidth: 620
    panelHeight: 640

    readonly property var categories: ["Window management", "Workspaces", "Applications", "Screenshots", "System controls", "Other shortcuts"]
    property var binds: []   // [{ category, text, combo }]
    readonly property var shown: {
        const words = search.text.toLowerCase().split(/\s+/).filter(w => w);
        const hits = binds.filter(b => { const s = `${b.combo} ${b.text} ${b.category}`.toLowerCase(); return words.every(w => s.includes(w)); });
        // The first row of each category carries its heading.
        return [].concat(...categories.map(c => hits.filter(b => b.category === c).map((b, i) => Object.assign({ heading: i === 0 ? c : "" }, b))));
    }

    function keyName(b: var): string {
        const names = { left: "←", right: "→", up: "↑", down: "↓", Return: "Enter", "mouse:272": "Left mouse", "mouse:273": "Right mouse", "mouse:274": "Middle mouse", mouse_down: "Scroll down", mouse_up: "Scroll up" };
        const key = b.key || (b.catch_all ? "Any key" : "Key " + b.keycode);
        return names[key] ?? key.replace(/^XF86(Audio|Mon)?/, "").replace(/([a-z])([A-Z])/g, "$1 $2");
    }
    function load(json: string): void {
        const rows = new Map();
        for (const b of JSON.parse(json)) {
            const mods = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]].filter(m => b.modmask & m[0]).map(m => m[1] + " + ").join("");
            // Binds without a description still show, named after their dispatcher.
            const raw = b.description || (b.dispatcher.replace(/^HL\.Dispatcher\((.*)\)$/, "$1") + (/^\d*$/.test(b.arg) ? "" : " " + b.arg));
            const category = categories.find(c => raw.startsWith(c + ": ")) ?? "Other shortcuts";
            const text = raw.startsWith(category + ": ") ? raw.slice(category.length + 2) : raw;
            // Same action and modifiers, such as workspaces 1-0, share one row.
            const id = b.description ? [category, text, mods, b.submap].join("|") : rows.size;
            if (!rows.has(id)) rows.set(id, { category: category, text: text + (b.submap ? ` (${b.submap})` : ""), mods: mods, keys: [] });
            rows.get(id).keys.push(keyName(b));
        }
        binds = [...rows.values()].map(r => ({ category: r.category, text: r.text, combo: r.mods + (r.keys.length > 4 ? r.keys[0] + " … " + r.keys[r.keys.length - 1] : r.keys.join(" / ")) }));
    }
    onOpened: { search.text = ""; search.input.forceActiveFocus(); list.positionViewAtBeginning(); query.running = true; }

    Process {
        id: query
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector { onStreamFinished: root.load(text) }
    }

    Label { id: header; height: 34; text: "Keyboard shortcuts"; font.pixelSize: 18; font.weight: Font.DemiBold }
    Field { id: search; anchors { top: header.bottom; topMargin: 8; left: parent.left; right: parent.right } placeholder: "Search shortcuts" }
    Label { visible: list.count === 0; anchors.centerIn: parent; text: "No shortcuts match"; color: Theme.muted }
    ListView {
        id: list
        anchors { top: search.bottom; topMargin: 8; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.shown
        delegate: Item {
            id: row
            required property var modelData
            width: list.width; height: heading.height + 34
            Label { id: heading; visible: text !== ""; width: parent.width; height: visible ? 38 : 0; verticalAlignment: Text.AlignBottom; bottomPadding: 6; text: row.modelData.heading; font.pixelSize: 12; font.weight: Font.DemiBold; color: Theme.pink }
            Label { anchors { left: parent.left; right: keys.left; rightMargin: 12; verticalCenter: keys.verticalCenter } text: row.modelData.text }
            Rectangle {
                id: keys
                anchors { right: parent.right; bottom: parent.bottom; bottomMargin: 4 }
                width: combo.implicitWidth + 20; height: 26
                radius: 8
                color: Theme.card
                border.width: 1
                border.color: Theme.hairline
                Label { id: combo; anchors.centerIn: parent; mono: true; font.pixelSize: 12; text: row.modelData.combo }
            }
        }
    }
}
