// volume popup, notifications, polkit prompt
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.Notifications
import Quickshell.Services.Polkit
import QtQuick

Scope {
  id: root
  readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
  property bool center: false
  property bool fresh: false
  property bool osd: false
  PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
  Connections {
    target: root.audio
    function onVolumeChanged() { root.osd = true; hide.restart() }
    function onMutedChanged() { root.osd = true; hide.restart() }
  }
  Timer { id: hide; interval: 1500; onTriggered: root.osd = false }
  Timer { id: toast; interval: 5000; onTriggered: root.fresh = false }
  NotificationServer {
    id: server
    onNotification: n => { n.tracked = true; root.fresh = true; toast.restart() }
  }

  PanelWindow {
    visible: root.osd
    anchors.bottom: true; margins.bottom: 60
    implicitWidth: 260; implicitHeight: 44; color: "transparent"
    WlrLayershell.namespace: "spoonyspoonicus"
    Rectangle {
      anchors.fill: parent; radius: 22; color: Theme.glass
      Rectangle { x: 16; y: 18; height: 8; radius: 4; color: Theme.accent
        width: root.audio?.muted ? 0 : 228 * Math.min(1, root.audio?.volume ?? 0)
        Behavior on width { NumberAnimation { duration: 120 } } }
    }
  }

  PanelWindow {
    visible: (root.center || root.fresh) && server.trackedNotifications.values.length > 0
    anchors { top: true; right: true }
    margins { top: 8; right: 12 }
    implicitWidth: 340; implicitHeight: Math.min(col.height, 600); color: "transparent"
    WlrLayershell.namespace: "spoonyspoonicus"
    Column {
      id: col; spacing: 8
      Repeater {
        model: server.trackedNotifications
        Rectangle {
          required property var modelData
          width: 340; height: body.height + 24; radius: 16; color: Theme.glass
          Column { id: body; x: 14; y: 12; width: 312; spacing: 4
            Text { width: parent.width; text: modelData.summary; textFormat: Text.PlainText; color: Theme.accent; font.bold: true; elide: Text.ElideRight }
            Text { width: parent.width; text: modelData.body; textFormat: Text.PlainText; color: Theme.fg; wrapMode: Text.Wrap; maximumLineCount: 4 }
          }
          MouseArea { anchors.fill: parent; onClicked: parent.modelData.dismiss() }
        }
      }
    }
  }

  PolkitAgent { id: agent }
  PanelWindow {
    visible: agent.isActive
    implicitWidth: 420; implicitHeight: 160; color: "transparent"
    WlrLayershell.namespace: "spoonyspoonicus"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    Rectangle {
      anchors.fill: parent; radius: 22; color: Theme.glass
      Text { x: 20; y: 18; width: 380; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.fg
        text: agent.flow?.message ?? "" }
      Rectangle { x: 20; y: 100; width: 380; height: 38; radius: 12; color: "#33ffffff"
        TextInput { anchors.fill: parent; anchors.margins: 10; focus: true
          echoMode: TextInput.Password; color: Theme.accent
          onAccepted: { agent.flow.submit(text); text = "" }
          Keys.onEscapePressed: { text = ""; agent.flow.cancelAuthenticationRequest() } } }
    }
  }
}
