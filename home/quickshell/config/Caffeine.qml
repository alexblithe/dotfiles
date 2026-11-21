pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root
    property bool active: false

    function toggle() {
        root.active = !root.active;
    }
}
