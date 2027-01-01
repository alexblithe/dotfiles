pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets

PopupWindow {
    id: root

    required property PwNode sink
    readonly property PwNodeAudio audio: sink?.audio ?? null
    readonly property var otherOutputs: BluetoothOutput.sinks
        .filter(node => node !== root.sink)
        .map(node => ({ node, label: root.deviceName(node) }))
        .concat(BluetoothOutput.candidates.map(device => ({
            device,
            label: device.name || device.address,
        })))

    function deviceName(node: PwNode): string {
        return node.description || node.nickname || node.name || "Audio output"
    }

    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    visible: false
    grabFocus: true
    color: "transparent"
    implicitWidth: 300
    implicitHeight: content.implicitHeight + 32

    Rectangle {
        anchors.fill: parent
        color: Theme.bg0
        radius: 12
        border.color: Theme.bg2

        Shortcut {
            sequence: "Escape"
            enabled: root.visible
            onActivated: root.visible = false
        }

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                IconImage {
                    source: Quickshell.iconPath("audio-card")
                    implicitSize: 18
                }

                Text {
                    Layout.fillWidth: true
                    color: Theme.fg
                    font.bold: true
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: root.sink ? root.deviceName(root.sink) : "No output device"
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Slider {
                    id: volumeSlider
                    Layout.fillWidth: true
                    enabled: !!root.audio
                    opacity: enabled ? 1 : 0.5
                    Accessible.name: "Output volume"
                    to: 1
                    stepSize: 0.01
                    value: Math.min(1, Math.max(0, root.audio?.volume ?? 0))
                    onMoved: {
                        const audio = root.audio
                        if (audio) {
                            audio.volume = value
                            if (audio.muted) {
                                audio.muted = false
                            }
                        }
                    }

                    background: Rectangle {
                        x: volumeSlider.leftPadding
                        y: volumeSlider.topPadding + (volumeSlider.availableHeight - height) / 2
                        width: volumeSlider.availableWidth
                        implicitHeight: 4
                        radius: 2
                        color: Theme.bg3

                        Rectangle {
                            width: parent.width * volumeSlider.position
                            height: parent.height
                            radius: parent.radius
                            color: Theme.green
                        }
                    }

                    handle: Rectangle {
                        x: volumeSlider.leftPadding + volumeSlider.position * (volumeSlider.availableWidth - width)
                        y: volumeSlider.topPadding + (volumeSlider.availableHeight - height) / 2
                        implicitWidth: 14
                        implicitHeight: 14
                        radius: 7
                        color: Theme.green
                        border.width: volumeSlider.visualFocus ? 2 : 0
                        border.color: Theme.fg
                    }
                }

                Text {
                    Layout.minimumWidth: 38
                    horizontalAlignment: Text.AlignRight
                    color: Theme.fg
                    text: root.audio ? Math.round(root.audio.volume * 100) + "%" : "—"
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                visible: outputs.count > 0
                color: Theme.bg3
            }

            Text {
                Layout.fillWidth: true
                visible: BluetoothOutput.error !== ""
                text: BluetoothOutput.error
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                color: Theme.red
            }

            ListView {
                id: outputs
                Layout.fillWidth: true
                implicitHeight: Math.min(count, 5) * 32
                visible: count > 0
                clip: true
                model: root.otherOutputs
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {}

                delegate: ItemDelegate {
                    id: outputRow
                    required property var modelData
                    readonly property bool connecting: !!modelData.device
                        && modelData.device === BluetoothOutput.pendingDevice
                    width: outputs.width - (outputs.count > 5 ? 10 : 0)
                    height: 32
                    text: modelData.label
                    enabled: !connecting
                    onClicked: {
                        if (modelData.device) {
                            BluetoothOutput.connectDevice(modelData.device)
                        } else if (modelData.node) {
                            BluetoothOutput.selectSink(modelData.node)
                        }
                    }

                    contentItem: RowLayout {
                        spacing: 8

                        Text {
                            Layout.fillWidth: true
                            text: outputRow.text
                            color: Theme.fg
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                        }

                        Text {
                            visible: !!outputRow.modelData.device
                            text: {
                                const device = outputRow.modelData.device
                                if (!device) return ""
                                if (outputRow.connecting) {
                                    return device.connected ? "Waiting for audio…" : "Connecting…"
                                }
                                if (device.connected) return "Select"
                                return device.adapter?.enabled ? "Connect" : "Turn on & connect"
                            }
                            color: Theme.grey2
                        }
                    }

                    background: Rectangle {
                        radius: 6
                        color: outputRow.hovered || outputRow.visualFocus ? Theme.bg2 : "transparent"
                    }
                }
            }
        }
    }
}
