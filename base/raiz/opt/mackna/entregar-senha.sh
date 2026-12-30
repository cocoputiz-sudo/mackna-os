#!/bin/sh
# Entrega a senha do disco a sessao do usuario, para abrir o cofre de senhas, e apaga a copia.
A=/run/mackna/senha; [ -s "$A" ] || exit 0
u=$(id -u mackna) || { rm -f "$A"; exit 0; }
n=0; while [ $n -lt 180 ] && ! loginctl list-sessions --no-legend 2>/dev/null | grep -qE "[[:space:]]mackna[[:space:]].*seat0"; do sleep 1; n=$((n+1)); done
if [ $n -lt 180 ] && [ -d "/run/user/$u" ]; then install -m 600 -o mackna -g mackna "$A" "/run/user/$u/mackna-senha"; fi
rm -f "$A"; sleep 120; rm -f "/run/user/$u/mackna-senha"
