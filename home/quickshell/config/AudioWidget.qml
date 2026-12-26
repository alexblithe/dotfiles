pragma ComponentBehavior: Bound

import Quickshell
import QtQuick

import Quickshell.Services.Pipewire
import Quickshell.Widgets

Rectangle {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNodeAudio audio: sink?.audio ?? null

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    color: mouseArea.containsMouse || popupLoader.active ? Theme.bg2 : Theme.bg1
    radius: 8
    implicitWidth: content.implicitWidth + 16
    implicitHeight: content.implicitHeight + 8
    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        IconImage {
            source: {
                if (!root.audio) {
                    return Quickshell.iconPath("audio-volume-off")
                }
                if (root.audio.muted) {
                    return Quickshell.iconPath("audio-volume-muted")
                }
                if (root.audio.volume <= 0.33) {
                    return Quickshell.iconPath("audio-volume-low")
                }
                if (root.audio.volume <= 0.66) {
                    return Quickshell.iconPath("audio-volume-medium")
                }
                return Quickshell.iconPath("audio-volume-high")
            }
            implicitSize: 18
        }

        Text {
            color: Theme.fg
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
            text: {
                if (!root.audio) {
                    return "No output"
                }
                if (root.audio.muted) {
                    return "Muted"
                }
                return Math.round(root.audio.volume * 100) + "%"
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) {
                popupLoader.active = !popupLoader.active
            } else if (root.audio) {
                root.audio.muted = !root.audio.muted
            }
        }
    }

    LazyLoader {
        id: popupLoader

        AudioPopover {
            id: popup
            anchor.item: root
            sink: root.sink
            visible: true
            onVisibleChanged: {
                if (!popup.visible) {
                    popupLoader.active = false
                }
            }
        }
    }
}
