# MPirer OS – LiveISO

## ISO in der Cloud bauen (kein Linux nötig)
1. Auf github.com ein **öffentliches** Repository anlegen.
2. Inhalt dieses Ordners hochladen, **inklusive `.github/workflows/iso.yml`**
   (versteckter Ordner; notfalls per "Add file > Create new file" mit genau diesem Pfad anlegen).
3. Reiter **Actions** > "MPirer OS ISO bauen" > **Run workflow**.
4. Am Ende unter **Artifacts** "MPirer-OS" herunterladen. Darin liegt die ISO (bei Fehler nur die Logs).

## Lokal bauen (Linux mit Docker, ca. 60 GB frei)
    mkdir -p /var/tmp/mpirer-work
    sudo docker run --rm --privileged -v /dev:/dev -v "$PWD:/src" -v /var/tmp/mpirer-work:/work fedora:44 bash /src/build.sh
Ergebnis: `out/MPirer-OS-1.0.iso`

## Testen
Erst in einer VM, dann per Ventoy oder Fedora Media Writer auf USB-Stick.
Im installierten System: `glas` zum Anpassen.

## Hinweise
- Basis: offizieller Nobara-44-KDE-Kickstart (Nobara-Project/nobara-images).
- Boot-Logo und einige Grafiken stammen noch von Nobara. Vor einer Veröffentlichung eigene einsetzen
  und die Marken-/Lizenzregeln der enthaltenen Projekte beachten.
