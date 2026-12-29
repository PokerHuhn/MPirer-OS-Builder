#!/usr/bin/env bash
# Erzeugt mpirer.ks = offizieller Nobara-KDE-Kickstart + MPirer-Anpassungen
set -euo pipefail
base="$1"; out="$2"; here="$(cd "$(dirname "$0")" && pwd)"
# mehr Platz im Image für Design und Effekt
sed -E '/^part +\/ /s/--size[= ]+[0-9]+/--size=24576/' "$base" > "$out"
{
  echo
  echo '%post --erroronfail --log=/root/mpirer-build.log'
  echo 'set -e'
  echo 'mkdir -p /root/mpirer'
  echo "base64 -d <<'B64' | tar xz -C /root/mpirer"
  tar cz -C "$here/overlay" . | base64
  echo 'B64'
  cat <<'P'
# DNS nur für den Build
cp -a /etc/resolv.conf /root/resolv.bak 2>/dev/null || true
if ! getent hosts github.com >/dev/null; then rm -f /etc/resolv.conf; echo "nameserver 1.1.1.1" > /etc/resolv.conf; fi
/root/mpirer/setup.sh
rm -rf /root/mpirer
if [ -e /root/resolv.bak ] || [ -L /root/resolv.bak ]; then rm -f /etc/resolv.conf; mv /root/resolv.bak /etc/resolv.conf; fi
%end
P
} >> "$out"

# NVIDIA 620 ausschliessen (Versionskonflikt in der Paketquelle)
sed -i -E '/^repo .*nvidia/{s/--excludepkgs="?([^" ]*)"?/--excludepkgs="\1,*-620.*,*-3:620.*"/;t;s/$/ --excludepkgs="*-620.*,*-3:620.*"/}' "$out"
grep '^repo ' "$out" || true
