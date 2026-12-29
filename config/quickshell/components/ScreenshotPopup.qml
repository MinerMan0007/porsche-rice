// Screenshots with grim and slurp, saved to Pictures/Screenshots.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.styles
import qs.services

Popout {
    id: root
    name: "screenshot"
    panelWidth: 300
    panelHeight: 36 + body.implicitHeight
    property bool copy: true
    property string window: ""   // address of the window in use when the popup opened
    property string mode: ""
    onOpened: active.running = true

    // Asks Hyprland, because Quickshell does not know the window until focus changes.
    Process {
        id: active
        command: ["hyprctl", "activewindow", "-j"]
        stdout: StdioCollector { onStreamFinished: root.window = (text.match(/"address": "0x(\w+)"/) ?? ["", ""])[1] }
    }

    function take(what: string): void { mode = what; Ui.close(); delay.restart(); }

    // Lets the popup fade out first, so it is not in the picture.
    Timer {
        id: delay
        interval: Theme.fast + 200
        onTriggered: Quickshell.execDetached(["sh", "-c", `
            dir="\${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
            file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
            fail() { notify-send -a Screenshot "Screenshot failed" "$1"; exit 1; }
            mkdir -p "$dir" || fail "Cannot write to $dir"
            case $1 in
                screen) set -- "$1" "$2" "$3" "$4" -o "$2" ;;
                area) area=$(slurp -d -w 2 -c "$5" -b 00000066) || exit 0   # cancelled
                      sleep 0.15   # until the selection frame is off the screen
                      set -- "$1" "$2" "$3" "$4" -g "$area" ;;
                window) area=$(hyprctl clients | awk -v w="$3" '/^Window /{on = $2 == w} on && $1 == "at:"{at = $2} on && $1 == "size:"{sub(",", "x", $2); print at, $2; exit}')
                      [ -n "$area" ] || fail "No active window"
                      set -- "$1" "$2" "$3" "$4" -g "$area" ;;
            esac
            copy=$4; shift 4
            grim "$@" "$file" || fail "grim could not capture the screen"
            [ "$copy" = true ] && wl-copy -t image/png < "$file" && note=" and copied"
            notify-send -a Screenshot "Screenshot saved$note" "$file"
        `, "screenshot", root.mode, root.screen?.name ?? "", root.window, String(root.copy), String(Theme.pink)])
    }

    Column {
        id: body
        width: parent.width
        spacing: 10
        Label { height: 30; text: "Screenshot"; font.pixelSize: 18; font.weight: Font.DemiBold }
        ToggleTile { width: parent.width; icon: Icons.monitor; title: "Fullscreen"; status: "This monitor"; onClicked: root.take("screen") }
        ToggleTile { width: parent.width; icon: Icons.area; title: "Select area"; status: "Drag to select, Esc to cancel"; onClicked: root.take("area") }
        ToggleTile { width: parent.width; icon: Icons.window; title: "Active window"; status: root.window ? "The window in use" : "No active window"; interactive: root.window !== ""; onClicked: root.take("window") }
        ToggleTile { width: parent.width; icon: Icons.copy; title: "Copy to clipboard"; status: root.copy ? "On" : "Off"; active: root.copy; onClicked: root.copy = !root.copy }
    }
}
