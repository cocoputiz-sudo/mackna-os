D=$(xdg-user-dir DESKTOP 2>/dev/null); [ -d "$D" ] || D="$HOME/Área de trabalho"; [ -d "$D" ] || exit 0
cp /usr/share/applications/mackna-atualizar.desktop "$D/" && chmod 755 "$D/mackna-atualizar.desktop"
gio set -t string "$D/mackna-atualizar.desktop" metadata::xfce-exe-checksum "$(sha256sum "$D/mackna-atualizar.desktop" | cut -d' ' -f1)" || true
