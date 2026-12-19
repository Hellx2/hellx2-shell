import QtQuick
import QtQuick.Shapes
import Quickshell.Services.UPower
import qs.core

// TODO: Make this open a more advanced menu when clicked that shows
//       battery remaining, full battery life, and some kind of control
//       over auto-cpufreq or power profiles.

QButton {
    id: root
    property var device: Globals.state.batteryDevice
    property bool timeMode: false
    onClicked: timeMode = !timeMode
    clip: true
    anchors.verticalCenter: parent.verticalCenter
    shapeData: [path1, path2, path3]
    ShapePath {
        id: path1
        strokeColor: "transparent"
        fillColor: Globals.theme.dark ? Qt.lighter(root.bgcolor) : Qt.darker(root.bgcolor)
        startX: 5
        startY: 18

        PathLine {
            x: 15
            y: 18
        }
        PathLine {
            x: 15
            y: 4
        }
        PathLine {
            x: 13
            y: 4
        }
        PathLine {
            x: 13
            y: 2
        }
        PathLine {
            x: 7
            y: 2
        }
        PathLine {
            x: 7
            y: 4
        }
        PathLine {
            x: 5
            y: 4
        }
    }
    ShapePath {
        id: path2
        strokeColor: "transparent"
        fillColor: Globals.state.batteryPercentage < 0.2 ? Globals.theme.fail : Qt.darker(Globals.theme.accent1, 1.2)
        startX: 5
        startY: 18

        PathLine {
            x: 15
            y: 18
        }
        PathLine {
            x: 15
            y: 4 + Math.max(0.875 - Globals.state.batteryPercentage, 0) / 0.875 * 14
        }
        PathLine {
            x: 5
            y: 4 + Math.max(0.875 - Globals.state.batteryPercentage, 0) / 0.875 * 14
        }
    }
    ShapePath {
        id: path3
        strokeColor: "transparent"
        fillColor: Qt.darker(Globals.theme.accent1, 1.2)
        startX: 7
        startY: 4
        PathLine {
            x: 13
            y: 4
        }
        PathLine {
            x: 13
            y: 2 + (1 - Math.max(Globals.state.batteryPercentage - 0.875, 0) / 0.125) * 2
        }
        PathLine {
            x: 7
            y: 2 + (1 - Math.max(Globals.state.batteryPercentage - 0.875, 0) / 0.125) * 2
        }
    }
    content: (UPower.onBattery ? '-' : '+') + ' ' + (root.timeMode ? `(${UPower.onBattery ? Math.floor(device.timeToEmpty / 3600) : Math.floor(device.timeToFull / 3600)}` + `:${String(Math.floor(UPower.onBattery ? device.timeToEmpty / 60 % 60 : device.timeToFull / 60 % 60)).padStart(2, 0)})` : `${Math.round(device?.percentage * 100)}%`)
    
}
