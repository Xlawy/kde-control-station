import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

import "../lib" as Lib

Lib.Card {
    id: vantageCard

    property bool isLongButton: true
    readonly property color activePillColor: root.useSystemColorsOnToggles ? root.themeHighlightColor : root.toggleButtonsColor
    readonly property color activeTextColor: root.useSystemColorsOnToggles ? Kirigami.Theme.highlightedTextColor : root.toggleButtonsIconColor

    cornerRadius: roundedWidget ? 24 : 12
    Layout.fillWidth: true
    Layout.fillHeight: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.largeSpacing
        spacing: 5 * root.scale

        // Row 1: Header + CPU/DRAM badges + open detail page
        RowLayout {
            Layout.fillWidth: true
            spacing: root.smallSpacing

            Kirigami.Icon {
                source: "speedometer"
                Layout.preferredWidth: 16 * root.scale
                Layout.preferredHeight: 16 * root.scale
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: "联想控制中心"
                font.weight: Font.DemiBold
                font.pixelSize: root.mediumFontSize
                elide: Text.ElideRight
            }

            // CPU Temp badge
            Rectangle {
                radius: 6 * root.scale
                color: root.disabledBgColor
                implicitWidth: cpuBadge.implicitWidth + 10 * root.scale
                implicitHeight: cpuBadge.implicitHeight + 3 * root.scale

                PlasmaComponents.Label {
                    id: cpuBadge
                    anchors.centerIn: parent
                    text: "CPU " + vantagePage.tempText
                    font.pixelSize: root.smallFontSize
                    font.weight: Font.Medium
                }
            }

            // DRAM badge
            Rectangle {
                radius: 6 * root.scale
                color: root.disabledBgColor
                implicitWidth: memBadge.implicitWidth + 10 * root.scale
                implicitHeight: memBadge.implicitHeight + 3 * root.scale

                PlasmaComponents.Label {
                    id: memBadge
                    anchors.centerIn: parent
                    text: "内存 " + vantagePage.percentText(vantagePage.memoryPercent)
                    font.pixelSize: root.smallFontSize
                    font.weight: Font.Medium
                }
            }

            // Open full Vantage page button
            Rectangle {
                radius: 6 * root.scale
                color: moreMouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.16) : "transparent"
                implicitWidth: 20 * root.scale
                implicitHeight: 20 * root.scale

                Kirigami.Icon {
                    anchors.centerIn: parent
                    source: "arrow-right"
                    width: 12 * root.scale
                    height: 12 * root.scale
                }

                MouseArea {
                    id: moreMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: fullRep.togglePage(fullRep.defaultInitialWidth, 430, vantagePage)
                }
            }
        }

        // Row 2: Power Mode
        RowLayout {
            Layout.fillWidth: true
            spacing: 4 * root.scale

            PlasmaComponents.Label {
                text: "电源"
                font.pixelSize: root.smallFontSize
                opacity: 0.72
                Layout.preferredWidth: 28 * root.scale
            }

            Repeater {
                model: [
                    { id: "quiet", label: "省电" },
                    { id: "balanced", label: "平衡" },
                    { id: "performance", label: "性能" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isActive: vantagePage.powerMode === modelData.id

                    Layout.fillWidth: true
                    Layout.preferredHeight: 24 * root.scale
                    radius: 7 * root.scale
                    color: isActive ? vantageCard.activePillColor : (powerMouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14) : root.disabledBgColor)

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }

                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: modelData.label
                        font.pixelSize: root.smallFontSize
                        font.weight: isActive ? Font.DemiBold : Font.Normal
                        color: isActive ? vantageCard.activeTextColor : Kirigami.Theme.textColor
                    }

                    MouseArea {
                        id: powerMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: vantagePage.setPowerMode(modelData.id)
                    }
                }
            }
        }

        // Row 3: Fan Mode
        RowLayout {
            Layout.fillWidth: true
            spacing: 4 * root.scale

            PlasmaComponents.Label {
                text: "风扇"
                font.pixelSize: root.smallFontSize
                opacity: 0.72
                Layout.preferredWidth: 28 * root.scale
            }

            Repeater {
                model: [
                    { id: "super_silent", label: "静音" },
                    { id: "standard", label: "标准" },
                    { id: "performance", label: "性能" },
                    { id: "dust_cleaning", label: "除尘" }
                ]

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool isActive: vantagePage.fanMode === modelData.id

                    Layout.fillWidth: true
                    Layout.preferredHeight: 24 * root.scale
                    radius: 7 * root.scale
                    color: isActive ? vantageCard.activePillColor : (fanMouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.14) : root.disabledBgColor)

                    Behavior on color {
                        ColorAnimation { duration: 120 }
                    }

                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: modelData.label
                        font.pixelSize: root.smallFontSize
                        font.weight: isActive ? Font.DemiBold : Font.Normal
                        color: isActive ? vantageCard.activeTextColor : Kirigami.Theme.textColor
                    }

                    MouseArea {
                        id: fanMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: vantagePage.setFanMode(modelData.id)
                    }
                }
            }
        }
    }
}
