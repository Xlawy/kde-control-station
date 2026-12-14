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

    cornerRadius: roundedWidget ? 24 : 14
    Layout.fillWidth: true
    Layout.fillHeight: true

    MouseArea {
        id: cardBgMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: fullRep.togglePage(fullRep.defaultInitialWidth, 430, vantagePage)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.largeSpacing
        spacing: 6 * root.scale

        // Row 1: Header + CPU/MEM badges + chevron
        RowLayout {
            Layout.fillWidth: true
            spacing: root.smallSpacing

            Kirigami.Icon {
                source: "speedometer"
                Layout.preferredWidth: 16 * root.scale
                Layout.preferredHeight: 16 * root.scale
                opacity: 0.95
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: "Vantage"
                font.weight: Font.DemiBold
                font.pixelSize: root.cardTitleFontSize
                elide: Text.ElideRight
            }

            Rectangle {
                radius: 6 * root.scale
                color: root.trackBgColor
                implicitWidth: cpuBadge.implicitWidth + 10 * root.scale
                implicitHeight: cpuBadge.implicitHeight + 4 * root.scale

                PlasmaComponents.Label {
                    id: cpuBadge
                    anchors.centerIn: parent
                    text: "CPU " + root.vantageTempText
                    font.pixelSize: root.smallFontSize
                    font.weight: Font.Medium
                    opacity: 0.88
                }
            }

            Rectangle {
                radius: 6 * root.scale
                color: root.trackBgColor
                implicitWidth: memBadge.implicitWidth + 10 * root.scale
                implicitHeight: memBadge.implicitHeight + 4 * root.scale

                PlasmaComponents.Label {
                    id: memBadge
                    anchors.centerIn: parent
                    text: "MEM " + root.formatPercent(root.vantageMemoryPercent)
                    font.pixelSize: root.smallFontSize
                    font.weight: Font.Medium
                    opacity: 0.88
                }
            }

            Kirigami.Icon {
                source: "arrow-right"
                Layout.preferredWidth: 13 * root.scale
                Layout.preferredHeight: 13 * root.scale
                opacity: cardBgMouse.containsMouse ? 1.0 : 0.55
                Behavior on opacity { NumberAnimation { duration: 120 } }
            }
        }

        // Row 2: Power Mode segmented track
        RowLayout {
            Layout.fillWidth: true
            spacing: 6 * root.scale

            PlasmaComponents.Label {
                text: "Power"
                font.pixelSize: root.smallFontSize
                font.weight: Font.Medium
                opacity: 0.68
                Layout.preferredWidth: 38 * root.scale
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 28 * root.scale
                radius: 8 * root.scale
                color: root.trackBgColor

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 3 * root.scale
                    spacing: 3 * root.scale

                    Repeater {
                        model: [
                            { id: "quiet", label: "Quiet" },
                            { id: "balanced", label: "Balanced" },
                            { id: "performance", label: "Perf" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isActive: vantagePage.powerMode === modelData.id

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 6 * root.scale
                            color: isActive
                                ? vantageCard.activePillColor
                                : (powerMouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10) : "transparent")

                            Behavior on color { ColorAnimation { duration: 120 } }

                            PlasmaComponents.Label {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: root.smallFontSize
                                font.weight: isActive ? Font.DemiBold : Font.Medium
                                color: isActive ? vantageCard.activeTextColor : Kirigami.Theme.textColor
                                opacity: isActive ? 1.0 : 0.78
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
            }
        }

        // Row 3: Fan Mode segmented track
        RowLayout {
            Layout.fillWidth: true
            spacing: 6 * root.scale

            PlasmaComponents.Label {
                text: "Fan"
                font.pixelSize: root.smallFontSize
                font.weight: Font.Medium
                opacity: 0.68
                Layout.preferredWidth: 38 * root.scale
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 28 * root.scale
                radius: 8 * root.scale
                color: root.trackBgColor

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 3 * root.scale
                    spacing: 3 * root.scale

                    Repeater {
                        model: [
                            { id: "super_silent", label: "Silent" },
                            { id: "standard", label: "Standard" },
                            { id: "performance", label: "Perf" },
                            { id: "dust_cleaning", label: "Dust" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isActive: vantagePage.fanMode === modelData.id

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 6 * root.scale
                            color: isActive
                                ? vantageCard.activePillColor
                                : (fanMouse.containsMouse ? Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.10) : "transparent")

                            Behavior on color { ColorAnimation { duration: 120 } }

                            PlasmaComponents.Label {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: root.smallFontSize
                                font.weight: isActive ? Font.DemiBold : Font.Medium
                                color: isActive ? vantageCard.activeTextColor : Kirigami.Theme.textColor
                                opacity: isActive ? 1.0 : 0.78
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
    }
}
