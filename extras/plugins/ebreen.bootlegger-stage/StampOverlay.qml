import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons

// Collector's Vinyl Obi-Strip overlay moment: briefly flashes at top-right
// when pressing / switching a K.G.L.W. Bootlegger tour stop, then cleanly
// dissolves and tears down its layer surface.
PanelWindow {
    id: overlay
    required property var modelData
    property var stage: null

    screen: modelData
    anchors { top: true; right: true }
    margins { top: 44; right: 20 }
    implicitWidth: 348
    implicitHeight: 92
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "bootlegger-stamp"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    readonly property var sv: Color.shellValues
    readonly property color acc1: Color.accent
    readonly property color acc2: Color.flatColor(sv["bootlegger.accent2"] || "#ff4fc3", acc1)
    readonly property color wax: Color.flatColor(sv["bootlegger.wax"] || "#ffe145", acc1)

    property bool shown: false

    Component.onCompleted: {
        enterTimer.start()
        dismissTimer.start()
    }

    Timer { id: enterTimer; interval: 25; onTriggered: overlay.shown = true }
    Timer { id: dismissTimer; interval: 2300; onTriggered: { overlay.shown = false; teardownTimer.start() } }
    Timer { id: teardownTimer; interval: 380; onTriggered: if (overlay.stage) overlay.stage.clearStamp() }

    Rectangle {
        id: card
        width: parent.width
        height: parent.height
        radius: 10
        color: Util.alpha("#0b0d12", 0.90)
        border.width: 1.5
        border.color: overlay.acc1
        opacity: overlay.shown ? 1.0 : 0.0
        x: overlay.shown ? 0 : 28
        Behavior on opacity { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
        Behavior on x { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

        // Left vertical obi-strip spot-ink gradient spine
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 1
            width: 7
            radius: 4
            gradient: Gradient {
                GradientStop { position: 0.0; color: overlay.acc1 }
                GradientStop { position: 0.55; color: overlay.acc2 }
                GradientStop { position: 1.0; color: overlay.wax }
            }
        }

        Row {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 14
            anchors.topMargin: 12
            anchors.bottomMargin: 12
            spacing: 12

            Rectangle {
                width: 68
                height: 68
                radius: 5
                color: "#06070a"
                border.width: 1
                border.color: Util.alpha(overlay.acc1, 0.7)
                clip: true

                Image {
                    anchors.fill: parent
                    source: overlay.stage && overlay.stage.stampThumb ? ("file://" + overlay.stage.stampThumb) : ""
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                }
            }

            Column {
                width: parent.width - 80
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3

                Text {
                    width: parent.width
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    text: "NOW PRESSING  //  " + (overlay.stage ? overlay.stage.stampCatalog : "KGLW-BL-01")
                    color: overlay.acc1
                    font.family: Style.font.family
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 0.8
                }

                Text {
                    width: parent.width
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    text: overlay.stage ? overlay.stage.stampTitle : "Live At Red Rocks '22"
                    color: Color.foreground
                    font.family: Style.font.family
                    font.pixelSize: 14
                    font.bold: true
                }

                Text {
                    width: parent.width
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    text: overlay.stage ? overlay.stage.stampSubtitle : "Artwork by Jason Galea"
                    color: Color.muted
                    font.family: Style.font.family
                    font.pixelSize: 11
                }
            }
        }
    }
}
