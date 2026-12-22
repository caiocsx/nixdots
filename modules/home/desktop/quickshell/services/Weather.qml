pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Weather from Open-Meteo via packaged weather script (cached JSON).
Singleton {
    id: root

    property bool available: false
    property string city: ""
    property real temp: 0
    property real feels: 0
    property int humidity: 0
    property real wind: 0
    property int code: 0
    property bool isDay: true
    property var uv: null
    property var clouds: null
    property var daily: []
    property var hourly: []
    property int utcOffset: 0
    property string updated: ""
    property double nowMs: Date.now()
    // Open-Meteo returns local wall times. Compare them in the forecast location.
    readonly property string localTime: localIso(nowMs)
    readonly property var today: daily.find(d => d.day === localTime.slice(0, 10)) ?? null
    readonly property var nextHours: hourly.filter(h => h.time > localTime).slice(0, 6)
    readonly property real solarProgress: {
        if (!today?.sunrise || !today.sunset)
            return 0;
        const start = Date.parse(today.sunrise + ":00Z");
        const duration = Date.parse(today.sunset + ":00Z") - start;
        return duration > 0 ? Math.max(0, Math.min(1, (nowMs + utcOffset * 1000 - start) / duration)) : 0;
    }

    function localIso(ms) {
        return new Date(ms + utcOffset * 1000).toISOString().slice(0, 16);
    }

    Timer {
        interval: 60000
        repeat: true
        running: root.available && Config.weatherEnabled
        onTriggered: root.nowMs = Date.now()
    }

    property bool loading: false
    property string error: ""

    readonly property string icon: iconFor(code, isDay)
    readonly property string description: describe(code)

    function refresh() {
        if (proc.running || !Config.weatherEnabled)
            return;
        loading = true;
        error = "";
        proc.running = true;
    }

    function iconFor(c, day) {
        const g = cp => String.fromCodePoint(cp);
        if (c === 0)
            return day ? g(0xF0599) : g(0xF0594);
        if (c <= 2)
            return day ? g(0xF0595) : g(0xF0F31);
        if (c === 3)
            return g(0xF0590);
        if (c === 45 || c === 48)
            return g(0xF0591);
        if (c >= 95)
            return g(0xF067E);
        if (c === 65 || c === 82)
            return g(0xF0596);
        if ((c >= 51 && c <= 67) || (c >= 80 && c <= 82))
            return g(0xF0597);
        if ((c >= 71 && c <= 77) || c === 85 || c === 86)
            return g(0xF059A);
        return g(0xF0590);
    }

    function describe(c) {
        if (c === 0)
            return "Clear";
        if (c === 1)
            return "Mostly clear";
        if (c === 2)
            return "Partly cloudy";
        if (c === 3)
            return "Overcast";
        if (c === 45 || c === 48)
            return "Fog";
        if (c >= 51 && c <= 57)
            return "Drizzle";
        if (c === 65)
            return "Heavy rain";
        if (c >= 61 && c <= 67)
            return "Rain";
        if (c >= 71 && c <= 77)
            return "Snow";
        if (c >= 80 && c <= 82)
            return "Rain showers";
        if (c === 85 || c === 86)
            return "Snow showers";
        if (c >= 95)
            return "Thunderstorm";
        return "—";
    }

    function parse(raw) {
        let j;
        try {
            j = JSON.parse(raw);
        } catch (e) {
            return;
        }
        if (typeof j?.current?.temperature_2m !== "number")
            return;

        city = Config.weatherCity !== "" ? Config.weatherCity : (j.city ?? "");
        temp = j.current.temperature_2m;
        feels = j.current.apparent_temperature;
        humidity = j.current.relative_humidity_2m;
        wind = j.current.wind_speed_10m;
        code = j.current.weather_code;
        isDay = j.current.is_day === 1;
        uv = j.current.uv_index ?? null;
        clouds = j.current.cloud_cover ?? null;
        utcOffset = j.utc_offset_seconds ?? 0;
        nowMs = Date.now();
        updated = j.fetched_at ? localIso(j.fetched_at * 1000) : (j.current.time ?? "");

        const h = j.hourly ?? {};
        hourly = (h.time ?? []).map((time, i) => ({
                    time: time,
                    temp: h.temperature_2m?.[i],
                    code: h.weather_code?.[i],
                    day: h.is_day?.[i] === 1,
                    rain: h.precipitation_probability?.[i] ?? null
                }));

        const d = j.daily ?? {};
        const out = [];
        for (let i = 0; i < (d.time ?? []).length; i++) {
            const [y, m, dd] = d.time[i].split("-").map(Number);
            out.push({
                day: d.time[i],
                date: new Date(y, m - 1, dd),
                sunrise: d.sunrise?.[i],
                sunset: d.sunset?.[i],
                precipitation: d.precipitation_sum?.[i] ?? null,
                code: d.weather_code?.[i],
                max: d.temperature_2m_max?.[i],
                min: d.temperature_2m_min?.[i],
                rain: d.precipitation_probability_max?.[i] ?? null
            });
        }
        daily = out;
        available = true;
    }

    FileView {
        path: Config.weatherCache
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parse(text())
    }

    Process {
        id: proc
        command: [Config.weatherScript, Config.weatherLat, Config.weatherLon, Config.weatherCity, Config.weatherCache]
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "")
                root.error = text.trim().split("\n").pop()
        }
        onExited: root.loading = false
    }

    Timer {
        interval: Math.max(10, Config.weatherRefreshMinutes) * 60 * 1000
        repeat: true
        running: Config.weatherEnabled
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
