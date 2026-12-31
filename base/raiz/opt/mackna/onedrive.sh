#!/bin/bash
# Icone OneDrive: na primeira vez liga a conta; depois so abre a pasta.
P="$HOME/OneDrive"; C="$HOME/.config/rclone/rclone.conf"; S=mackna-onedrive.service
aviso(){ zenity --info --width=420 --title=OneDrive --text="$1" 2>/dev/null; }
montada(){ mountpoint -q "$P"; }
conta(){ [ -s "$C" ] && grep -q '^\[onedrive\]' "$C"; }
esperar(){ local n=0; while ! montada && [ $n -lt "$1" ]; do sleep 1; n=$((n+1)); done; montada; }
abrir(){ exec xdg-open "$P"; }

if [ "${1:-}" = desligar ]; then
  systemctl --user disable --now $S 2>/dev/null; rclone config delete onedrive
  echo "OneDrive desligado deste notebook. Os arquivos continuam na Microsoft."; exit 0
fi

if [ "${1:-}" != ligar ]; then
  montada && abrir
  if conta; then
    systemctl --user reset-failed $S 2>/dev/null; systemctl --user restart --no-block $S
    esperar 25 && abrir
    e=$(timeout 30 rclone lsd onedrive: --retries 1 --low-level-retries 1 2>&1 >/dev/null) || true
    if ! grep -qiE 'invalid_grant|token.*(expired|refresh)|InvalidAuthenticationToken|empty token' <<<"$e"; then
      aviso "Nao consegui falar com o OneDrive agora. Veja a internet e abra de novo.\n\nO que voce salvou na pasta esta guardado e sera enviado quando a conexao voltar."; exit 1
    fi
  fi
  exec xfce4-terminal --title=OneDrive -x "$0" ligar
fi

fim(){ echo; read -rp "Enter para fechar" _; exit "${1:-0}"; }
echo "LIGAR O ONEDRIVE"; echo
if ! dpkg --compare-versions "$(dpkg-query -W -f='${Version}' rclone 2>/dev/null || echo 0)" ge 1.76; then
  echo "Primeiro instalo o programa que fala com o OneDrive (uns 32 MB)."; echo "Digite a senha do notebook:"
  sudo -v && sudo apt-get update -qq && sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq -o DPkg::Lock::Timeout=180 rclone >/dev/null || { echo "Nao consegui instalar. Veja a internet e tente de novo."; fim 1; }
fi
echo; echo "Vou abrir a pagina da Microsoft no navegador."; echo "Entre com o seu Hotmail e aceite o pedido do rclone. Depois volte aqui."; echo
systemctl --user stop $S 2>/dev/null
umask 077; T=$(mktemp -p "${XDG_RUNTIME_DIR:-/tmp}"); trap 'rm -f "$T"' EXIT
rclone authorize onedrive > "$T" 2> >(grep --line-buffered -oE 'http://127[^ ]+' | sed -u 's/^/Se o navegador nao abrir, use: /' > /dev/tty) || { echo "O login nao foi concluido."; fim 1; }
python3 -I /opt/mackna/onedrive-conta.py "$T" || fim 1
mkdir -p "$P"; systemctl --user daemon-reload; systemctl --user enable $S >/dev/null 2>&1; systemctl --user restart --no-block $S
echo "Abrindo a pasta..."
esperar 60 || { echo "A conta entrou, mas a pasta nao abriu. Mande uma foto disto:"; journalctl --user -u $S -n 8 --no-pager -o cat; fim 1; }
G=$HOME/.config/gtk-3.0/bookmarks; mkdir -p "${G%/*}"; grep -qs "file://$P" "$G" || echo "file://$P OneDrive" >> "$G"
echo; echo "PRONTO. A pasta OneDrive aparece no gerenciador de arquivos e abre sozinha ao ligar."
(setsid xdg-open "$P" >/dev/null 2>&1 &); fim 0
