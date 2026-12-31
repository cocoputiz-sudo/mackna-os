#!/bin/sh
# Entrega a senha do disco a sessao do usuario, para abrir o cofre de senhas, e apaga a copia.
A=/run/mackna/senha; [ -s "$A" ] || exit 0
u=$(id -u mackna) || { rm -f "$A"; exit 0; }
P=/run/user/$u
# So entrega depois que a conta entrou na tela e a pasta da sessao esta montada e em uso.
pronta(){ loginctl list-sessions --no-legend 2>/dev/null | grep -qE "[[:space:]]mackna[[:space:]].*seat0" && mountpoint -q "$P" && [ -S "$P/bus" ]; }
n=0; while [ $n -lt 180 ] && ! pronta; do sleep 1; n=$((n+1)); done
if [ $n -lt 180 ]; then install -m 600 -o mackna -g mackna "$A" "$P/mackna-senha" && echo "senha entregue ao cofre"; else echo "a conta nao entrou; copia apagada"; fi
rm -f "$A"; sleep 120; rm -f "$P/mackna-senha"
