#!/bin/bash
# Baixa o rclone oficial (licenca MIT), usado pela pasta OneDrive, e confere. Uso: baixar-rclone.sh PASTA
set -euo pipefail
V=1.76.0; H=9db7ee9b725bce7cdd195b9183449a4c6fb93cad3e6578e70b87c0bc7f6062e9; D="$1/rclone_${V}_amd64.deb"
curl -fsSL --retry 5 -o "$D" "https://github.com/rclone/rclone/releases/download/v$V/rclone-v$V-linux-amd64.deb"
echo "$H  $D" | sha256sum -c -
