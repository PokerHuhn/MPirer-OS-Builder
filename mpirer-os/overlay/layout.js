// Menüleiste oben, schwebendes Dock unten
panels().forEach(function (p) { p.remove(); });

var top = new Panel;
top.location = "top";
top.height = 30;
top.floating = false;
["org.kde.plasma.kickoff", "org.kde.plasma.appmenu", "org.kde.plasma.panelspacer",
 "org.kde.plasma.systemtray", "org.kde.plasma.digitalclock"].forEach(function (w) { top.addWidget(w); });

var dock = new Panel;
dock.location = "bottom";
dock.height = 60;
dock.floating = true;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.hiding = "dodgewindows";
var t = dock.addWidget("org.kde.plasma.icontasks");
t.currentConfigGroup = ["General"];
t.writeConfig("launchers", ["applications:org.kde.dolphin.desktop",
  "preferred://browser", "applications:org.kde.konsole.desktop", "applications:systemsettings.desktop"]);
