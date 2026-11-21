import QtQuick
import Quickshell
import Quickshell.Wayland

Rectangle {
    id: root

    property bool showTooltip: false

    color: mouseArea.containsMouse ? Theme.bg2 : Theme.bg1
    radius: 8
    implicitWidth: Math.max(icon.implicitWidth + 20, 32)
    implicitHeight: Math.max(icon.implicitHeight + 8, 26)

    IdleInhibitor {
        window: root.QsWindow.window
        enabled: Caffeine.active
    }

    Text {
        id: icon
        anchors.centerIn: parent
        text: Caffeine.active ? "󰅶" : "󰾪"
        color: Caffeine.active ? Theme.orange : Theme.fg
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 15
    }

    Timer {
        id: tooltipTimer
        interval: 300
        onTriggered: root.showTooltip = true
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onClicked: Caffeine.toggle()
        onContainsMouseChanged: {
            if (containsMouse) {
                tooltipTimer.restart();
            } else {
                tooltipTimer.stop();
                root.showTooltip = false;
            }
        }
    }

    LazyLoader {
        active: root.showTooltip

        PopupWindow {
            visible: root.showTooltip
            anchor.item: root
            anchor.rect: Qt.rect(0, 0, root.width, root.height)
            anchor.edges: Edges.Bottom
            anchor.gravity: Edges.Bottom

            color: "transparent"
            implicitWidth: tooltipBg.implicitWidth
            implicitHeight: tooltipBg.implicitHeight + 4

            Rectangle {
                id: tooltipBg
                anchors.bottom: parent.bottom
                color: Theme.bg1
                border.color: Theme.bg3
                border.width: 1
                radius: 6
                implicitWidth: tooltipText.implicitWidth + 16
                implicitHeight: tooltipText.implicitHeight + 10

                Text {
                    id: tooltipText
                    anchors.centerIn: parent
                    text: Caffeine.active ? "Caffeine on" : "Caffeine off"
                    color: Theme.fg
                    font.pixelSize: 12
                }
            }
        }
    }
}
