// maximalist desktop widgets (SUPER+M to toggle)
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

Scope {
  id: root
  property bool on: true
  property var bars: []
  property real cpu: 0
  property real ram: 0
  property var last: [0, 0]

  Process {
    running: root.on
    command: ["cava", "-p", Theme.home + "/.config/quickshell/spoonyspoonicus/cava-raw.conf"]
    stdout: SplitParser { onRead: line => root.bars = line.split(";").slice(0, 48).map(Number) }
  }
  FileView { id: stat; path: "/proc/stat"; blockLoading: true }
  FileView { id: meminfo; path: "/proc/meminfo"; blockLoading: true }
  FileView { id: bat; path: "/sys/class/power_supply/BAT0/capacity"; blockLoading: true; printErrors: false }
  SystemClock { id: clock; precision: SystemClock.Seconds }
  Timer {
    interval: 2000; running: root.on; repeat: true; triggeredOnStart: true
    onTriggered: {
      stat.reload(); meminfo.reload(); bat.reload()
      const v = stat.text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
      const total = v.reduce((a, b) => a + b, 0), idle = v[3] + v[4]
      if (total > root.last[0]) root.cpu = 1 - (idle - root.last[1]) / (total - root.last[0])
      root.last = [total, idle]
      const m = k => Number((meminfo.text().match(new RegExp(k + ":\\s+(\\d+)")) || [0, 0])[1])
      root.ram = 1 - m("MemAvailable") / (m("MemTotal") || 1)
    }
  }

  component Meter: Row {
    property string label
    property real value
    spacing: 10
    Text { width: 40; text: parent.label; color: Theme.fg; font.pixelSize: 13 }
    Rectangle { width: 170; height: 8; radius: 4; color: "#33ffffff"; anchors.verticalCenter: parent.verticalCenter
      Rectangle { height: 8; radius: 4; color: Theme.accent; width: 170 * Math.max(0, Math.min(1, parent.parent.value))
        Behavior on width { NumberAnimation { duration: 600 } } } }
  }

  // clock + stats card, behind your windows
  PanelWindow {
    visible: root.on
    anchors { bottom: true; left: true }
    margins { bottom: 130; left: 24 }
    implicitWidth: 270; implicitHeight: card.height + 36; color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "spoonyspoonicus"
    Rectangle {
      anchors.fill: parent; radius: 26; color: Theme.pill; border.width: 2; border.color: Theme.accent
      Column {
        id: card; x: 22; y: 18; spacing: 8
        Text { text: Qt.formatDateTime(clock.date, "HH:mm:ss"); color: Theme.accent; font.pixelSize: 46; font.bold: true }
        Text { text: Qt.formatDateTime(clock.date, "dddd, d MMMM"); color: Theme.fg; font.pixelSize: 15 }
        Meter { label: "CPU"; value: root.cpu }
        Meter { label: "RAM"; value: root.ram }
        Meter { label: "BAT"; value: Number(bat.text()) / 100; visible: bat.text().length > 0 }
        Text { text: "✦ " + Theme.wall + " ✦"; color: Theme.accent; font.pixelSize: 14 }
      }
    }
  }

  // full width visualizer, clicks pass through
  PanelWindow {
    visible: root.on
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 110; color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "spoonyspoonicus-visualizer"
    Row {
      id: viz
      anchors.fill: parent; spacing: 4
      Repeater {
        model: 48
        Rectangle {
          required property int index
          anchors.bottom: parent.bottom
          width: (viz.width - 188) / 48; radius: 4
          height: 4 + (root.bars[index] || 0)
          color: Theme.accent; opacity: 0.75
        }
      }
    }
  }
}
