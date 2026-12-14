import QtQml
import QtQuick
import QtQuick.Layouts

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

import "../lib" as Lib
import "../js/funcs.js" as Funcs

Lib.CardButton {
    id: netBtn

    // NETWORK
    property var network: network

    readonly property bool administrativelyEnabled:
                !PlasmaNM.Configuration.airplaneModeEnabled
                && network.availableDevices.wirelessDeviceAvailable
                && network.enabledConnections.wirelessHwEnabled

    readonly property bool administrativelyWiredEnabled:
                !PlasmaNM.Configuration.airplaneModeEnabled
                && network.availableDevices.modemDeviceAvailable
                && network.enabledConnections.wwanHwEnabled

    readonly property bool wifiCheckChecked: administrativelyEnabled && network.enabledConnections.wirelessEnabled
    readonly property bool wifiCheckVisible: network.availableDevices.wirelessDeviceAvailable

    readonly property bool airplaneCheckchecked: PlasmaNM.Configuration.airplaneModeEnabled
    readonly property bool airplaneCheckVisible: network.availableDevices.modemDeviceAvailable || network.availableDevices.wirelessDeviceAvailable

    readonly property bool wiredCheckchecked: administrativelyWiredEnabled && network.enabledConnections.wwanEnabled
    readonly property bool wiredCheckVisible: network.availableDevices.modemDeviceAvailable

    readonly property var isWifi: wifiCheckChecked && wifiCheckVisible
    readonly property var isAirplane: airplaneCheckchecked && airplaneCheckVisible
    readonly property var isWired: wiredCheckchecked && wiredCheckVisible
    readonly property bool isConnected: network.networkStatus.activeConnections !== ""
    readonly property string activeIconName: String(network.activeConnectionIcon || "")
    readonly property bool isActiveWired: isConnected && activeIconName.indexOf("wired") !== -1
    readonly property bool isActiveWifi: isConnected && activeIconName.indexOf("wireless") !== -1

    Network {
        id: network
    }

    Sensors.Sensor {
        id: downloadSpeedSensor
        sensorId: "network/all/download"
        enabled: root.expanded && netBtn.isLongButton && netBtn.isConnected
        updateRateLimit: 1000
    }

    Sensors.Sensor {
        id: uploadSpeedSensor
        sensorId: "network/all/upload"
        enabled: root.expanded && netBtn.isLongButton && netBtn.isConnected
        updateRateLimit: 1000
    }

    function formatSpeed(bytesPerSec) {
        if (typeof bytesPerSec !== "number" || !Number.isFinite(bytesPerSec) || bytesPerSec <= 0)
            return "0B/s"
        if (bytesPerSec < 1024)
            return Math.round(bytesPerSec) + "B/s"
        if (bytesPerSec < 1024 * 1024)
            return (bytesPerSec / 1024).toFixed(bytesPerSec < 10240 ? 1 : 0) + "K/s"
        if (bytesPerSec < 1024 * 1024 * 1024)
            return (bytesPerSec / (1024 * 1024)).toFixed(1) + "M/s"
        return (bytesPerSec / (1024 * 1024 * 1024)).toFixed(2) + "G/s"
    }

    visible: true

    Layout.fillWidth: true
    Layout.fillHeight: true
    heading: isLongButton
        ? (isAirplane ? "Airplane"
           : isActiveWired ? "Wired"
           : isActiveWifi ? "Wi-Fi"
           : isWifi ? "Wi-Fi" : "Network")
        : ""

    title: (isLongButton && isConnected)
        ? ("↓ " + formatSpeed(downloadSpeedSensor.value) + "  ↑ " + formatSpeed(uploadSpeedSensor.value))
        : Funcs.getNetworkConnectionName()

    showContentOverflowIndicator: isLongButton

    Lib.Icon {
        anchors.fill: parent
        source: network.activeConnectionIcon
        selected: netBtn.isConnected || isAirplane
        enableQuickAction: root.enableQuickActions

        onQuickActionTriggered: {
            if (!wifiCheckVisible) { return; }
            if (!isAirplane) {
                network.handler.enableWireless(!wifiCheckChecked);
            } else {
                network.handler.enableAirplaneMode(false);
                PlasmaNM.Configuration.airplaneModeEnabled = false;
            }
        }
    }
    onClicked: fullRep.togglePage(fullRep.defaultInitialWidth, 400, networkPage)
}
