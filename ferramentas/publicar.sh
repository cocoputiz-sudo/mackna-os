#!/bin/bash
# Junta pacotes novos ao repositorio, na publicacao "apt". Uso: publicar.sh PASTA_COM_DEBS
set -euo pipefail
N=$(realpath "$1"); A=$(cd "$(dirname "$0")/.." && pwd); T=$(mktemp -d); GNUPGHOME=$(mktemp -d); export GNUPGHOME
FP=$(gpg --show-keys --with-colons "$A/chaves/mackna-os.asc" | awk -F: '/^fpr/{print $10;exit}')
"$A/ferramentas/importar-chave.py"; gpg --list-secret-keys "$FP" >/dev/null
# O GitHub as vezes responde erro 500: insiste antes de desistir.
insistir(){ local n; for n in 1 2 3 4 5; do "$@" && return 0; echo "Tentativa $n falhou: $1 $2 $3" >&2; sleep $((n*8)); done; return 1; }
gh release view apt >/dev/null 2>&1 || gh release create apt --title "Repositorio de atualizacoes" --notes "Usado pelo icone Atualizar do MackNa OS." --latest=false
Q=$(gh release view apt --json assets -q '[.assets[].name|select(endswith(".deb"))]|length')
[ "$Q" = 0 ] || insistir gh release download apt --clobber -p '*.deb' -D "$T"
cp "$N"/*.deb "$T/"
velhos(){ ls -1 "$T" | grep -E "^$1" | sort -V | head -n -"$2" || true; }
R=$(velhos linux-image- 3; velhos mackna-kernel_ 3; velhos mackna-base_ 5; velhos rclone_ 2); for f in $R; do rm -f "${T:?}/${f:?}"; done
"$A/ferramentas/montar-indice.sh" "$T" "$FP"
sed "s|@CHAVE@|$(base64 -w0 "$A/chaves/mackna-os.asc")|" "$A/ferramentas/ligar.sh.modelo" > "$T/ligar.sh"
insistir gh release upload apt --clobber "$N"/*.deb "$T/ligar.sh"
insistir gh release upload apt --clobber "$T/Packages" "$T/Packages.xz" "$T/Release" "$T/Release.gpg"; insistir gh release upload apt --clobber "$T/InRelease"
for f in $R; do gh release delete-asset apt "$f" -y || true; done
