#!/bin/bash
# Liga o kernel numa maquina virtual com disco criptografado. Uso: testar-kernel.sh linux-image.deb
set -euo pipefail
D=$(realpath "$1"); T=$(mktemp -d); cd "$T"
dpkg-deb -x "$D" p; K=$(ls p/boot/vmlinuz-*); R=${K##*/vmlinuz-}
mkdir -p i/{bin,sbin,dev,proc,sys,lib/modules,mnt,tmp,run}; cp "$(command -v busybox)" i/bin/busybox
M=p/lib/modules/$R; [ -d "$M" ] || M=p/usr/lib/modules/$R; rsync -a --exclude build --exclude source "$M" i/lib/modules/; depmod -b i "$R"
C=$(command -v cryptsetup); cp "$C" i/sbin/; ldd "$C" | grep -oE '/[^ ]+' | sort -u | while read -r l; do mkdir -p "i$(dirname "$l")"; cp -L "$l" "i$l"; done
cat > i/init <<'I'
#!/bin/busybox sh
/bin/busybox --install -s /bin; export PATH=/bin:/sbin; mount -t proc p /proc; mount -t sysfs s /sys; mount -t devtmpfs d /dev
f(){ echo "TESTE-FALHOU $1"; poweroff -f; }
for m in rmi_smbus elan_i2c hid_multitouch rtsx_pci iwlwifi i915 snd_hda_intel uvcvideo btusb zram kvm nf_tables; do modprobe $m || f "modulo $m"; done
n=0; while [ ! -b /dev/sda ] && [ $n -lt 30 ]; do sleep 1; n=$((n+1)); done; [ -b /dev/sda ] || f disco
echo -n senha > /tmp/s; cryptsetup luksFormat --batch-mode --pbkdf pbkdf2 --pbkdf-force-iterations 1000 --key-file /tmp/s /dev/sda || f luksFormat
cryptsetup open --key-file /tmp/s /dev/sda disco || f luksOpen
mke2fs /dev/mapper/disco >/dev/null 2>&1; mount -t ext4 /dev/mapper/disco /mnt && echo ok > /mnt/a && sync && grep -q ok /mnt/a || f gravacao
grep -q squashfs /proc/filesystems && grep -q overlay /proc/filesystems || f sistemas-de-arquivo
echo "TESTE-OK $(uname -r)"; poweroff -f
I
chmod 755 i/init; (cd i && find . | cpio -o -H newc --quiet | gzip -1) > i.gz; truncate -s 200M d.img
A="-cpu max"; [ -w /dev/kvm ] && A="-enable-kvm -cpu host"
timeout 900 qemu-system-x86_64 $A -m 2048 -smp 2 -kernel "$K" -initrd i.gz -append "console=ttyS0 panic=-1 quiet" -drive file=d.img,format=raw,if=none,id=d -device ahci,id=a -device ide-hd,drive=d,bus=a.0 -display none -serial stdio -no-reboot -nic none < /dev/null | tee s.log | tail -5
grep -q "TESTE-OK $R" s.log
