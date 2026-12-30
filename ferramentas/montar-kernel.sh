#!/bin/bash
# Compila o kernel, confere as opcoes obrigatorias e monta os pacotes. Uso: montar-kernel.sh VERSAO PASTA_DO_FONTE SAIDA
set -euo pipefail
export LOCALVERSION=
V=$1; F=$(realpath "$2"); S=$(realpath "$3"); A=$(cd "$(dirname "$0")/.." && pwd); REV=${REV:-1}
cp "$A/kernel/config" "$F/.config"; cd "$F"; scripts/config --set-str LOCALVERSION "-r$REV-mackna" -d LOCALVERSION_AUTO -d DEBUG_INFO_BTF -e DEBUG_INFO_NONE
make -s olddefconfig; make -s syncconfig
for k in CPU_FREQ_DEFAULT_GOV_SCHEDUTIL DM_CRYPT CRYPTO_XTS CRYPTO_AES_NI_INTEL BLK_DEV_NVME SATA_AHCI EXT4_FS SQUASHFS OVERLAY_FS IWLWIFI KVM NF_TABLES THINKPAD_ACPI SND_HDA_INTEL RMI4_SMB RMI4_F03 RMI4_F11 RMI4_F12 RMI4_F30 MOUSE_ELAN_I2C HID_MULTITOUCH MISC_RTSX_PCI E1000E BT_HCIBTUSB USB_VIDEO_CLASS ZRAM; do grep -qE "^CONFIG_$k=[ym]" .config || { echo "Opcao obrigatoria ausente: $k"; exit 1; }; done
R=$(make -s kernelrelease); [ "$R" = "$V-r$REV-mackna" ] || { echo "Nome inesperado do kernel: $R"; exit 1; }; rm -f ../linux-*.deb ../linux-upstream*
make -j"$(nproc)" KDEB_PKGVERSION="$V-$REV" KDEB_COMPRESS=xz INSTALL_MOD_STRIP=1 DPKG_FLAGS=-d bindeb-pkg
cp ../"linux-image-${R}_${V}-${REV}_amd64.deb" "$S/"
T=$(mktemp -d); mkdir "$T/DEBIAN"
cat > "$T/DEBIAN/control" <<C
Package: mackna-kernel
Version: $V-$REV
Architecture: amd64
Maintainer: MackNa OS <mackna-os@users.noreply.github.com>
Section: kernel
Priority: optional
Depends: linux-image-$R (= $V-$REV)
Description: Kernel atual do MackNa OS
C
chmod 755 "$T" "$T/DEBIAN"; dpkg-deb --root-owner-group -Zxz --build "$T" "$S/mackna-kernel_${V}-${REV}_amd64.deb"; rm -rf "${T:?}"; echo "$R"
