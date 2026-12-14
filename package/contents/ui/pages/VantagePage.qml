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

    sectionTitle: "联想控制中心"
    extraHeaderItems: headerActionsRow

    readonly property string dbusService: "org.lenovo.Vantage"
    readonly property string dbusPath: "/org/lenovo/Vantage"
    readonly property string dbusIface: "org.lenovo.Vantage"

    property real cpuTemp: -1
    property real cpuUsage: -1
    property string batHealth: ""
    property string fanMode: ""
    property string powerMode: ""
    property bool conservation: false
    property bool fnLock: false
    property bool usbCharging: false
    property string daemonError: ""
    property bool busy: false
    property int pollTick: 0

    readonly property string tempText: cpuTemp > 0 ? Math.round(cpuTemp) + "°C" : "—"
    readonly property real memoryPercent: percentValue(memoryUsage)
    readonly property real effectiveCpuUsage: {
        const v = percentValue(cpuSensorUsage)
        return v >= 0 ? v : cpuUsage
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

    function percentText(val) {
        return val >= 0 ? Math.round(val) + "%" : "—"
    }

    function extractValue(raw) {
        if (raw !== undefined && raw !== null && typeof raw === "object" && raw.value !== undefined)
            return raw.value
        return raw
    }

    function normalizeKey(raw) {
        const unwrapped = extractValue(raw)
        if (unwrapped === undefined || unwrapped === null)
            return ""
        return String(unwrapped).trim().toLowerCase().replace(/\s+/g, "_")
    }

    function fanLabel(key) {
        switch (key) {
        case "super_silent": return "静音"
        case "standard": return "标准"
        case "performance": return "性能"
        case "dust_cleaning": return "除尘"
        default: return "—"
        }
    }

    function powerLabel(key) {
        switch (key) {
        case "quiet": return "省电"
        case "balanced": return "平衡"
        case "performance": return "性能"
        default: return "—"
        }
    }

    Sensors.Sensor {
        id: memoryUsage
        sensorId: "memory/physical/usedPercent"
        enabled: root.expanded
        updateRateLimit: 1000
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
                daemonError = "无法连接 vantaged 服务"
            } else {
                daemonError = ""
                onSuccess(extractValue(reply.value))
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
                daemonError = "设置失败：" + (reply.error.message || member)
            } else {
                daemonError = ""
            }
            if (afterSet)
                afterSet()
        })
    }

    function refreshSensors() {
        callGet("GetSensors", function(val) {
            if (!val || typeof val !== "object")
                return
            const ct = Number(extractValue(val.cpu_temp))
            cpuTemp = (Number.isFinite(ct) && ct > 0) ? ct : -1

            const cu = Number(extractValue(val.cpu_usage))
            cpuUsage = (Number.isFinite(cu) && cu >= 0) ? Math.min(100, cu) : -1

            const health = extractValue(val.bat_health)
            if (health !== undefined && health !== null && String(health).length > 0)
                batHealth = String(health)
        })
    }

    function refreshSummary() {
        refreshSensors()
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

    Timer {
        id: pollTimer
        interval: 2000
        repeat: true
        running: root.expanded
        onTriggered: {
            vantagePage.pollTick = (vantagePage.pollTick + 1) % 4
            vantagePage.refreshSensors()
            if (vantagePage.pollTick === 0) {
                if (vantagePage.shown)
                    vantagePage.refreshAll()
                else
                    vantagePage.refreshSummary()
            }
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
            PlasmaComponents.ToolTip.text: "刷新状态"
            PlasmaComponents.ToolTip.visible: hovered
            onClicked: vantagePage.refreshAll()
        }

        PlasmaComponents.ToolButton {
            icon.name: "window-new-symbolic"
            display: PlasmaComponents.AbstractButton.IconOnly
            PlasmaComponents.ToolTip.text: "打开 Vantage 窗口"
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

            // Sensors Card
            Lib.Card {
                Layout.fillWidth: true
                Layout.preferredHeight: sensorsCol.implicitHeight + root.largeSpacing * 2 + 12

                ColumnLayout {
                    id: sensorsCol
                    anchors.fill: parent
                    anchors.margins: root.largeSpacing
                    spacing: root.smallSpacing

                    SensorRow {
                        label: "CPU"
                        detail: vantagePage.tempText
                        usage: vantagePage.effectiveCpuUsage
                    }

                    SensorRow {
                        label: "内存"
                        detail: vantagePage.memoryAmount
                        usage: vantagePage.memoryPercent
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
                        title: "电池养护"
                        subtitle: vantagePage.batHealth.length > 0
                            ? "限制充电上限 · 电池健康度 " + vantagePage.batHealth + "%"
                            : "限制充电上限以延长电池寿命"
                        checked: vantagePage.conservation
                        onToggled: function(state) { vantagePage.setConservation(state) }
                    }

                    ToggleRow {
                        title: "Fn 快捷键锁"
                        checked: vantagePage.fnLock
                        onToggled: function(state) { vantagePage.setFnLock(state) }
                    }

                    ToggleRow {
                        title: "关机 USB 供电"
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
        spacing: 3

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            PlasmaComponents.Label {
                text: sensorRow.label
                font.pixelSize: root.mediumFontSize
                font.weight: Font.Medium
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                opacity: 0.7
                font.pixelSize: root.smallFontSize
                text: sensorRow.detail
            }

            PlasmaComponents.Label {
                horizontalAlignment: Text.AlignRight
                font.pixelSize: root.smallFontSize
                opacity: sensorRow.usage >= 0 ? 1.0 : 0.65
                text: vantagePage.percentText(sensorRow.usage)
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
                font.pixelSize: root.mediumFontSize
            }

            PlasmaComponents.Label {
                visible: toggleRow.subtitle.length > 0
                Layout.fillWidth: true
                opacity: 0.7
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
