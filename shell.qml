//@ pragma NativeTextRendering
//@ pragma UseQApplication
//@ pragma Env QS_DROP_EXPENSIVE_FONTS = 1
//@ pragma AppId io.github.hellx2.hellx2shell
//@ pragma IconTheme Papirus-Dark

pragma ComponentBehavior: Bound

// qmllint disable import
import QtCore
import QtQuick
import Quickshell
import Quickshell.Io
// qmllint enable import

//import qs.bars
import qs.modules
import qs.rootmodules
import qs.core

ShellRoot {
    id: root

    Binding {
        target: Application
        property: "organization"
        value: "Hellx2"
        delayed: false
    }
    Binding {
        target: Application
        property: "domain"
        value: "io.github.hellx2"
        delayed: false
    }

    Timer {
        id: startTimer
        interval: 500
        running: true
        repeat: false
        onTriggered: appLoader.active = true
    }

    Component.onCompleted: Globals.initialise = true

    Loader {
        asynchronous: true
        sourceComponent: Background {}
    }

    Loader {
        id: appLoader
        active: false
        sourceComponent: Scope {
            id: main

            Component.onCompleted: {
                IdleManager.running = true;
                //SystemUpdater.updateChecking = true;
            }

            Variants {
                model: [...(Globals.currLayout["extraModules"] ?? [])]
                delegate: Loader {
                    required property var modelData
                    asynchronous: true
                    source: Quickshell.shellPath(Globals.settings.extraModules[modelData])
                }
            }

            Variants {
                model: Globals.currLayout["bars"]
                delegate: Variants {
                    id: v1
                    required property var modelData
                    model: Quickshell.screens
                    delegate: Bar {
                        leftModules: v1.modelData["leftModules"]
                        rightModules: v1.modelData["rightModules"]
                        fillWidth: v1.modelData["width"] == undefined
                        implicitWidth: !!v1.modelData["width"] ? v1.modelData["width"] : implicitWidth
                        topOfScreen: v1.modelData["position"] == "top"
                    }
                }
            }

            property var coreAsyncModules: ["PKAgent", "NotifyDaemon", "OSD"]

            Variants {
                model: main.coreAsyncModules
                delegate: Loader {
                    required property string modelData
                    source: Quickshell.shellPath("rootmodules/" + modelData + ".qml")
                    asynchronous: true
                    active: true
                }
            }
        }
    }
}
