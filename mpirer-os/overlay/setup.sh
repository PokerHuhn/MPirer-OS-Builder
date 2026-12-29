#!/usr/bin/env bash
# Verwandelt Nobara KDE in "MPirer OS". Aufruf: sudo ./setup.sh
set -euo pipefail
[ "$EUID" -eq 0 ] || { echo "Bitte mit sudo starten."; exit 1; }
command -v plasmashell >/dev/null || { echo "Kein KDE Plasma gefunden (Nobara KDE wählen)."; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
SHARE=/usr/share/mpirer
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

echo "== Pakete =="
dnf -y install git cmake extra-cmake-modules gcc-c++ kvantum wine winetricks kdialog qt6-qttools flatpak

echo "== macOS-artiges Design (WhiteSur) =="
for r in WhiteSur-kde WhiteSur-icon-theme WhiteSur-cursors; do
  git clone --depth 1 "https://github.com/vinceliuice/$r.git" "$TMP/$r"
done
(cd "$TMP/WhiteSur-kde" && ./install.sh)
(cd "$TMP/WhiteSur-icon-theme" && ./install.sh -d /usr/share/icons)
(cd "$TMP/WhiteSur-cursors" && ./install.sh)

echo "== Dateien =="
install -d "$SHARE"
install -m755 "$HERE/first-login.sh" "$HERE/build-glass.sh" "$SHARE/"
install -m644 "$HERE/layout.js" "$SHARE/"
install -m755 "$HERE/glas" /usr/local/bin/glas
install -m755 "$HERE/glas-exe" /usr/local/bin/glas-exe

cat > /usr/share/applications/glas-exe.desktop <<'D'
[Desktop Entry]
Type=Application
Name=Windows-Programm ausführen
Exec=/usr/local/bin/glas-exe %f
Icon=wine
NoDisplay=true
MimeType=application/x-ms-dos-executable;application/x-msdownload;application/vnd.microsoft.portable-executable;application/x-msi;application/x-ms-installer;
D
{ echo "[Default Applications]"
  for m in x-ms-dos-executable x-msdownload vnd.microsoft.portable-executable x-msi x-ms-installer; do
    echo "application/$m=glas-exe.desktop"
  done; } > /etc/xdg/kde-mimeapps.list
update-desktop-database /usr/share/applications || true

cat > /etc/xdg/autostart/glas-first-login.desktop <<'D'
[Desktop Entry]
Type=Application
Name=MPirer OS einrichten
Exec=/usr/share/mpirer/first-login.sh
OnlyShowIn=KDE;
D

echo "== Liquid Glass =="
"$SHARE/build-glass.sh" || echo "WARNUNG: Glass-Effekt nicht gebaut. Normaler Blur wird genutzt. Später: sudo glas reparieren"
echo "Fertig. Jetzt abmelden und neu anmelden."

# Name setzen, auch nach Updates bei jedem Start
install -m755 "$HERE/brand.sh" /usr/local/sbin/mpirer-brand
cat > /etc/systemd/system/mpirer-brand.service <<'D'
[Unit]
Description=MPirer OS Branding
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/mpirer-brand
[Install]
WantedBy=multi-user.target
D
systemctl enable mpirer-brand.service
/usr/local/sbin/mpirer-brand
