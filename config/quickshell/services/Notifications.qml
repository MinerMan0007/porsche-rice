pragma Singleton
// The desktop's org.freedesktop.Notifications server, plus history and popups.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs

Singleton {
    id: root
    property bool silent: false
    property var popups: []      // currently shown as toasts, newest first
    property var received: ({})  // notification id -> arrival time (ms)
    readonly property var history: [...server.trackedNotifications.values].reverse()
    readonly property int count: server.trackedNotifications.values.length

    function hidePopup(n: var): void { popups = popups.filter(p => p !== n); }
    function clear(): void {
        popups = [];
        for (const n of [...server.trackedNotifications.values]) n.dismiss();
    }
    function age(id: int, now: real): string {
        const m = Math.floor((now - (received[id] ?? now)) / 60000);
        return m < 1 ? "now" : m < 60 ? m + "m" : m < 1440 ? Math.floor(m / 60) + "h" : Math.floor(m / 1440) + "d";
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            root.received[n.id] = Date.now();
            n.closed.connect(() => { root.hidePopup(n); delete root.received[n.id]; });
            if (!n.lastGeneration && (!root.silent || n.urgency === NotificationUrgency.Critical))
                root.popups = [n, ...root.popups.filter(p => p !== n)].slice(0, 4);
        }
    }
}
