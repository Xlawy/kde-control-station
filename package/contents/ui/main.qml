import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "js/colorType.js" as ColorType
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.workspace.dbus as DBus

PlasmoidItem {
    id: root

    clip: true

    // PROPERTIES
    property bool animations: plasmoid.configuration.animations
    property bool enableTransparency: Plasmoid.configuration.transparency
    property int transparencyLevel: Plasmoid.configuration.transparencyLevel
    property bool showBorders: Plasmoid.configuration.showBorders
    property var animationDuration: Kirigami.Units.veryShortDuration

    property bool preferChangeGlobalTheme: Plasmoid.configuration.preferChangeGlobalTheme
    property string generalLightTheme: preferChangeGlobalTheme ? Plasmoid.configuration.lightGlobalTheme : Plasmoid.configuration.lightTheme
    property string generalDarkTheme: preferChangeGlobalTheme ? Plasmoid.configuration.darkGlobalTheme : Plasmoid.configuration.darkTheme

    property var scale: Plasmoid.configuration.scale * 1 / 100
    property int fullRepWidth: {
        switch (plasmoid.configuration.layout) {
            case 0: return 420 * scale;
            case 3: return 330 * scale;
            case 4: return 330 * scale; // custom
            default: return 380 * scale;
        }
    }
    property int fullRepHeight: 380 * scale
    property int sectionHeight: 180 * scale

    property int largeSpacing: 12 * scale
    property int mediumSpacing: 8 * scale
    property int smallSpacing: 6 * scale

    property int buttonMargin: 4 * scale
    property int buttonHeight: 48 * scale

    // Unified typography scale
    property int largeFontSize: 14 * scale
    property int cardTitleFontSize: 13 * scale
    property int mediumFontSize: 12 * scale
    property int smallFontSize: 11 * scale

    property int itemSpacing: 8

    // Color variables
    property color themeBgColor: Kirigami.Theme.backgroundColor
    property color themeHighlightColor: Kirigami.Theme.highlightColor
    property bool isDarkTheme: ColorType.isDark(themeBgColor)
    property color disabledBgColor: isDarkTheme ? Qt.rgba(255, 255, 255, 0.10) : Qt.rgba(0, 0, 0, 0.08)
    property color trackBgColor: isDarkTheme ? Qt.rgba(0, 0, 0, 0.22) : Qt.rgba(0, 0, 0, 0.06)
    property color subtleBorderColor: isDarkTheme ? Qt.rgba(255, 255, 255, 0.09) : Qt.rgba(0, 0, 0, 0.08)
    property color redColor: Kirigami.Theme.negativeTextColor

    // Shared Lenovo Vantage telemetry (used by top bar & popup)
    property real vantageCpuTemp: -1
    property real vantageCpuUsage: -1
    property string vantageBatHealth: ""
    readonly property string vantageTempText: vantageCpuTemp > 0 ? Math.round(vantageCpuTemp) + "°C" : "—"
    readonly property real vantageMemoryPercent: {
        const v = memoryUsageSensor.value
        return (typeof v === "number" && Number.isFinite(v) && v >= 0) ? Math.min(v, 100) : -1
    }

    function formatPercent(val) {
        return val >= 0 ? Math.round(val) + "%" : "—"
    }

    function unwrapDBusValue(raw) {
        if (raw !== undefined && raw !== null && typeof raw === "object" && raw.value !== undefined)
            return raw.value
        return raw
    }

    function refreshVantageTelemetry() {
        const reply = DBus.SystemBus.asyncCall({
            service: "org.lenovo.Vantage",
            path: "/org/lenovo/Vantage",
            iface: "org.lenovo.Vantage",
            member: "GetSensors"
        })
        reply.finished.connect(function() {
            if (reply.isError)
                return
            const val = root.unwrapDBusValue(reply.value)
            if (!val || typeof val !== "object")
                return
            const ct = Number(root.unwrapDBusValue(val.cpu_temp))
            root.vantageCpuTemp = (Number.isFinite(ct) && ct > 0) ? ct : -1

            const cu = Number(root.unwrapDBusValue(val.cpu_usage))
            root.vantageCpuUsage = (Number.isFinite(cu) && cu >= 0) ? Math.min(100, cu) : -1

            const health = root.unwrapDBusValue(val.bat_health)
            if (health !== undefined && health !== null && String(health).length > 0)
                root.vantageBatHealth = String(health)
        })
    }

    Sensors.Sensor {
        id: memoryUsageSensor
        sensorId: "memory/physical/usedPercent"
        updateRateLimit: 1000
    }

    Timer {
        id: telemetryTimer
        interval: 2000
        repeat: true
        running: true
        onTriggered: root.refreshVantageTelemetry()
    }

    Component.onCompleted: refreshVantageTelemetry()

    // Main Icon
    Plasmoid.icon: Plasmoid.configuration.useCustomButtonImage
        && Plasmoid.configuration.customButtonImage.toString().length > 0
        ? Plasmoid.configuration.customButtonImage : Plasmoid.configuration.icon

    // Components
    property bool showKDEConnect: Plasmoid.configuration.showKDEConnect
    property bool showNightLight: Plasmoid.configuration.showNightLight
    property bool showColorSwitcher: Plasmoid.configuration.showColorSwitcher
    property bool showDnd: Plasmoid.configuration.showDnd
    property bool showVolume: Plasmoid.configuration.showVolume
    property bool showBrightness: Plasmoid.configuration.showBrightness
    property bool showMediaPlayer: Plasmoid.configuration.showMediaPlayer
    property bool showAvatar: Plasmoid.configuration.showAvatar
    property bool showBattery: Plasmoid.configuration.showBattery
    property bool showSessionActions: Plasmoid.configuration.showSessionActions
    property bool showScreenshot: Plasmoid.configuration.showScreenshot
    property bool showCmd1: Plasmoid.configuration.showCmd1
    property bool showCmd2: Plasmoid.configuration.showCmd2
    property bool showPercentage: Plasmoid.configuration.showPercentage

    property string cmdRun1: Plasmoid.configuration.cmdRun1
    property string cmdTitle1: Plasmoid.configuration.cmdTitle1
    property string cmdIcon1: Plasmoid.configuration.cmdIcon1
    property string cmdRun2: Plasmoid.configuration.cmdRun2
    property string cmdTitle2: Plasmoid.configuration.cmdTitle2
    property string cmdIcon2: Plasmoid.configuration.cmdIcon2

    property bool volume_widget_flat: Plasmoid.configuration.volume_widget_flat
    property bool volume_widget_title: Plasmoid.configuration.volume_widget_title
    property bool volume_widget_thin: Plasmoid.configuration.volume_widget_thin
    property bool brightness_widget_flat: Plasmoid.configuration.brightness_widget_flat
    property bool brightness_widget_title: Plasmoid.configuration.brightness_widget_title
    property bool brightness_widget_thin: Plasmoid.configuration.brightness_widget_thin

    property bool useSystemColorsOnToggles: Plasmoid.configuration.useSystemColorsOnToggles
    property bool useSystemColorsOnSliders: Plasmoid.configuration.useSystemColorsOnSliders
    property color toggleButtonsColor: Plasmoid.configuration.toggleButtonsColor
    property color toggleButtonsIconColor: Plasmoid.configuration.toggleButtonsIconColor
    property color slidersColor: Plasmoid.configuration.slidersColor
    property bool usePlasmaSliders: Plasmoid.configuration.usePlasmaSliders

    property bool hideWidgetBeforeScreenshot: Plasmoid.configuration.hideWidgetOnScreenshot
    property string screenshotCommand: Plasmoid.configuration.screenshotCommand

    property bool editingLayout: false
    property bool enableQuickActions: Plasmoid.configuration.enableQuickActions

    readonly property var layouts: {
        "Default": 0,
        "ControlCenter": 1,
        "Flat": 2,
        "Tahoe": 3,
        "Custom": 4
    }

    readonly property bool inPanel: (Plasmoid.location === PlasmaCore.Types.TopEdge
        || Plasmoid.location === PlasmaCore.Types.RightEdge
        || Plasmoid.location === PlasmaCore.Types.BottomEdge
        || Plasmoid.location === PlasmaCore.Types.LeftEdge)

    TextMetrics {
        id: compactTextMetrics
        font.family: Kirigami.Theme.defaultFont.family
        font.pointSize: Kirigami.Theme.defaultFont.pointSize
        font.weight: Font.DemiBold
        text: "CPU 100°C  DRAM 100%"
    }

    readonly property int panelButtonWidth: inPanel && Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        ? Math.ceil(compactTextMetrics.advanceWidth) + 14
        : -1
    Layout.minimumWidth: panelButtonWidth
    Layout.preferredWidth: panelButtonWidth

    toolTipMainText: "Control Station"
    toolTipSubText: "CPU " + root.vantageTempText + " · DRAM " + root.formatPercent(root.vantageMemoryPercent)

    property int plasmaVersion

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: ["plasmashell -v"]
        onNewData: {
            if (data["exit code"] == 0) {
                plasmaVersion = data.stdout.split(" ")[1].split(".")[1];
            }
            disconnectSource(connectedSources)
        }
    }

    switchHeight: fullRepWidth
    switchWidth: fullRepWidth
    preferredRepresentation: inPanel ? Plasmoid.compactRepresentation : Plasmoid.fullRepresentation
    fullRepresentation: FullRepresentation { }
    compactRepresentation: CompactRepresentation {
        controller: root
        panelButtonWidth: root.panelButtonWidth
        labelFont: compactTextMetrics.font
        displayText: "CPU " + root.vantageTempText + "  DRAM " + root.formatPercent(root.vantageMemoryPercent)
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Edit Layout")
            icon.name: "document-edit-symbolic"
            visible: (Plasmoid.immutability !== PlasmaCore.Types.SystemImmutable)
                     && Plasmoid.configuration.layout == layouts.Custom
            onTriggered: root.editingLayout = true
        }
    ]
}
