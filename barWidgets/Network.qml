import QtQuick
import Quickshell
import Quickshell.Networking
import qs.core

QButton {
    id: root

    property var mainDevice: Networking.devices.values.find(x => x instanceof WifiDevice)
    property var win: QsWindow.window

    bgcolor: Networking.wifiEnabled ? Globals.theme.accent : Globals.theme.button_bg
    icon: Quickshell.iconPath(Networking.wifiEnabled ? (root.mainDevice?.state == ConnectionState.Connected ? "nm-signal-" + (Math.round(root.mainDevice.networks.values[0]?.signalStrength * 4) * 25) : (root.mainDevice?.state == ConnectionState.Connecting ? "nm-stage01-connecting01" : "nm-no-connection-symbolic")) : "nm-no-connection-symbolic", true)

    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: m => {
        if (m.button & Qt.LeftButton) {
            mainDevice.scannerEnabled = true;
            PanelManager.openPanelAt("network", win.mapFromItem(root, 0, 0).x + win.margins.left + width / 2 - 200, 10, win.anchors.top, false)
        } else
            Networking.wifiEnabled = !Networking.wifiEnabled;
    }
}
