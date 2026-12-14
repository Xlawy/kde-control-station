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
    required property bool showPanelSwitches

    Layout.minimumWidth: panelButtonWidth
    Layout.preferredWidth: panelButtonWidth
    padding: 0
    Accessible.name: Plasmoid.title

    onClicked: controller.expanded = !controller.expanded
    Keys.onReturnPressed: animateClick()
    Keys.onEnterPressed: animateClick()

    contentItem: Item {
        Column {
            anchors.centerIn: parent
            spacing: 3
            scale: 0.875
            opacity: 0.93
            visible: compactRep.showPanelSwitches

            Repeater {
                model: [true, false]

                Item {
                    id: controlMark
                    required property bool modelData
                    width: 16
                    height: 5

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: controlMark.modelData ? 0 : parent.width - width
                        width: 10
                        height: 3
                        radius: height / 2
                        color: Kirigami.Theme.textColor
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: controlMark.modelData ? parent.width - width : 0
                        width: 4
                        height: width
                        radius: height / 2
                        color: Kirigami.Theme.textColor
                    }
                }
            }
        }

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(26, parent.width, parent.height + 3)
            height: width
            roundToIconSize: false
            visible: !compactRep.showPanelSwitches
            source: Plasmoid.icon
            color: Kirigami.Theme.textColor
        }
    }
}
