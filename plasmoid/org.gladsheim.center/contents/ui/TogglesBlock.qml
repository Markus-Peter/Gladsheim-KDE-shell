// Quick toggles: one row of round icon buttons (like COSMIC's applets) –
// caffeine, do not disturb, tiling, panel layout, window buttons. The line
// below shows the hovered button's name and state, otherwise a summary.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: toggles
    property var app
    property var card

    spacing: Kirigami.Units.smallSpacing * 2

    property bool caffeine: false
    property string tiling: "off"        // on | off | missing
    property string layout: "top"        // gladsheim-layout status
    property string buttons: "right"     // gladsheim-buttons status
    property bool switching: false       // layout switch restarts the panel
    property var hoveredToggle: null

    function refresh() {
        app.exec.run("gladsheim-caffeine status", (code, out) => toggles.caffeine = out.trim() === "on");
        app.exec.run("gladsheim-tiling status", (code, out) => {
            const s = out.trim();
            toggles.tiling = (s === "on" || s === "off") ? s : "missing";
        });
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

    function hover(t, isHovered) {
        if (isHovered) hoveredToggle = t;
        else if (hoveredToggle === t) hoveredToggle = null;
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Kirigami.Units.largeSpacing

        RoundToggle {
            id: caffeineToggle
            glyph: toggles.caffeine ? "cup-full" : "cup-empty"
            label: "Caffeine"
            status: toggles.caffeine ? "on – the screen stays on" : "off"
            checked: toggles.caffeine
            onHoveredChanged: toggles.hover(caffeineToggle, hovered)
            onClicked: {
                toggles.caffeine = !toggles.caffeine;    // show it at once
                app.exec.run("gladsheim-caffeine " + (toggles.caffeine ? "on" : "off"),
                             () => app.exec.run("gladsheim-caffeine status",
                                                (code, out) => toggles.caffeine = out.trim() === "on"));
            }
        }

        Loader {
            id: dnd
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2.7
            Layout.preferredHeight: Kirigami.Units.gridUnit * 2.7
            Component.onCompleted: setSource("DndToggle.qml", {})
            onStatusChanged: if (status === Loader.Error) {
                console.warn("Gladsheim Center: Do Not Disturb toggle could not be loaded");
                sourceComponent = dndMissing;
            }
            Component {
                id: dndMissing
                RoundToggle {
                    glyph: "bell-off"
                    label: "Do not disturb"
                    status: "not available"
                    available: false
                }
            }
        }
        Connections {
            target: dnd.item
            function onHoveredChanged() { toggles.hover(dnd.item, dnd.item.hovered); }
        }

        RoundToggle {
            id: tilingToggle
            glyph: toggles.tiling === "on" ? "tile" : "float"
            label: "Tiling"
            status: toggles.tiling === "on" ? "on – windows side by side"
                  : toggles.tiling === "off" ? "off – windows float" : "not installed (Kröhnkite)"
            checked: toggles.tiling === "on"
            available: toggles.tiling !== "missing"
            onHoveredChanged: toggles.hover(tilingToggle, hovered)
            onClicked: {
                toggles.tiling = toggles.tiling === "on" ? "off" : "on";
                app.exec.run("gladsheim-tiling " + toggles.tiling,
                             () => app.exec.run("gladsheim-tiling status", (code, out) => {
                                 const s = out.trim();
                                 toggles.tiling = (s === "on" || s === "off") ? s : "missing";
                             }));
            }
        }

        RoundToggle {
            id: layoutToggle
            glyph: toggles.layout === "top" ? "layout-top" : "layout-bottom"
            label: "Panel layout"
            status: toggles.layout === "top" ? "top bar + dock – click for the bottom panel"
                                             : "bottom panel – click for top bar + dock"
            busy: toggles.switching
            onHoveredChanged: toggles.hover(layoutToggle, hovered)
            onClicked: {
                // The panel restarts, so this card closes; the new layout has the
                // widget again. The switch runs as its own user service
                // (systemd-run): run from here, it would sit inside Plasma and
                // end with Plasma's restart.
                toggles.switching = true;
                const target = toggles.layout === "top" ? "bottom" : "top";
                app.exec.run('systemd-run --user --quiet --collect --unit=gladsheim-layout-switch-$(date +%s) '
                             + '"$(command -v gladsheim-layout)" ' + target,
                             () => toggles.switching = false);
            }
        }

        RoundToggle {
            id: buttonsToggle
            glyph: toggles.buttons === "right" ? "buttons-right" : "buttons-left"
            label: "Window buttons"
            status: toggles.buttons === "right" ? "right – click for left" : "left – click for right"
            onHoveredChanged: toggles.hover(buttonsToggle, hovered)
            onClicked: {
                toggles.buttons = toggles.buttons === "right" ? "left" : "right";
                app.exec.run("gladsheim-buttons " + toggles.buttons);
            }
        }
    }

    PlasmaComponents.Label {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        font: Kirigami.Theme.smallFont
        opacity: toggles.hoveredToggle ? 1 : 0.65
        text: toggles.hoveredToggle
              ? toggles.hoveredToggle.label + ": " + toggles.hoveredToggle.status
              : [toggles.caffeine ? "Caffeine on" : "",
                 dnd.item && dnd.item.checked ? "Do not disturb" : "",
                 toggles.tiling === "on" ? "Tiling" : "Floating"].filter(s => s).join(" · ")
    }
}
