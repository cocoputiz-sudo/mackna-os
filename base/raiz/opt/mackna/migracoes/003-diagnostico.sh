D=$(xdg-user-dir DESKTOP 2>/dev/null); [ -d "$D" ] || D="$HOME/Área de trabalho"; [ -d "$D" ] || exit 0
cp /usr/share/applications/mackna-diagnostico.desktop "$D/" && chmod 755 "$D/mackna-diagnostico.desktop"
gio set -t string "$D/mackna-diagnostico.desktop" metadata::xfce-exe-checksum "$(sha256sum "$D/mackna-diagnostico.desktop" | cut -d' ' -f1)" || true
