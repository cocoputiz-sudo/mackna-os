#!/usr/bin/env bash
# Painel do servidor MackNa na area de trabalho (Debian + XFCE).
# Rode no NOTEBOOK, com seu usuario comum (sem sudo na frente):
#   bash instalar-painel-mackna.sh                 pergunta o endereco
#   bash instalar-painel-mackna.sh IP       usa esse endereco
# Pode rodar de novo para trocar o endereco.
set -euo pipefail
[ -t 0 ] && trap 'r=$?; [ $r = 0 ] || { echo; echo "Nao terminou (codigo $r). Mande uma foto desta tela."; }' EXIT

HOST="${1:-}"; [ -n "$HOST" ] || { echo "O notebook precisa estar na mesma rede do servidor, ou os dois no Tailscale."; echo "O IP aparece no servidor com o comando: hostname -I"; read -rp "Endereco do servidor (IP da rede ou do Tailscale): " HOST; }
USUARIO="${MACKNA_USER:-}"; [ -n "$USUARIO" ] || read -rp "Usuario no servidor: " USUARIO
PORTA="${MACKNA_PORT:-22}"
SSH="$HOME/.ssh"; BIN="$HOME/.local/bin"; CFG="$HOME/.config/mackna"

[ "$(id -u)" -ne 0 ] || { echo "Rode sem sudo, com seu usuario comum."; exit 1; }
[[ "$HOST" =~ ^[A-Za-z0-9.:-]+$ && "$PORTA" =~ ^[0-9]+$ ]] && [[ "$USUARIO" =~ ^[a-z_][a-z0-9_-]*$ ]] || { echo "Endereco, usuario ou porta invalidos."; exit 1; }

timeout 6 bash -c "</dev/tcp/$HOST/$PORTA" 2>/dev/null || { echo "Nao alcancei $HOST na porta $PORTA. Confira o IP, se o servidor esta ligado e se o notebook esta na mesma rede."; exit 1; }

echo "1/4 Programas"
if ! command -v conky >/dev/null || ! command -v ssh >/dev/null; then
  sudo apt-get update && sudo apt-get install -y conky-std openssh-client
fi

echo "2/4 Chaves de acesso"
mkdir -p "$SSH" "$BIN" "$CFG" "$HOME/.config/autostart"; chmod 700 "$SSH"
[ -f "$SSH/mackna_leitura" ] || ssh-keygen -q -t ed25519 -N "" -C mackna-leitura -f "$SSH/mackna_leitura"
if [ ! -f "$SSH/mackna_acesso" ]; then
  echo "Crie uma senha para a chave de acesso completo:"
  ssh-keygen -q -t ed25519 -C mackna-acesso -f "$SSH/mackna_acesso"
fi

cat > "$SSH/mackna.conf" <<CONF
Host mackna
  HostName $HOST
  Port $PORTA
  User $USUARIO
  IdentityFile ~/.ssh/mackna_acesso
  IdentitiesOnly yes
  AddKeysToAgent yes
  ServerAliveInterval 30

Host mackna-leitura
  HostName $HOST
  Port $PORTA
  User $USUARIO
  IdentityFile ~/.ssh/mackna_leitura
  IdentitiesOnly yes
  BatchMode yes
  ConnectTimeout 4
  ServerAliveInterval 5
  ServerAliveCountMax 2
  ControlMaster auto
  ControlPath ~/.ssh/cm-%C
  ControlPersist 120
CONF
touch "$SSH/config"; chmod 600 "$SSH/config" "$SSH/mackna.conf"
if ! grep -qxF "Include ~/.ssh/mackna.conf" "$SSH/config"; then
  { echo "Include ~/.ssh/mackna.conf"; echo; cat "$SSH/config"; } > "$SSH/config.novo"
  chmod 600 "$SSH/config.novo"; mv "$SSH/config.novo" "$SSH/config"
fi

echo "3/4 Servidor (pode pedir a senha de $USUARIO)"
cat > "$CFG/mackna-status" <<'STATUS'
#!/bin/sh
# So le informacoes; nao fica rodando no servidor.
export LC_ALL=C
awk '/^MemTotal/{t=$2}/^MemAvailable/{a=$2}END{printf "mem %d %.1f %.1f\n",(t-a)*100/t,(t-a)/1048576,t/1048576}' /proc/meminfo
df -P / | awk 'NR==2{sub("%","",$5);printf "disco %d %.0f %.0f\n",$5,$3/1048576,$2/1048576}'
awk -v n="$(nproc)" '{printf "cpu %d %s\n",$1*100/n,$1}' /proc/loadavg
awk '{printf "ligado %dd %dh\n",$1/86400,($1%86400)/3600}' /proc/uptime
m=0; for f in /sys/class/hwmon/hwmon*/temp*_input; do
  [ -r "$f" ] && v=$(cat "$f" 2>/dev/null) && [ "${v:-0}" -gt "$m" ] && m=$v
