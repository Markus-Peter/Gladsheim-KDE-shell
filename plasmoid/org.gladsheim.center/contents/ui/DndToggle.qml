// Do not disturb – the same switch as in Plasma's notification tray, through
// Plasma's notification settings (it is on "for a year", like the tray's own
// button, until you switch it off).
import QtQuick
import org.kde.notificationmanager as NotificationManager

ToggleButton {
    id: dnd

    NotificationManager.Settings {
        id: settings
        live: true
    }

    property date tick: new Date()
    Timer { interval: 5000; running: true; repeat: true; onTriggered: dnd.tick = new Date() }

    readonly property bool on: {
        const until = settings.notificationsInhibitedUntil;
        return !!until && !isNaN(until.getTime()) && until > dnd.tick;
    }

    iconName: on ? "notifications-disabled" : "notifications"
    text: "Do not disturb"
    subText: on ? "Notifications hidden" : "Off"
    checked: on

    onClicked: {
        if (on) {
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
