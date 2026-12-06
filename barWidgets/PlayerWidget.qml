//qmllint disable import
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.core

//qmllint enable import

QButton {
    visible: !!Mpris.players.values[0]
    onClicked: Mpris.players.values[0].togglePlaying()
    height: 30
    bgcolor: Mpris.players.values[0]?.isPlaying ? (hovered ? Qt.lighter(Globals.theme.accent, 1.3) : Globals.theme.accent) : (hovered ? Globals.theme.button_bg_hover : Globals.theme.button_bg)
    icon: Quickshell.iconPath(DesktopEntries.byId(Mpris.players.values[0]?.desktopEntry)?.icon, true)
    content: (Mpris.players.values[0]?.isPlaying ? "▶" : "⏸") + " " + (Mpris.players.values[0]?.trackArtist != "" ? Mpris.players.values[0]?.trackArtist + " - " : "") + (Mpris.players.values[0]?.trackTitle || "Unknown Track")
}
