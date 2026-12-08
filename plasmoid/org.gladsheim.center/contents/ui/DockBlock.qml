// Dock settings (layout "top") – or the bottom panel's (layout "bottom"):
// behaviour and size, through gladsheim-dock. Changes apply at once and are
// kept when the layout is switched or rebuilt.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: dock
    property var app
    property var card

    spacing: Kirigami.Units.smallSpacing

    property string layout: "top"
    property string behaviour: "covered"     // always | covered | hidden
    property int size: 0                     // pixels; 0 = default
    readonly property int defaultSize: Math.round(Kirigami.Units.gridUnit * (layout === "top" ? 1.8 : 2.6))
    property bool busy: false

    function refresh() {
        app.exec.run("gladsheim-dock status", (code, out) => {
            const f = out.trim().split(/\s+/);
            if (f.length < 3) return;
            dock.layout = f[0] === "bottom" ? "bottom" : "top";
            dock.size = /^\d+$/.test(f[1]) ? parseInt(f[1]) : 0;
            dock.behaviour = f[2];
            slider.value = dock.size > 0 ? dock.size : dock.defaultSize;
        });
    }
    Component.onCompleted: refresh()
    Connections {
        target: dock.card
        function onRefresh() { dock.refresh(); }
    }

    function run(args) {
        dock.busy = true;
        app.exec.run("gladsheim-dock " + args, () => dock.busy = false);
    }
    function setBehaviour(b) {
        dock.behaviour = b;
        run("behaviour " + b);
    }

    PlasmaComponents.Label {
        text: dock.layout === "top" ? "Dock" : "Bottom panel"
        font.weight: Font.DemiBold
        opacity: 0.7
    }

    PlasmaComponents.RadioButton {
        Layout.fillWidth: true
        text: "Always shown"
        checked: dock.behaviour === "always"
        onClicked: dock.setBehaviour("always")
    }
    PlasmaComponents.RadioButton {
        Layout.fillWidth: true
        text: "Hide when a window covers it"
        checked: dock.behaviour === "covered"
        onClicked: dock.setBehaviour("covered")
    }
    PlasmaComponents.RadioButton {
        Layout.fillWidth: true
        text: "Always hidden"
        checked: dock.behaviour === "hidden"
        onClicked: dock.setBehaviour("hidden")
    }
    PlasmaComponents.Label {
        Layout.fillWidth: true
        visible: dock.behaviour !== "always"
        text: "Comes back when the mouse touches the bottom screen edge."
        font: Kirigami.Theme.smallFont
        opacity: 0.6
        wrapMode: Text.Wrap
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.Label { text: "Size" }
        PlasmaComponents.Slider {
            id: slider
            Layout.fillWidth: true
            from: 24
            to: 72
            stepSize: 2
            value: dock.defaultSize
            // Apply when the slider is let go, not on every step
            onPressedChanged: if (!pressed) {
                dock.size = Math.round(value);
                dock.run("size " + dock.size);
            }
        }
        PlasmaComponents.Label {
            text: Math.round(slider.value) + " px"
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5
            horizontalAlignment: Text.AlignRight
        }
        PlasmaComponents.ToolButton {
            icon.name: "edit-undo"
            enabled: dock.size > 0
            onClicked: {
                dock.size = 0;
                slider.value = dock.defaultSize;
                dock.run("size default");
            }
        }
    }

    Item { Layout.fillHeight: true }
}
