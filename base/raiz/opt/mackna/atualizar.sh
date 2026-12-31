#!/bin/bash
# Atualiza o sistema, o kernel e os programas do MackNa OS.
fim(){ echo; read -rp "Enter para fechar" _; exit "${1:-0}"; }
echo "ATUALIZAR O MACKNA OS"; echo
[ "$(awk '{print int($4/1024)}' < <(df -Pk /boot | tail -1))" -ge 150 ] || { echo "Pouco espaco em /boot. Peca ajuda antes de atualizar."; fim 1; }
for b in /sys/class/power_supply/BAT*; do [ -r "$b/capacity" ] && [ "$(cat $b/capacity)" -lt 25 ] && [ "$(cat $b/status)" = Discharging ] && { echo "Bateria abaixo de 25%. Ligue o carregador e tente de novo."; fim 1; }; done
echo "Digite a sua senha:"; sudo -v || fim 1
sudo apt-get update || { echo; echo "Nao consegui buscar as novidades. Veja a internet e tente de novo."; fim 1; }
echo; echo "Novidades:"; L=$(apt list --upgradable 2>/dev/null | grep / | sed 's|/.*||'); [ -n "$L" ] && echo "$L" | sed 's/^/  /' || echo "  nenhuma, tudo em dia"
[ -n "$L" ] || { sudo /opt/mackna/verificar.sh --sem-buscar; fim 0; }
echo; read -rp "Instalar agora? [S/n] " r; [[ "$r" =~ ^[nN] ]] && fim 0
sudo env DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold --with-new-pkgs upgrade || { echo; echo "Algo falhou. Nada foi apagado; mande uma foto desta tela."; fim 1; }
/opt/mackna/ao-entrar.sh --so-mudancas; sudo /opt/mackna/limpar-kernels.sh; sudo /opt/mackna/verificar.sh --sem-buscar
novo=$(ls -1 /boot/vmlinuz-* | sed 's|.*/vmlinuz-||' | sort -V | tail -1)
echo; echo "PRONTO."
[ "$novo" != "$(uname -r)" ] && echo "Ha um kernel novo ($novo). Reinicie quando puder." && echo "Se algo falhar, ao ligar aperte F9 varias vezes, escolha Advanced options e depois o kernel anterior."
fim 0
