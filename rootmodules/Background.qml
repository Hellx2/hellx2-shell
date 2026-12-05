import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core

Variants {
    model: Quickshell.screens
    delegate: PanelWindow {
        required property var modelData
        screen: modelData
        anchors {
            left: true
            right: true
            bottom: true
            top: true
        }
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "wallpaper"
        color: "transparent"

        Image {
            id: mainImage
            anchors.fill: parent
            source: Globals.settings.backgroundPath
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }
}
