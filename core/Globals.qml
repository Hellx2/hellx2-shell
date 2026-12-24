pragma Singleton

// qmllint disable import
import Quickshell.Io
import Quickshell
import QtCore
import QtQuick

// qmllint enable import

Singleton {
    id: root

    property var settingsPath: Quickshell.env("HOME") + "/.config/h2s/settings.json"
    property alias settings: shellSettings
    property alias theme: shellTheme
    property alias state: shellState

    property var currLayout: settings.layouts[settings.mode]

    function setValue(prop: string, value: variant) {
      settings[prop] = value;
      writeSettings();
    }
    function writeSettings() {
      let a = Object.getOwnPropertyNames(settings).filter(x => {
        return !x.endsWith("Changed") && x != "objectName" && typeof settings[x] !== "function";
      });
      let x = {};
      for (let i of a) x[i] = settings[i];
      settingsfile.setText(JSON.stringify(x));
    }

    ShellSettings {
        id: defaultSettings
    }
    ShellState {
        id: shellState
    }
    ShellSettings {
        id: shellSettings
    }
    ShellTheme {
        id: shellTheme
    }

    Component.onCompleted: void DesktopEntries.applications

    FileView {
      id: settingsfile
      path: Qt.resolvedUrl(root.settingsPath)
      watchChanges: true
      onLoaded: {
        for (let i of Object.entries(JSON.parse(this.text()))) {
            if (Globals.settings.hasOwnProperty(i[0]))
                Globals.settings[i[0]] = i[1];
        }
        themeloader.active = true;
      }
      onFileChanged: reload()
    }

    Loader {
        id: themeloader
        active: false
        sourceComponent: FileView {
            id: themefile
            path: Qt.resolvedUrl(Globals.settings.theme)
            watchChanges: true
            onLoaded: {
                let a = JSON.parse(this.text());
                for (let i of Object.entries(a)) {
                    if (Globals.theme.hasOwnProperty(i[0]))
                        Globals.theme[i[0]] = i[1];
                }
                root.state.loadApp = true
            }
            onFileChanged: reload()
        }
    }

    IpcHandler {
        function set(prop: string, value: string): string {
            if (Globals.settings.hasOwnProperty(prop)) {
                if (!prop.startsWith("_") && !prop.endsWith("Changed") && prop != "objectName" && typeof Globals.settings[prop] !== "function")
                    root.setValue(prop, value);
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
                Globals.setValue(prop, defaultSettings[prop]);
                return "Success";
            } else
                return `Error: Invalid setting '${prop}'!`;
        }
        target: "settings"
    }
    property var components: ({
            "battery": "Battery",
            "bluetooth": "BluetoothButton",
            "clock": "Clock",
            "currentWindow": "CurrentWindow",
            "launcher": "Launcher",
            "network": "Network",
            "player": "PlayerWidget",
            "pomodoro": "PomodoroButton",
            "spacer": "Spacer",
            "tailscale": Globals.settings.useTailscale ? "Tailscale" : "",
            "tray": "Tray",
            "volume": "Volume",
            "windows": "Windows",
            "workspaces": "Workspaces"
        })
}
