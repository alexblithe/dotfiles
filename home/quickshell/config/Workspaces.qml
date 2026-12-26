import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

Row {
    id: workspaces

    spacing: 4

    // The first rule that matches all of its patterns wins.
    readonly property var iconRules: [
        { app: /(^|[.-])(code|vscode)([.-]|$)/i, icon: "󰨞" },
        { title: /youtube/i, icon: "" },
        { app: /^firefox$/i, title: /github/i, icon: "" },
        { app: /^firefox$/i, icon: "" },
        { app: /foot|kitty/i, icon: "" },
        { app: /discord/i, icon: "" },
        { app: /zathura/i, icon: "󰌱" },
        { app: /calibri/i, icon: "" },
        { app: /spotify/i, icon: "" },
        { title: /\b(visual studio code|vs ?code|code)\s*$/i, icon: "󰨞" },
        { title: /.* - (.*) - VSCodium/, format: match => "codium " + match[1] },
        { title: /foot|kitty/i, icon: "" },
        { title: /discord/i, icon: "" },
        { title: /zathura/i, icon: "󰌱" },
        { title: /calibri/i, icon: "" },
        { title: /spotify/i, icon: "" },
        { icon: "" }
    ]

    function windowIcon(toplevel) {
        const title = toplevel.title || ""
        const ipc = toplevel.lastIpcObject
        const app = ipc?.class || toplevel.wayland?.appId || ipc?.initialClass || ""

        for (const rule of iconRules) {
            if (rule.app && !rule.app.test(app))
                continue

            const titleMatch = rule.title?.exec(title)
            if (rule.title && !titleMatch)
                continue

            return rule.format ? rule.format(titleMatch) : rule.icon
        }
    }

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            id: workspaceButton

            required property var modelData

            property var windows: Hyprland.toplevels.values.filter(
                toplevel => toplevel.workspace && toplevel.workspace.id === modelData.id
            )
            property bool hovered: mouseArea.containsMouse

            implicitWidth: workspaceLabel.implicitWidth + 16
            width: implicitWidth
            height: 27
            radius: 6
            color: modelData.focused ? Theme.bg1 :
                   modelData.urgent ? Theme.bg_red :
                   hovered ? Theme.bg2 : "transparent"

            Text {
                id: workspaceLabel

                anchors.centerIn: parent
                text: `${workspaceButton.modelData.name}:${workspaceButton.windows.map(toplevel => workspaces.windowIcon(toplevel)).join(":")}`
                color: workspaceButton.modelData.focused ? Theme.blue :
                       workspaceButton.modelData.urgent ? Theme.red : Theme.grey1
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
            }

            MouseArea {
                id: mouseArea
                cursorShape: Qt.PointingHandCursor
                anchors.fill: parent
                hoverEnabled: true
                onClicked: workspaceButton.modelData.activate()
            }
        }
    }
}
