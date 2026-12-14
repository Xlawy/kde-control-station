import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami 

Card {
    id: sliderComp
    signal moved(real newValue)
    signal actionButtonClicked

    property bool pressed: false
    property alias title: title.text
    property alias secondaryTitle: secondaryTitle.text
    property var value: 0
    property bool useIconButton: false
    property string source

    property bool canTogglePage: false

    property bool showTitle: true
    property bool thinSlider: false
    property bool mediumSizeSlider: false

    property int from: 0
    property int to: 100
    property real stepSize: 2

    property color highlightColor: root.useSystemColorsOnSliders ? root.themeHighlightColor : root.slidersColor

    // Helps to play volume feedback while moving with cursor
    Binding { sliderComp.pressed: sliderLoader.item.pressed }

    // Binds slider value whent it's changed by keyboard
    Binding { 
        target: sliderLoader.item
        property: "value"
        value: sliderComp.value
        restoreMode: Binding.RestoreBindingOrValue
    }

    Connections {
        target: sliderLoader.item
        function onMoved() {
            sliderComp.moved(sliderLoader.item.value);
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: sliderComp.canTogglePage
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: sliderComp.clicked()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.largeSpacing
        clip: true
        spacing: 1

        RowLayout {
            Layout.fillHeight: true
            Layout.fillWidth: true
            spacing: 1
            visible: showTitle

            PlasmaComponents.Label {
                id: title
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                font.pixelSize: root.cardTitleFontSize
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            PlasmaComponents.Label {
                id: secondaryTitle
                visible: secondaryTitle.text.length > 0
                Layout.fillHeight: true
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                font.pixelSize: root.smallFontSize
                font.weight: Font.Medium
                opacity: 0.68
                horizontalAlignment: Text.AlignRight
            }


        }
        RowLayout {
            Layout.fillHeight: true
            Layout.fillWidth: true
            spacing: 8 * root.scale

            Item {
                Layout.preferredWidth: 22 * root.scale
                Layout.preferredHeight: 22 * root.scale
                Layout.alignment: Qt.AlignVCenter

                Kirigami.Icon {
                    id: icon
                    anchors.centerIn: parent
                    source: sliderComp.source
                    width: 18 * root.scale
                    height: 18 * root.scale
                    opacity: 0.9
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: sliderComp.useIconButton
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: sliderComp.actionButtonClicked()
                }
            }

            Loader {
                id: sliderLoader
                sourceComponent: root.usePlasmaSliders ? plasmaSlider : customSlider
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                Layout.margins: 0
            }

            Component {
                id: customSlider

                Slider {
                    id: slider
                    Layout.fillWidth: true
                    Layout.margins: 0
                    padding: 0
                    from: sliderComp.from
                    to: sliderComp.to
                    stepSize: sliderComp.stepSize
                    snapMode: Slider.SnapAlways

                    readonly property int trackHeight: {
                        const base = thinSlider ? 8 : mediumSizeSlider ? 12 : 20
                        const scaled = Math.round(base * root.scale)
                        return scaled % 2 === 0 ? scaled : scaled + 1
                    }
                    readonly property int handleSize: thinSlider ? 16 : trackHeight

                    implicitHeight: Math.max(trackHeight, handleSize) + 4

                    background: Kirigami.ShadowedRectangle {
                        x: slider.leftPadding
                        y: slider.topPadding + (slider.availableHeight - height) / 2
                        implicitWidth: 200
                        implicitHeight: slider.trackHeight
                        width: slider.availableWidth
                        height: slider.trackHeight
                        radius: height / 2
                        color: root.trackBgColor
                        border.width: 0

                        Kirigami.ShadowedRectangle {
                            id: levelIndicator
                            x: 0
                            y: 0
                            width: Math.max(height, slider.visualPosition * (slider.availableWidth - slider.handleSize) + slider.handleSize)
                            height: parent.height
                            radius: height / 2
                            color: highlightColor
                            border.width: 0
                        }
                    }

                    handle: Kirigami.ShadowedRectangle {
                        id: handle
                        x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                        y: slider.topPadding + (slider.availableHeight - height) / 2
                        implicitWidth: slider.handleSize
                        implicitHeight: slider.handleSize
                        width: slider.handleSize
                        height: slider.handleSize
                        radius: height / 2
                        color: slider.pressed ? "#e6e6e6" : "#ffffff"
                        border.width: 0
                        shadow.size: 6
                        shadow.yOffset: 1
                        shadow.color: Qt.rgba(0, 0, 0, 0.28)
                    }

                    WheelHandler {
                        orientation: Qt.Vertical | Qt.Horizontal
                        property int wheelDelta: 0
                        acceptedButtons: Qt.NoButton
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: wheel => {
                            const lastValue = slider.value
                            // We want a positive delta to increase the slider for up/right scrolling,
                            // independently of the scrolling inversion setting
                            // The x-axis is also inverted (scrolling right produce negative values)
                            const delta = (wheel.angleDelta.y || -wheel.angleDelta.x) * (wheel.inverted ? -1 : 1)
                            wheelDelta += delta;
                            // magic number 120 for common "one click"
                            // See: https://doc.qt.io/qt-6/qml-qtquick-wheelevent.html#angleDelta-prop
                            while (wheelDelta >= 120) {
                                wheelDelta -= 120;
                                slider.increase();
                            }
                            while (wheelDelta <= -120) {
                                wheelDelta += 120;
                                slider.decrease();
                            }
                            if (lastValue !== slider.value) {
                                slider.moved();
                            }
                        }     
                    }
                }

            }

            Component {
                id: plasmaSlider

                PlasmaComponents.Slider {
                    id: slider
                    Layout.fillWidth: true
                    Layout.margins: 0
                    from: sliderComp.from
                    to: sliderComp.to
                    stepSize: sliderComp.stepSize
                    snapMode: Slider.SnapAlways
                }
            }
        }
    }
}
