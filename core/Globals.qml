pragma Singleton

// qmllint disable import
import Quickshell.Io
import Quickshell
import QtCore
import QtQuick

// qmllint enable import

Singleton {
    id: root
    property bool initialise: false
    ShellSettings {
        id: shellSettings
    }
    Theme {
        id: shellTheme
    }

    Component.onCompleted: {
        let _ = DesktopEntries.applications;
        let settings = JSON.parse(persistentSettings.settings);
        for (let i of Object.entries(settings)) {
            if (Globals.settings.hasOwnProperty(i[0]))
                Globals.settings[i[0]] = i[1];
        }
        themeTimer.running = true;
    }

    Settings {
        id: persistentSettings
        property string settings: {
            let a = Object.getOwnPropertyNames(Globals.settings).filter(x => {
                return !x.endsWith("Changed") && x != "objectName" && typeof Globals.settings[x] !== "function";
            });

            let x = {};
            for (let i of a) {
                x[i] = Globals.settings[i];
            }

            return JSON.stringify(x);
        }
    }

    Timer {
        id: themeTimer
        interval: 200
        running: false
        onTriggered: {
            themeloader.active = true;
        }
    }

    LazyLoader {
        id: themeloader
        active: false
        FileView {
            id: themefile
            path: Qt.resolvedUrl(Globals.settings.theme)
            blockLoading: true
            blockAllReads: true
            watchChanges: true
            onLoaded: {
                let a = JSON.parse(this.text());
                for (let i of Object.entries(a)) {
                    if (Globals.theme.hasOwnProperty(i[0]))
                        Globals.theme[i[0]] = i[1];
                }
            }
            onFileChanged: {
                let a = JSON.parse(this.text());
                for (let i of Object.entries(a)) {
                    if (Globals.theme.hasOwnProperty(i[0]))
                        Globals.theme[i[0]] = i[1];
                }
            }
        }
    }

    ShellSettings {
        id: defaultSettings
    }

    IpcHandler {
        function set(prop: string, value: string): string {
            if (Globals.settings.hasOwnProperty(prop)) {
                if (!prop.startsWith("_") && !prop.endsWith("Changed") && prop != "objectName" && typeof Globals.settings[prop] !== "function")
                    Globals.settings[prop] = value;
                else
                    return `Error: Cannot change value ${prop}`;
            } else
                return `Error: Invalid setting '${prop}'!`;
        }
        function get(prop: string): string {
            return Globals.settings[prop];
        }
        function reset(prop: string): string {
            if (Globals.settings.hasOwnProperty(prop)) {
                Globals.settings[prop] = defaultSettings[prop];
                return "Success";
            } else
                return `Error: Invalid setting '${prop}'!`;
        }
        target: "settings"
    }

    property alias settings: shellSettings
    property alias theme: shellTheme
    property var mainSettings: ({})

    property var settingsMan: settingsInst
    property var currLayout: settings.layouts[settings.mode]

    Settings {
        id: settingsInst
        property string mainSettings: JSON.stringify(root.mainSettings)
        property string theme: JSON.stringify(root.theme)
    }
}
