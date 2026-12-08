// Gladsheim layout "bottom": classic KDE – one panel at the bottom with
// launcher, workspaces, task bar, tray and clock. Run by gladsheim-layout;
// @LAUNCHERS@ is replaced with the task bar's pinned apps, @DOCK_HEIGHT@ and
// @DOCK_HIDING@ with the saved panel settings (gladsheim-dock).
var launchers = @LAUNCHERS@;
// The Gladsheim Center widget (clock + drop-down card) if it is installed,
// otherwise Plasma's own clock
var clock = typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf("org.gladsheim.center") >= 0
    ? "org.gladsheim.center" : "org.kde.plasma.digitalclock";

panels().forEach(function (p) { p.remove(); });

var panel = new Panel;
panel.location = "bottom";
panel.height = @DOCK_HEIGHT@;           // gladsheim-dock size (default: 2.6 grid units)
panel.hiding = "@DOCK_HIDING@";         // gladsheim-dock behaviour (default: always shown)
panel.floating = true;
panel.addWidget("org.kde.plasma.kickoff");
var pager = panel.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("displayedText", "Number");
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);
panel.addWidget("org.kde.plasma.marginsseparator");
panel.addWidget("org.kde.plasma.systemtray");
panel.addWidget(clock);
panel.addWidget("org.kde.plasma.showdesktop");
