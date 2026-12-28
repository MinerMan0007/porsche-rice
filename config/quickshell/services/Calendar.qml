pragma Singleton
// Local calendar events, kept in ~/.local/share/porsche-rice/calendar.json.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property alias events: store.events   // [{ id, title, date: "yyyy-MM-dd", time: "HH:mm" or "" }]

    function key(d: date): string { return Qt.formatDate(d, "yyyy-MM-dd"); }
    function on(day: string): var { return events.filter(e => e.date === day); }
    function from(day: string): var { return events.filter(e => e.date >= day); }

    // Adds the event, or replaces the one with the same id.
    function save(event: var): void {
        const e = Object.assign({}, event, { id: event.id || Date.now().toString(36) });
        store.events = [...events.filter(x => x.id !== e.id), e]
            .sort((a, b) => (a.date + a.time).localeCompare(b.date + b.time));
        file.writeAdapter();
    }
    function remove(id: string): void {
        store.events = events.filter(e => e.id !== id);
        file.writeAdapter();
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/porsche-rice/calendar.json"
        blockLoading: true
        printErrors: false   // the file does not exist until the first event
        onSaveFailed: error => console.warn("calendar: could not save events:", FileViewError.toString(error))
        JsonAdapter { id: store; property var events: [] }
    }
}
