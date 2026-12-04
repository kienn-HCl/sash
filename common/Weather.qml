// Weather from Open-Meteo (https://open-meteo.com/, free, no API key). The place is chosen by
// name (Open-Meteo geocoding) and saved to sash.json as "weather"; nothing else is sent.
pragma Singleton
import QtQuick

QtObject {
    id: weather

    // { name, admin, country, latitude, longitude } or null
    readonly property var place: Theme.store.json && Theme.store.json.weather ? Theme.store.json.weather : null

    property var current: null   // { temperature, apparent, humidity, code, wind, isDay, time }
    property var hourly: []      // [{ time: Date, temperature, code, precipitation, isDay }] next 24 h
    property var daily: []       // [{ date: Date, code, max, min, precipitation, sunrise, sunset }]
    property bool loading: false
    property string error: ""
    property date updatedAt
    property string fetchedFor: ""   // place key of the data shown

    property var searchResults: []
    property bool searching: false

    readonly property int maxAgeMs: 15 * 60 * 1000

    function placeKey(p) { return p ? p.latitude + "," + p.longitude : "" }

    // Fetch if there is no data for the place yet or it is older than maxAgeMs.
    function refreshIfStale() {
        if (!place) return
        if (fetchedFor !== placeKey(place) || !updatedAt.getTime() || Date.now() - updatedAt.getTime() > maxAgeMs)
            refresh()
    }

    function get(url, done) {
        const xhr = new XMLHttpRequest()
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status === 200) {
                try { done(JSON.parse(xhr.responseText), "") } catch (e) { done(null, "応答を読めませんでした") }
            } else {
                done(null, xhr.status ? "取得に失敗しました (" + xhr.status + ")" : "接続できませんでした")
            }
        }
        xhr.open("GET", url)
        xhr.send()
    }

    function refresh() {
        if (!place || loading) return
        const p = place
        loading = true
        get("https://api.open-meteo.com/v1/forecast?latitude=" + p.latitude + "&longitude=" + p.longitude
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m,is_day"
            + "&hourly=temperature_2m,weather_code,precipitation_probability,is_day"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset"
            + "&timezone=auto&forecast_days=7&wind_speed_unit=ms",
            (data, err) => {
                loading = false
                error = err
                if (!data) return
                const c = data.current
                current = { temperature: c.temperature_2m, apparent: c.apparent_temperature, humidity: c.relative_humidity_2m,
                            code: c.weather_code, wind: c.wind_speed_10m, isDay: c.is_day === 1 }
                // Times are local to the place ("2026-12-03T14:00"); compare as text with the current hour.
                const nowHour = c.time.slice(0, 13)
                const h = data.hourly
                let start = h.time.findIndex(t => t.slice(0, 13) >= nowHour)
                if (start < 0) start = 0
                const hours = []
                for (let i = start; i < Math.min(h.time.length, start + 24); ++i)
                    hours.push({ hour: parseInt(h.time[i].slice(11, 13)), temperature: h.temperature_2m[i], code: h.weather_code[i],
                                 precipitation: h.precipitation_probability[i], isDay: h.is_day[i] === 1 })
                hourly = hours
                const d = data.daily
                const days = []
                for (let i = 0; i < d.time.length; ++i)
                    days.push({ date: new Date(d.time[i] + "T12:00:00"), code: d.weather_code[i], max: d.temperature_2m_max[i],
                                min: d.temperature_2m_min[i], precipitation: d.precipitation_probability_max[i],
                                sunrise: d.sunrise[i].slice(11, 16), sunset: d.sunset[i].slice(11, 16) })
                daily = days
                updatedAt = new Date()
                fetchedFor = placeKey(p)
            })
    }

    function search(name) {
        if (name.trim() === "") { searchResults = []; return }
        searching = true
        get("https://geocoding-api.open-meteo.com/v1/search?count=8&language=ja&format=json&name=" + encodeURIComponent(name.trim()),
            (data, err) => {
                searching = false
                error = err
                searchResults = data && data.results ? data.results.map(r => ({
                    name: r.name, admin: r.admin1 || "", country: r.country || "",
                    latitude: Math.round(r.latitude * 1000) / 1000, longitude: Math.round(r.longitude * 1000) / 1000 })) : []
            })
    }

    function setPlace(p) {
        Theme.store.writeJson(Object.assign({}, Theme.store.json || {}, { weather: p }))
        current = null; hourly = []; daily = []; fetchedFor = ""
        searchResults = []
        Qt.callLater(refresh)
    }

    // WMO weather interpretation codes.
    function describe(code) {
        if (code === 0) return "快晴"
        if (code === 1) return "晴れ"
        if (code === 2) return "晴れ時々曇り"
        if (code === 3) return "曇り"
        if (code === 45 || code === 48) return "霧"
        if (code >= 51 && code <= 57) return "霧雨"
        if (code === 61 || code === 80) return "小雨"
        if (code === 63 || code === 81) return "雨"
        if (code === 65 || code === 82) return "強い雨"
        if (code === 66 || code === 67) return "着氷性の雨"
        if (code === 71 || code === 85) return "小雪"
        if (code === 73 || code === 77) return "雪"
        if (code === 75 || code === 86) return "大雪"
        if (code === 95) return "雷雨"
        if (code === 96 || code === 99) return "雷雨 (ひょう)"
        return "不明"
    }
    function icon(code, isDay) {
        if (code <= 1) return isDay === false ? Icons.moon : Icons.sun
        if (code === 2) return isDay === false ? Icons.cloudMoon : Icons.cloudSun
        if (code === 3) return Icons.cloud
        if (code === 45 || code === 48) return Icons.cloudFog
        if (code >= 71 && code <= 77 || code === 85 || code === 86) return Icons.cloudSnow
        if (code >= 95) return Icons.cloudLightning
        return Icons.cloudRain
    }
}
