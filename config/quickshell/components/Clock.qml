// Large desktop clock with date and optional weather.
import QtQuick
import qs.styles
import qs.services

Column {
    spacing: 2
    Row {
        LiveLabel { value: Qt.formatDateTime(Time.now, "HH"); font.pixelSize: 148; font.weight: Font.Bold; font.letterSpacing: -7 }
        Label { text: ":"; font.pixelSize: 132; font.weight: Font.Light; color: Theme.pink; leftPadding: 8; rightPadding: 2 }
        LiveLabel { value: Qt.formatDateTime(Time.now, "mm"); font.pixelSize: 148; font.weight: Font.Light; font.letterSpacing: -7 }
    }
    Row {
        leftPadding: 8
        spacing: 12
        Rectangle {
            width: 34; height: 3; radius: 2
            anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.red }
                GradientStop { position: 1; color: Theme.pink }
            }
        }
        Label { text: Qt.formatDateTime(Time.now, "dddd"); font.pixelSize: 21; font.weight: Font.DemiBold }
        Label { text: Qt.formatDateTime(Time.now, "d MMMM yyyy"); font.pixelSize: 21; color: Theme.alpha(Theme.text, 0.7) }
    }
    WeatherWidget { visible: Weather.ready; topPadding: 14; leftPadding: 8 }
}
