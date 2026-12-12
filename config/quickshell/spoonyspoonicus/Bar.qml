import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import QtQuick

PanelWindow {
  id: bar
  anchors { top: true; left: true; right: true }
  margins { top: 8; left: 12; right: 12 }
  implicitHeight: 40
  color: "transparent"
  WlrLayershell.namespace: "spoonyspoonicus"

  FileView { id: osr; path: "/etc/os-release"; blockLoading: true }
  readonly property string distro: (osr.text().match(/^ID="?([^"\n]+)/m) || [])[1] || "linux"
  readonly property var glyphs: ({ arch: "\uf303", artix: "\uf31f", gentoo: "\uf30d",
    fedora: "\uf30a", nixos: "\uf313", void: "\uf32e", endeavouros: "\uf322", cachyos: "\uf303" })

  // prefer whatever is actually playing
  readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
  readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
  PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

  property string ssid: ""
  Process {
    id: net
    command: ["sh", "-c", "LC_ALL=C nmcli -t -f ACTIVE,SSID device wifi list --rescan no | sed -n 's/^yes://p' | head -n1"]
    stdout: StdioCollector { onStreamFinished: bar.ssid = text.trim() }
  }
  FileView { id: cap; path: "/sys/class/power_supply/BAT0/capacity"; blockLoading: true; printErrors: false }
  FileView { id: chg; path: "/sys/class/power_supply/BAT0/status"; blockLoading: true; printErrors: false }
  Timer {
    interval: 5000; running: true; repeat: true; triggeredOnStart: true
    onTriggered: { net.running = true; cap.reload(); chg.reload() }
  }
  Timer { interval: 1000; repeat: true; running: bar.player?.isPlaying ?? false; onTriggered: bar.player.positionChanged() }
  SystemClock { id: clock; precision: SystemClock.Minutes }

  component Pill: Rectangle {
    default property alias content: inner.data
    height: 40; width: inner.width + 24; radius: 20; color: Theme.pill
    border.width: 1; border.color: "#22ffffff"
    Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
    Row { id: inner; anchors.centerIn: parent; spacing: 8; height: 28 }
  }
  component Label: Text {
    height: 28; verticalAlignment: Text.AlignVCenter
    color: Theme.fg; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 14
  }
  // hoverable button
  component Chip: Rectangle {
    id: chip
    property alias text: t.text
    property alias textColor: t.color
    signal clicked()
    signal scrolled(int dir)
    height: 28; width: Math.max(28, t.implicitWidth + 14); radius: 14
    color: area.containsMouse ? "#33ffffff" : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }
    Label { id: t; anchors.centerIn: parent }
    MouseArea {
      id: area; anchors.fill: parent; hoverEnabled: true
      onClicked: chip.clicked()
      onWheel: w => chip.scrolled(w.angleDelta.y > 0 ? 1 : -1)
    }
  }

  Pill {
    anchors.left: parent.left
    Label { text: bar.glyphs[bar.distro] ?? "\uf17c"; font.pixelSize: 20; color: Theme.accent; rightPadding: 4 }
    Repeater {
      model: Hyprland.workspaces
      Rectangle {
        id: ws
        required property var modelData
        readonly property bool active: modelData.focused
        visible: modelData.id > 0
        height: 28; width: wsRow.width + 18; radius: 14
        color: active ? Theme.accent : hover.containsMouse ? "#33ffffff" : "#14ffffff"
        Behavior on color { ColorAnimation { duration: 150 } }
        Row {
          id: wsRow; anchors.centerIn: parent; spacing: 5
          Label { text: ws.modelData.id; font.bold: true; color: ws.active ? "#15121a" : Theme.fg }
          Repeater {
            model: ws.modelData.toplevels.values.slice(0, 3)
            IconImage {
              required property var modelData
              anchors.verticalCenter: parent.verticalCenter
              implicitSize: 16
              source: Quickshell.iconPath(DesktopEntries.heuristicLookup(modelData.wayland?.appId ?? "")?.icon ?? "", "application-x-executable")
            }
          }
        }
        MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; onClicked: ws.modelData.activate() }
      }
    }
  }

  Pill {
    anchors.horizontalCenter: parent.horizontalCenter
    visible: bar.player !== null
    ClippingRectangle {
      width: 28; height: 28; radius: 14; color: "#33ffffff"
      Image { anchors.fill: parent; source: bar.player?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop }
    }
    Column {
      width: 190; spacing: 3
      anchors.verticalCenter: parent.verticalCenter
      Text { width: 190; text: bar.player?.trackTitle || "Nothing playing"; textFormat: Text.PlainText
        elide: Text.ElideRight; color: Theme.fg; font.pixelSize: 13 }
      Rectangle { width: 190; height: 3; radius: 2; color: "#33ffffff"
        Rectangle { height: 3; radius: 2; color: Theme.accent
          width: bar.player?.length > 0 ? 190 * Math.min(1, bar.player.position / bar.player.length) : 0 } }
    }
    Chip { text: "\uf048"; onClicked: bar.player.previous() }
    Chip { text: bar.player?.isPlaying ? "\uf04c" : "\uf04b"; textColor: Theme.accent; onClicked: bar.player.togglePlaying() }
    Chip { text: "\uf051"; onClicked: bar.player.next() }
  }

  Pill {
    anchors.right: parent.right
    Chip {
      text: "\uf1eb  " + (bar.ssid ? bar.ssid.slice(0, 12) : "off")
      onClicked: Quickshell.execDetached(["kitty", "-e", "nmtui"])
    }
    Chip {
      text: bar.audio?.muted ? "\uf026  mute" : "\uf028  " + Math.round((bar.audio?.volume ?? 0) * 100) + "%"
      onClicked: if (bar.audio) bar.audio.muted = !bar.audio.muted
      onScrolled: dir => { if (bar.audio) bar.audio.volume = Math.max(0, Math.min(1, bar.audio.volume + dir * 0.05)) }
    }
    Label {
      readonly property int pct: Number(cap.text())
      visible: cap.text().length > 0
      text: (chg.text().startsWith("Charging") ? "\uf0e7 " : "") +
        ["\uf244", "\uf243", "\uf242", "\uf241", "\uf240"][Math.min(4, Math.floor(pct / 20))] + "  " + pct + "%"
      color: pct <= 20 ? "#ff5f87" : Theme.fg
      leftPadding: 6; rightPadding: 6
    }
    Label { text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm"); color: Theme.accent; font.bold: true; leftPadding: 4; rightPadding: 4 }
  }
}
