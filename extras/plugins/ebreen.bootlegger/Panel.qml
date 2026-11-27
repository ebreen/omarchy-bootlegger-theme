pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Bootlegger Record Crate popup: visual 2-column browser for all 10 live tour
// pressings with official cover art thumbnails, spot-ink swatches, 1-click
// desktop re-inking, randomizer, and Liquid Lights projector controls.
Panel {
  id: root
  moduleName: "ebreen.bootlegger"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root
  readonly property var api: bar

  readonly property string home: Quickshell.env("HOME")
  readonly property var sv: Commons.Color.shellValues
  readonly property string currentSlug: sv["bootlegger.stop"] || "red-rocks-22"
  readonly property string currentCatalog: sv["bootlegger.catalog"] || "KGLW-BL-01"
  readonly property string currentTitle: sv["bootlegger.title"] || "Live At Red Rocks '22"
  readonly property string currentArtist: sv["bootlegger.artist"] || "Jason Galea"
  readonly property string currentVenue: sv["bootlegger.venue"] || "Red Rocks Amphitheatre"
  readonly property color textColor: Commons.Color.popups.text
  readonly property color mutedColor: Commons.Color.muted
  readonly property color accentColor: Commons.Color.accent
  readonly property color accent2Color: Commons.Color.flatColor(sv["bootlegger.accent2"] || "#ff4fc3", accentColor)
  readonly property color waxColor: Commons.Color.flatColor(sv["bootlegger.wax"] || "#ffe145", accentColor)

  property var stops: []
  property bool shaderPaused: false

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

  Process {
    id: stageStatusProc
    command: ["omarchy-shell", "bootlegger", "status"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          var s = JSON.parse(text.trim())
          root.shaderPaused = !!s.paused
        } catch (e) {}
      }
    }
  }

  onOpenedChanged: {
    if (opened) {
      stopsFile.reload()
      if (!stageStatusProc.running) stageStatusProc.running = true
    }
  }

  function open() {
    setCenterHoverRevealSuppressed(false)
    root.controller.show()
  }

  function openFromHotkey() {
    root.controller.show()
    Qt.callLater(function() { if (root.opened) setCenterHoverRevealSuppressed(true) })
  }

  function close() {
    setCenterHoverRevealSuppressed(false)
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.openFromHotkey()
  }

  function switchPanel(direction) {
    if (api && typeof api.switchPanelFrom === "function")
      return api.switchPanelFrom(root.barIdentity, direction)
    return false
  }

  function setCenterHoverRevealSuppressed(value) {
    if (api && typeof api.setCenterHoverRevealSuppressed === "function")
      api.setCenterHoverRevealSuppressed(value)
  }

  function selectStop(slug) {
    if (api) api.run("bootlegger-switch " + slug)
    root.close()
  }

  function spinRandom() {
    if (api) api.run("bootlegger-switch --random")
    root.close()
  }

  function toggleLiquidLights() {
    if (api) api.run("omarchy-shell bootlegger toggle")
    root.shaderPaused = !root.shaderPaused
  }

  function triggerPulse() {
    if (api) api.run("omarchy-shell bootlegger pulse")
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(468))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      implicitHeight: body.implicitHeight
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: direction => root.switchPanel(direction)

      Column {
        id: body
        width: parent.width
        spacing: Style.spacing.md

        // --- Header: active pressing banner + spot-ink chips ---
        Item {
          width: parent.width
          height: headerCol.implicitHeight

          Column {
            id: headerCol
            width: parent.width - swatchRow.width - Style.spacing.md
            spacing: Style.space(2)

            Row {
              spacing: Style.spacing.sm

              Rectangle {
                radius: 3
                color: root.accentColor
                width: catLabel.implicitWidth + Style.space(10)
                height: catLabel.implicitHeight + Style.space(4)
                anchors.verticalCenter: parent.verticalCenter

                Text {
                  id: catLabel
                  anchors.centerIn: parent
                  textFormat: Text.PlainText
                  text: root.currentCatalog
                  color: Commons.Color.background
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: true
                }
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                textFormat: Text.PlainText
                text: "K.G.L.W. BOOTLEGGER CRATE"
                color: root.mutedColor
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: true
                font.letterSpacing: 0.6
              }
            }

            Text {
              width: parent.width
              textFormat: Text.PlainText
              elide: Text.ElideRight
              text: root.currentTitle
              color: root.textColor
              font.family: Style.font.family
              font.pixelSize: Style.font.heading
              font.bold: true
            }

            Text {
              width: parent.width
              textFormat: Text.PlainText
              elide: Text.ElideRight
              text: root.currentVenue + " · Art: " + root.currentArtist
              color: root.mutedColor
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }
          }

          // Spot-ink plate indicators
          Row {
            id: swatchRow
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: Style.space(4)
            spacing: Style.space(5)

            Rectangle { width: 10; height: 10; radius: 5; color: root.accentColor }
            Rectangle { width: 10; height: 10; radius: 5; color: root.accent2Color }
            Rectangle { width: 10; height: 10; radius: 5; color: root.waxColor }
          }
        }

        PanelSeparator { foreground: root.textColor }

        // --- 2-Column Visual Record Crate (all 10 live pressings) ---
        Grid {
          id: crateGrid
          width: parent.width
          columns: 2
          rowSpacing: Style.spacing.sm
          columnSpacing: Style.spacing.sm

          readonly property real cardWidth: Math.floor((width - columnSpacing) / 2)

          Repeater {
            model: root.stops

            delegate: Rectangle {
              id: card
              required property var modelData
              readonly property bool active: modelData.slug === root.currentSlug
              readonly property color stopAcc1: modelData.accent || root.accentColor
              readonly property color stopAcc2: modelData.accent2 || root.accent2Color

              width: crateGrid.cardWidth
              height: Style.space(64)
              radius: Style.space(7)
              color: active
                ? Util.alpha(stopAcc1, 0.16)
                : (cardMouse.containsMouse ? Util.alpha(root.textColor, 0.08) : Util.alpha(root.textColor, 0.03))
              border.width: active ? 1.5 : 1
              border.color: active
                ? stopAcc1
                : (cardMouse.containsMouse ? Util.alpha(stopAcc1, 0.55) : Util.alpha(root.textColor, 0.11))

              Row {
                anchors.fill: parent
                anchors.margins: Style.space(6)
                spacing: Style.space(8)

                // Official cover art thumbnail
                Rectangle {
                  width: Style.space(52)
                  height: Style.space(52)
                  radius: Style.space(4)
                  color: Commons.Color.background
                  clip: true
                  border.width: 1
                  border.color: card.active ? card.stopAcc1 : Util.alpha(root.textColor, 0.18)

                  Image {
                    anchors.fill: parent
                    source: "file://" + card.modelData.thumb
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                  }
                }

                // Pressing metadata
                Column {
                  width: parent.width - Style.space(60)
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.space(2)

                  Row {
                    width: parent.width
                    spacing: Style.space(4)

                    Text {
                      width: parent.width - Style.space(22)
                      textFormat: Text.PlainText
                      elide: Text.ElideRight
                      text: card.modelData.shortLabel
                      color: card.active ? card.stopAcc1 : root.textColor
                      font.family: Style.font.family
                      font.pixelSize: Style.font.bodySmall
                      font.bold: true
                    }

                    Row {
                      anchors.verticalCenter: parent.verticalCenter
                      spacing: Style.space(3)
                      Rectangle { width: 6; height: 6; radius: 3; color: card.stopAcc1 }
                      Rectangle { width: 6; height: 6; radius: 3; color: card.stopAcc2 }
                    }
                  }

                  Text {
                    width: parent.width
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    text: card.modelData.artist
                    color: root.mutedColor
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }

                  Text {
                    width: parent.width
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    text: card.active ? "● PRESSED NOW" : card.modelData.catalogNo
                    color: card.active ? root.waxColor : Util.alpha(root.mutedColor, 0.78)
                    font.family: Style.font.family
                    font.pixelSize: Math.max(9, Style.font.caption - 1)
                    font.bold: card.active
                  }
                }
              }

              MouseArea {
                id: cardMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selectStop(card.modelData.slug)
              }
            }
          }
        }

        PanelSeparator { foreground: root.textColor }

        // --- Footer Stage Controls ---
        Row {
          width: parent.width
          spacing: Style.spacing.sm

          readonly property real btnW: Math.floor((width - spacing * 2) / 3)

          Rectangle {
            width: parent.btnW
            height: Style.space(30)
            radius: Style.space(6)
            color: shufMouse.containsMouse ? Util.alpha(root.accentColor, 0.22) : Util.alpha(root.accentColor, 0.11)
            border.width: 1
            border.color: Util.alpha(root.accentColor, 0.45)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: "SHUFFLE"
              color: root.accentColor
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
            }

            MouseArea {
              id: shufMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.spinRandom()
            }
          }

          Rectangle {
            width: parent.btnW
            height: Style.space(30)
            radius: Style.space(6)
            color: lightMouse.containsMouse ? Util.alpha(root.accent2Color, 0.22) : Util.alpha(root.textColor, 0.06)
            border.width: 1
            border.color: root.shaderPaused ? Util.alpha(root.textColor, 0.16) : Util.alpha(root.accent2Color, 0.55)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: root.shaderPaused ? "LIGHTS: OFF" : "LIGHTS: ON"
              color: root.shaderPaused ? root.mutedColor : root.accent2Color
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
            }

            MouseArea {
              id: lightMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.toggleLiquidLights()
            }
          }

          Rectangle {
            width: parent.btnW
            height: Style.space(30)
            radius: Style.space(6)
            color: pulseMouse.containsMouse ? Util.alpha(root.waxColor, 0.22) : Util.alpha(root.textColor, 0.06)
            border.width: 1
            border.color: Util.alpha(root.waxColor, 0.45)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: "JAM PULSE"
              color: root.waxColor
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
            }

            MouseArea {
              id: pulseMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: root.triggerPulse()
            }
          }
        }
      }
    }
  }
}
