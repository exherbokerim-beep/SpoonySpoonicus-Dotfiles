pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: t
  readonly property string home: Quickshell.env("HOME")
  readonly property string state: home + "/.local/state/spoonyspoonicus/"
  readonly property string wall: f.text().trim() || "golden"
  readonly property var cols: c.text().trim().split(" ")
  readonly property string accent: cols[0] || "#f2b45a"
  readonly property string base: (cols[1] || "#15121a").slice(1)
  // alpha stays the same, so the blur stays
  readonly property color glass: "#aa" + base
  readonly property color pill: "#88" + base
  readonly property color fg: "#eae4f0"
  FileView {
    id: f; path: t.state + "wall"; watchChanges: true; blockLoading: true
    onFileChanged: { reload(); c.reload() }
  }
  FileView { id: c; path: t.state + "colors"; watchChanges: true; blockLoading: true; onFileChanged: reload() }
}
