// Month calendar with local events. Click a day to see or add its events.
import QtQuick
import Quickshell
import qs.styles
import qs.services

Popout {
    id: root
    name: "calendar"
    topCenter: true
    panelWidth: 400
    panelHeight: 36 + body.height

    readonly property string today: Calendar.key(Time.now)
    property int year
    property int month            // 0-11
    property string selected: ""  // a day, or "" for upcoming events
    property var draft: null      // the event being added or edited
    readonly property var shown: selected ? Calendar.on(selected) : Calendar.from(today)
    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7

    function show(d: date): void { year = d.getFullYear(); month = d.getMonth(); }
    function move(step: int): void { show(new Date(year, month + step, 1)); }
    function parse(day: string): date { const p = day.split("-"); return new Date(p[0], p[1] - 1, p[2]); }
    function reset(): void { draft = null; selected = ""; show(Time.now); }
    function edit(event: var): void {
        draft = event;
        title.text = event.title; time.text = event.time;
        title.invalid = time.invalid = false;
        show(parse(event.date));
        title.input.forceActiveFocus();
    }
    function pick(day: string): void {
        if (draft) draft = Object.assign({}, draft, { date: day });
        else selected = selected === day ? "" : day;
    }
    function commit(): void {
        const t = time.text.trim().match(/^([01]?\d|2[0-3]):([0-5]\d)$/);
        title.invalid = !title.text.trim();
        time.invalid = !t && time.text.trim() !== "";
        if (title.invalid || time.invalid) return;
        Calendar.save({ id: draft.id, title: title.text.trim(), date: draft.date, time: t ? t[1].padStart(2, "0") + ":" + t[2] : "" });
        draft = null;
    }
    onOpened: reset()

    Column {
        id: body
        width: parent.width
        spacing: 12

        Item {
            width: parent.width; height: 34
            Label { text: Qt.formatDate(new Date(root.year, root.month, 1), "MMMM yyyy"); font.pixelSize: 18; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 4
                IconButton { icon: Icons.left; iconSize: 20; onClicked: root.move(-1) }
                IconButton { icon: Icons.right; iconSize: 20; onClicked: root.move(1) }
            }
        }

        Grid {
            id: grid
            readonly property real cell: width / 7
            width: parent.width
            columns: 7
            Repeater {
                model: 7
                Label {
                    required property int index
                    width: grid.cell; height: 24
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.locale().dayName((root.firstDay + index) % 7, Locale.ShortFormat)
                    font.pixelSize: 11; color: Theme.muted
                }
            }
            Repeater {
                model: 42
                Item {
                    id: day
                    required property int index
                    readonly property int offset: (new Date(root.year, root.month, 1).getDay() - root.firstDay + 7) % 7
                    readonly property date date: new Date(root.year, root.month, index - offset + 1)
                    readonly property string key: Calendar.key(date)
                    readonly property bool isToday: key === root.today
                    readonly property bool chosen: key === (root.draft?.date ?? root.selected)
                    width: grid.cell; height: 38
                    Rectangle {
                        anchors.centerIn: parent
                        width: 34; height: 34; radius: 17
                        color: day.isToday ? Theme.pink : hover.containsMouse || day.chosen ? Theme.cardHover : Theme.alpha(Theme.cardHover, 0)
                        border.width: day.chosen ? 2 : 0
                        border.color: Theme.purple
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                    }
                    Label {
                        anchors.centerIn: parent
                        text: day.date.getDate()
                        font.weight: day.isToday ? Font.Bold : Font.Normal
                        color: day.isToday ? Theme.background : day.date.getMonth() === root.month ? Theme.text : Theme.alpha(Theme.muted, 0.55)
                    }
                    Rectangle {
                        visible: Calendar.on(day.key).length > 0
                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 5 }
                        width: 4; height: 4; radius: 2
                        color: day.isToday ? Theme.background : Theme.pink
                    }
                    MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.pick(day.key) }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.hairline }

        Item {
            width: parent.width; height: 30
            Label {
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: 15; font.weight: Font.DemiBold
                text: root.draft ? (root.draft.id ? "Edit event" : "New event") : root.selected ? Qt.formatDate(root.parse(root.selected), "dddd, d MMMM") : "Upcoming"
            }
            Label {
                visible: root.draft !== null
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: root.draft ? Qt.formatDate(root.parse(root.draft.date), "ddd d MMM yyyy") : ""
                color: Theme.pink
            }
            IconButton {
                visible: root.draft === null
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                size: 30; iconSize: 18; icon: Icons.plus
                onClicked: root.edit({ id: "", title: "", date: root.selected || root.today, time: "" })
            }
        }

        // --- Add or edit ---
        Column {
            visible: root.draft !== null
            width: parent.width
            spacing: 10
            Row {
                width: parent.width
                spacing: 10
                Field { id: title; width: parent.width - time.width - 10; placeholder: "Title"; input.KeyNavigation.tab: time.input; onAccepted: root.commit() }
                Field { id: time; width: 92; placeholder: "HH:mm"; input.KeyNavigation.tab: title.input; onAccepted: root.commit() }
            }
            Item {
                width: parent.width; height: 32
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Click a day to change the date"; font.pixelSize: 12; color: Theme.muted }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 6
                    TextButton { text: "Cancel"; onClicked: root.draft = null }
                    TextButton { text: "Save"; primary: true; onClicked: root.commit() }
                }
            }
        }

        // --- Event list ---
        Label { visible: !root.draft && root.shown.length === 0; width: parent.width; height: 44; horizontalAlignment: Text.AlignHCenter; text: root.selected ? "Nothing on this day" : "No upcoming events"; color: Theme.muted }
        ListView {
            visible: !root.draft && count > 0
            width: parent.width
            height: Math.min(contentHeight, 212)
            clip: true
            spacing: 6
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: root.shown; objectProp: "id" }
            delegate: Rectangle {
                id: row
                required property var modelData
                width: ListView.view.width; height: 48
                radius: Theme.radiusSmall
                color: rowArea.containsMouse ? Theme.cardHover : Theme.card
                Behavior on color { ColorAnimation { duration: Theme.fast } }
                MouseArea { id: rowArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.edit(row.modelData) }
                Rectangle { x: 10; width: 3; height: 24; radius: 2; color: Theme.pink; anchors.verticalCenter: parent.verticalCenter }
                Column {
                    anchors { left: parent.left; leftMargin: 24; right: bin.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    spacing: 1
                    Label { width: parent.width; text: row.modelData.title; font.weight: Font.DemiBold }
                    Label { width: parent.width; font.pixelSize: 11; color: Theme.muted; text: (row.modelData.date === root.today ? "Today" : Qt.formatDate(root.parse(row.modelData.date), "ddd d MMM")) + (row.modelData.time ? " · " + row.modelData.time : "") }
                }
                IconButton { id: bin; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } size: 30; iconSize: 16; icon: Icons.trash; accent: Theme.red; onClicked: Calendar.remove(row.modelData.id) }
            }
        }
    }

    component TextButton: Rectangle {
        id: button
        property string text
        property bool primary: false
        signal clicked()
        implicitWidth: label.implicitWidth + 28
        implicitHeight: 32
        radius: 16
        color: primary ? Theme.pink : area.containsMouse ? Theme.cardHover : Theme.card
        opacity: primary && area.containsMouse ? 0.88 : 1
        Label { id: label; anchors.centerIn: parent; text: button.text; font.weight: Font.DemiBold; color: button.primary ? Theme.background : Theme.text }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: button.clicked() }
    }
}
