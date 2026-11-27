import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons

// Per-screen translucent Liquid-Light stage layer on WlrLayer.Bottom
// (above Omarchy's gatefold wallpaper, below all windows, click-through).
PanelWindow {
    id: win
    required property var modelData
    property var stage: null

    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "bootlegger-stage"
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    readonly property var monitor: Hyprland.monitorFor(modelData)
    readonly property var ws: monitor ? monitor.activeWorkspace : null
    readonly property int screenIndex: Quickshell.screens.indexOf(modelData)
    readonly property bool fullscreen: ws ? ws.hasFullscreen : false
    readonly property bool emptySpace: ws ? ws.toplevels.values.length === 0 : false
    readonly property bool running: !fullscreen && !(stage && (stage.idle || stage.paused))

    property real energy: stage ? stage.energy : 0.18
    Behavior on energy { NumberAnimation { duration: 2400; easing.type: Easing.InOutQuad } }

    property real pulse: stage ? stage.pulseLevel : 0.0
    Behavior on pulse { NumberAnimation { duration: 1400; easing.type: Easing.OutCubic } }

    property real clock: 12.0 + screenIndex * 47.0

    // Integrate monotonic shader phase at 20 fps so speed shifts are always
    // continuous and never jump or reverse the oil-plate flow.
    Timer {
        interval: 50
        repeat: true
        running: win.running
        onTriggered: win.clock += 0.05 * (0.13 + win.energy * 0.05)
    }

    readonly property var sv: Color.shellValues
    readonly property color c1: Color.accent
    readonly property color c2: Color.flatColor(sv["bootlegger.accent2"] || "#ff4fc3", c1)
    readonly property color c3: Color.flatColor(sv["bootlegger.wax"] || "#ffe145", c1)

    ShaderEffect {
        id: liquidFx
        anchors.fill: parent
        visible: !(win.stage && win.stage.paused)
        layer.enabled: true
        layer.smooth: true
        layer.textureSize: Qt.size(Math.max(64, Math.round(width * 0.75)), Math.max(64, Math.round(height * 0.75)))

        property real time: win.clock
        property real energy: win.energy
        property real pulse: win.pulse
        property real seed: 0.23 + win.screenIndex * 0.31
        property size res: Qt.size(width, height)
        property color color1: win.c1
        property color color2: win.c2
        property color color3: win.c3
        fragmentShader: Qt.resolvedUrl("shaders/liquid.frag.qsb")
    }

    // Subtle live stage status telemetry in the bottom-right margin on empty workspaces only
    Rectangle {
        visible: opacity > 0.01
        opacity: win.emptySpace && !win.fullscreen ? 0.85 : 0.0
        Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 64
        anchors.bottomMargin: 58
        height: 24
        width: tickerRow.implicitWidth + 20
        radius: 4
        color: Util.alpha(Color.background, 0.72)
        border.width: 1
        border.color: Util.alpha(win.c1, 0.35)

        Row {
            id: tickerRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                width: 6
                height: 6
                radius: 3
                anchors.verticalCenter: parent.verticalCenter
                color: (win.stage && win.stage.paused) ? Color.muted : win.c1
            }

            Text {
                textFormat: Text.PlainText
                text: (win.stage && win.stage.paused ? "LIQUID LIGHTS PAUSED" : "LIQUID LIGHTS LIVE")
                      + "  ·  " + Color.pick("bootlegger.catalog", "KGLW-BL-01")
                      + "  ·  WS " + (win.ws ? win.ws.id : 1)
                color: Color.foreground
                font.family: Style.font.family
                font.pixelSize: 11
                font.bold: true
                font.letterSpacing: 0.5
            }
        }
    }

    Connections {
        target: win.stage
        function onSnapshotRequested(path, screenName) {
            if (screenName && screenName !== "" && screenName !== win.modelData.name) return
            liquidFx.grabToImage(function(res) { res.saveToFile(path) })
        }
    }
}
