// Gladsheim Center – the clock in the middle of the top bar. Hovering it (or
// clicking) drops down a wide card: calendar, quick toggles, theme, reminder,
// media and system meters – inspired by Caelestia's dashboard.
//
// Buttons call the Gladsheim commands (gladsheim-theme, -layout, -buttons,
// -caffeine, -remind), so everything also works from a terminal.
// Each block of the card is its own file, loaded with a Loader: a block whose
// Plasma module is missing or changed shows a note instead of breaking the
// whole widget.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // --- Time, shared by bar and card --------------------------------------
    property date now: new Date()
    property date today: new Date()          // changes once a day (calendar)
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            root.now = new Date();
            if (root.now.toDateString() !== root.today.toDateString()) {
                root.today = root.now;
            }
        }
    }

    // --- Commands ------------------------------------------------------------
    Exec { id: execSource }
    readonly property var exec: execSource

    // Shell-quote one argument
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'"; }

    // --- Open on hover, close when the mouse has left bar and card --------------
    property bool barHovered: false
    property bool cardHovered: false
    property bool keepOpen: false            // a text field in the card is being typed in
    property double openedAt: 0

    onBarHoveredChanged: {
        if (barHovered) { closeTimer.stop(); openTimer.restart(); }
        else { openTimer.stop(); closeTimer.restart(); }
    }
    onCardHoveredChanged: cardHovered ? closeTimer.stop() : closeTimer.restart()
    onExpandedChanged: {
        if (expanded) { openedAt = Date.now(); }
        else { keepOpen = false; cardHovered = false; }
    }

    Timer {
        id: openTimer
        interval: 180
        onTriggered: if (root.barHovered) root.expanded = true
    }
    Timer {
        id: closeTimer
        interval: 450
        onTriggered: {
            if (!root.barHovered && !root.cardHovered && !root.keepOpen) root.expanded = false;
        }
    }

    // A click right after the hover opened the card must not close it again
    function clicked() {
        if (expanded && Date.now() - openedAt < 800) return;
        expanded = !expanded;
    }

    // No tooltip: hovering opens the card instead
    toolTipMainText: ""
    toolTipSubText: ""

    preferredRepresentation: compactRepresentation
    compactRepresentation: Clock { app: root }
    fullRepresentation: Card { app: root }
}
