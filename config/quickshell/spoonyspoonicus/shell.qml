import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import Qt.labs.folderlistmodel

ShellRoot {
  Bar {}
  Maxi { id: widgets }
  Popups { id: popups }
  Picker { id: picker }
  Lock { id: locker }

  IpcHandler {
    target: "shell"
    function apps(): void { picker.show("apps") }
    function clip(): void { picker.show("clip") }
    function notifs(): void { popups.center = !popups.center }
    function maxi(): void { widgets.on = !widgets.on }
    function lock(): void { locker.lock() }
  }
  id: root
  property bool open: false
  readonly property string home: Quickshell.env("HOME")
  function apply(name) {
    Quickshell.execDetached([home + "/.local/bin/spoony-wall", name])
    open = false
  }

  IpcHandler {
    target: "themes"
    function toggle(): void { root.open = !root.open }
  }

  // every jpg in thumbs/ is a wallpaper, so new ones need no code changes
  FolderListModel {
    id: thumbs
    folder: "file://" + root.home + "/.local/share/spoonyspoonicus/wallpapers/thumbs"
    nameFilters: ["*.jpg"]; showDirs: false
  }

  PanelWindow {
    visible: root.open
    anchors.top: true
    margins.top: 12
    implicitWidth: Math.min(thumbs.count * 186 - 10, 1106) + 24
    implicitHeight: 126
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "spoonyspoonicus"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Rectangle {
      anchors.fill: parent
      radius: 20
      color: Theme.pill
      ListView {
        id: list
        anchors { fill: parent; margins: 12 }
        orientation: ListView.Horizontal
        spacing: 10; clip: true; focus: true
        model: thumbs
        Keys.onEscapePressed: root.open = false
        Keys.onLeftPressed: decrementCurrentIndex()
        Keys.onRightPressed: incrementCurrentIndex()
        Keys.onReturnPressed: root.apply(thumbs.get(currentIndex, "fileBaseName"))
        delegate: Rectangle {
          required property string fileBaseName
          required property url fileUrl
          required property int index
          width: 176; height: 102; radius: 10
          color: "transparent"
          border.width: 3
          border.color: ListView.isCurrentItem ? Theme.accent : "transparent"
          Image { anchors.fill: parent; anchors.margins: 3; source: parent.fileUrl; fillMode: Image.PreserveAspectCrop }
          MouseArea {
            anchors.fill: parent; hoverEnabled: true
            onEntered: list.currentIndex = parent.index
            onClicked: root.apply(parent.fileBaseName)
          }
        }
      }
    }
  }
}
