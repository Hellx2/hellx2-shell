import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Bluetooth

import qs.core

QButton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property var win: QsWindow.window
    bgcolor: adapter?.enabled ? Globals.theme.accent : Globals.theme.button_bg
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
    onClicked: m => {
        if (m.button & Qt.LeftButton) {
            adapter.discovering = !adapter.discovering;
            PanelManager.openPanelAt("bluetooth", win.mapFromItem(root, 0, 0).x + win.margins.left + width / 2 - 200, 10, win.anchors.top, false);
        } else {
            if (root.adapter.state == BluetoothAdapterState.Blocked)
                Quickshell.execDetached(["rfkill", "unblock", "bluetooth"]);
            root.adapter.enabled = !root.adapter.enabled;
        }
    }

    ShapePath {
        id: bticon
        strokeColor: (root.adapter?.enabled) ? (Globals.theme.extreme) : (Globals.theme.dark ? Qt.lighter : Qt.darker)(Globals.theme.button_bg)
        fillColor: "transparent"
        strokeWidth: 2
        startX: 6
        startY: 6
        PathLine {
            x: 15
            y: 14
        }
        PathLine {
            x: 10
            y: 18
        }
        PathLine {
            x: 10
            y: 2
        }
        PathLine {
            x: 15
            y: 6
        }
        PathLine {
            x: 6
            y: 14
        }
    }

    shapeData: [bticon]

    Connections {
        target: root.adapter
        function onStateChanged() {
            if (root.adapter.state == BluetoothAdapterState.Enabled)
                if (PanelManager.activePanel == "bluetooth")
                    root.adapter.discovering = true;
        }
    }
}
