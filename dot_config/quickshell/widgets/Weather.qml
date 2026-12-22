pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// open-meteo.com forecast for Store.location (no API key). Refreshed at most every 30 minutes,
// only when a visible widget asks; the last answer is cached for the next start.
Singleton {
    id: root
    property var data: null
    property bool failed: false
    property bool searching: false
    property string searchError: ""
    property double fetched: 0
    property bool busy: false
    readonly property string key: Store.location.lat + "," + Store.location.lon
    readonly property bool current: data !== null && data.key === key

    function refresh() {
        if (busy || (current && Date.now() - fetched < 30 * 60000)) return
        const asked = key
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            root.busy = false
            let o = null
            try { if (x.status === 200) o = JSON.parse(x.responseText) } catch (e) {}
            root.failed = !o || !o.current
            if (root.failed) return
            o.key = asked
            root.fetched = Date.now()
            root.data = o
            cache.setText(JSON.stringify({ fetched: root.fetched, data: o }))
            if (asked !== root.key) root.refresh()
        }
        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + Store.location.lat + "&longitude=" + Store.location.lon
            + "&current=temperature_2m,weather_code,is_day&hourly=temperature_2m,weather_code,is_day"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_hours=7&forecast_days=6")
        x.timeout = 15000
        busy = true
        x.send()
    }

    function search(name) {
        if (name.trim() === "" || searching) return
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            root.searching = false
            let hit = null
            try { hit = JSON.parse(x.responseText).results[0] } catch (e) {}
            if (!hit) { root.searchError = x.status === 200 ? "City not found" : "No connection"; return }
            Store.setLocation({ name: hit.name, lat: hit.latitude, lon: hit.longitude })
            root.refresh()
        }
        x.open("GET", "https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(name.trim()))
        x.timeout = 15000
        searching = true
        searchError = ""
        x.send()
    }

    // WMO weather code to label and icon
    function kind(code, day) {
        if (code === 0) return { label: day ? "Sunny" : "Clear", icon: day ? "sun" : "moon" }
        if (code <= 2) return { label: "Partly Cloudy", icon: day ? "cloud-sun" : "cloud-moon" }
        if (code === 3) return { label: "Cloudy", icon: "cloud" }
        if (code <= 48) return { label: "Fog", icon: "cloud-fog" }
        if (code <= 57) return { label: "Drizzle", icon: "cloud-rain" }
        if (code <= 67) return { label: "Rain", icon: "cloud-rain" }
        if (code <= 77) return { label: "Snow", icon: "cloud-snow" }
        if (code <= 82) return { label: "Showers", icon: "cloud-rain" }
        if (code <= 86) return { label: "Snow", icon: "cloud-snow" }
        return { label: "Thunderstorm", icon: "cloud-lightning" }
    }

    FileView {
        id: cache
        path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/desktop-weather.json"
        blockLoading: true
        printErrors: false
    }
    Component.onCompleted: {
        try { const o = JSON.parse(cache.text()); data = o.data; fetched = o.fetched } catch (e) {}
    }
}
