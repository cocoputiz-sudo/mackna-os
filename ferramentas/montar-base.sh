#!/bin/bash
# Monta o pacote mackna-base. Uso: montar-base.sh VERSAO SAIDA
set -euo pipefail
V=$1; S=$(realpath "$2"); A=$(cd "$(dirname "$0")/.." && pwd); T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
cp -r "$A/base/raiz/." "$T/"; mkdir -p "$T/usr/share/keyrings" "$T/etc/apt/sources.list.d"
gpg --batch --yes --dearmor -o "$T/usr/share/keyrings/mackna-os.gpg" "$A/chaves/mackna-os.asc"
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/mackna-os.gpg] ${MACKNA_REPO:-https://github.com/cocoputiz-sudo/mackna-os/releases/download/apt} ./" > "$T/etc/apt/sources.list.d/mackna-os.list"
echo /etc/apt/sources.list.d/mackna-os.list >> "$T/DEBIAN/conffiles"
chmod -R u+rwX,go+rX,go-w "$T"; chmod 644 "$T/DEBIAN/conffiles"
cat > "$T/DEBIAN/control" <<C
Package: mackna-base
Version: $V
Architecture: all
Maintainer: MackNa OS <mackna-os@users.noreply.github.com>
Section: misc
Priority: optional
Depends: bash, sudo, libnotify-bin, wmctrl, restic, cups-client, openssh-client, grub2-common, systemd-timesyncd, tlp, i965-va-driver, btop, rtkit, gstreamer1.0-libav, libva-x11-2, mesa-utils, xclip, pciutils, cryptsetup-initramfs, gnome-keyring, python3, fuse3, zenity, smartmontools
Description: Visual, ferramentas e atualizador do MackNa OS
C
dpkg-deb --root-owner-group -Zxz --build "$T" "$S/mackna-base_${V}_all.deb"
