pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import QtQuick.Shapes
import qs.core

Panel { // qmllint disable uncreatable-type
    id: root
    property var settings: Globals.state.pomodoro
    implicitWidth: 400
    implicitHeight: 500
    // qmllint disable missing-property
    margins {
        bottom: 10
        top: 10
        right: 10
    }
    // qmllint enable missing-property

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 5

        Repeater {
            model: [[(Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.bgcol, 1.2), "transparent", 270], ["transparent", root.settings.col, root.settings.arcWidth / 100 * 270]]
            Shape {
                id: sp
                required property var modelData
                width: Math.min(root.width, root.height) / 2
                height: Math.min(root.width, root.height) / 2

                ShapePath {
                    fillColor: sp.modelData[0]
                    strokeColor: sp.modelData[1]
                    strokeWidth: Math.min(root.width, root.height) / 20
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: root.width / 2
                        centerY: Math.min(root.width, root.height) / 2
                        radiusX: Math.min(root.width, root.height) * 5 / 16
                        radiusY: radiusX

                        startAngle: -225
                        sweepAngle: sp.modelData[2]
                    }
                }
            }
        }
        Row {
            id: timeRow
            anchors.horizontalCenter: parent.horizontalCenter
            x: 6 / 20 * root.width
            y: 7 / 8 * Math.min(root.width / 2, root.height / 2)
            width: 4 / 10 * root.width

            Repeater {
                id: timeRep
                model: [3600, 60, 1]
                Row {
                    id: trRow
                    required property int index
                    required property var modelData
                    NInput {
                        text: String(Math.floor((root.settings.countdown % (timeRep.model[trRow.index - 1] ?? Infinity)) / trRow.modelData)).padStart(2, 0)
                        onTextEdited: root.settings.countdown += text * trRow.modelData + (root.settings.countdown % trRow.modelData) - (root.settings.countdown % (timeRep.model[trRow.index - 1] ?? Infinity))
                        color: root.settings.col
                        fontSize: 2 / 40 * Math.min(root.width, root.height)
                        horizontalAlignment: Text.AlignHCenter
                        width: timeRow.width / 4
                    }
                    Loader {
                        active: trRow.index != 2
                        sourceComponent: NText {
                            text: ":"
                            color: root.settings.col
                            fontSize: 2 / 40 * Math.min(root.width, root.height)
                            horizontalAlignment: Text.AlignHCenter
                            width: timeRow.width / 8
                        }
                    }
                }
            }
        }

        QButton {
            id: playPauseBtn
            x: 1 / 5 * root.width
            y: 7 / 8 * Math.min(root.width, root.height)
            width: Math.min(root.width, root.height) / 6
            height: Math.min(root.width, root.height) / 6
            shapeHeight: height
            shapeWidth: width
            sidePad: 0
            shapeData: root.settings.countdown_timer.running ? pauseBtn.instances : [path1]
            onClicked: root.settings.countdown_timer.running = !root.settings.countdown_timer.running
            // Play Button
            ShapePath {
                id: path1
                property int baseline: playPauseBtn.width
                strokeColor: root.settings.col
                fillColor: root.settings.col
                startX: baseline * 5 / 16
                startY: baseline * 1 / 4
                PathLine {
                    x: path1.baseline * 5 / 16
                    y: path1.baseline * 3 / 4
                }
                PathLine {
                    x: path1.baseline * 3 / 4
                    y: path1.baseline * 1 / 2
                }
                PathLine {
                    x: path1.baseline * 5 / 16
                    y: path1.baseline * 1 / 4
                }
            }

            Variants {
                id: pauseBtn
                model: [1, 2]
                ShapePath {
                    id: pbSp
                    property int baseline: playPauseBtn.width
                    required property int modelData
                    strokeColor: root.settings.col
                    fillColor: root.settings.col
                    startX: baseline * (1 + modelData * 2) / 8
                    startY: baseline * 5 / 16
                    strokeWidth: playPauseBtn.width * 1 / 8
                    PathLine {
                        x: pbSp.baseline * (1 + pbSp.modelData * 2) / 8
                        y: pbSp.baseline * 3 / 8 + pbSp.baseline * 5 / 16
                    }
                }
            }
        }
        QButton {
            x: 3 / 5 * root.width
            y: 7 / 8 * Math.min(root.width, root.height)
            width: Math.min(root.width, root.height) / 6
            height: Math.min(root.width, root.height) / 6
            content: "↺"
            fgcolor: root.settings.col
            fontSize: Math.min(root.width, root.height) / 10
            sidePad: 0
            contentItem.anchors.horizontalCenter: rowItem.horizontalCenter
            onClicked: {
                root.settings.countdown_timer.running = false;
                root.settings.isBreak = false;
                root.settings.breakNumber = 0;
                root.settings.countdown = Globals.settings.pomodoroDefaultCountdown;
            }
        }
    }
}
