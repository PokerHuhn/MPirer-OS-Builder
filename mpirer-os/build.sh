#!/usr/bin/env bash
# Läuft in einem privilegierten Fedora-44-Container. /src = dieses Projekt, /work = viel Platz
set -euo pipefail
dnf -y install mock git util-linux
for i in $(seq 0 31); do [ -e /dev/loop$i ] || mknod /dev/loop$i b 7 $i; done
useradd -G mock builder
mkdir -p /work/mock && chown -R builder:mock /work && chmod 2775 /work/mock

git clone --depth 1 https://github.com/Nobara-Project/nobara-images.git /work/images
/src/make-ks.sh /work/images/ISO-ready-flattened-kickstarts/44/nv-flat-nobara-live-kde-44.ks /work/mpirer.ks
chmod 644 /work/mpirer.ks

M=(mock -r /work/images/nobara-44-x86_64.cfg --config-opts=basedir=/work/mock
   --isolation=simple --no-bootstrap-image --enable-network
   '--plugin-option=bind_mount:dirs=[("/dev/","/dev/")]')
run() { su builder -c "$(printf '%q ' "${M[@]}" "$@")"; }

run --install lorax-lmc-novirt vim-minimal pykickstart
run --copyin /work/mpirer.ks /builddir/mpirer.ks
rc=0
run --chroot "cd /builddir && livemedia-creator --ks mpirer.ks --no-virt --resultdir ./release \
  --project 'MPirer OS' --make-iso --iso-only --volid MPirer-OS --iso-name MPirer-OS-1.0.iso \
  --releasever 44 --macboot --extra-boot-args 'modules_load=nvidia'" || rc=$?
mkdir -p /src/out
# Logs immer sichern, auch bei Fehlern
run --chroot "mkdir -p /builddir/logs; cp /builddir/*.log /builddir/release/*.log /builddir/logs/ 2>/dev/null; true"
run --copyout /builddir/logs /work/logs || true
cp -r /work/logs /src/out/ 2>/dev/null || true
[ $rc -eq 0 ] || { echo "Build fehlgeschlagen, siehe out/logs"; exit $rc; }
run --copyout /builddir/release/MPirer-OS-1.0.iso /work/MPirer-OS-1.0.iso
mv /work/MPirer-OS-1.0.iso /src/out/
(cd /src/out && sha256sum MPirer-OS-1.0.iso > MPirer-OS-1.0.iso.sha256)
