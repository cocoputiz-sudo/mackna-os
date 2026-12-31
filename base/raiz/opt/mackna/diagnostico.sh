#!/bin/bash
# Mede o notebook e copia um resumo. Nao inclui senhas, arquivos, nomes de rede nem enderecos.
S=$(mktemp); export LC_ALL=C; t(){ echo; echo "## $1"; }
echo "DIAGNOSTICO DO MACKNA OS (leva uns 30 segundos)"; echo "Digite a sua senha:"; sudo -v || { read -rp "Enter para fechar" _; exit 1; }
gov(){ echo "$(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_driver 2>/dev/null) $(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_governor 2>/dev/null)"; }
mhz(){ cat /sys/devices/system/cpu/cpufreq/policy*/scaling_cur_freq 2>/dev/null | awk '{if($1>m)m=$1}END{printf "%d MHz",m/1000}'; }
graus(){ for f in /sys/class/hwmon/hwmon*; do case "$(cat $f/name 2>/dev/null)" in coretemp|thinkpad) cat $f/temp1_input 2>/dev/null;; esac; done | sort -n | tail -1 | awk '{printf "%d C",$1/1000}'; }
{
echo "MackNa OS $(dpkg-query -W -f '${Version}' mackna-base 2>/dev/null) | kernel $(uname -r) $(dpkg-query -W -f '${Version}' mackna-kernel 2>/dev/null)"
t Maquina; cat /sys/class/dmi/id/product_version 2>/dev/null; grep -m1 'model name' /proc/cpuinfo | cut -d: -f2; free -m | sed -n 2,3p; lspci | grep -E 'VGA|3D|Network|Ethernet' | cut -d' ' -f2-
t Processador; echo "controle: $(gov)"; echo "parado: $(mhz), $(graus)"
for i in $(seq "$(nproc)"); do timeout 8 sh -c 'while :; do :; done' & done; sleep 6; echo "com esforco: $(mhz), $(graus)"; wait; echo "limite: $(awk '{printf "%d MHz",$1/1000}' /sys/devices/system/cpu/cpufreq/policy0/cpuinfo_max_freq 2>/dev/null)"
t Energia; for b in /sys/class/power_supply/BAT*; do [ -e $b ] || continue; f=$(cat $b/energy_full 2>/dev/null || cat $b/charge_full); d=$(cat $b/energy_full_design 2>/dev/null || cat $b/charge_full_design); echo "$(basename $b): $(cat $b/capacity)% $(cat $b/status), saude $((f*100/d))%"; done
t Disco; lsblk -dno NAME,ROTA,SIZE,MODEL | grep -vE '^(zram|loop)' ; r=$(findmnt -nro SOURCE /); sudo sh -c "echo 3 > /proc/sys/vm/drop_caches"; echo "leitura: $(sudo dd if=$r of=/dev/null bs=1M count=512 iflag=direct 2>&1 | tail -1 | awk -F, '{print $NF}')"; df -h / | tail -1 | awk '{print "uso: "$5" de "$2}'
t "Saude do disco"; for d in $(lsblk -dno NAME,TYPE | awk '$2=="disk"&&$1!~/^(zram|loop)/{print $1}'); do echo "$d:"; sudo smartctl -H -A "/dev/$d" 2>/dev/null | grep -iE 'overall-health|SMART Health|Realloc|Pending|Uncorrect|Wear|Life|Percent|Power_On_Hours|Power On Hours|Written|Spare' | sed -E 's/ +/ /g;s/^ //' || echo "  sem leitura"; done
t Video; [ -n "${DISPLAY:-}" ] && glxinfo -B 2>/dev/null | grep -E 'OpenGL renderer|Accelerated|direct rendering'
t Inicializacao; systemd-analyze 2>/dev/null | head -1; systemd-analyze blame 2>/dev/null | head -6
t "Servicos com falha"; systemctl --failed --no-legend --plain | awk '{print $1}'; systemctl --user --failed --no-legend --plain | awk '{print $1}'
t "Maior uso de memoria"; ps -eo rss,comm --sort=-rss --no-headers | head -8 | awk '{printf "%d MB %s\n",$1/1024,$2}'
t "Avisos do kernel"; sudo dmesg --level=emerg,alert,crit,err 2>/dev/null | sed -E 's/^\[[^]]*\] *//; s/([0-9a-f]{2}:){5}[0-9a-f]{2}/(mac)/Ig' | grep -viE 'ssid' | sort | uniq -c | sort -rn | head -15 | cut -c1-150
} > "$S" 2>&1
clear; cat "$S"; cp "$S" "$HOME/Diagnostico.txt"; [ -n "${DISPLAY:-}" ] && xclip -selection clipboard < "$S" >/dev/null 2>&1
echo; echo "COPIADO. Abra a conversa com o Claude e aperte Ctrl+V."; echo "Tambem ficou salvo em Diagnostico.txt, na sua pasta."; read -rp "Enter para fechar" _
