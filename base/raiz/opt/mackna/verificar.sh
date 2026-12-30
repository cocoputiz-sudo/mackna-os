#!/bin/sh
# Conta as atualizacoes disponiveis (roda uma vez por dia, como root).
export LC_ALL=C
[ "${1:-}" = --sem-buscar ] || apt-get -qq update || exit 0
mkdir -p /var/lib/mackna
apt-get -s --with-new-pkgs upgrade 2>/dev/null | grep -c '^Inst' > /var/lib/mackna/novidades; chmod 644 /var/lib/mackna/novidades
exit 0
