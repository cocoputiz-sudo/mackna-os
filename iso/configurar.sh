#!/bin/bash
set -e
R=/home/claude/macknaos/deb13b; C="chroot $R"
V=0.4
echo macknaos > $R/etc/hostname; printf '127.0.0.1 localhost macknaos\n::1 localhost\n' > $R/etc/hosts
printf 'NAME="MackNa OS"\nPRETTY_NAME="MackNa OS 0.4"\nID=macknaos\nID_LIKE=debian\nVERSION_ID="0.4"\nVERSION_CODENAME=trixie\n' > $R/etc/os-release
S="main contrib non-free non-free-firmware"; K="signed-by=/usr/share/keyrings/debian-archive-keyring.gpg"
printf "deb [$K] https://deb.debian.org/debian trixie $S\ndeb [$K] https://deb.debian.org/debian trixie-updates $S\ndeb [$K] https://security.debian.org/debian-security trixie-security $S\n" > $R/etc/apt/sources.list
echo 'pt_BR.UTF-8 UTF-8' > $R/etc/locale.gen; $C locale-gen >/dev/null; echo 'LANG=pt_BR.UTF-8' > $R/etc/default/locale
ln -sf /usr/share/zoneinfo/America/Sao_Paulo $R/etc/localtime; echo America/Sao_Paulo > $R/etc/timezone
sed -i 's/^XKBLAYOUT=.*/XKBLAYOUT="br"/;s/^XKBMODEL=.*/XKBMODEL="abnt2"/' $R/etc/default/keyboard
$C id mackna >/dev/null 2>&1 || $C useradd -m -s /bin/bash -c MackNa -G sudo,video,audio,input,netdev,plugdev,bluetooth,kvm mackna
$C usermod -aG kvm mackna
echo 'mackna:mackna' | $C chpasswd
echo 'mackna ALL=(root) NOPASSWD: /opt/mackna/instalar-no-disco.sh' > $R/etc/sudoers.d/mackna-instalar; chmod 440 $R/etc/sudoers.d/mackna-instalar
mkdir -p $R/etc/lightdm/lightdm.conf.d $R/etc/X11/xorg.conf.d $R/usr/share/mackna $R/opt/mackna $R/etc/firefox/policies
printf '[Seat:*]\nautologin-user=mackna\nautologin-user-timeout=0\nuser-session=xfce\n' > $R/etc/lightdm/lightdm.conf.d/50-mackna.conf
printf '[Seat:*]\ngreeter-hide-users=false\nuser-session=xfce\n' > $R/etc/lightdm/lightdm.conf.d/40-mackna-login.conf
printf 'Section "InputClass"\n Identifier "touchpad"\n MatchIsTouchpad "on"\n Option "Tapping" "on"\nEndSection\n' > $R/etc/X11/xorg.conf.d/30-touchpad.conf
printf 'ALGO=zstd\nPERCENT=50\n' > $R/etc/default/zramswap
printf '{"policies":{"SecurityDevices":{"Token A3 (SafeSign)":"/usr/lib/libaetpkss.so.3"}}}\n' > $R/etc/firefox/policies/policies.json
$C pam-auth-update --enable fprintd --package >/dev/null 2>&1 || true
cp /home/claude/painel/instalar-painel-mackna.sh $R/opt/mackna/
icone(){ echo "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"96\" height=\"96\"><rect width=\"96\" height=\"96\" rx=\"20\" fill=\"#$3\"/><text x=\"48\" y=\"67\" font-family=\"DejaVu Sans\" font-weight=\"bold\" font-size=\"$4\" text-anchor=\"middle\" fill=\"#fff\">$2</text></svg>" > $R/usr/share/mackna/$1.svg; }
icone mackna M 2E9E74 54; icone token A3 7A5AC0 44; icone digital D B0823A 54
cat > $R/opt/mackna/testar-token.sh <<'T'
#!/bin/bash
echo "Teste do token A3 (nao pede senha)"; echo
echo "Aparelhos USB:"; lsusb | grep -v 'root hub'; echo
echo "Leitor visto pelo sistema:"; timeout 6 pcsc_scan -r 2>&1 || echo "nenhum leitor encontrado"
echo; echo "Copie este resultado e mande no chat para achar o driver."
read -rp "Enter para fechar"
T
cat > $R/opt/mackna/cadastrar-digital.sh <<'T'
#!/bin/bash
echo "Passe o dedo indicador direito no leitor varias vezes."; echo
fprintd-enroll -f right-index-finger && echo && fprintd-verify
read -rp "Enter para fechar"
T
chmod 755 $R/opt/mackna/*.sh
app(){ printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s\nIcon=/usr/share/mackna/%s.svg\nTerminal=%s\nCategories=Network;\n' "$2" "$3" "$4" "$5" > $R/usr/share/applications/mackna-$1.desktop; chmod 755 $R/usr/share/applications/mackna-$1.desktop; }
app painel "Painel" "bash -c 'bash /opt/mackna/instalar-painel-mackna.sh; read -rp Enter'" mackna true
app token "Token A3" /opt/mackna/testar-token.sh token true
app digital "Digital" /opt/mackna/cadastrar-digital.sh digital true
H=$R/home/mackna; mkdir -p "$H/Área de trabalho" $H/.config/autostart
printf 'XDG_DESKTOP_DIR="$HOME/Área de trabalho"\n' > $H/.config/user-dirs.dirs
app instalar "Instalar" "sudo /opt/mackna/instalar-no-disco.sh" instalar true
icone instalar "↓" 3C6FC4 60
rm -f $R/usr/share/applications/mackna-{claude,chatgpt}.desktop "$H/Área de trabalho/"*.desktop
app backup Backup /opt/mackna/backup.sh backup true
app impressora Impressora /opt/mackna/impressora.sh impressora true
app pjeoffice PJeOffice /opt/pjeoffice-pro/pjeoffice-pro.sh pje false
icone backup B 2B8A9E 54; icone impressora P 5B6B80 54; icone pje PJe 1F5FA8 36
cp /home/claude/macknaos/{backup,impressora}.sh $R/opt/mackna/; chown root:root $R/opt/mackna/*.sh; chmod 755 $R/opt/mackna/*.sh
printf '#!/bin/sh\nif wmctrl -m | grep -q "mode: ON"; then wmctrl -k off; else wmctrl -k on; fi\n' > $R/opt/mackna/mostrar-mesa.sh; chmod 755 $R/opt/mackna/mostrar-mesa.sh
cat > $R/etc/nftables.conf <<'N'
#!/usr/sbin/nft -f
flush ruleset
table inet mackna {
  chain entrada {
    type filter hook input priority filter; policy drop;
    ct state established,related accept
    iif lo accept
    ip protocol icmp accept
    meta l4proto ipv6-icmp accept
    udp sport 67 udp dport 68 accept
    ip6 saddr fe80::/10 udp dport 546 accept
    udp dport 5353 accept
  }
}
N
mkdir -p $R/etc/systemd/user $R/etc/tlp.d
printf '[Unit]\nDescription=Backup do MackNa OS\n[Service]\nType=oneshot\nNice=15\nIOSchedulingClass=idle\nExecStart=/opt/mackna/backup.sh auto\n' > $R/etc/systemd/user/mackna-backup.service
printf '[Unit]\nDescription=Backup diario\n[Timer]\nOnStartupSec=15min\nOnUnitActiveSec=6h\n[Install]\nWantedBy=timers.target\n' > $R/etc/systemd/user/mackna-backup.timer
printf 'START_CHARGE_THRESH_BAT0=75\nSTOP_CHARGE_THRESH_BAT0=80\nSTART_CHARGE_THRESH_BAT1=75\nSTOP_CHARGE_THRESH_BAT1=80\nUSB_AUTOSUSPEND=0\n' > $R/etc/tlp.d/50-mackna.conf
for a in instalar painel token digital backup impressora pjeoffice; do cp -p $R/usr/share/applications/mackna-$a.desktop "$H/Área de trabalho/"; done
cat > $R/opt/mackna/confiar-icones.sh <<'T'
#!/bin/bash
for f in "$HOME/Área de trabalho"/*.desktop; do gio set -t string "$f" metadata::xfce-exe-checksum "$(sha256sum "$f"|cut -d' ' -f1)"; done
sleep 2
for m in $(xrandr | awk '/ connected/{print $1}'); do for w in 0 1 2 3; do
 b=/backdrop/screen0/monitor$m/workspace$w
 xfconf-query -c xfce4-desktop -p $b/last-image >/dev/null 2>&1 || xfconf-query -c xfce4-desktop -p $b/last-image -n -t string -s /usr/share/mackna/fundo.png
 xfconf-query -c xfce4-desktop -p $b/image-style -n -t int -s 5
done; done
xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-device-fixed -n -t bool -s false
xfconf-query -c xfce4-desktop -p /desktop-icons/file-icons/show-device-removable -n -t bool -s false
xfdesktop --reload
(sleep 4; pgrep -f xfce4-clipman >/dev/null || exec setsid xfce4-clipman) >/dev/null 2>&1 &
T
chmod 755 $R/opt/mackna/confiar-icones.sh
cp /home/claude/macknaos/fundo.png $R/usr/share/mackna/fundo.png
printf 'MackNa OS 0.4 \\n \\l\n\n' > $R/etc/issue
printf '[Desktop Entry]\nType=Application\nName=Confiar icones\nExec=/opt/mackna/confiar-icones.sh\n' > $H/.config/autostart/confiar.desktop
bash /home/claude/macknaos/visual.sh $R
bash /home/claude/macknaos/atalhos.sh $R
$C chown -R mackna:mackna /home/mackna
mkdir -p $R/etc/polkit-1/rules.d
cat > $R/etc/polkit-1/rules.d/50-mackna-token.rules <<'T'
polkit.addRule(function(a, s) {
  if (a.id == "org.freedesktop.udisks2.filesystem-mount" && s.isInGroup("plugdev")) return polkit.Result.YES;
  if ((a.id == "org.debian.pcsc-lite.access_pcsc" || a.id == "org.debian.pcsc-lite.access_card") && s.isInGroup("plugdev")) return polkit.Result.YES;
});
T
$C systemctl enable NetworkManager lightdm pcscd.socket bluetooth zramswap tlp nftables >/dev/null 2>&1
$C systemctl set-default graphical.target >/dev/null 2>&1
printf 'kvm\nvhost_vsock\n' > $R/etc/modules-load.d/mackna.conf
cp /home/claude/macknaos/instalar-no-disco.sh $R/opt/mackna/; chown root:root $R/opt/mackna/instalar-no-disco.sh; chmod 755 $R/opt/mackna/instalar-no-disco.sh
: > $R/etc/machine-id; : > $R/etc/fstab
# Pacotes do proprio MackNa OS (os mesmos das atualizacoes): base e kernel
P=/home/claude/macknaos/rep4
rm -rf $R/usr/lib/modules/*-mackna $R/boot/*-mackna
cp $P/linux-image-*.deb $P/mackna-kernel_*.deb $P/mackna-base_*.deb $R/tmp/
cp /etc/resolv.conf $R/etc/resolv.conf; printf '#!/bin/sh\nexit 101\n' > $R/usr/sbin/policy-rc.d; chmod 755 $R/usr/sbin/policy-rc.d
mount -t proc proc $R/proc; mount --bind /dev $R/dev; mount -t devpts devpts $R/dev/pts 2>/dev/null || true
O="-o Dir::Etc::sourcelist=/tmp/f.list -o Dir::Etc::sourceparts=/dev/null -o Dir::Etc::preferencesparts=/dev/null -o APT::Sandbox::User=root"
$C sh -c "export DEBIAN_FRONTEND=noninteractive; apt-get $O update; apt-get $O -y upgrade; apt-get $O -y -o Dpkg::Options::=--force-confnew install --no-install-recommends --reinstall --allow-downgrades /tmp/mackna-base_*.deb /tmp/linux-image-*.deb /tmp/mackna-kernel_*.deb" > /tmp/iso-pacotes.log 2>&1; r=$?
umount $R/dev/pts $R/dev $R/proc; rm -f $R/usr/sbin/policy-rc.d $R/tmp/*.deb $R/boot/initrd.img-*; : > $R/etc/resolv.conf
[ $r = 0 ] || { tail -5 /tmp/iso-pacotes.log; exit 1; }
for a in atualizar monitor diagnostico onedrive; do cp -p $R/usr/share/applications/mackna-$a.desktop "$H/Área de trabalho/"; chmod 755 "$H/Área de trabalho/mackna-$a.desktop"; done
sed -i 's|xfce4-session-logout|/opt/mackna/monitor.sh|' $H/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-keyboard-shortcuts.xml
mkdir -p $H/.config/mackna/migracoes; for m in $R/opt/mackna/migracoes/*.sh; do touch $H/.config/mackna/migracoes/$(basename $m); done
$C chown -R mackna:mackna /home/mackna; : > $R/etc/machine-id
