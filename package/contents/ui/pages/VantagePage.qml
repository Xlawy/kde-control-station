import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.workspace.dbus as DBus

import "../lib" as Lib

PageTemplate {
    id: vantagePage

    sectionTitle: "Lenovo Vantage"
    extraHeaderItems: headerActionsRow

    readonly property string dbusService: "org.lenovo.Vantage"
    readonly property string dbusPath: "/org/lenovo/Vantage"
    readonly property string dbusIface: "org.lenovo.Vantage"

    property string fanMode: ""
    property string powerMode: ""
    property bool conservation: false
    property bool fnLock: false
    property bool usbCharging: false
    property string daemonError: ""
    property bool busy: false

    readonly property real effectiveCpuUsage: {
        const v = percentValue(cpuSensorUsage)
        return v >= 0 ? v : root.vantageCpuUsage
    }
    readonly property real gpuPercent: percentValue(gpuSensorUsage)
    readonly property string memoryAmount: {
        const used = sensorValue(memoryUsed)
        const total = sensorValue(memoryTotal)
        const gibibytes = 1024 * 1024 * 1024
        if (used < 0 || total <= 0)
            return ""
        return (used / gibibytes).toFixed(1) + " / " + (total / gibibytes).toFixed(1) + " GiB"
    }

    function sensorValue(sensor) {
        const value = sensor.value
        return typeof value === "number" && Number.isFinite(value) ? value : -1
    }

    function percentValue(sensor) {
        const value = sensorValue(sensor)
        return value < 0 ? -1 : Math.min(value, 100)
    }

    function normalizeKey(raw) {
        const unwrapped = root.unwrapDBusValue(raw)
        if (unwrapped === undefined || unwrapped === null)
            return ""
        return String(unwrapped).trim().toLowerCase().replace(/\s+/g, "_")
    }

    Sensors.Sensor {
        id: memoryUsed
        sensorId: "memory/physical/used"
        enabled: vantagePage.shown
        updateRateLimit: 1000
    }

    Sensors.Sensor {
        id: memoryTotal
        sensorId: "memory/physical/total"
        enabled: vantagePage.shown
    }

    Sensors.Sensor {
        id: cpuSensorUsage
        sensorId: "cpu/all/usage"
        enabled: vantagePage.shown
        updateRateLimit: 1000
    }

    Sensors.Sensor {
        id: gpuSensorUsage
        sensorId: "gpu/all/usage"
        enabled: vantagePage.shown
        updateRateLimit: 1000
    }

    function callGet(member, onSuccess) {
        const reply = DBus.SystemBus.asyncCall({
            service: dbusService,
            path: dbusPath,
            iface: dbusIface,
            member: member
        })
        reply.finished.connect(function() {
            if (reply.isError) {
                daemonError = "Unable to connect to vantaged service"
            } else {
                daemonError = ""
                onSuccess(root.unwrapDBusValue(reply.value))
            }
        })
    }

    function callSet(member, signature, args, afterSet) {
        busy = true
        const reply = DBus.SystemBus.asyncCall({
            service: dbusService,
            path: dbusPath,
            iface: dbusIface,
            member: member,
            signature: signature,
            arguments: args
        })
        reply.finished.connect(function() {
            busy = false
            if (reply.isError) {
                daemonError = "Failed to set " + member + ": " + (reply.error.message || "")
            } else {
                daemonError = ""
            }
            if (afterSet)
                afterSet()
        })
    }

    function refreshSummary() {
        root.refreshVantageTelemetry()
        callGet("GetFanMode", function(val) { fanMode = normalizeKey(val) })
        callGet("GetPowerMode", function(val) { powerMode = normalizeKey(val) })
    }

    function refreshAll() {
        refreshSummary()
        callGet("GetConservation", function(val) { conservation = Boolean(val) })
        callGet("GetFnLock", function(val) { fnLock = Boolean(val) })
        callGet("GetUsbCharging", function(val) { usbCharging = Boolean(val) })
    }

    function setFanMode(mode) {
        fanMode = mode
        callSet("SetFanMode", "(s)", [mode], function() { refreshSummary() })
    }

    function setPowerMode(mode) {
        powerMode = mode
        callSet("SetPowerMode", "(s)", [mode], function() { refreshSummary() })
    }

    function setConservation(enabled) {
        conservation = enabled
        callSet("SetConservation", "(b)", [enabled], function() {
            callGet("GetConservation", function(val) { conservation = Boolean(val) })
        })
    }

    function setFnLock(enabled) {
        fnLock = enabled
        callSet("SetFnLock", "(b)", [enabled], function() {
            callGet("GetFnLock", function(val) { fnLock = Boolean(val) })
        })
    }

    function setUsbCharging(enabled) {
        usbCharging = enabled
        callSet("SetUsbCharging", "(b)", [enabled], function() {
            callGet("GetUsbCharging", function(val) { usbCharging = Boolean(val) })
        })
    }

    Plasma5Support.DataSource {
        id: launcher
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName) {
            disconnectSource(sourceName)
        }
    }

    Connections {
        target: root
        function onExpandedChanged() {
            if (root.expanded)
                vantagePage.refreshAll()
        }
    }

    Component.onCompleted: refreshAll()

    RowLayout {
        id: headerActionsRow
        anchors.fill: parent
        spacing: 2

        Item { Layout.fillWidth: true }

        PlasmaComponents.ToolButton {
            icon.name: "view-refresh-symbolic"
            display: PlasmaComponents.AbstractButton.IconOnly
            PlasmaComponents.ToolTip.text: "Refresh"
            PlasmaComponents.ToolTip.visible: hovered
            onClicked: vantagePage.refreshAll()
        }

        PlasmaComponents.ToolButton {
            icon.name: "window-new-symbolic"
            display: PlasmaComponents.AbstractButton.IconOnly
            PlasmaComponents.ToolTip.text: "Open Vantage App"
            PlasmaComponents.ToolTip.visible: hovered
            onClicked: {
                launcher.connectSource("vantage-gui")
                root.expanded = false
            }
        }
    }

    PlasmaComponents.ScrollView {
        anchors.fill: parent
        PlasmaComponents.ScrollBar.horizontal.policy: PlasmaComponents.ScrollBar.AlwaysOff

        ColumnLayout {
            width: parent.width
            spacing: root.smallSpacing

            // Resources Card
            Lib.Card {
                Layout.fillWidth: true
                Layout.preferredHeight: sensorsCol.implicitHeight + root.largeSpacing * 2 + 12

                ColumnLayout {
                    id: sensorsCol
                    anchors.fill: parent
                    anchors.margins: root.largeSpacing
                    spacing: root.mediumSpacing

                    SensorRow {
                        label: "CPU"
                        detail: root.vantageTempText
                        usage: vantagePage.effectiveCpuUsage
                    }

                    SensorRow {
                        label: "Memory"
                        detail: vantagePage.memoryAmount
                        usage: root.vantageMemoryPercent
                    }

                    SensorRow {
                        label: "GPU"
                        usage: vantagePage.gpuPercent
                    }
                }
            }

            // Hardware Toggles Card
            Lib.Card {
                Layout.fillWidth: true
                Layout.preferredHeight: togglesCol.implicitHeight + root.largeSpacing * 2 + 12

                ColumnLayout {
                    id: togglesCol
                    anchors.fill: parent
                    anchors.margins: root.largeSpacing
                    spacing: root.mediumSpacing

                    ToggleRow {
                        title: "Battery Conservation"
                        subtitle: root.vantageBatHealth.length > 0
                            ? "Limit charge threshold · Health " + root.vantageBatHealth + "%"
                            : "Limit charge threshold to extend battery lifespan"
                        checked: vantagePage.conservation
                        onToggled: function(state) { vantagePage.setConservation(state) }
                    }

                    ToggleRow {
                        title: "Fn Lock"
                        subtitle: "Use F1–F12 keys directly without holding Fn"
                        checked: vantagePage.fnLock
                        onToggled: function(state) { vantagePage.setFnLock(state) }
                    }

                    ToggleRow {
                        title: "Always-On USB"
                        subtitle: "Keep USB ports powered when powered off"
                        checked: vantagePage.usbCharging
                        onToggled: function(state) { vantagePage.setUsbCharging(state) }
                    }
                }
            }

            PlasmaComponents.Label {
                visible: vantagePage.daemonError.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: root.smallSpacing
                Layout.rightMargin: root.smallSpacing
                wrapMode: Text.WordWrap
                font.pixelSize: root.smallFontSize
                color: root.redColor
                text: vantagePage.daemonError
            }
        }
    }

    component SensorRow: ColumnLayout {
        id: sensorRow
        required property string label
        required property real usage
        property string detail: ""

        Layout.fillWidth: true
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            PlasmaComponents.Label {
                text: sensorRow.label
                font.pixelSize: root.cardTitleFontSize
                font.weight: Font.DemiBold
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                opacity: 0.68
                font.pixelSize: root.smallFontSize
                text: sensorRow.detail
            }

            PlasmaComponents.Label {
                horizontalAlignment: Text.AlignRight
                font.pixelSize: root.smallFontSize
                font.weight: Font.Medium
                opacity: sensorRow.usage >= 0 ? 0.92 : 0.6
                text: root.formatPercent(sensorRow.usage)
            }
        }

        PlasmaComponents.ProgressBar {
            Layout.fillWidth: true
            from: 0
            to: 100
            value: Math.max(0, sensorRow.usage)
            opacity: sensorRow.usage < 0 ? 0.45 : 1.0
        }
    }

    component ToggleRow: RowLayout {
        id: toggleRow
        required property string title
        property string subtitle: ""
        required property bool checked
        signal toggled(bool state)

        Layout.fillWidth: true
        spacing: 8

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: toggleRow.title
                font.pixelSize: root.cardTitleFontSize
                font.weight: Font.DemiBold
            }

            PlasmaComponents.Label {
                visible: toggleRow.subtitle.length > 0
                Layout.fillWidth: true
                opacity: 0.68
                font.pixelSize: root.smallFontSize
                text: toggleRow.subtitle
                elide: Text.ElideRight
            }
        }

        PlasmaComponents.Switch {
            id: sw
            checked: toggleRow.checked
            onToggled: {
                const next = sw.checked
                sw.checked = Qt.binding(function() { return toggleRow.checked })
                toggleRow.toggled(next)
            }
        }
    }
}
