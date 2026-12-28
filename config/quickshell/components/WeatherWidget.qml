// One-line weather summary; only shown once real data has arrived.
import QtQuick
import qs.styles
import qs.services

Row {
    spacing: 10
    Glyph { text: Weather.icon; font.pixelSize: 24; color: Theme.pink; anchors.verticalCenter: temp.verticalCenter }
    Label { id: temp; text: Math.round(Weather.temperature) + "°"; font.pixelSize: 21; font.weight: Font.DemiBold }
    Label {
        anchors.verticalCenter: temp.verticalCenter
        text: [Weather.city?.name, Weather.description, Math.round(Weather.wind) + " m/s"].filter(s => s).join("  ·  ")
        font.pixelSize: 15
        color: Theme.alpha(Theme.text, 0.7)
    }
}
