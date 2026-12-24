pragma ComponentBehavior: Bound
//qmllint disable import
//qmllint disable uncreatable-type
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Widgets

import qs.core

Scope {
    id: root

    // None = 0, Brightness = 1, Player = 2, PlayerNext = 3, PlayerPrev = 4, Volume = 5
    property int osd: 0
    property var currentBrightness: 50

    property MprisPlayer activePlayer: Mpris.players.values.find((x) => x.canPlay) ?? null;

    IpcHandler {
        function playPause() {
            root.activePlayer.togglePlaying();
            root.osd = 2; // Player
            hideTimer.restart();
        }
        function next() {
            if (root.activePlayer.canGoNext) {
                root.activePlayer.next();
                root.osd = 3; // PlayerNext
                hideTimer.restart();
            }
        }
        function prev() {
            if (root.activePlayer.canGoPrevious) {
                root.activePlayer.previous();
                root.osd = 4; // PlayerPrev
                hideTimer.restart();
            }
        }
        target: "players"
    }

    Process {
        id: setBrightnessProc
        property var setBrightnessTo
        command: ["fish", "-c", `brightnessctl s ${setBrightnessTo} &>/dev/null; math "$(brightnessctl g)/$(brightnessctl m)"`]

        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                root.currentBrightness = Number(this.text);
                root.osd = 1; // Brightness
                hideTimer.restart();
            }
        }
    }

    IpcHandler {
        function set(brightness: string) {
            setBrightnessProc.setBrightnessTo = brightness;
            setBrightnessProc.running = true;
        }
        target: "brightness"
    }

    Connections {
        enabled: !!Pipewire.defaultAudioSink
        target: Pipewire.defaultAudioSink?.audio ?? null

        function onVolumeChanged() {
            root.osd = 5; //Player
            hideTimer.restart();
        }

        function onMutedChanged() {
            root.osd = 5; //Player
            hideTimer.restart();
        }
    }

    Timer {
        id: hideTimer
        interval: 1000
        onTriggered: {
            root.osd = 0;
        }
    }

    PanelWindow {
        visible: root.osd != 0

        anchors.bottom: true
        margins.bottom: screen.height / 5
        exclusiveZone: 0
        implicitWidth: 400
        implicitHeight: 50
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: Globals.theme.bgcol
            border {
                width: 1
                color: Globals.theme.border
            }
            radius: height / 2
            Loader {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                active: root.osd == 2 || root.osd == 3 || root.osd == 4
                sourceComponent: Row {
                    spacing: 10
                    NText {
                        visible: root.osd != 1 && root.osd != 5
                        anchors.verticalCenter: parent.verticalCenter
                        fontSize: root.osd == 2 ? (root.activePlayer.isPlaying ? 25 : 30) : 30
                        width: 20
                        horizontalAlignment: Text.AlignHCenter
                        text: [root.activePlayer.isPlaying ? "▶" : "⏸", "⇥", "⇤"][root.osd - 2]
                    }
                    IconImage {
                        anchors.verticalCenter: parent.verticalCenter
                        source: Quickshell.iconPath(DesktopEntries.byId(root.activePlayer.desktopEntry)?.icon, true)
                        implicitSize: 25
                    }
                    NText {
                        anchors.verticalCenter: parent.verticalCenter
                        fontSize: 16
                        text: root.activePlayer.trackTitle || "Unknown"
                        width: 295
                        elide: Text.ElideRight
                    }
                }
            }
            Loader {
                active: root.osd == 1 || root.osd == 5
                width: parent.width - 25
                anchors {
                    verticalCenter: parent.verticalCenter
                    left: parent.left
                    leftMargin: 10
                    rightMargin: 15
                }

                sourceComponent: Row {
                    Image {
                        width: 30
                        height: 30
                        sourceSize: Qt.size(24, 24)
                        source: Quickshell.iconPath(root.osd == 5 ? ("audio-volume-" + (Pipewire.defaultAudioSink?.audio.muted ?? true ? "muted" : "high") + "-symbolic") : "brightness", true)
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - parent.children[0].width - parent.spacing

                        height: 10
                        radius: 20
                        color: (Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.bgcol)

                        Rectangle {
                            anchors.fill: parent
                            anchors.rightMargin: parent.width * (1 - (root.osd == 5 ? Pipewire.defaultAudioSink?.audio.volume ?? 0 : root.currentBrightness))
                            radius: parent.radius
                            color: Globals.theme[root.osd == 5 ? (Pipewire.defaultAudioSink?.audio.muted ?? true ? "inactive_item" : "accent") : "accent"]
                        }
                    }
                }
            }
        }
    }
}
