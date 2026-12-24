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
import qs.rootmodules
import qs.core

ShellRoot {
    id: root
    Component.onCompleted: void Globals.theme

    Binding {
        target: Application
        property: "organization"
        value: "Hellx2"
    }
    Binding {
        target: Application
        property: "domain"
        value: "io.github.hellx2"
    }

    Background {}

    LazyLoader {
        id: appLoader
        loading: Globals.state.loadApp ?? false
        Scope {
            Variants {
                model: [...(Globals.currLayout["extraModules"] ?? [])]
                delegate: LazyLoader {
                    required property var modelData
                    loading: true
                    source: Quickshell.shellPath(Globals.settings.extraModules[modelData])
                }
            }
            Variants {
                id: v1
                model: Quickshell.screens
                delegate: Variants {
                    id: v2
                    required property var modelData
                    model: Globals.currLayout["bars"]
                    delegate: Bar {
                        required property var modelData
                        screen: v2.modelData
                        leftModules: modelData["leftModules"]
                        rightModules: modelData["rightModules"]
                        fillWidth: modelData["width"] == undefined
                        implicitWidth: !!modelData["width"] ? modelData["width"] : implicitWidth
                        topOfScreen: modelData["position"] == "top"
                    }
                }
            }
            Variants {
                property var coreAsyncModules: ["PKAgent", "NotifyDaemon", "OSD", "IdleManager"]
                model: coreAsyncModules
                delegate: LazyLoader {
                    required property string modelData
                    source: Quickshell.shellPath("rootmodules/" + modelData + ".qml")
                    loading: true
                }
            }
        }
    }
}
