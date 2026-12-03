pragma Singleton
pragma ComponentBehavior: Bound

// qmllint disable import
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import QtCore
// qmllint enable import

import qs.core

Singleton {
    id: root
    property bool showPomodoro: false
    property bool buttonEnabled: true

    property int countdown: Globals.settings.pomodoroDefaultCountdown

    property bool isBreak: false
    property int breakNumber: 0

    property color col: Globals.theme["pomodoro_" + (isBreak ? "break" : "normal")]

    property bool onTopBar: false

    Settings {
        property alias countdown: root.countdown
        property alias isBreak: root.isBreak
        property alias breakNumber: root.breakNumber
        property alias countingDown: countdownTimer.running
    }

    Timer {
        id: enabledTimer
        interval: 100
        onTriggered: root.buttonEnabled = true
    }

    Timer {
        id: countdownTimer
        running: false
        repeat: true
        onTriggered: {
            root.countdown -= 1;
            if (root.countdown <= 0) {
                root.isBreak = !root.isBreak;
                if (root.isBreak) {
                    root.breakNumber += 1;
                    root.countdown = Globals.settings["pomodoro" + (root.breakNumber % Globals.settings.pomodoroLongBreakOn == 0 ? "LongBreak" : "ShortBreak")];
                } else
                    root.countdown = Globals.settings.pomodoroDefaultCountdown;
                Quickshell.execDetached(["notify-send", root.isBreak ? `Take a ${root.breakNumber % Globals.settings.pomodoroLongBreakOn == 0 ? "long" : "short"} break!` : "Back to work!"]);
            }
        }
    }

    property var arcWidth: Math.min(root.countdown / Globals.settings["pomodoro" + (!root.isBreak ? "DefaultCountdown" : (root.breakNumber % Globals.settings.pomodoroLongBreakOn == 0 ? "LongBreak" : "ShortBreak"))] * 100, 100)

    LazyLoader {
        active: root.showPomodoro
        PanelWindow { // qmllint disable uncreatable-type
            id: panel1
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
            Connections {
                target: ToplevelManager
                function onActiveToplevelChanged() {
                    if (!!ToplevelManager.activeToplevel) {
                        root.showPomodoro = false;
                        root.buttonEnabled = false;
                        enabledTimer.running = true;
                    }
                }
            }

            implicitWidth: 400
            implicitHeight: 500
            color: "transparent"
            // qmllint disable missing-property
            margins {
                bottom: 10
                top: 10
                right: 10
            }
            // qmllint enable missing-property
            Rectangle {
                anchors.fill: parent
                color: Globals.theme.bgcol
                radius: 15
                border {
                    width: 1
                    color: Globals.theme.border
                }
            }
            anchors {
                bottom: !root.onTopBar
                top: root.onTopBar
                right: true
            }

            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.samples: 5

                Repeater {
                    model: [[(Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.bgcol, 1.2), "transparent", 270], ["transparent", root.col, root.arcWidth / 100 * 270]]
                    Shape {
                        id: sp
                        required property var modelData
                        width: Math.min(panel1.width, panel1.height) / 2
                        height: Math.min(panel1.width, panel1.height) / 2

                        ShapePath {
                            fillColor: sp.modelData[0]
                            strokeColor: sp.modelData[1]
                            strokeWidth: Math.min(panel1.width, panel1.height) / 20
                            capStyle: ShapePath.RoundCap

                            PathAngleArc {
                                centerX: panel1.width / 2
                                centerY: Math.min(panel1.width, panel1.height) / 2
                                radiusX: Math.min(panel1.width, panel1.height) * 5 / 16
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
                    x: 6 / 20 * panel1.width
                    y: 7 / 8 * Math.min(panel1.width / 2, panel1.height / 2)
                    width: 4 / 10 * panel1.width

                    Repeater {
                        id: timeRep
                        model: [3600, 60, 1]
                        Row {
                            id: trRow
                            required property int index
                            required property var modelData
                            NInput {
                                text: String(Math.floor((root.countdown % (timeRep.model[trRow.index - 1] ?? Infinity)) / trRow.modelData)).padStart(2, 0)
                                onTextEdited: root.countdown += text * trRow.modelData + (root.countdown % trRow.modelData) - (root.countdown % (timeRep.model[trRow.index - 1] ?? Infinity))
                                color: root.col
                                fontSize: 2 / 40 * Math.min(panel1.width, panel1.height)
                                horizontalAlignment: Text.AlignHCenter
                                width: timeRow.width / 4
                            }
                            Loader {
                                active: trRow.index != 2
                                sourceComponent: NText {
                                    text: ":"
                                    color: root.col
                                    fontSize: 2 / 40 * Math.min(panel1.width, panel1.height)
                                    horizontalAlignment: Text.AlignHCenter
                                    width: timeRow.width / 8
                                }
                            }
                        }
                    }
                }

                NButton {
                    id: playPauseBtn
                    x: 1 / 5 * panel1.width
                    y: 7 / 8 * Math.min(panel1.width, panel1.height)
                    width: Math.min(panel1.width, panel1.height) / 6
                    height: Math.min(panel1.width, panel1.height) / 6
                    padding: 0
                    contentItem: Item {
                        // Play Button
                        ShapePath {
                            id: path1
                            strokeColor: root.col
                            fillColor: root.col
                            startX: playPauseBtn.width * 5 / 16
                            startY: playPauseBtn.width * 1 / 4
                            PathLine {
                                x: playPauseBtn.width * 5 / 16
                                y: playPauseBtn.width * 3 / 4
                            }
                            PathLine {
                                x: playPauseBtn.width * 3 / 4
                                y: playPauseBtn.width * 1 / 2
                            }
                            PathLine {
                                x: playPauseBtn.width * 5 / 16
                                y: playPauseBtn.width * 1 / 4
                            }
                        }

                        Variants {
                            id: pauseBtn
                            model: [1, 2]
                            ShapePath {
                                id: pbSp
                                required property int modelData
                                strokeColor: root.col
                                fillColor: root.col
                                startX: playPauseBtn.width * (1 + modelData * 2) / 8
                                startY: playPauseBtn.width * 5 / 16
                                strokeWidth: playPauseBtn.width * 1 / 8
                                PathLine {
                                    x: playPauseBtn.width * (1 + pbSp.modelData * 2) / 8
                                    y: playPauseBtn.width * 3 / 8 + playPauseBtn.width * 5 / 16
                                }
                            }
                        }

                        Shape {
                            data: countdownTimer.running ? pauseBtn.instances : [path1]
                        }
                    }
                    background: Rectangle {
                        color: Globals.theme.button_bg
                        radius: parent.height / 2
                    }
                    onClicked: countdownTimer.running = !countdownTimer.running
                }
                NButton {
                    x: 3 / 5 * panel1.width
                    y: 7 / 8 * Math.min(panel1.width, panel1.height)
                    width: Math.min(panel1.width, panel1.height) / 6
                    height: Math.min(panel1.width, panel1.height) / 6
                    contentItem: NText {
                        text: "↺"
                        color: root.col
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        fontSize: 1 / 10 * Math.min(panel1.width, panel1.height)
                    }
                    background: Rectangle {
                        color: Globals.theme.button_bg
                        radius: parent.height / 2
                    }
                    onClicked: {
                        countdownTimer.running = false;
                        root.isBreak = false;
                        root.breakNumber = 0;
                        root.countdown = Globals.settings.pomodoroDefaultCountdown;
                    }
                }
            }
        }
    }
}
