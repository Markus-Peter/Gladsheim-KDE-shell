// Gladsheim layout "top": a slim bar at the top (launcher, workspaces, clock
// in the middle, tray) and a floating dock at the bottom that makes room for
// windows. Run by gladsheim-layout through PlasmaShell.evaluateScript;
// @LAUNCHERS@ is replaced with the dock's pinned apps, @DOCK_HEIGHT@ and
// @DOCK_HIDING@ with the saved dock settings (gladsheim-dock).
var launchers = @LAUNCHERS@;
// The Gladsheim Center widget (clock + drop-down card) if it is installed,
// otherwise Plasma's own clock
var clock = typeof knownWidgetTypes !== "undefined" && knownWidgetTypes.indexOf("org.gladsheim.center") >= 0
    ? "org.gladsheim.center" : "org.kde.plasma.digitalclock";

panels().forEach(function (p) { p.remove(); });

var bar = new Panel;
bar.location = "top";
bar.height = Math.round(gridUnit * 1.8);
bar.floating = true;
bar.addWidget("org.kde.plasma.kickoff");
var pager = bar.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("displayedText", "Number");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget(clock);
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.systemtray");

var dock = new Panel;
dock.location = "bottom";
dock.height = @DOCK_HEIGHT@;            // gladsheim-dock size (default: as high as the bar)
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "@DOCK_HIDING@";          // gladsheim-dock behaviour (default: dodgewindows)
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", launchers);
