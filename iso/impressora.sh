#!/bin/bash
# Usa a impressora do servidor MackNa no Ctrl+P, por um tunel SSH.
set -uo pipefail
S=$HOME/.ssh; mkdir -p $S $HOME/.cups $HOME/.config/systemd/user; chmod 700 $S
fim(){ echo; read -rp "Enter para fechar" _; exit "${1:-0}"; }
H=$(awk '/HostName/{print $2;exit}' $S/mackna.conf 2>/dev/null); PO=$(awk '/Port/{print $2;exit}' $S/mackna.conf 2>/dev/null)
read -rp "Endereco do servidor${H:+ [$H]}: " x; H=${x:-$H}; PO=${PO:-22}
[[ "$H" =~ ^[A-Za-z0-9.:-]+$ && "$PO" =~ ^[0-9]+$ ]] || { echo "Endereco invalido."; fim 1; }
U=$(awk '/User /{print $2;exit}' $S/mackna.conf 2>/dev/null); read -rp "Usuario no servidor${U:+ [$U]}: " x; U=${x:-$U}
[[ "$U" =~ ^[a-z_][a-z0-9_-]*$ ]] || { echo "Usuario invalido."; fim 1; }
[ -f $S/mackna_impressora ] || ssh-keygen -q -t ed25519 -N "" -C mackna-impressora -f $S/mackna_impressora
PUB=$(cat $S/mackna_impressora.pub)
echo "Liberando so a impressora no servidor (pode pedir a senha de $U)"
ssh -p $PO "$U@$H" 'sh -s' <<R || { echo "Nao consegui entrar no servidor."; fim 1; }
umask 077; mkdir -p ~/.ssh; touch ~/.ssh/authorized_keys
[ -z "\$(tail -c1 ~/.ssh/authorized_keys)" ] || echo >> ~/.ssh/authorized_keys
grep -qF '$PUB' ~/.ssh/authorized_keys || echo 'restrict,port-forwarding,permitopen="localhost:631",command="/bin/false" $PUB' >> ~/.ssh/authorized_keys
R
cat > $HOME/.config/systemd/user/mackna-impressora.service <<T
[Unit]
Description=Tunel da impressora do MackNa
StartLimitIntervalSec=0
[Service]
ExecStart=/usr/bin/ssh -N -i %h/.ssh/mackna_impressora -o IdentitiesOnly=yes -o BatchMode=yes -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -o ConnectTimeout=10 -p $PO -L 127.0.0.1:6310:localhost:631 $U@$H
Restart=always
RestartSec=30
[Install]
WantedBy=default.target
T
echo "ServerName localhost:6310" > $HOME/.cups/client.conf
systemctl --user daemon-reload; systemctl --user enable mackna-impressora >/dev/null 2>&1; systemctl --user restart mackna-impressora; sleep 4
echo; echo "Impressoras encontradas:"
if lpstat -a; then echo; echo "Pronto: elas aparecem no Ctrl+P de qualquer programa."; else echo "Nenhuma. Veja se o servidor esta ligado e se a impressora esta cadastrada nele."; fi
fim
