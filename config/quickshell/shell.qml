import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
  id: root
  readonly property string home: Quickshell.env("HOME")
  readonly property string cache: home + "/.cache/spoonyspoonicus"
  property color accent: "#d8578c"

  FileView {
    path: root.cache + "/color"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: {
      const c = Qt.color("#" + text().trim())
      root.accent = Qt.hsla(Math.max(c.hslHue, 0), Math.max(c.hslSaturation, 0.55), 0.6, 1)
    }
  }

  IpcHandler {
    target: "theme"
    function toggle(): void { picker.visible = !picker.visible }
  }

  PanelWindow {
    id: picker
    visible: false
    anchors.top: true
    margins.top: 12
    implicitWidth: Math.min(screen.width - 40, 900)
    implicitHeight: 134
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    onVisibleChanged: if (visible) list.forceActiveFocus()

    Rectangle {
      anchors.fill: parent
      radius: 24
      color: Qt.alpha(root.accent, 0.35)
      border.color: Qt.alpha("white", 0.25)

      ListView {
        id: list
        anchors.fill: parent
        anchors.margins: 14
        orientation: ListView.Horizontal
        spacing: 12
        clip: true
        focus: true
        keyNavigationEnabled: true
        model: FolderListModel {
          folder: "file://" + root.home + "/.local/share/spoonyspoonicus/wallpapers"
          nameFilters: ["*.mp4"]
          showDirs: false
        }

        function apply(path) {
          Quickshell.execDetached([root.home + "/.local/bin/spoony-wall", "set", path])
          picker.visible = false
        }
        Keys.onEscapePressed: picker.visible = false
        Keys.onReturnPressed: if (currentItem) apply(currentItem.path)

        delegate: Rectangle {
          required property string filePath
          required property string fileBaseName
          required property int index
          readonly property string path: filePath
          width: 188
          height: ListView.view.height
          radius: 14
          color: "black"
          border.width: ListView.isCurrentItem ? 3 : 0
          border.color: "white"

          Image {
            anchors.fill: parent
            anchors.margins: 3
            source: "file://" + root.cache + "/" + fileBaseName + ".jpg"
            fillMode: Image.PreserveAspectCrop
          }
          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: list.currentIndex = index
            onClicked: list.apply(filePath)
          }
        }
      }
    }
  }
}
