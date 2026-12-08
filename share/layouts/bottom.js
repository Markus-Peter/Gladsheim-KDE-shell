// Gladsheim layout "bottom": classic KDE – one panel at the bottom with
// launcher, workspaces, task bar, tray and clock. Run by gladsheim-layout;
// @LAUNCHERS@ is replaced with the task bar's pinned apps.
var launchers = @LAUNCHERS@;

panels().forEach(function (p) { p.remove(); });

var panel = new Panel;
panel.location = "bottom";
panel.height = Math.round(gridUnit * 2.6);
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
panel.addWidget("org.kde.plasma.digitalclock");
panel.addWidget("org.kde.plasma.showdesktop");
