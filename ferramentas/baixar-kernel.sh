#!/bin/bash
# Baixa o codigo do kernel e confere a assinatura dos mantenedores. Uso: baixar-kernel.sh VERSAO PASTA
set -euo pipefail
A=$(cd "$(dirname "$0")/.." && pwd); V=$1; mkdir -p "$2"; cd "$2"; U=https://cdn.kernel.org/pub/linux/kernel/v${V%%.*}.x
GNUPGHOME=$(mktemp -d); export GNUPGHOME; curl -fsSO "$U/linux-$V.tar.xz"; curl -fsSO "$U/linux-$V.tar.sign"
gpg --batch -q --import "$A/chaves/kernel.asc"
S=$(xz -dc "linux-$V.tar.xz" | gpg --batch --status-fd 1 --verify "linux-$V.tar.sign" - 2>/dev/null || true)
F=$(awk '$2=="VALIDSIG"{print $NF}' <<<"$S")
case "$F" in 647F28654894E3BD457199BE38DBBDC86092693E|ABAF11C65A2970B130ABE3C479BE3E4300411886|E27E5D8A3403A2EF66873BBCDEA66FF797772CDC) echo "Assinatura do kernel $V confere ($F)";; *) echo "ASSINATURA NAO CONFERE: ${F:-nenhuma}"; exit 1;; esac
tar xf "linux-$V.tar.xz"
