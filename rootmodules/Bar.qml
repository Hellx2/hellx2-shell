pragma ComponentBehavior: Bound

// qmllint disable import
import Quickshell
import Quickshell.Wayland
import QtQuick
// qmllint enable import

import qs.core

PanelWindow { //qmllint disable uncreatable-type
    id: root
    property int leftHeight
    property int rightHeight
    property int leftSpacing
    property int rightSpacing

    property var components: ({
            "battery": "Battery",
            "bluetooth": "BluetoothButton",
            "clock": "Clock",
            "currentWindow": "CurrentWindow",
            "launcher": "Launcher",
            "network": "Network",
            "player": "PlayerWidget",
            "pomodoro": "PomodoroButton",
            "spacer": "Spacer",
            "tailscale": Globals.settings.useTailscale ? "Tailscale" : "",
            "tray": "Tray",
            "volume": "Volume",
            "windows": "Windows",
            "workspaces": "Workspaces"
        })

    property var leftModules: ["clock"]
    property var rightModules: ["clock"]

    WlrLayershell.layer: PanelManager.activePanel == "appMenu" ? WlrLayer.Overlay : WlrLayer.Top

    required property var modelData
    screen: modelData

    property var bgcolor: Globals.theme.bgcol
    property bool fillWidth: true
    property bool topOfScreen: false

    property int padHorizontal: 20
    property int padVertical: 10

    property int radius: 15

    implicitHeight: 40
    color: "transparent"

    anchors {
        left: root.fillWidth
        right: root.fillWidth
        top: root.topOfScreen
        bottom: !root.topOfScreen
    }

    // qmllint disable missing-property
    margins {
        bottom: root.topOfScreen ? 0 : root.padVertical
        top: root.topOfScreen ? root.padVertical : 0
        left: root.fillWidth ? root.padHorizontal : 0
        right: root.fillWidth ? root.padHorizontal : 0
    }
    // qmllint enable missing-property

    Rectangle {
        id: bgrect
        anchors.fill: parent
        color: root.bgcolor
        radius: root.radius
    }

    Row {
        id: left
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: !!root.leftSpacing ? root.leftSpacing : 5
        height: root.leftHeight ?? implicitHeight

        Repeater {
            model: root.leftModules
            Loader {
                required property var modelData
                source: {
                    let x = root.components[typeof modelData === "string" ? modelData : modelData["type"]];
                    return x == "" ? null : Quickshell.shellPath("barWidgets/" + x + ".qml");
                }
                Component.onCompleted: {
                    if (typeof modelData != "string") {
                        for (let i of Object.entries(modelData.props))
                            if (item.hasOwnProperty(i[0]))
                                item[i[0]] = i[1];
                    }
                    this.anchors.verticalCenter = parent.verticalCenter;
                }
            }
        }
    }

    Row {
        id: right
        anchors.verticalCenter: parent.verticalCenter
        spacing: !!root.rightSpacing ? root.rightSpacing : 5
        height: root.rightHeight ?? implicitHeight
        anchors.right: parent.right
        anchors.rightMargin: 10

        Repeater {
            model: root.rightModules
            Loader {
                required property var modelData
                source: {
                    let x = root.components[typeof modelData === "string" ? modelData : modelData["type"]];
                    return x == "" ? "" : Quickshell.shellPath("barWidgets/" + x + ".qml");
                }
                Component.onCompleted: {
                    if (typeof modelData != "string") {
                        for (let i of Object.entries(modelData.props))
                            item[i[0]] = i[1];
                    }
                    this.anchors.verticalCenter = parent.verticalCenter;
                }
            }
        }
    }
}
