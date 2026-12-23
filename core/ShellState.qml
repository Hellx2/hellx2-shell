pragma ComponentBehavior: Bound
import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Scope {
    id: root

    property bool loadApp: false

    Process {
        id: getTailscaleStatus
        running: Globals.settings?.useTailscale ?? false
        command: ["tailscale", "status"]
        onExited: c => root.tailscaleOn = !c
    }

    property var desktopEntries: [...DesktopEntries.applications.values].sort((a, b) => {
        let hist = JSON.parse(Globals.settings.history);
        let A = a.name.toUpperCase();
        let B = b.name.toUpperCase();
        return ((a, b) => {
            let rv = (!!hist[a.id] && (!hist[b.id] || (hist[a.id] > hist[b.id]))) ? -1 : ((!hist[a.id] || hist[b.id] > hist[a.id]) ? 1 : 0);
            return rv;
        })(a, b) || (A < B ? -1 : (A > B ? 1 : 0));
    })

    // Only really need to check every 2 minutes, every
    // minute could work too, but it's not necessary.
    Timer {
        interval: 120000
        repeat: true
        running: Globals.settings?.useTailscale ?? false

        onTriggered: getTailscaleStatus.running = true
    }

    property bool tailscaleOn: false

    property UPowerDevice batteryDevice: UPower.devices.values.find((x) => x.isLaptopBattery) ?? null
    property double batteryPercentage: batteryDevice?.percentage ?? 0

    property bool batteryWarn1: false

    onBatteryPercentageChanged: {
        if (batteryDevice.onBattery && batteryPercentage < 0.2 && !batteryWarn1) {
            Quickshell.execDetached(["notify-send", "WARNING: Low battery", "Battery at 20%, plug in soon."])
            batteryWarn1 = true;
        } else if (!batteryDevice.onBattery) batteryWarn1 = false;
    }

    property alias pomodoro: pomodoroLoader.item
    Timer {
        running: true
        interval: 200
        onTriggered: pomodoroLoader.active = true;
    }
    Loader {
        id: pomodoroLoader
        active: false
        sourceComponent: Scope {
            id: pomodoroScope
            property var countdown: Globals.settings.pomodoroDefaultCountdown
            property var isBreak: false
            property var breaknum: 0
            property var col: Globals.theme["pomodoro_" + (isBreak ? "break" : "normal")]
            property var countdown_timer: countdownTimer
            property var arcWidth: Math.min(countdown / Globals.settings["pomodoro" + (!isBreak ? "DefaultCountdown" : (breakNumber % Globals.settings.pomodoroLongBreakOn == 0 ? "LongBreak" : "ShortBreak"))] * 100, 100)


            Settings {
                property alias countdown: pomodoroScope.countdown
                property alias isBreak: pomodoroScope.isBreak
                property alias breaknum: pomodoroScope.breaknum
            }

            Timer {
                id: countdownTimer
                running: false
                repeat: true
                onTriggered: {
                    pomodoroScope.countdown -= 1;
                    if (pomodoroScope.countdown <= 0) {
                        pomodoroScope.isBreak = !pomodoroScope.isBreak;
                        if (pomodoroScope.isBreak) {
                            pomodoroScope.breakNumber += 1;
                            pomodoroScope.countdown = Globals.settings["pomodoro" + (pomodoroScope.breakNumber % Globals.settings.pomodoroLongBreakOn == 0 ? "LongBreak" : "ShortBreak")];
                        } else
                        pomodoroScope.countdown = Globals.settings.pomodoroDefaultCountdown;
                        Quickshell.execDetached(["notify-send", root.isBreak ? `Take a ${pomodoroScope.breakNumber % Globals.settings.pomodoroLongBreakOn == 0 ? "long" : "short"} break!` : "Back to work!"]);
                    }
                }
            }
        }
    }
}
