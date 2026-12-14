pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid

PlasmaComponents.ToolButton {
    id: compactRep

    required property PlasmoidItem controller
    required property int panelButtonWidth
    required property font labelFont
    required property string displayText

    Layout.minimumWidth: panelButtonWidth
    Layout.preferredWidth: panelButtonWidth
    padding: 0
    font: labelFont
    text: displayText
    Accessible.name: displayText
    Accessible.description: "Open Control Station"

    onClicked: controller.expanded = !controller.expanded
    Keys.onReturnPressed: animateClick()
    Keys.onEnterPressed: animateClick()
}
