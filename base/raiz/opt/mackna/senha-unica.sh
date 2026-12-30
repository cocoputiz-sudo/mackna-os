#!/bin/bash
# Uma senha so ao ligar: a do disco tambem entra na conta. Nao altera nenhuma senha.
# Uso: senha-unica.sh ligar | desligar
set -uo pipefail
[ "$(id -u)" = 0 ] || { echo "Rode com sudo."; exit 1; }
M=/var/lib/mackna/senha-unica; L=/etc/lightdm/lightdm.conf.d/45-mackna-senha-unica.conf; C=/etc/crypttab; mkdir -p /var/lib/mackna
if [ "${1:-}" = desligar ]; then rm -f "$L"; echo desligada > "$M"; echo "Desligada. A conta volta a pedir a senha."; exit 0; fi
if [ "${1:-}" = automatico ]; then
  [ -e "$M" ] && exit 0
  # so mexe quando o kernel em uso e o mais novo, para o anterior continuar intacto
  [ "$(ls -1 /boot/vmlinuz-* | sed 's|.*/vmlinuz-||' | sort -V | tail -1)" = "$(uname -r)" ] || exit 0
  [ "$(ls -1 /boot/vmlinuz-* | wc -l)" -ge 2 ] || exit 0
fi
K=${KERNEL:-$(uname -r)}; I=/boot/initrd.img-$K
grep -qE '^disco[[:space:]]+UUID=[^[:space:]]+[[:space:]]+none[[:space:]]+luks,discard' "$C" || { echo "Disco criptografado nao encontrado."; exit 1; }
[ "$(df -Pk /boot | awk 'NR==2{print int($4/1024)}')" -ge 150 ] || { echo "Pouco espaco em /boot."; exit 1; }
cp -p "$C" "$C.antes"; [ -e "$I" ] && cp -p "$I" "$I.antes"
volta(){ cp -p "$C.antes" "$C"; [ -e "$I.antes" ] && mv -f "$I.antes" "$I"; rm -f "$L"; echo "$1 Nada mudou."; exit 1; }
grep -q 'keyscript=' "$C" || sed -i -E '/^disco[[:space:]]/ s|luks,discard|luks,discard,initramfs,keyscript=/opt/mackna/chave-disco.sh|' "$C"
update-initramfs -c -k "$K" > /var/log/mackna-initramfs.log 2>&1 || volta "Falha ao preparar a inicializacao."
T=$(mktemp); lsinitramfs "$I" > "$T" 2>/dev/null
for f in 'sbin/cryptsetup$' 'chave-disco' 'cryptsetup/askpass$' 'dm-crypt|dm_crypt|cryptroot'; do grep -qE "$f" "$T" || { rm -f "$T"; volta "Inicializacao incompleta ($f)."; }; done; rm -f "$T" "$I.antes"
mkdir -p "$(dirname "$L")"; printf '[Seat:*]\nautologin-user=mackna\nautologin-user-timeout=0\nautologin-session=xfce\n' > "$L"
echo ligada > "$M"; echo "Ligada. Vale a partir da proxima vez que o notebook ligar."
