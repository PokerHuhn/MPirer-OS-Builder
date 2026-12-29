#!/usr/bin/env bash
# Läuft einmal pro Benutzer bei der ersten Anmeldung.
MARK="$HOME/.config/mpirer.done"
[ -e "$MARK" ] && exit 0
sleep 6
w() { kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"; }

plasma-apply-lookandfeel -a com.github.vinceliuice.WhiteSur
qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat /usr/share/mpirer/layout.js)"

# Fensterknöpfe links wie bei macOS
w kwinrc org.kde.kdecoration2 ButtonsOnLeft XIA
w kwinrc org.kde.kdecoration2 ButtonsOnRight ""
# Animationen: kurz und fließend
w kdeglobals KDE AnimationDurationFactor 0.8
w kwinrc Plugins magiclampEnabled true
w kwinrc Plugins squashEnabled false
w kwinrc Plugins scaleEnabled true
w kwinrc Plugins wobblywindowsEnabled false
w kwinrc Plugins translucencyEnabled false
glas glas mittel

for m in x-ms-dos-executable x-msdownload vnd.microsoft.portable-executable x-msi x-ms-installer; do
  xdg-mime default glas-exe.desktop "application/$m"
done
touch "$MARK"
