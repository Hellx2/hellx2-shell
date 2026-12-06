import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.core

Loader {
    active: SystemTray.items.values.length > 0
    sourceComponent: Row {
        id: root
        property bool showTray: false
        spacing: 5
        layoutDirection: Qt.RightToLeft
        width: root.showTray ? SystemTray.items.values.length * 32.5 + 32.5 : 30

        QButton {
            id: btn1
            textPad: 5
            onClicked: root.showTray = !root.showTray
            content: root.showTray ? "<" : ">"
            fontSize: 16
        }

        Loader {
            active: root.showTray
            sourceComponent: Rectangle {
                id: mainrect
                height: 30
                width: SystemTray.items.values.length * 32.5 - 2.5
                color: (Globals.theme.dark ? Qt.darker : Qt.lighter)(Globals.theme.button_bg, 1.2)
                radius: height / 2

                Row {
                    spacing: 2.5
                    anchors.fill: parent
                    Repeater {
                        id: mainRepeater
                        model: SystemTray.items
                        QButton {
                            id: qb1
                            required property var modelData

                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: m => {
                                if (m.button == Qt.RightButton || modelData.onlyMenu) {
                                    trayMenu.open();
                                } else {
                                    modelData.activate();
                                }
                            }
                            icon: modelData.icon
                            QsMenuAnchor {
                                id: trayMenu
                                anchor.item: qb1.iconItem
                                anchor.margins.bottom: 30
                                anchor.margins.top: 30
                                menu: qb1.modelData.menu
                            }
                        }
                    }
                }
            }
        }
    }
}
