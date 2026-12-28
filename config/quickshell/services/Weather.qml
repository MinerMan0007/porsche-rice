pragma Singleton
// Forecast for the selected city, from open-meteo.com. The cities, the choice and
// the last answers are kept in ~/.local/share/porsche-rice/weather.json.
import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.styles

Singleton {
    id: root
    readonly property alias cities: store.cities   // [{ name, country, latitude, longitude }]
    readonly property var city: cities.find(c => key(c) === store.selected) ?? cities[0] ?? null
    readonly property var entry: city ? store.cache[key(city)] ?? null : null   // { time, data }
    readonly property var data: entry?.data ?? null
    readonly property bool ready: data !== null
    readonly property date updated: new Date(entry?.time ?? 0)

    readonly property real temperature: data?.current.temperature_2m ?? 0
    readonly property real feelsLike: data?.current.apparent_temperature ?? 0
    readonly property real wind: data?.current.wind_speed_10m ?? 0
    readonly property real high: data?.daily.temperature_2m_max[0] ?? 0
    readonly property real low: data?.daily.temperature_2m_min[0] ?? 0
    readonly property var rainChance: data?.daily.precipitation_probability_max?.[0] ?? null   // null: not available
    readonly property string icon: iconFor(data?.current.weather_code ?? 0, data?.current.is_day ?? 1)
    readonly property string description: describe(data?.current.weather_code ?? 0)
    readonly property string today: describe(data?.daily.weather_code[0] ?? 0)
    // Every third hour from now: [{ hour, temperature, icon }]
    readonly property var hours: data ? [0, 3, 6, 9, 12].filter(i => i < data.hourly.time.length).map(i => ({
        hour: data.hourly.time[i].slice(11, 16),
        temperature: data.hourly.temperature_2m[i],
        icon: iconFor(data.hourly.weather_code[i], data.hourly.is_day[i])
    })) : []

    property var results: []        // cities found by search()
    property string searchState     // "", "searching", "none" or "failed"

    property bool settled: false    // the saved choice has been read, or there is none
    property var attempted: ({})    // key -> time of the last request

    function key(c: var): string { return c.latitude + "," + c.longitude; }
    function snowy(code: int): bool { return (code >= 71 && code <= 77) || code === 85 || code === 86; }
    function iconFor(code: int, day: int): string {
        return code === 0 ? (day ? Icons.sun : Icons.night) : code <= 2 ? Icons.partlyCloudy : code === 3 ? Icons.cloud
            : code <= 48 ? Icons.fog : snowy(code) ? Icons.snow : code >= 95 ? Icons.storm : Icons.rain;
    }
    function describe(code: int): string {
        return code === 0 ? "Clear" : code <= 2 ? "Partly cloudy" : code === 3 ? "Overcast"
            : code <= 48 ? "Fog" : snowy(code) ? "Snow" : code >= 95 ? "Thunderstorm" : code <= 57 ? "Drizzle" : "Rain";
    }

    function select(c: var): void {
        store.selected = key(c);
        file.writeAdapter();
        refresh();
    }
    function add(c: var): void {
        if (!cities.some(x => key(x) === key(c))) store.cities = [...cities, c];
        clearSearch();
        select(c);
    }
    function remove(c: var): void {
        if (cities.length < 2) return;
        const cache = Object.assign({}, store.cache);
        delete cache[key(c)];
        store.cache = cache;
        store.cities = cities.filter(x => key(x) !== key(c));
        select(city);
    }
    function clearSearch(): void { results = []; searchState = ""; }

    function get(url: string, done: var): void {
        const x = new XMLHttpRequest();
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return;
            let answer = null;
            try { if (x.status === 200) answer = JSON.parse(x.responseText); } catch (e) { console.warn("weather: unexpected response"); }
            done(answer);
        };
        x.open("GET", url);
        x.send();
    }
    function search(name: string): void {
        if (!name.trim()) { clearSearch(); return; }
        results = [];
        searchState = "searching";
        get(`https://geocoding-api.open-meteo.com/v1/search?count=4&language=en&name=${encodeURIComponent(name.trim())}`, a => {
            results = (a?.results ?? []).map(r => ({ name: r.name, country: r.country ?? "", latitude: r.latitude, longitude: r.longitude }));
            searchState = !a ? "failed" : results.length ? "" : "none";
        });
    }

    // Asks only when the answer is over 30 minutes old, and at most every 2 minutes
    // while there is no connection.
    function refresh(): void {
        if (!city) return;
        const id = key(city), now = Date.now();
        if (now - (entry?.time ?? 0) < 1800000 || now - (attempted[id] ?? 0) < 120000) return;
        attempted[id] = now;
        get(`https://api.open-meteo.com/v1/forecast?latitude=${city.latitude}&longitude=${city.longitude}`
            + "&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m,is_day"
            + "&hourly=temperature_2m,weather_code,is_day&forecast_hours=13"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&forecast_days=1"
            + "&wind_speed_unit=ms&timezone=auto", a => {
            if (!a?.current || !a.daily || !a.hourly) return;
            store.cache = Object.assign({}, store.cache, { [id]: { time: Date.now(), data: a } });
            file.writeAdapter();
        });
    }
    // Only compares times; also catches up soon after the computer wakes.
    Timer { interval: 60000; repeat: true; triggeredOnStart: true; running: root.settled && root.city !== null; onTriggered: root.refresh() }

    FileView {
        id: file
        path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/porsche-rice/weather.json"
        blockLoading: true
        onLoaded: root.settled = true
        onLoadFailed: root.settled = true
        printErrors: false   // the file does not exist until the first answer
        onSaveFailed: error => console.warn("weather: could not save:", FileViewError.toString(error))
        JsonAdapter {
            id: store
            property string selected: ""
            property var cities: Config.weatherCities
            property var cache: ({})
        }
    }
}
