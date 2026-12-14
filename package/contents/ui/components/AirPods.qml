import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.dbus as DBus

import "../lib" as Lib

Lib.Card {
    id: airpodsCard

    property bool isLongButton: true
    property var currentDevice: null
    readonly property bool hasConnectedDevice: serviceWatcher.registered && currentDevice !== null && !!currentDevice.connected
    readonly property bool noiseSupported: hasConnectedDevice && (!currentDevice.capabilities || currentDevice.capabilities.noise_control !== false)
    readonly property bool adaptiveSupported: hasConnectedDevice && (!currentDevice.capabilities || currentDevice.capabilities.adaptive_audio !== false)
    readonly property string currentMode: (hasConnectedDevice && currentDevice.noise_mode) ? currentDevice.noise_mode : "off"
    readonly property color activePillColor: root.useSystemColorsOnToggles ? root.themeHighlightColor : root.toggleButtonsColor
    readonly property color activeTextColor: root.useSystemColorsOnToggles ? Kirigami.Theme.highlightedTextColor : root.toggleButtonsIconColor

    visible: true
    cornerRadius: roundedWidget ? 24 : 12
    Layout.fillWidth: true
    Layout.fillHeight: true

    DBus.DBusServiceWatcher {
        id: serviceWatcher
        busType: DBus.BusType.Session
        watchedService: "org.kairpods"

        onRegisteredChanged: {
            if (registered) {
                managerProps.updateAll()
            } else {
                airpodsCard.currentDevice = null
            }
        }
    }

    DBus.Properties {
        id: managerProps
        busType: DBus.BusType.Session
        service: "org.kairpods"
        path: "/org/kairpods/manager"
        iface: "org.kairpods.manager"

        onRefreshed: airpodsCard.syncFromProperties()

        onPropertiesChanged: function(ifaceName, changed, invalidated) {
            if (ifaceName !== "org.kairpods.manager")
                return
            if (changed.Devices != null || invalidated.indexOf("Devices") !== -1) {
                airpodsCard.syncFromProperties()
            }
        }
    }

    Component.onCompleted: {
        if (serviceWatcher.registered) {
            managerProps.updateAll()
        }
    }

    function syncFromProperties() {
        if (!managerProps.properties)
            return
        let list = []
        try {
            list = JSON.parse(managerProps.properties.Devices || "[]")
        } catch (e) {
            list = []
        }

        let chosen = null
        for (let i = 0; i < list.length; ++i) {
            if (list[i] && list[i].connected) {
                chosen = list[i]
                break
            }
        }
        currentDevice = chosen
    }

    function setNoiseMode(mode) {
        if (!hasConnectedDevice || !currentDevice.address)
            return
        DBus.SessionBus.asyncCall({
            service: "org.kairpods",
            path: "/org/kairpods/manager",
            iface: "org.kairpods.manager",
            member: "SendCommand",
            arguments: [currentDevice.address, "set_noise_mode", { value: mode }]
        })
    }

    function formatBattery(label, info) {
        if (!info || info.level == null)
            return ""
        return label + " " + Math.round(info.level) + "%" + (info.charging ? "⚡" : "")
    }

    function isLowBattery(info) {
        return info && info.level != null && info.level <= 20 && !info.charging
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.largeSpacing
        spacing: root.smallSpacing

        // Top row: Icon + Device Name + Battery Badges (or Disconnected status)
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: !airpodsCard.noiseSupported
            spacing: root.smallSpacing

            Kirigami.Icon {
                source: "audio-headphones"
                Layout.preferredWidth: 18 * root.scale
                Layout.preferredHeight: 18 * root.scale
                opacity: airpodsCard.hasConnectedDevice ? 1.0 : 0.65
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: airpodsCard.hasConnectedDevice ? (airpodsCard.currentDevice.name || "AirPods") : "AirPods"
                font.weight: Font.DemiBold
                font.pixelSize: root.mediumFontSize
                elide: Text.ElideRight
                opacity: airpodsCard.hasConnectedDevice ? 1.0 : 0.75
            }

            // Disconnected badge (click to open Bluetooth page)
            Rectangle {
                visible: !airpodsCard.hasConnectedDevice
                radius: 6 * root.scale
                color: disconnectedMouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.16) : root.disabledBgColor
                implicitWidth: disconnectedLabel.implicitWidth + 12 * root.scale
                implicitHeight: disconnectedLabel.implicitHeight + 4 * root.scale

                PlasmaComponents.Label {
                    id: disconnectedLabel
                    anchors.centerIn: parent
                    text: serviceWatcher.registered ? "未连接" : "服务未运行"
                    font.pixelSize: root.smallFontSize
                    opacity: 0.8
                }

                MouseArea {
                    id: disconnectedMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fullRep.togglePage(fullRep.defaultInitialWidth, 400, bluetoothPage)
                }
            }

            // Battery badges
            RowLayout {
                visible: airpodsCard.hasConnectedDevice
                spacing: 4 * root.scale

                Repeater {
                    model: {
                        const b = airpodsCard.currentDevice ? airpodsCard.currentDevice.battery : null
                        if (!b) return []
                        const items = []
                        if (b.headphone) {
                            items.push({ text: airpodsCard.formatBattery("MX", b.headphone), low: airpodsCard.isLowBattery(b.headphone) })
                        } else {
                            if (b.left) items.push({ text: airpodsCard.formatBattery("L", b.left), low: airpodsCard.isLowBattery(b.left) })
                            if (b.right) items.push({ text: airpodsCard.formatBattery("R", b.right), low: airpodsCard.isLowBattery(b.right) })
                            if (b.case) items.push({ text: airpodsCard.formatBattery("盒", b.case), low: airpodsCard.isLowBattery(b.case) })
                        }
                        return items
                    }

                    delegate: Rectangle {
                        required property var modelData
                        radius: 6 * root.scale
                        color: root.disabledBgColor
                        implicitWidth: badgeLabel.implicitWidth + 10 * root.scale
                        implicitHeight: badgeLabel.implicitHeight + 4 * root.scale

                        PlasmaComponents.Label {
                            id: badgeLabel
                            anchors.centerIn: parent
                            text: modelData.text
                            font.pixelSize: root.smallFontSize
                            font.weight: Font.Medium
                            color: modelData.low ? root.redColor : Kirigami.Theme.textColor
                        }
                    }
                }
            }
        }

        // Bottom row: Noise Control Mode Pills
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: airpodsCard.noiseSupported
            spacing: 4 * root.scale

            Repeater {
                model: {
                    const modes = [
                        { id: "off", label: "关闭" },
                        { id: "anc", label: "降噪" },
                        { id: "transparency", label: "通透" }
                    ]
                    if (airpodsCard.adaptiveSupported) {
                        modes.push({ id: "adaptive", label: "自适应" })
                    }
                    return modes
                }

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isActive: airpodsCard.currentMode === modelData.id

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 28 * root.scale
                    radius: 8 * root.scale
                    color: isActive ? airpodsCard.activePillColor : (pillMouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14) : root.disabledBgColor)

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }

                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: modelData.label
                        font.pixelSize: root.smallFontSize
                        font.weight: isActive ? Font.DemiBold : Font.Normal
                        color: isActive ? airpodsCard.activeTextColor : Kirigami.Theme.textColor
                    }

                    MouseArea {
                        id: pillMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: airpodsCard.setNoiseMode(modelData.id)
                    }
                }
            }
        }
    }
}
