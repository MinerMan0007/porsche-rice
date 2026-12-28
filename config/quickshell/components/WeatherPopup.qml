// Today's weather, and the choice of city.
import QtQuick
import qs.styles
import qs.services

Popout {
    id: root
    name: "weather"
    topCenter: true
    panelWidth: 400
    panelHeight: 36 + body.height
    onOpened: { query.text = ""; Weather.clearSearch(); query.input.forceActiveFocus(); }

    component Fact: Column {
        id: fact
        property string icon
        property string title
        property string value
        width: parent.width / 4
        spacing: 3
        Glyph { width: parent.width; text: fact.icon; font.pixelSize: 17; color: Theme.purple }
        Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: fact.value; font.weight: Font.DemiBold }
        Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: fact.title; font.pixelSize: 11; color: Theme.muted }
    }

    // A city: click to choose it.
    component CityRow: Rectangle {
        id: row
        property var city
        property bool active: false
        property bool removable: false
        signal clicked()
        width: parent?.width ?? 0; height: 40
        radius: Theme.radiusSmall
        color: rowArea.containsMouse ? Theme.cardHover : Theme.card
        Behavior on color { ColorAnimation { duration: Theme.fast } }
        MouseArea { id: rowArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.clicked() }
        Glyph { id: pin; x: 12; anchors.verticalCenter: parent.verticalCenter; text: Icons.pin; color: row.active ? Theme.pink : Theme.muted }
        Label {
            anchors { left: pin.right; leftMargin: 10; right: bin.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            text: [row.city.name, row.city.country].filter(s => s).join(", ")
            font.weight: row.active ? Font.DemiBold : Font.Normal
        }
        IconButton { id: bin; visible: row.removable; anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter } size: 28; iconSize: 15; icon: Icons.trash; accent: Theme.red; onClicked: Weather.remove(row.city) }
    }

    Column {
        id: body
        width: parent.width
        spacing: 14

        Item {
            width: parent.width; height: 34
            Label { width: parent.width - stamp.width - 10; text: Weather.city?.name ?? "Weather"; font.pixelSize: 18; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
            Label { id: stamp; text: Weather.ready ? "updated " + Qt.formatDateTime(Weather.updated, "HH:mm") : "No data yet"; mono: true; font.pixelSize: 12; color: Theme.muted; anchors { right: parent.right; verticalCenter: parent.verticalCenter } }
        }

        Row {
            visible: Weather.ready
            spacing: 16
            Glyph { text: Weather.icon; font.pixelSize: 54; color: Theme.pink; anchors.verticalCenter: parent.verticalCenter }
            Label { text: Math.round(Weather.temperature) + "°"; font.pixelSize: 54; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Label { text: Weather.description; font.pixelSize: 15; font.weight: Font.DemiBold }
                Label { text: "Today: " + Weather.today.toLowerCase(); color: Theme.muted }
            }
        }

        Row {
            visible: Weather.ready
            width: parent.width
            Fact { icon: Icons.temperature; title: "High / low"; value: Math.round(Weather.high) + "° / " + Math.round(Weather.low) + "°" }
            Fact { icon: Icons.temperature; title: "Feels like"; value: Math.round(Weather.feelsLike) + "°" }
            Fact { icon: Icons.wind; title: "Wind"; value: Math.round(Weather.wind) + " m/s" }
            Fact { icon: Icons.water; title: "Rain"; value: Weather.rainChance === null ? "–" : Weather.rainChance + "%" }
        }

        Rectangle {
            visible: Weather.ready
            width: parent.width; height: 84
            radius: Theme.radius
            color: Theme.card
            Row {
                anchors { fill: parent; margins: 10 }
                Repeater {
                    model: Weather.hours
                    Column {
                        required property var modelData
                        width: parent.width / 5
                        spacing: 4
                        Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: parent.modelData.hour; mono: true; font.pixelSize: 11; color: Theme.muted }
                        Glyph { width: parent.width; text: parent.modelData.icon; font.pixelSize: 18 }
                        Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Math.round(parent.modelData.temperature) + "°"; font.weight: Font.DemiBold }
                    }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.hairline }

        Column {
            width: parent.width
            spacing: 6
            Repeater {
                model: Weather.cities
                CityRow {
                    required property var modelData
                    city: modelData
                    active: modelData === Weather.city || Weather.key(modelData) === Weather.key(Weather.city)
                    removable: Weather.cities.length > 1
                    onClicked: Weather.select(modelData)
                }
            }
        }

        Column {
            width: parent.width
            spacing: 6
            Field { id: query; width: parent.width; placeholder: "Add a city, then press Enter"; onAccepted: Weather.search(text) }
            Repeater {
                model: Weather.results
                CityRow {
                    required property var modelData
                    city: modelData
                    onClicked: { query.text = ""; Weather.add(modelData); }
                }
            }
            Label { visible: Weather.searchState !== ""; width: parent.width; horizontalAlignment: Text.AlignHCenter; color: Theme.muted; text: Weather.searchState === "searching" ? "Searching…" : Weather.searchState === "none" ? "No city with that name" : "Could not reach the weather service" }
        }
    }
}
