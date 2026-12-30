#!/bin/bash
# Ao entrar: aplica mudancas novas uma unica vez e avisa sobre atualizacoes.
F=$HOME/.config/mackna/migracoes; mkdir -p "$F"
for m in /opt/mackna/migracoes/*.sh; do [ -e "$m" ] || continue; n=$(basename "$m"); [ -e "$F/$n" ] || { bash "$m" && touch "$F/$n"; }; done
[ "${1:-}" = --so-mudancas ] && exit 0
sleep 60; q=$(cat /var/lib/mackna/novidades 2>/dev/null || echo 0)
[ "$q" -gt 0 ] 2>/dev/null && notify-send -i /usr/share/mackna/atualizar.svg "MackNa OS" "$q atualizacoes disponiveis. Abra o icone Atualizar."
exit 0
