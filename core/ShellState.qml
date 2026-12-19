import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Scope {
    id: root
    Process {
        id: getTailscaleStatus
        running: true
        command: ["tailscale", "status"]
        onExited: c => root.tailscaleOn = !c
    }

    // Only really need to check every 2 minutes, every
    // minute could work too, but it's not necessary.
    Timer {
        interval: 120000
        repeat: true
        running: true

        onTriggered: getTailscaleStatus.running = true
    }

    property bool tailscaleOn: false

    property UPowerDevice batteryDevice: UPower.devices.values.find((x) => x.isLaptopBattery)
    property double batteryPercentage: batteryDevice?.percentage

    property bool batteryWarn1: false

    onBatteryPercentageChanged: {
      if (batteryDevice.onBattery && batteryPercentage < 0.2 && !batteryWarn1) {
        Quickshell.execDetached(["notify-send", "WARNING: Low battery", "Battery at 20%, plug in soon."])
        batteryWarn1 = true;
      } else if (!batteryDevice.onBattery) batteryWarn1 = false;
    }
}
