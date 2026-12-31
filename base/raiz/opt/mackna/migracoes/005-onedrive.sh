D=$(xdg-user-dir DESKTOP 2>/dev/null); [ -d "$D" ] || D="$HOME/Área de trabalho"; [ -d "$D" ] || exit 0
cp /usr/share/applications/mackna-onedrive.desktop "$D/" && chmod 755 "$D/mackna-onedrive.desktop"
gio set -t string "$D/mackna-onedrive.desktop" metadata::xfce-exe-checksum "$(sha256sum "$D/mackna-onedrive.desktop" | cut -d' ' -f1)" || true
