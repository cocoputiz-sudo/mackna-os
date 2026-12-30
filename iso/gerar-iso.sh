#!/bin/bash
set -e
B=/home/claude/macknaos; I=$B/ini; O=$B/iso
mkdir -p $I/{bin,dev,proc,sys,midia,base,dados,novo} $O/mackna $O/boot/grub
cp /usr/bin/busybox $I/bin/busybox
for a in sh mount umount mkdir sleep cat switch_root findfs echo ls losetup mknod; do ln -sf busybox $I/bin/$a; done
cat > $I/init <<'T'
#!/bin/sh
export PATH=/bin
mount -t proc proc /proc; mount -t sysfs sys /sys; mount -t devtmpfs dev /dev
n=0; achou=
while [ $n -lt 40 ] && [ -z "$achou" ]; do
  for d in /dev/sr[0-9] /dev/sd* /dev/nvme*n* /dev/vd* /dev/mmcblk*; do
    [ -b "$d" ] || continue
    mount -o ro -t iso9660 "$d" /midia 2>/dev/null || mount -o ro -t vfat "$d" /midia 2>/dev/null || continue
    if [ -f /midia/mackna/sistema.sfs ]; then achou=$d; break; fi
    umount /midia
  done
  [ -n "$achou" ] || { n=$((n+1)); sleep 1; }
done
[ -n "$achou" ] || { echo "MackNa OS: nao achei o pendrive do sistema."; exec sh; }
mount -t squashfs -o ro,loop /midia/mackna/sistema.sfs /base || exec sh
p=$(findfs LABEL=MACKNA-DADOS 2>/dev/null)
{ [ -n "$p" ] && mount -t ext4 "$p" /dados; } || mount -t tmpfs -o size=60% tmpfs /dados
mkdir -p /dados/cima /dados/trab
mount -t overlay -o lowerdir=/base,upperdir=/dados/cima,workdir=/dados/trab over /novo || exec sh
mount --move /dev /novo/dev; mount --move /proc /novo/proc; mount --move /sys /novo/sys
exec switch_root /novo /sbin/init
T
chmod 755 $I/init
(cd $I && find . | cpio -o -H newc --quiet | gzip -9) > $O/boot/initrd.gz
cp $(ls -1 $B/deb13b/boot/vmlinuz-*-mackna | sort -V | tail -1) $O/boot/kernel
mksquashfs $B/deb13b $O/mackna/sistema.sfs -noappend -comp zstd -Xcompression-level 15 -no-progress -wildcards -e 'var/cache/apt/*' 'tmp/*' 'proc/*' 'sys/*' 'dev/*' 'run/*' 'home/mackna/.cache/*' >/tmp/sq.log
cat > $O/boot/grub/grub.cfg <<'T'
set timeout=4
set default=0
menuentry "MackNa OS 0.4" { linux /boot/kernel quiet loglevel=3 console=ttyS0,115200 console=tty0
 initrd /boot/initrd.gz }
menuentry "MackNa OS 0.4 (video basico)" { linux /boot/kernel nomodeset
 initrd /boot/initrd.gz }
T
grub-mkrescue -volid MACKNAOS -o $B/macknaos-0.4.iso $O >/tmp/grub.log 2>&1
ls -lh $B/macknaos-0.4.iso $O/mackna/sistema.sfs
