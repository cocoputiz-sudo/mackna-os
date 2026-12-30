#!/bin/sh
# Roda antes do sistema: pede a senha do disco e a guarda na memoria so ate a entrada na conta.
umask 077
[ "${CRYPTTAB_TRIED:-0}" -gt 0 ] 2>/dev/null && echo "Senha errada, tente de novo." >&2
s=$(/lib/cryptsetup/askpass "Senha do MackNa OS: ") || exit 1
mkdir -p /run/mackna && printf '%s' "$s" > /run/mackna/senha
printf '%s' "$s"
