import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.Commons

// K.G.L.W. Bootlegger Live Stage service.
// Strictly gated on Color.shellValues["desktop.style"] === "bootlegger" —
// creates zero windows and runs zero timers in every other Omarchy theme.
Item {
    id: root
    property var shell: null
    readonly property bool active: Color.shellValues["desktop.style"] === "bootlegger"
    readonly property string home: Quickshell.env("HOME")

    property real energy: 0.22
    property real pulseLevel: 0.0
    property bool idle: false
    property bool paused: false

    // Vinyl Obi-Strip stamp state
    property var stops: []
    property bool stampActive: false
    property var stampScreen: null
    property string stampCatalog: ""
    property string stampTitle: ""
    property string stampSubtitle: ""
    property string stampThumb: ""
    property int stampSerial: 0

    signal snapshotRequested(string path, string screenName)

    function bump(amount) {
        if (!active) return
        energy = Math.min(1.0, energy + amount)
    }

    function triggerPulse() {
        if (!active) return
        energy = Math.min(1.0, energy + 0.35)
        pulseLevel = 1.0
        pulseDecay.restart()
    }

    function showStampForSlug(slug) {
        if (!active) return
        var found = null
        for (var i = 0; i < stops.length; i++) {
            if (stops[i].slug === slug) { found = stops[i]; break }
        }
        stampCatalog = found ? found.catalogNo : Color.pick("bootlegger.catalog", "KGLW-BL-01")
        stampTitle = found ? found.title : Color.pick("bootlegger.title", "Live At Red Rocks '22")
        stampSubtitle = found ? ("Art: " + found.artist + " · " + found.location) : Color.pick("bootlegger.venue", "")
        stampThumb = found ? found.thumb : (home + "/.config/omarchy/bootlegger/thumbs/" + Color.pick("bootlegger.stop", "red-rocks-22") + ".png")

        var fm = Hyprland.focusedMonitor
        stampScreen = Quickshell.screens.find(function(s) { return fm && s.name === fm.name }) || Quickshell.screens[0] || null
        stampActive = false
        stampSerial++
        Qt.callLater(function() { if (root.active && root.stampScreen) root.stampActive = true })
        triggerPulse()
    }

    function clearStamp() {
        stampActive = false
    }

    FileView {
        id: stopsFile
        path: root.home + "/.config/omarchy/bootlegger/stops.json"
        printErrors: false
        onLoaded: {
            try {
                var parsed = JSON.parse(text())
                if (Array.isArray(parsed)) root.stops = parsed
            } catch (e) {}
        }
    }

    onActiveChanged: if (active) stopsFile.reload()
    Component.onCompleted: if (active) stopsFile.reload()

    // React organically to Hyprland desktop activity
    Connections {
        target: Hyprland
        enabled: root.active
        function onRawEvent(e) {
            var name = e.name
            if (name === "openwindow" || name === "closewindow") root.bump(0.14)
            else if (name === "workspacev2") root.bump(0.08)
            else if (name === "activewindowv2") root.bump(0.03)
        }
    }

    Timer {
        interval: 8000
        repeat: true
        running: root.active && !root.idle
        onTriggered: root.energy = Math.max(0.16, root.energy * 0.94)
    }

    Timer {
        id: pulseDecay
        interval: 1200
        onTriggered: root.pulseLevel = 0.0
    }

    IdleMonitor {
        enabled: root.active
        timeout: 240
        respectInhibitors: true
        onIsIdleChanged: root.idle = isIdle
    }

    Variants {
        model: root.active ? Quickshell.screens : []
        delegate: StageWindow { stage: root }
    }

    Variants {
        model: root.active && root.stampActive && root.stampScreen ? [root.stampScreen] : []
        delegate: StampOverlay { stage: root }
    }

    IpcHandler {
        target: "bootlegger"
        function status(): string {
            return JSON.stringify({
                active: root.active,
                stop: Color.pick("bootlegger.stop", ""),
                catalog: Color.pick("bootlegger.catalog", ""),
                paused: root.paused,
                idle: root.idle,
                energy: Number(root.energy.toFixed(3)),
                stamps: root.stampSerial,
                stopsLoaded: root.stops.length
            })
        }
        function pause(): string { root.paused = true; return "paused" }
        function resume(): string { root.paused = false; return "running" }
        function toggle(): string { root.paused = !root.paused; return root.paused ? "paused" : "running" }
        function pulse(): string { root.triggerPulse(); return "pulsed" }
        function stamp(slug: string): string {
            root.showStampForSlug(slug || Color.pick("bootlegger.stop", "red-rocks-22"))
            return "stamped"
        }
        function snapshot(path: string, screen: string): string {
            root.snapshotRequested(path, screen || "")
            return "requested"
        }
    }
}
