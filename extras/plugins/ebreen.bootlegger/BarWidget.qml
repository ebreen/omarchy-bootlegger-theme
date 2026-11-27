import QtQuick
import QtQuick.Shapes
import Quickshell.Io
import Quickshell.Hyprland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// K.G.L.W. Bootlegger bar deck:
//   left   = open Record Crate (all 10 live tour pressings)
//   right  = spin a random tour pressing
//   middle = cycle to the next tour pressing
BarWidget {
  id: root
  moduleName: "ebreen.bootlegger"

  readonly property var api: bar
  readonly property var sv: Commons.Color.shellValues
  readonly property bool isBootlegger: sv["desktop.style"] === "bootlegger"
  readonly property string stopSlug: sv["bootlegger.stop"] || "red-rocks-22"
  readonly property string stopLabel: sv["bootlegger.label"] || "RED ROCKS '22"
  readonly property string stopTitle: sv["bootlegger.title"] || "Live At Red Rocks '22"
  readonly property string stopArtist: sv["bootlegger.artist"] || "Jason Galea"
  readonly property color fg: api ? api.barForeground : Commons.Color.foreground
  readonly property color accent1: Commons.Color.accent
  readonly property color accent2: Commons.Color.flatColor(sv["bootlegger.accent2"] || "#ff4fc3", accent1)
  readonly property color waxColor: Commons.Color.flatColor(sv["bootlegger.wax"] || "#ffe145", accent1)

  // --- popup panel lifecycle (matches Omarchy 4.5 Panel contract) ---
  readonly property var panel: panelLoader.item
  readonly property bool opened: panel ? panel.opened === true : false
  readonly property bool popoutSwitchClosing: panel ? panel.popoutSwitchClosing === true : false

  function injectPanel() {
    var p = root.panel
    if (!p) return
    p.bar = root.bar
    p.settings = root.settings
    p.anchorItem = button
    p.hostWidget = root
  }

  onBarChanged: injectPanel()

  function open() {
    if (panel) panel.openFromHotkey()
  }

  function close() {
    if (panel) panel.close()
  }

  function closeForPopoutSwitch() {
    if (panel) panel.closeForPopoutSwitch()
  }

  function togglePanel() {
    if (panel) panel.toggle()
  }

  function runCmd(cmd) {
    if (root.api) root.api.run(cmd)
  }

  property int pressCount: 0
  property int lastButton: 0

  function pressButton(b) {
    pressCount++
    lastButton = b
    if (b === Qt.RightButton) runCmd("bootlegger-switch --random")
    else if (b === Qt.MiddleButton) runCmd("bootlegger-switch --next")
    else togglePanel()
  }

  Loader {
    id: panelLoader
    active: true
    visible: false
    source: Qt.resolvedUrl("Panel.qml")
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  IpcHandler {
    target: "bootlegger-crate"
    function toggle(): string {
      root.togglePanel()
      return root.opened ? "opened" : "closed"
    }
    function click(): string {
      button.triggerPress(Qt.LeftButton)
      return root.opened ? "opened" : "closed"
    }
    function status(): string {
      return JSON.stringify({
        panelReady: panelLoader.status === Loader.Ready,
        opened: root.opened,
        stop: root.stopSlug,
        label: root.stopLabel,
        hasBar: !!root.bar,
        hasPanelBar: !!(root.panel && root.panel.bar),
        hasAnchor: !!(root.panel && root.panel.anchorItem),
        regBar: !!button.registeredBar,
        btnW: Math.round(button.width),
        btnH: Math.round(button.height),
        rootW: Math.round(root.width),
        rootH: Math.round(root.height),
        pressCount: root.pressCount,
        lastButton: root.lastButton
      })
    }
  }

  readonly property bool showLabel: !vertical && stopLabel !== ""
  readonly property real markSize: Math.min(Style.bar.iconCanvas, Style.bar.iconSize + Style.space(2), Math.max(12, barSize - Style.space(4)))

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    foreground: root.fg
    tooltipText: root.stopTitle + " · Art: " + root.stopArtist + "\nLeft: Record Crate · Right: Random · Middle: Next"
    fixedWidth: root.vertical ? -1 : face.width + scaledHorizontalMargin * 2
    fixedHeight: root.vertical ? Style.bar.iconSlot : -1
    onPressed: b => root.pressButton(b)

    Row {
      id: face
      x: (button.width - width) / 2
      y: (button.height - height) / 2
      spacing: Style.space(6)
      scale: button.pressScale

      // Geometric Nonagon Infinity + Lizard-Eye emblem
      Item {
        id: nonagonIcon
        width: root.markSize
        height: root.markSize
        anchors.verticalCenter: parent.verticalCenter

        Shape {
          anchors.fill: parent
          preferredRendererType: Shape.CurveRenderer

          // Outer 9-sided Nonagon polygon
          ShapePath {
            strokeColor: root.accent1
            strokeWidth: 1.6
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            startX: nonagonIcon.width * 0.50; startY: nonagonIcon.height * 0.06
            PathLine { x: nonagonIcon.width * 0.78; y: nonagonIcon.height * 0.16 }
            PathLine { x: nonagonIcon.width * 0.93; y: nonagonIcon.height * 0.42 }
            PathLine { x: nonagonIcon.width * 0.88; y: nonagonIcon.height * 0.72 }
            PathLine { x: nonagonIcon.width * 0.65; y: nonagonIcon.height * 0.91 }
            PathLine { x: nonagonIcon.width * 0.35; y: nonagonIcon.height * 0.91 }
            PathLine { x: nonagonIcon.width * 0.12; y: nonagonIcon.height * 0.72 }
            PathLine { x: nonagonIcon.width * 0.07; y: nonagonIcon.height * 0.42 }
            PathLine { x: nonagonIcon.width * 0.22; y: nonagonIcon.height * 0.16 }
            PathLine { x: nonagonIcon.width * 0.50; y: nonagonIcon.height * 0.06 }
          }

          // Inner Nonagon triad chord
          ShapePath {
            strokeColor: Util.alpha(root.accent2, 0.85)
            strokeWidth: 1.1
            fillColor: "transparent"
            startX: nonagonIcon.width * 0.50; startY: nonagonIcon.height * 0.06
            PathLine { x: nonagonIcon.width * 0.88; y: nonagonIcon.height * 0.72 }
            PathLine { x: nonagonIcon.width * 0.12; y: nonagonIcon.height * 0.72 }
            PathLine { x: nonagonIcon.width * 0.50; y: nonagonIcon.height * 0.06 }
          }

          // Glowing Lizard-Eye / Vinyl Center diamond
          ShapePath {
            strokeColor: "transparent"
            fillColor: root.waxColor
            startX: nonagonIcon.width * 0.50; startY: nonagonIcon.height * 0.34
            PathLine { x: nonagonIcon.width * 0.64; y: nonagonIcon.height * 0.52 }
            PathLine { x: nonagonIcon.width * 0.50; y: nonagonIcon.height * 0.70 }
            PathLine { x: nonagonIcon.width * 0.36; y: nonagonIcon.height * 0.52 }
            PathLine { x: nonagonIcon.width * 0.50; y: nonagonIcon.height * 0.34 }
          }
        }
      }

      // Active tour pressing pill
      Text {
        visible: root.showLabel
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: root.stopLabel
        color: root.fg
        font.family: root.api ? root.api.fontFamily : Style.font.family
        font.pixelSize: Style.font.bodySmall
        font.bold: true
        font.letterSpacing: 0.4
        renderType: Text.NativeRendering
      }

      // Secondary spot-ink indicator pip
      Rectangle {
        visible: root.showLabel
        width: 5
        height: 5
        radius: 2.5
        anchors.verticalCenter: parent.verticalCenter
        color: root.accent2
      }
    }
  }
}
