// A round quick-toggle: just an icon; filled with the accent colour when on.
// Name and state show in the line under the row while hovered.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: toggle
    property string glyph
    property string label
    property string status: checked ? "on" : "off"
    property bool checked: false
    property bool busy: false
    property bool available: true
    signal clicked()

    readonly property bool hovered: mouse.containsMouse

    implicitWidth: Kirigami.Units.gridUnit * 2.7
    implicitHeight: implicitWidth
    radius: width / 2
    opacity: available ? 1 : 0.4
    color: checked ? Kirigami.Theme.highlightColor
                   : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b,
                             hovered ? 0.16 : 0.08)
    border.width: hovered ? 1 : 0
    border.color: Kirigami.Theme.highlightColor
    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

    Glyph {
        anchors.centerIn: parent
        width: Kirigami.Units.iconSizes.smallMedium
        height: width
        name: toggle.glyph
        color: toggle.checked ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
        visible: !toggle.busy
    }
    PlasmaComponents.BusyIndicator {
        anchors.centerIn: parent
        width: Kirigami.Units.iconSizes.smallMedium
        height: width
        running: toggle.busy
        visible: toggle.busy
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: toggle.available ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: !toggle.busy
        onClicked: if (toggle.available) toggle.clicked()
    }
}
