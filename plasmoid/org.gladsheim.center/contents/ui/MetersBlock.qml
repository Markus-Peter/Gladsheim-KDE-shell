// CPU, memory and temperature – from Plasma's system monitor (ksystemstats),
// the same source as the System Monitor app. A value the machine doesn't
// report (e.g. temperature in a VM) shows "–".
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors

ColumnLayout {
    id: meters
    property var app
    property var card

    spacing: Kirigami.Units.smallSpacing * 2

    Sensors.Sensor { id: cpu;  sensorId: "cpu/all/usage" }
    Sensors.Sensor { id: ram;  sensorId: "memory/physical/usedPercent" }
    Sensors.Sensor { id: temp; sensorId: "cpu/all/averageTemperature" }

    function num(v) { const n = Number(v); return isNaN(n) ? -1 : n; }

    component MeterRow: RowLayout {
        property string label
        property real value: -1          // -1 = not reported
        property real max: 100
        property string unit: "%"
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing * 2

        PlasmaComponents.Label {
            text: parent.label
            Layout.preferredWidth: Kirigami.Units.gridUnit * 3.5
            opacity: 0.8
        }
        PlasmaComponents.ProgressBar {
            Layout.fillWidth: true
            from: 0
            to: parent.max
            value: Math.max(0, parent.value)
        }
        PlasmaComponents.Label {
            text: parent.value < 0 ? "–" : Math.round(parent.value) + parent.unit
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2.5
            horizontalAlignment: Text.AlignRight
        }
    }

    MeterRow { label: "CPU";    value: meters.num(cpu.value) }
    MeterRow { label: "Memory"; value: meters.num(ram.value) }
    MeterRow { label: "Temp";   value: meters.num(temp.value); unit: "°C" }
}
