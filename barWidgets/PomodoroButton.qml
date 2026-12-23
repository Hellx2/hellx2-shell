import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.core

QButton {
    id: root
    readonly property var win: QsWindow.window
    property var settings: Globals.state.pomodoro
    clip: true
    content: " " + String((settings?.countdown - settings?.countdown % 3600) / 3600).padStart(2, 0) + ":" + String((settings?.countdown % 3600 - settings?.countdown % 60) / 60).padStart(2, 0) + ":" + String(settings?.countdown % 60).padStart(2, 0)
    fgcolor: settings?.col ?? Globals.theme.pomodoro_normal
    rowSpacing: 0
    onClicked: PanelManager.openPanelAt("pomodoro", win.mapFromItem(this, 0, 0).x + win.margins.left + width / 2 - 200, 10, win.anchors.top, false)
    txtVisible: hovered
    shapeData: [path1, path2]
    ShapePath {
        id: path1
        strokeColor: root.settings?.col ?? Globals.theme.pomodoro_normal
        strokeWidth: 3
        fillColor: "transparent"
        PathAngleArc {
            centerX: 10
            centerY: 10
            radiusX: 8
            radiusY: 8
            startAngle: 0
            sweepAngle: 360
        }
    }
    ShapePath {
        id: path2
        startX: 10
        startY: 2
        strokeColor: root.settings?.col ?? Globals.theme.pomodoro_normal
        fillColor: root.settings?.col ?? Globals.theme.pomodoro_normal
        PathLine {
            x: 10
            y: 10
        }
        PathAngleArc {
            moveToStart: false
            radiusX: 8
            radiusY: 8
            centerX: 10
            centerY: 10
            startAngle: -90
            sweepAngle: (1 - root.settings?.arcWidth / 100) * 360
        }
        PathLine {
            x: 10
            y: 10
        }
    }
}
