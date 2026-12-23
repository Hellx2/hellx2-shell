import Quickshell
import qs.core
import QtQuick
import QtQuick.Shapes

QButton {
    id: btn1
    clip: true
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    property bool showDate: false
    onClicked: showDate = !showDate
    shapeData: [path1, path2, path3]

    ShapePath {
        id: path1
        strokeColor: Globals.theme.extreme
        strokeWidth: 2
        capStyle: ShapePath.RoundCap
        startX: Math.cos((clock.hours % 12 + clock.minutes / 60) / 6 * Math.PI - Math.PI / 2) * 3 + 10
        startY: Math.sin((clock.hours % 12 + clock.minutes / 60) / 6 * Math.PI - Math.PI / 2) * 3 + 10
        PathLine {
            x: 10
            y: 10
        }
    }
    ShapePath {
        id: path2
        strokeColor: Globals.theme.extreme
        fillColor: "transparent"
        startX: 10
        startY: 10

        PathLine {
            x: Math.cos((clock.minutes % 60) / 30 * Math.PI - Math.PI / 2) * 6 + 10
            y: Math.sin((clock.minutes % 60) / 30 * Math.PI - Math.PI / 2) * 6 + 10
        }
    }

    ShapePath {
        id: path3
        strokeColor: Globals.theme.extreme
        fillColor: "transparent"
        strokeWidth: 2
        PathAngleArc {
            centerX: 10
            centerY: 10
            radiusX: 8
            radiusY: 8
            startAngle: 0
            sweepAngle: 360
        }
    }
    content: Qt.formatDateTime(clock.date, btn1.showDate ? "dd/MM/yy" : "hh:mm")
    height: 30
}
