#!/bin/bash
# Instala o MackNa OS no disco inteiro. APAGA o disco escolhido.
set -uo pipefail
erro(){ echo; echo "ERRO: $1"; read -rp "Enter para fechar" _; exit 1; }
[ "$(id -u)" = 0 ] || erro "precisa ser administrador"
clear; echo "INSTALAR O MACKNA OS NO COMPUTADOR"; echo
echo "Isto APAGA TUDO do disco escolhido, inclusive Windows ou Debian que estiver nele."
echo "Copie seus arquivos antes. Para desistir, feche esta janela."; echo
fonte=$(lsblk -rno PKNAME,LABEL | awk '$2=="MACKNAOS"{print $1}' | head -1)
[ -n "$fonte" ] || fonte=$(lsblk -rno NAME,LABEL | awk '$2=="MACKNAOS"{print $1}' | head -1)
[ -n "$fonte" ] || erro "este sistema nao foi ligado pelo pendrive do MackNa OS"
mapfile -t discos < <(lsblk -dnbo NAME,TYPE,SIZE,RO | awk -v f="$fonte" '$2=="disk" && $1!=f && $4==0 && $3>=16000000000 && $1 !~ /^(zram|loop|ram|fd)/ {print $1}')
[ ${#discos[@]} -gt 0 ] || erro "nao achei disco com pelo menos 16 GB"
i=1; for d in "${discos[@]}"; do echo "  $i) $(lsblk -dno SIZE,MODEL /dev/$d | xargs)  (/dev/$d)"; lsblk -rno NAME,SIZE,FSTYPE,LABEL /dev/$d | tail -n +2 | sed 's/^/        /'; i=$((i+1)); done; echo
read -rp "Numero do disco: " n; [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le ${#discos[@]} ] || erro "numero invalido"
nome=${discos[$((n-1))]}; D=/dev/$nome
[ -n "$(lsblk -rno MOUNTPOINT $D | tr -d "[:space:]")" ] && erro "o disco esta em uso; feche o gerenciador de arquivos e tente de novo"
echo; echo "Vai ser apagado por inteiro: $(lsblk -dno SIZE,MODEL $D | xargs) ($D)"
read -rp "Para confirmar, digite APAGAR $nome: " c; [ "$c" = "APAGAR $nome" ] || erro "nao confirmado, nada foi alterado"
read -rp "Seu nome, para a tela de entrada: " quem; quem=$(tr -d ':,=\n' <<<"$quem"); [ -n "$quem" ] || quem=MackNa
echo; echo "A senha abaixo abre o disco criptografado e tambem entra na sua conta."
echo "ANOTE EM LUGAR SEGURO: se esquecer, ninguem recupera os arquivos."
while :; do read -rsp "Crie a senha do computador (minimo 8): " s1; echo; read -rsp "Repita a senha: " s2; echo; [ "$s1" = "$s2" ] && [ ${#s1} -ge 8 ] && break; echo "Senhas diferentes ou curtas."; done
p(){ case $nome in *[0-9]) echo "${D}p$1";; *) echo "$D$1";; esac; }
echo; echo "1/5 Preparando o disco"
wipefs -aq $D && sgdisk -Z $D >/dev/null 2>&1; sgdisk -n1:0:+1M -t1:ef02 -n2:0:+512M -t2:ef00 -n3:0:+1G -t3:8300 -n4:0:0 -t4:8309 $D >/dev/null || erro "falha ao particionar"
partprobe $D; udevadm settle; sleep 2
printf '%s' "$s1" | cryptsetup luksFormat --batch-mode --type luks2 --key-file - $(p 4) || erro "falha ao criptografar"
printf '%s' "$s1" | cryptsetup open --allow-discards --key-file - $(p 4) disco || erro "falha ao abrir o disco"
mkfs.vfat -F32 $(p 2) >/dev/null && mkfs.ext4 -qF $(p 3) && mkfs.ext4 -qF -L MACKNA /dev/mapper/disco || erro "falha ao formatar"
T=/mnt/mackna; mkdir -p $T; mount /dev/mapper/disco $T && mkdir -p $T/boot && mount $(p 3) $T/boot && mkdir -p $T/boot/efi && mount $(p 2) $T/boot/efi || erro "falha ao montar"
echo "2/5 Copiando o sistema (alguns minutos)"
rsync -aHAX --one-file-system --exclude={"/proc/*","/sys/*","/dev/*","/run/*","/tmp/*","/mnt/*","/media/*","/var/cache/apt/archives/*.deb"} / $T/ || erro "falha na copia"
mkdir -p $T/{proc,sys,dev,run,tmp,mnt,media}; chmod 1777 $T/tmp
echo "3/5 Configurando"
U=$(blkid -s UUID -o value /dev/mapper/disco); BU=$(blkid -s UUID -o value $(p 3)); LU=$(blkid -s UUID -o value $(p 4)); E=$(blkid -s UUID -o value $(p 2))
printf '/dev/mapper/disco / ext4 defaults,noatime 0 1\nUUID=%s /boot ext4 defaults 0 2\nUUID=%s /boot/efi vfat umask=0077 0 2\n' "$BU" "$E" > $T/etc/fstab
printf 'disco UUID=%s none luks,discard,initramfs,keyscript=/opt/mackna/chave-disco.sh\n' "$LU" > $T/etc/crypttab
sed -i 's/^GRUB_ENABLE_CRYPTODISK.*//' $T/etc/default/grub 2>/dev/null
chroot $T usermod -c "$quem" mackna
: > $T/etc/machine-id
rm -f $T/etc/lightdm/lightdm.conf.d/50-mackna.conf $T/etc/sudoers.d/mackna-instalar $T/usr/share/applications/mackna-instalar.desktop
rm -f "$T/home/mackna/Área de trabalho/mackna-instalar.desktop"; rm -rf $T/home/mackna/.local/share/keyrings
printf 'mackna:%s\n' "$s1" | chroot $T chpasswd || erro "falha ao gravar a senha"; unset s1 s2
mkdir -p $T/boot/grub $T/var/lib/mackna
for d in proc sys dev; do mount --rbind /$d $T/$d && mount --make-rslave $T/$d; done
K=$(uname -r); printf '[Seat:*]\nautologin-user=mackna\nautologin-user-timeout=0\nautologin-session=xfce\n' > $T/etc/lightdm/lightdm.conf.d/45-mackna-senha-unica.conf; echo ligada > $T/var/lib/mackna/senha-unica
chroot $T update-initramfs -c -k $K >/tmp/initramfs.log 2>&1 || erro "falha no initramfs, veja /tmp/initramfs.log"
lsinitramfs $T/boot/initrd.img-$K > /tmp/initramfs.lista 2>/dev/null; grep -q 'sbin/cryptsetup' /tmp/initramfs.lista || erro "initramfs sem suporte ao disco criptografado"; grep -q chave-disco /tmp/initramfs.lista || erro "initramfs sem o pedido de senha"
chroot $T update-grub >/tmp/grub0.log 2>&1; grep -Eq "vmlinuz-$K root=(UUID=$U|/dev/mapper/disco) " $T/boot/grub/grub.cfg || erro "menu de inicializacao incompleto, veja /tmp/grub0.log"
umount -R $T/dev $T/sys $T/proc
echo "4/5 Instalando a inicializacao"
grub-install --target=i386-pc --boot-directory=$T/boot $D >/tmp/grub1.log 2>&1 || erro "GRUB BIOS falhou, veja /tmp/grub1.log"
grub-install --target=x86_64-efi --efi-directory=$T/boot/efi --boot-directory=$T/boot --removable --no-nvram >/tmp/grub2.log 2>&1 || erro "GRUB UEFI falhou, veja /tmp/grub2.log"
echo "5/5 Finalizando"; sync; umount $T/boot/efi && umount $T/boot && umount $T || erro "falha ao desmontar"; sync; cryptsetup close disco 2>/dev/null || cryptsetup close --deferred disco 2>/dev/null || true
echo; echo "PRONTO. Desligue, tire o pendrive e ligue de novo."; echo "Usuario: mackna. A senha e pedida uma vez, ao ligar. Ela tambem vale no terminal e na tela bloqueada."
read -rp "Enter para fechar" _
