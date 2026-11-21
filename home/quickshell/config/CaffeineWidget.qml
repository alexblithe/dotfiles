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
    }
}
