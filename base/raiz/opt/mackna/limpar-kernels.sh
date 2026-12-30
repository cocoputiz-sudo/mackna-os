#!/bin/bash
# Guarda os dois kernels mais novos e o que esta em uso; remove os demais.
set -u; [ "$(id -u)" = 0 ] || exit 1
mapfile -t V < <(ls -1 /boot/vmlinuz-*-mackna* 2>/dev/null | sed 's|.*/vmlinuz-||' | sort -V)
[ ${#V[@]} -gt 2 ] || exit 0
for v in "${V[@]:0:${#V[@]}-2}"; do
  [ "$v" = "$(uname -r)" ] && continue
  if dpkg -s "linux-image-$v" >/dev/null 2>&1; then apt-get -y purge "linux-image-$v" >/dev/null
  else rm -f /boot/{vmlinuz,initrd.img,config,System.map}-"${v:?}"; rm -rf "/usr/lib/modules/${v:?}"; update-grub >/dev/null 2>&1; fi
  echo "Kernel antigo removido: $v"
done
