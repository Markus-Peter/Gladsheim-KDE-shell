// In the bar: a pill with the time and the date. Hover → card opens.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: clock
    property var app

    readonly property bool lit: mouse.containsMouse || (app && app.expanded)

    Layout.minimumWidth: Math.max(row.implicitWidth + Kirigami.Units.gridUnit * 2, Kirigami.Units.gridUnit * 11)
    Layout.preferredWidth: Layout.minimumWidth
    Layout.fillHeight: true

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: Math.round(parent.height * 0.12)
        anchors.bottomMargin: anchors.topMargin
        radius: height / 2
        color: Kirigami.Theme.highlightColor
        opacity: clock.lit ? 0.35 : 0.12
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing * 2

        PlasmaComponents.Label {
            text: app ? Qt.formatTime(app.now, Qt.locale().timeFormat(Locale.ShortFormat)) : ""
            font.weight: Font.Bold
        }
        PlasmaComponents.Label {
            text: "·"
            opacity: 0.6
        }
        PlasmaComponents.Label {
            text: app ? Qt.formatDate(app.now, "ddd d MMM") : ""
            opacity: 0.85
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onContainsMouseChanged: if (clock.app) clock.app.barHovered = containsMouse
        onClicked: if (clock.app) clock.app.clicked()
    }
}
