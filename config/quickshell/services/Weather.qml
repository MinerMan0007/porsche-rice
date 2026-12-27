pragma Singleton
// Optional. Inactive until coordinates are set in Config.qml.
import QtQuick
import Quickshell
import qs
import qs.styles

Singleton {
    id: root
    readonly property bool configured: !isNaN(Config.weatherLatitude) && !isNaN(Config.weatherLongitude)
    property bool ready: false
    property real temperature: 0
    property real wind: 0
    property int code: 0

    readonly property string icon: code === 0 ? Icons.sun : code <= 2 ? Icons.partlyCloudy : code === 3 ? Icons.cloud
        : code <= 48 ? Icons.fog : (code >= 71 && code <= 77) || code === 85 || code === 86 ? Icons.snow : code >= 95 ? Icons.storm : Icons.rain
    readonly property string description: code === 0 ? "Clear" : code <= 2 ? "Partly cloudy" : code === 3 ? "Overcast"
        : code <= 48 ? "Fog" : (code >= 71 && code <= 77) || code === 85 || code === 86 ? "Snow" : code >= 95 ? "Thunderstorm" : "Rain"

    function refresh(): void {
        const x = new XMLHttpRequest();
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || x.status !== 200) return;
            try {
                const c = JSON.parse(x.responseText).current;
                temperature = c.temperature_2m; wind = c.wind_speed_10m; code = c.weather_code;
                ready = true;
            } catch (e) { console.warn("weather: unexpected response"); }
        };
        x.open("GET", `https://api.open-meteo.com/v1/forecast?latitude=${Config.weatherLatitude}&longitude=${Config.weatherLongitude}&current=temperature_2m,weather_code,wind_speed_10m&wind_speed_unit=ms`);
        x.send();
    }
    Timer { interval: 1800000; repeat: true; triggeredOnStart: true; running: root.configured; onTriggered: root.refresh() }
}
