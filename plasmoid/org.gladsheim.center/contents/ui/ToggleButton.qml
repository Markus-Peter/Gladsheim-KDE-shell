// A quick-toggle tile: icon + label, filled with the accent colour when on.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: button
    property string iconName
    property string iconFallback: "preferences-system"
    property string text
    property string subText: ""
    property bool checked: false
    property bool busy: false
    signal clicked()

    readonly property color fg: checked ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor

    implicitHeight: Kirigami.Units.gridUnit * 2.6
    implicitWidth: Kirigami.Units.gridUnit * 8
    radius: (Kirigami.Units.cornerRadius || 5) * 1.6
    color: checked ? Kirigami.Theme.highlightColor
                   : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b,
                             mouse.containsMouse ? 0.14 : 0.08)
    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing * 2

        Kirigami.Icon {
            source: button.iconName
            fallback: button.iconFallback
            color: button.fg
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            visible: !button.busy
        }
        PlasmaComponents.BusyIndicator {
            running: button.busy
            visible: button.busy
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
        }
        ColumnLayout {
            spacing: 0
            Layout.fillWidth: true
            PlasmaComponents.Label {
                text: button.text
                color: button.fg
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            PlasmaComponents.Label {
                visible: button.subText !== ""
                text: button.subText
                color: button.fg
                opacity: 0.7
                font: Kirigami.Theme.smallFont
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        enabled: !button.busy
        onClicked: button.clicked()
    }
}
