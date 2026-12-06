import QtQuick
import Quickshell.Services.Pipewire
import Quickshell
import qs.core

QButton {
    id: root
    hoverEnabled: true
    clip: true
    fgcolor: Pipewire.defaultAudioSink?.audio.muted ? (Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.button_bg_hover) : Globals.theme.text_fg

    onClicked: Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink?.audio.muted
    onWheel: m => Pipewire.defaultAudioSink.audio.volume = Math.min(Pipewire.defaultAudioSink.audio.volume + Math.sign(m.angleDelta.y) / 100, 1)

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    content: Math.round(Pipewire.defaultAudioSink?.audio.volume * 100) + "%"
    txtVisible: hovered
    icon: Quickshell.iconPath("audio-volume-" + (Pipewire.defaultAudioSink?.audio.muted ? "muted" : "high") + "-symbolic", true)
}
