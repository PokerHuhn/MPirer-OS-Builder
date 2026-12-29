#!/usr/bin/env bash
# Setzt den Namen. ID bleibt unverändert, damit Updates weiter funktionieren.
sed -i 's/^NAME=.*/NAME="MPirer OS"/; s/^PRETTY_NAME=.*/PRETTY_NAME="MPirer OS 1.0"/' /usr/lib/os-release
for f in /etc/calamares/branding/*/branding.desc /usr/share/calamares/branding/*/branding.desc; do
  [ -f "$f" ] && sed -i -E '/(productName|ProductName|VersionedName|versionedName|bootloaderEntryName)/s/Nobara( Linux)?/MPirer OS/g' "$f"
done
exit 0
