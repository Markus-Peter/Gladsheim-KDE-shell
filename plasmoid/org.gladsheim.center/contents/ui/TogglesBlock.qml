// Quick toggles: caffeine, do not disturb, panel layout, window buttons.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

GridLayout {
    id: toggles
    property var app
    property var card

    columns: 2
    columnSpacing: Kirigami.Units.smallSpacing * 2
    rowSpacing: Kirigami.Units.smallSpacing * 2

    property bool caffeine: false
    property string layout: "top"        // gladsheim-layout status
    property string buttons: "right"     // gladsheim-buttons status
    property bool switching: false       // layout switch restarts the panel

    function refresh() {
        app.exec.run("gladsheim-caffeine status", (code, out) => toggles.caffeine = out.trim() === "on");
        app.exec.run("gladsheim-layout status", (code, out) => {
            toggles.layout = out.trim() === "bottom" ? "bottom" : "top";
        });
        app.exec.run("gladsheim-buttons status", (code, out) => {
            toggles.buttons = out.trim() === "left" ? "left" : "right";
        });
    }
    Component.onCompleted: refresh()
    Connections {
        target: toggles.card
        function onRefresh() { toggles.refresh(); }
    }

    ToggleButton {
        Layout.fillWidth: true
        iconName: toggles.caffeine ? "caffeine-cup-full" : "caffeine-cup-empty"
        iconFallback: "video-display"
        text: "Caffeine"
        subText: toggles.caffeine ? "Screen stays on" : "Off"
        checked: toggles.caffeine
        onClicked: {
            toggles.caffeine = !toggles.caffeine;    // show it at once
            app.exec.run("gladsheim-caffeine " + (toggles.caffeine ? "on" : "off"),
                         () => app.exec.run("gladsheim-caffeine status",
                                            (code, out) => toggles.caffeine = out.trim() === "on"));
        }
    }

    Loader {
        id: dnd
        Layout.fillWidth: true
        Layout.preferredHeight: Kirigami.Units.gridUnit * 2.6
        Component.onCompleted: setSource("DndToggle.qml", {})
        onStatusChanged: if (status === Loader.Error) {
            console.warn("Gladsheim Center: Do Not Disturb toggle could not be loaded");
            sourceComponent = dndMissing;
        }
        Component {
            id: dndMissing
            ToggleButton {
                iconName: "notifications-disabled"
                text: "Do not disturb"
                subText: "not available"
                enabled: false
                opacity: 0.5
            }
        }
    }

    ToggleButton {
        Layout.fillWidth: true
        iconName: toggles.layout === "top" ? "go-top" : "go-bottom"
        text: toggles.layout === "top" ? "Top bar + dock" : "Bottom panel"
        subText: "Click to switch"
        busy: toggles.switching
        onClicked: {
            // The panel restarts, so this card closes; the new layout has the widget
            // again. The switch runs as its own user service (systemd-run): run
            // from here, it would sit inside Plasma and end with Plasma's restart.
            toggles.switching = true;
            const target = toggles.layout === "top" ? "bottom" : "top";
            app.exec.run('systemd-run --user --quiet --collect --unit=gladsheim-layout-switch-$(date +%s) '
                         + '"$(command -v gladsheim-layout)" ' + target,
                         () => toggles.switching = false);
        }
    }

    ToggleButton {
        Layout.fillWidth: true
        iconName: "window"
        text: toggles.buttons === "right" ? "Buttons right" : "Buttons left"
        subText: "Click to switch"
        onClicked: {
            toggles.buttons = toggles.buttons === "right" ? "left" : "right";
            app.exec.run("gladsheim-buttons " + toggles.buttons);
        }
    }
}
