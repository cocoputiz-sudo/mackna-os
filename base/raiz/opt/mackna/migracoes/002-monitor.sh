C=xfce4-keyboard-shortcuts; K='/commands/custom/<Primary><Alt>Delete'
v=$(xfconf-query -c $C -p "$K" 2>/dev/null)
if [ -z "$v" ] || [ "$v" = xfce4-session-logout ]; then xfconf-query -c $C -p "$K" -n -t string -s /opt/mackna/monitor.sh || exit 1; fi
D=$(xdg-user-dir DESKTOP 2>/dev/null); [ -d "$D" ] || D="$HOME/Área de trabalho"; [ -d "$D" ] || exit 0
cp /usr/share/applications/mackna-monitor.desktop "$D/" && chmod 755 "$D/mackna-monitor.desktop"
gio set -t string "$D/mackna-monitor.desktop" metadata::xfce-exe-checksum "$(sha256sum "$D/mackna-monitor.desktop" | cut -d' ' -f1)" || true
