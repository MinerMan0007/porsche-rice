// SDDM sign-in screen (Qt 6). The clock and the panel are where the desktop has them.
// Colours and wallpaper are in data/, which `porsche-login sync` fills; the screen also
// works without them. Try it with `porsche-login preview`.
import QtQuick
import QtQuick.Window
import "."

Rectangle {
    id: root
    width: 1920; height: 1080
    color: Look.background

    // Shown until the wallpaper is there, and when there is none.
    gradient: Gradient {
        GradientStop { position: 0; color: Look.background }
        GradientStop { position: 1; color: Qt.tint(Look.background, Look.alpha(Look.tertiary, 0.6)) }
    }
    Image {
        id: wallpaper
        anchors.fill: parent
        source: Qt.resolvedUrl("data/lock.png")
        fillMode: Image.PreserveAspectCrop
        cache: false
    }
    Rectangle { anchors.fill: parent; visible: wallpaper.status === Image.Ready; color: Look.alpha(Look.background, 0.3) }

    // Other monitors show the background only.
    Loader {
        anchors.fill: parent
        active: primaryScreen
        focus: true
        sourceComponent: Item {
            id: screen
            focus: true

            property int user: Math.max(0, userModel.lastIndex)
            property int session: Math.max(0, sessionModel.lastIndex)
            property bool busy: false
            property bool failed: false
            property bool welcome: false
            property string hint        // replaces "Sign in"
            property string notice      // from the system, for example a locked account

            readonly property int count: users.count
            readonly property var person: count > 0 ? users.objectAt(Math.min(user, count - 1)) : null
            readonly property string login: person ? person.name : who.input.trim()
            readonly property bool cramped: Look.factor < 0.5
            readonly property bool caps: keyboard.enabled && keyboard.capsLock

            // Lists of plain values, from the models of SDDM
            Instantiator { id: users; model: userModel; delegate: QtObject { required property string name; required property string realName; required property bool needsPassword } }
            Instantiator { id: sessions; model: sessionModel; delegate: QtObject { required property string name } }
            function list(from: var, show: var): var { const all = []; for (let i = 0; i < from.count; i++) all.push(show(from.objectAt(i))); return all; }

            function choose(index: int): void { if (!busy) { user = index; reset(); } }
            function reset(): void { field.text = ""; hint = ""; notice = ""; failed = false; }
            function submit(): void {
                if (busy) return;
                if (login === "") { hint = "Enter your name"; who.forceActiveFocus(); return; }
                // An empty password would only count as a failed attempt.
                if (field.text === "" && (!person || person.needsPassword)) { hint = "Enter password"; field.input.forceActiveFocus(); return; }
                busy = true; hint = ""; notice = ""; failed = false;
                if (Look.preview) pretend.start(); else sddm.login(login, field.text, session);
            }

            Timer { id: pretend; interval: 900; onTriggered: field.text === "right" ? sddm.loginSucceeded() : sddm.loginFailed() }
            Connections {
                target: sddm
                function onLoginFailed(): void {
                    screen.busy = false;
                    field.text = "";
                    screen.hint = "Wrong password";
                    screen.failed = true;
                    field.input.forceActiveFocus();
                }
                function onLoginSucceeded(): void { screen.welcome = true; leave.start(); }
                function onInformationMessage(message: string): void { screen.notice = message.trim(); }
            }
            // SDDM closes the window at once; hold it until the counter is full. The
            // session starts meanwhile, and SDDM ends this program after five seconds.
            Connections {
                target: screen.Window.window
                function onClosing(close: var): void { if (leave.running) close.accepted = false; }
            }
            Timer { id: leave; interval: Look.still ? 1 : 650; onTriggered: screen.Window.window.close() }

            readonly property real level: welcome ? 1 : busy ? 0.9 : failed ? 0 : 0.78 * (1 - Math.pow(0.875, field.text.length))

            Item {   // the canvas of DesktopWidgets.qml
                id: canvas
                width: screen.width / Look.factor
                height: screen.height / Look.factor
                scale: Look.factor
                transformOrigin: Item.TopLeft
                Clock { x: 56; y: 78 }
                Loader {
                    width: 930; height: 262
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 28 }
                    sourceComponent: Look.holographic ? skyline : counter
                }
                Component { id: counter; RevCounter { level: screen.level; failed: screen.failed } }
                Component { id: skyline; Skyline { level: screen.level; failed: screen.failed } }
            }

            // Controls keep a readable size, so they are outside the canvas. Tab follows their order.
            Who {
                id: who
                anchors { horizontalCenter: parent.horizontalCenter; bottom: field.top; bottomMargin: (Look.holographic ? 74 : screen.cramped ? 6 : 27) * Look.factor }
                focus: screen.count === 0
                names: screen.list(users, u => u.realName || u.name.charAt(0).toUpperCase() + u.name.slice(1))
                index: screen.user
                status: screen.welcome ? "Welcome" : screen.busy ? "Signing in" : screen.caps ? "Caps Lock is on" : screen.hint || "Sign in"
                warning: screen.failed || screen.caps && !screen.busy
                onChosen: index => { screen.choose(index); }
                onSubmitted: if (field.text === "" && input.trim() !== "") field.input.forceActiveFocus(); else screen.submit()
            }
            PasswordField {
                id: field
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: (Look.holographic ? 35 : screen.cramped ? 42 : 55) * Look.factor }
                focus: screen.count > 0
                failed: screen.failed
                busy: screen.busy
                input.onTextEdited: { screen.failed = false; screen.hint = ""; }
                onSubmitted: screen.submit()
                onStep: by => { if (screen.count > 1) screen.choose((screen.user + by + screen.count) % screen.count); }
            }
            Rectangle {
                visible: screen.notice !== ""
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 302 * Look.factor + 10 }
                width: Math.min(message.implicitWidth + 32, parent.width - 48); height: message.height + 16
                radius: Look.radiusSmall
                color: Look.alpha(Look.background, 0.92)
                border.width: 1; border.color: Look.secondary
                Label { id: message; anchors.centerIn: parent; width: Math.min(implicitWidth, screen.width - 80); text: screen.notice; wrapMode: Text.Wrap; maximumLineCount: 3; horizontalAlignment: Text.AlignHCenter }
            }

            Row {
                id: choices
                readonly property real room: (screen.width - 930 * Look.factor) / 2 - 36 * Look.factor - 8   // up to the panel
                anchors { left: parent.left; leftMargin: 36 * Look.factor; bottom: parent.bottom; bottomMargin: 36 * Look.factor }
                spacing: 9 * Look.size
                Choice {
                    id: sessionChoice
                    icon: "\u{F0379}"
                    most: choices.room - (layoutChoice.visible ? layoutChoice.width + choices.spacing : 0)
                    options: screen.list(sessions, s => s.name)
                    index: screen.session
                    title: options[index] ?? ""
                    visible: options.length > 0
                    onChosen: index => { screen.session = index; }
                }
                Choice {
                    id: layoutChoice
                    icon: "\u{F030C}"
                    visible: keyboard.enabled && keyboard.layouts.length > 0
                    options: keyboard.layouts.map(l => l.longName || l.shortName)
                    index: keyboard.currentLayout
                    title: (keyboard.layouts[index]?.shortName ?? "").toUpperCase()
                    onChosen: index => { keyboard.currentLayout = index; }
                }
            }
            Row {
                anchors { right: parent.right; rightMargin: 36 * Look.factor; bottom: parent.bottom; bottomMargin: 36 * Look.factor }
                spacing: 10 * Look.size
                PowerButton { icon: "\u{F04B2}"; label: "Suspend"; visible: sddm.canSuspend || Look.preview; onTriggered: sddm.suspend() }
                PowerButton { icon: "\u{F0709}"; label: "Restart"; confirm: true; visible: sddm.canReboot || Look.preview; onTriggered: sddm.reboot() }
                PowerButton { icon: "\u{F0425}"; label: "Shut down"; confirm: true; visible: sddm.canPowerOff || Look.preview; onTriggered: sddm.powerOff() }
            }
            Menu { id: menu }

            Component.onCompleted: (count > 0 ? field.input : who).forceActiveFocus()
        }
    }
    Binding { target: Look; property: "factor"; value: Math.min(root.width / 1920, root.height / 1000) }
}
