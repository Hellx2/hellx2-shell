// qmllint disable import
import QtQuick
import Quickshell
// qmllint enable import
import qs.core

QButton {
    visible: Globals.settings.useTailscale
    id: root

    property bool showMenu: false

    bgcolor: Globals.state.tailscaleOn ? Globals.theme.accent : Globals.theme.button_bg
    icon: Quickshell.iconPath("pgp-keys", true)
    acceptedButtons: Qt.MiddleButton | Qt.LeftButton

    onClicked: e => {
        if (e.button & Qt.MiddleButton) {
            Quickshell.execDetached(["tailscale", Globals.state.tailscaleOn ? "down" : "up"]);
            Globals.state.tailscaleOn = !Globals.state.tailscaleOn;
        } else if (e.button & Qt.LeftButton) {
            let win = QsWindow.window;
            PanelManager.openPanelAt("tailscale", win.mapFromItem(root, 0, 0).x + win.margins.left + width / 2 - 200, 10, win.anchors.top, false);
        }
    }
}
