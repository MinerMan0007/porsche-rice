pragma Singleton
// Restart and shut down after a short farewell (components/PowerDown.qml).
// The command hangs on the timer here, not on the animation: it runs even if nothing is drawn.
import QtQuick
import Quickshell
import qs

Singleton {
    id: root
    readonly property int duration: 2200
    property string action: ""         // what is under way: "", "Restart" or "Shut down"
    property list<string> command
    property bool sent: false          // the command has run; too late to cancel

    function begin(name: string, run: list<string>): void {
        if (action) return;
        if (Config.reducedMotion) { Quickshell.execDetached(run); return; }
        command = run;
        sent = false;
        action = name;
        wait.restart();
    }
    function cancel(): void {
        if (sent) return;
        wait.stop();
        action = "";
    }

    Timer {
        id: wait
        interval: root.duration
        onTriggered: { root.sent = true; Quickshell.execDetached(root.command); uncover.restart(); }
    }
    // Still here after a while: the system refused, so give the screen back.
    Timer { id: uncover; interval: 5000; onTriggered: root.action = "" }
}
