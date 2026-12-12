import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import QtQuick
import QtQuick.Effects

Scope {
  id: root
  property string pass: ""
  property string error: ""
  function lock() { error = ""; session.locked = true }
  PamContext {
    id: pam
    onPamMessage: if (responseRequired) respond(root.pass)
    onCompleted: result => {
      root.pass = ""
      if (result === PamResult.Success) session.locked = false
      else root.error = "Wrong password"
    }
  }
  SystemClock { id: clock; precision: SystemClock.Minutes }
  WlSessionLock {
    id: session
    WlSessionLockSurface {
      color: "black"
      Image {
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop
        source: "file://" + Theme.home + "/.local/share/spoonyspoonicus/wallpapers/thumbs/" + Theme.wall + ".jpg"
        layer.enabled: true
        layer.effect: MultiEffect { blurEnabled: true; blur: 1.0; blurMax: 48 }
      }
      Column {
        anchors.centerIn: parent; spacing: 18
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: Theme.accent
          text: Qt.formatDateTime(clock.date, "HH:mm"); font.pixelSize: 160; font.bold: true }
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: Theme.fg
          text: root.error || Qt.formatDateTime(clock.date, "ddd d MMM"); font.pixelSize: 24 }
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter
          width: 280; height: 44; radius: 22; color: Theme.glass
          TextInput { anchors.fill: parent; anchors.margins: 13; focus: true
            echoMode: TextInput.Password; color: Theme.fg
            enabled: !pam.active
            onEnabledChanged: if (enabled) forceActiveFocus()
            onAccepted: { root.pass = text; text = ""; pam.start() } } }
      }
    }
  }
}