done; [ "$m" -gt 0 ] && echo "temp $((m/1000))"
if l=$(timeout 3 docker ps -a --format '{{.State}} {{.Names}}' 2>/dev/null); then
  echo "$l" | awk 'NF{t++; if($1=="running")r++; else if($1=="restarting"||$1=="dead")p=p" "$2}END{printf "cont %d %d\n",r,t; if(p)print "falha"p}'
fi
exit 0
STATUS

PUBL=$(cat "$SSH/mackna_leitura.pub"); PUBA=$(cat "$SSH/mackna_acesso.pub")
{ cat <<REMOTO
set -e
umask 077
mkdir -p ~/.ssh ~/.local/bin
touch ~/.ssh/authorized_keys
cat > ~/.local/bin/mackna-status <<'FIMSTATUS'
$(cat "$CFG/mackna-status")
FIMSTATUS
chmod 700 ~/.local/bin/mackna-status
[ -z "\$(tail -c1 ~/.ssh/authorized_keys)" ] || echo >> ~/.ssh/authorized_keys
grep -qF '$PUBL' ~/.ssh/authorized_keys || echo 'restrict,command="~/.local/bin/mackna-status" $PUBL' >> ~/.ssh/authorized_keys
grep -qF '$PUBA' ~/.ssh/authorized_keys || echo '$PUBA' >> ~/.ssh/authorized_keys
REMOTO
} > "$CFG/preparar-servidor.sh"
ssh -p "$PORTA" ${MACKNA_SSH_OPTS:-} "$USUARIO@$HOST" 'sh -s' < "$CFG/preparar-servidor.sh"

echo "4/4 Painel"
cat > "$BIN/mackna-painel" <<'PAINEL'
#!/bin/sh
export LC_ALL=C
d=$(timeout 8 ssh -T mackna-leitura 2>/dev/null </dev/null)
if [ -z "$d" ]; then
  printf '${color FF6B6B}SEM RESPOSTA${color}\n${color 9AA5B1}servidor, rede ou tunel fora\ntentativa: %s${color}\n' "$(date +%H:%M:%S)"
  exit 0
fi
printf '%s\n' "$d" | tr -cd 'A-Za-z0-9 ._%\n-' | awk -v h="$(date +%H:%M:%S)" '
function cor(p){return p>=90?"FF6B6B":(p>=75?"FFC857":"5AD1A0")}
function linha(n,p,x){printf "%s${alignr}${color %s}%d%%${color}  %s\n",n,cor(p),p,x}
$1=="cpu"{linha("Carga",$2,$3)}
$1=="mem"{linha("Memoria",$2,$3" de "$4" GB")}
$1=="disco"{linha("Disco",$2,$3" de "$4" GB")}
$1=="temp"{printf "Temperatura${alignr}%d C\n",$2}
$1=="cont"{printf "Conteineres${alignr}%d de %d\n",$2,$3}
$1=="falha"{$1="";printf "${color FF6B6B}Com falha:%s${color}\n",$0}
$1=="ligado"{printf "Ligado ha${alignr}%s %s\n",$2,$3}
END{printf "${color 9AA5B1}lido as %s${color}\n",h}'
PAINEL
chmod 755 "$BIN/mackna-painel"

cat > "$CFG/conky.conf" <<CONKY
conky.config = {
  alignment = 'top_right', gap_x = 24, gap_y = 48,
  minimum_width = 290, maximum_width = 330,
  own_window = true, own_window_type = 'desktop',
  own_window_argb_visual = true, own_window_argb_value = 190, own_window_colour = '12181F',
  own_window_hints = 'undecorated,below,sticky,skip_taskbar,skip_pager',
  double_buffer = true, use_xft = true, font = 'DejaVu Sans:size=10',
  default_color = 'E8EDF2', border_inner_margin = 14, draw_borders = false,
  update_interval = 5, text_buffer_size = 4096,
}
conky.text = [[
\${font DejaVu Sans:bold:size=12}MackNa\${font}
\${hr 1}
\${execpi 15 $BIN/mackna-painel}]]
CONKY

cat > "$HOME/.config/autostart/mackna-painel.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Painel MackNa
Exec=sh -c "sleep 8; exec conky -c $CFG/conky.conf"
DESK

echo; echo "Teste de leitura:"
ssh -T mackna-leitura </dev/null 2>/dev/null || echo "A leitura falhou. Confira o endereco e a porta."
pkill -u "$(id -u)" -f "conky -c $CFG/conky.conf" 2>/dev/null || true
if [ -n "${DISPLAY:-}" ]; then
  setsid conky -c "$CFG/conky.conf" >/dev/null 2>&1 </dev/null &
fi
echo; echo "Pronto. Para entrar no servidor: ssh mackna"
