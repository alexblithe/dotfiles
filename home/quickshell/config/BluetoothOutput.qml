pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property list<PwNode> sinks: Pipewire.nodes.values.filter(node =>
        node && node.isSink && !node.isStream && (node.type & PwNodeType.Audio) !== 0)
    readonly property list<BluetoothDevice> candidates: Bluetooth.devices.values.filter(device =>
        device && (device.paired || device.bonded) && !device.blocked
        && device.adapter && /^audio-(card|headset|headphones|speakers?)$/.test(device.icon)
        && !root.sinkForAddress(device.address))

    property BluetoothDevice pendingDevice: null
    property string error: ""
    readonly property PwNode pendingSink: pendingDevice?.connected
        ? sinkForAddress(pendingDevice.address) : null

    function sinkForAddress(address: string): PwNode {
        if (!address) return null
        const mac = address.toLowerCase()
        const nodeName = "bluez_output." + mac.replace(/:/g, "_")
        return sinks.find(node => {
            const name = node.name.toLowerCase()
            return name === nodeName || name.startsWith(nodeName + ".")
                || node.properties?.["api.bluez5.address"]?.toLowerCase() === mac
        }) ?? null
    }

    function connectDevice(device: BluetoothDevice): void {
        if (!device || pendingDevice === device || !candidates.includes(device)) return

        error = ""
        timeout.restart()
        pendingDevice = device
        if (device.adapter.state === BluetoothAdapterState.Enabled) {
            connectPendingDevice()
        } else if (device.adapter.state !== BluetoothAdapterState.Enabling) {
            device.adapter.enabled = true
        }
    }

    function connectPendingDevice(): void {
        const device = pendingDevice
        if (device?.adapter?.state === BluetoothAdapterState.Enabled
            && !device.connected && device.state !== BluetoothDeviceState.Connecting) {
            device.connected = true
        }
    }

    Connections {
        target: root.pendingDevice?.adapter ?? null

        function onStateChanged(): void {
            root.connectPendingDevice()
        }
    }

    function selectSink(node: PwNode): void {
        if (!node || !sinks.includes(node)) return

        timeout.stop()
        pendingDevice = null
        error = ""
        Pipewire.preferredDefaultAudioSink = node
    }

    function routePendingSink(): void {
        if (pendingSink) selectSink(pendingSink)
    }

    onPendingSinkChanged: {
        if (pendingSink) Qt.callLater(root.routePendingSink)
    }

    Timer {
        id: timeout
        interval: 20000
        onTriggered: {
            const device = root.pendingDevice
            if (device) {
                root.error = device.adapter?.enabled
                    ? "No audio output from " + (device.name || device.address)
                    : "Bluetooth could not turn on"
                root.pendingDevice = null
            }
        }
    }
}
