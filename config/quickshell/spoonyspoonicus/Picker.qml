// app menu and clipboard history
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

PanelWindow {
  id: win
  property string mode: ""
  property var clips: []
  readonly property var items: {
    const q = input.text.toLowerCase()
    const all = mode === "apps"
      ? [...DesktopEntries.applications.values].sort((a, b) => a.name.localeCompare(b.name))
          .map(e => ({ label: e.name, entry: e }))
      : clips.map(l => ({ label: l.slice(l.indexOf("\t") + 1), line: l }))
    return all.filter(i => i.label.toLowerCase().includes(q))
  }
  function show(m) {
    mode = mode === m ? "" : m
    input.text = ""; list.currentIndex = 0
    if (mode === "clip") proc.running = true
  }
  function pick(i) {
    if (!i) return
    if (i.entry) i.entry.execute()
    else Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", i.line])
    mode = ""
  }
  Process {
    id: proc; command: ["cliphist", "list"]
    stdout: StdioCollector { onStreamFinished: win.clips = text.split("\n").filter(l => l) }
  }
  visible: mode !== ""
  implicitWidth: 460; implicitHeight: 420; color: "transparent"
  WlrLayershell.namespace: "spoonyspoonicus"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  Rectangle {
    anchors.fill: parent; radius: 22; color: Theme.glass
    TextInput {
      id: input
      x: 20; y: 16; width: parent.width - 40; focus: true
      color: Theme.accent; font.pixelSize: 18
      onTextChanged: list.currentIndex = 0
      Keys.onEscapePressed: win.mode = ""
      Keys.onUpPressed: list.decrementCurrentIndex()
      Keys.onDownPressed: list.incrementCurrentIndex()
      onAccepted: win.pick(win.items[list.currentIndex])
    }
    ListView {
      id: list
      anchors { fill: parent; topMargin: 52; margins: 10 }
      clip: true; model: win.items
      delegate: Rectangle {
        required property var modelData
        required property int index
        width: list.width; height: 36; radius: 10
        color: ListView.isCurrentItem ? "#33ffffff" : "transparent"
        Text { x: 12; width: parent.width - 24; anchors.verticalCenter: parent.verticalCenter
          text: parent.modelData.label; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.fg }
        MouseArea { anchors.fill: parent; onClicked: win.pick(parent.modelData) }
      }
    }
  }
}
