import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.core
import qs.rootmodules

QButton {
    id: btn1
    clip: true
    enabled: Pomodoro.buttonEnabled
    content: " " + String((Pomodoro.countdown - Pomodoro.countdown % 3600) / 3600).padStart(2, 0) + ":" + String((Pomodoro.countdown % 3600 - Pomodoro.countdown % 60) / 60).padStart(2, 0) + ":" + String(Pomodoro.countdown % 60).padStart(2, 0)
    fgcolor: Pomodoro.col
    rowSpacing: 0
    onClicked: {
        Pomodoro.onTopBar = QsWindow.window.anchors.top;
        Pomodoro.showPomodoro = true;
    }
    txtVisible: hovered
    shapeData: [path1, path2]
    ShapePath {
        id: path1
        strokeColor: Pomodoro.col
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
        strokeColor: Pomodoro.col
        fillColor: Pomodoro.col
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
            sweepAngle: (1 - Pomodoro.arcWidth / 100) * 360
        }
        PathLine {
            x: 10
            y: 10
        }
    }
}
