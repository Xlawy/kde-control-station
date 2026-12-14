import QtQml 2.0
import QtQuick 2.0
import QtQuick.Layouts

import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.kirigami as Kirigami

import "../../../components" as Components
import "../../../lib" as Lib

Lib.Card {
    id: sectionScreenControls
    Layout.fillWidth: true
    Layout.fillHeight: true
    //visible: brightnessSlider.visible || root.showBrightness || root.showColorSwitcher || root.showNightLight
    flat: true
    noMargins: true
    
    // Brightness control
    GridLayout {
        id: buttonsColumn
        anchors.fill: parent
        anchors.margins: 1
        rows: 1
        columns: 1
        Components.BrightnessSlider{
            id: brightnessSlider
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
