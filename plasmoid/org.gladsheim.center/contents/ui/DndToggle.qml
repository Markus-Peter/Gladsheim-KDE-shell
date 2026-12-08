// Do not disturb – the same switch as in Plasma's notification tray, through
// Plasma's notification settings (on "for a year", like the tray's own
// button, until switched off).
import QtQuick
import org.kde.notificationmanager as NotificationManager

RoundToggle {
    id: dnd

    NotificationManager.Settings {
        id: settings
        live: true
    }

    property date tick: new Date()
    Timer { interval: 5000; running: true; repeat: true; onTriggered: dnd.tick = new Date() }

    readonly property bool inhibited: {
        const until = settings.notificationsInhibitedUntil;
        return !!until && !isNaN(until.getTime()) && until > dnd.tick;
    }

    glyph: inhibited ? "bell-off" : "bell"
    label: "Do not disturb"
    status: inhibited ? "on – notifications hidden" : "off"
    checked: inhibited

    onClicked: {
        if (inhibited) {
            settings.notificationsInhibitedUntil = undefined;
            settings.revokeApplicationInhibitions();
        } else {
            const d = new Date();
            d.setFullYear(d.getFullYear() + 1);
            settings.notificationsInhibitedUntil = d;
        }
        settings.save();
        dnd.tick = new Date();
    }
}
