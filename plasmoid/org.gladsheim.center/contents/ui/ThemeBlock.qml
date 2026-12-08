// Theme rotator: ◀ [ name ] ▶ walks through all installed themes in a
// circle, plus Dark / Light. A short pause after the last click, then
// gladsheim-theme applies it (so clicking through doesn't apply every theme).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: themes
    property var app
    property var card

    spacing: Kirigami.Units.smallSpacing * 2

    property var slugs: []          // in gladsheim-theme list order (default first)
    property var names: ({})        // slug → display name
    property int index: 0
    property string mode: "dark"
    property bool applying: false
    property string error: ""

    readonly property string slug: slugs.length ? slugs[index] : ""

    function shortName(full) {
        // "Gladsheim Blood Moon Dark" → "Blood Moon"; "Gladsheim Dark" → "Gladsheim"
        let n = full.replace(/ (Dark|Light)$/, "");
        const rest = n.replace(/^Gladsheim /, "");
        return rest.length ? rest : n;
    }

    function refresh() {
        app.exec.run("gladsheim-theme list", (code, out) => {
            const order = [];
            const map = {};
            out.split("\n").forEach(line => {
                const m = line.trim().match(/^(\S+)\s+(dark|light)\s+(.+)$/);
                if (!m) return;
                if (!(m[1] in map)) { order.push(m[1]); map[m[1]] = themes.shortName(m[3]); }
            });
            themes.names = map;
            themes.slugs = order;
            app.exec.run("gladsheim-theme status", (code2, out2) => {
                const parts = out2.trim().split(/\s+/);
                const i = order.indexOf(parts[0]);
                if (i >= 0) themes.index = i;
                if (parts[1] === "light" || parts[1] === "dark") themes.mode = parts[1];
            });
        });
    }
    Component.onCompleted: refresh()
    Connections {
        target: themes.card
        function onRefresh() { if (!themes.applying && !applyTimer.running) themes.refresh(); }
    }

    function step(d) {
        if (!slugs.length) return;
        index = (index + d + slugs.length) % slugs.length;
        applyTimer.restart();
    }

    Timer {
        id: applyTimer
        interval: 700
        onTriggered: {
            themes.applying = true;
            themes.error = "";
            app.exec.run("gladsheim-theme set " + app.q(themes.slug) + " " + themes.mode, (code, out, err) => {
                themes.applying = false;
                if (code !== 0) themes.error = (err || out).trim().split("\n").pop();
            });
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.ToolButton {
            icon.name: "go-previous"
            onClicked: themes.step(-1)
        }
        PlasmaComponents.TextField {
            Layout.fillWidth: true
            readOnly: true
            horizontalAlignment: TextInput.AlignHCenter
            text: themes.slug ? themes.names[themes.slug] : "…"
            font.weight: Font.DemiBold
        }
        PlasmaComponents.ToolButton {
            icon.name: "go-next"
            onClicked: themes.step(1)
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.Button {
            Layout.fillWidth: true
            text: "Dark"
            icon.name: "weather-clear-night"
            checked: themes.mode === "dark"
            onClicked: { themes.mode = "dark"; applyTimer.restart(); }
        }
        PlasmaComponents.Button {
            Layout.fillWidth: true
            text: "Light"
            icon.name: "weather-clear"
            checked: themes.mode === "light"
            onClicked: { themes.mode = "light"; applyTimer.restart(); }
        }
        PlasmaComponents.BusyIndicator {
            running: themes.applying || applyTimer.running
            visible: running
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
        }
    }

    PlasmaComponents.Label {
        visible: themes.error !== ""
        text: themes.error
        color: Kirigami.Theme.negativeTextColor
        wrapMode: Text.Wrap
        Layout.fillWidth: true
        font: Kirigami.Theme.smallFont
    }
}
