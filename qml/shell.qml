import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

ShellRoot {
  id: root

  readonly property color bgColor: Quickshell.env("DLG_BG") || "#000000"
  readonly property color surfaceColor: Quickshell.env("DLG_SURFACE") || "#1a1a1a"
  readonly property color fgColor: Quickshell.env("DLG_FG") || "#CFB4DF"
  readonly property color brightFg: Quickshell.env("DLG_BRIGHT") || "#dbc7e7"
  readonly property color mutedColor: Quickshell.env("DLG_MUTED") || "#686163"
  readonly property color accentColor: Quickshell.env("DLG_ACCENT") || "#7c73b2"
  readonly property color selBg: Quickshell.env("DLG_SEL_BG") || "#b997e3"
  readonly property color selFg: Quickshell.env("DLG_SEL_FG") || "#000000"

  readonly property string headingText: Quickshell.env("DLG_HEADING") || "Close window?"
  readonly property string detailText: Quickshell.env("DLG_DETAIL") || ""
  readonly property string windowTitle: Quickshell.env("DLG_TITLE") || ""

  // 0 = Cancel (safe default), 1 = Close
  property int selectedIdx: 0

  function choose(action) {
    console.log("WINDOW_GUARD_CHOICE=" + action)
    Qt.quit()
  }

  PanelWindow {
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "omarchy-window-guard"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    // Dim backdrop — clicking outside cancels safely.
    Rectangle {
      anchors.fill: parent
      color: "#73000000"
      MouseArea {
        anchors.fill: parent
        onClicked: root.choose("Cancel")
      }
    }

    // Compact centered confirmation card.
    Rectangle {
      id: card
      width: 280
      height: contentCol.implicitHeight + 28
      anchors.centerIn: parent
      radius: 0
      color: root.bgColor
      border.width: 2
      border.color: root.accentColor

      // Swallow clicks inside the card so they don't hit the backdrop.
      MouseArea { anchors.fill: parent }

      Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()

        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape || event.key === Qt.Key_N) {
            root.choose("Cancel")
            event.accepted = true
          } else if (event.key === Qt.Key_Y) {
            root.choose("Close")
            event.accepted = true
          } else if (event.key === Qt.Key_Left || event.key === Qt.Key_H) {
            root.selectedIdx = 0
            event.accepted = true
          } else if (event.key === Qt.Key_Right || event.key === Qt.Key_L) {
            root.selectedIdx = 1
            event.accepted = true
          } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
            root.selectedIdx = root.selectedIdx === 0 ? 1 : 0
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.choose(root.selectedIdx === 1 ? "Close" : "Cancel")
            event.accepted = true
          }
        }
      }

      ColumnLayout {
        id: contentCol
        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
          margins: 14
        }
        spacing: 8

        Text {
          text: root.headingText
          color: root.brightFg
          font.family: "monospace"
          font.pixelSize: 14
          font.bold: true
          Layout.fillWidth: true
        }

        ColumnLayout {
          spacing: 2
          Layout.fillWidth: true

          Text {
            visible: root.detailText.length > 0
            text: root.detailText
            color: root.fgColor
            font.family: "monospace"
            font.pixelSize: 12
            elide: Text.ElideRight
            Layout.fillWidth: true
          }

          Text {
            visible: root.windowTitle.length > 0
            text: root.windowTitle
            color: root.mutedColor
            font.family: "monospace"
            font.pixelSize: 11
            elide: Text.ElideRight
            Layout.fillWidth: true
          }
        }

        RowLayout {
          Layout.fillWidth: true
          Layout.topMargin: 4
          spacing: 8

          // Cancel button (idx 0)
          Rectangle {
            Layout.fillWidth: true
            height: 30
            radius: 0
            property bool active: root.selectedIdx === 0 || cancelArea.containsMouse
            color: active ? root.selBg : root.surfaceColor
            border.width: 1
            border.color: active ? root.selBg : root.accentColor

            Text {
              anchors.centerIn: parent
              text: "Cancel"
              color: parent.active ? root.selFg : root.fgColor
              font.family: "monospace"
              font.pixelSize: 12
              font.bold: parent.active
            }

            MouseArea {
              id: cancelArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onEntered: root.selectedIdx = 0
              onClicked: root.choose("Cancel")
            }
          }

          // Close button (idx 1)
          Rectangle {
            Layout.fillWidth: true
            height: 30
            radius: 0
            property bool active: root.selectedIdx === 1 || closeArea.containsMouse
            color: active ? root.selBg : root.surfaceColor
            border.width: 1
            border.color: active ? root.selBg : root.accentColor

            Text {
              anchors.centerIn: parent
              text: "Close"
              color: parent.active ? root.selFg : root.fgColor
              font.family: "monospace"
              font.pixelSize: 12
              font.bold: parent.active
            }

            MouseArea {
              id: closeArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onEntered: root.selectedIdx = 1
              onClicked: root.choose("Close")
            }
          }
        }
      }
    }
  }
}
