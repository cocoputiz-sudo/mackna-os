#!/bin/bash
# Atalhos de teclado no estilo Windows
R=$1; P=$R/home/mackna/.config/xfce4/xfconf/xfce-perchannel-xml
e(){ sed 's/&/\&amp;/g;s/</\&lt;/g;s/>/\&gt;/g' <<<"$1"; }
b(){ while IFS='|' read -r k v; do [ -n "$k" ] && printf '<property name="%s" type="string" value="%s"/>\n' "$(e "$k")" "$(e "$v")"; done; }
{ echo '<?xml version="1.0" encoding="UTF-8"?>'; echo '<channel name="xfce4-keyboard-shortcuts" version="1.0">'
echo '<property name="commands" type="empty"><property name="custom" type="empty"><property name="override" type="bool" value="true"/>'
b <<'K'
Super_L|xfce4-popup-whiskermenu
<Primary>Escape|xfce4-popup-whiskermenu
<Super>e|thunar
<Super>d|/opt/mackna/mostrar-mesa.sh
<Super>l|xflock4
<Super>i|xfce4-settings-manager
<Super>r|xfce4-appfinder --collapsed
<Super>p|xfce4-display-settings --minimal
<Super>v|xfce4-popup-clipman
<Super>t|xfce4-terminal
<Shift><Super>s|xfce4-screenshooter -r -c
Print|xfce4-screenshooter -f
<Super>1|claude-desktop
<Super>2|chatgpt
<Super>3|firefox-esr
<Super>4|thunar
<Primary><Shift>Escape|xfce4-taskmanager
<Primary><Alt>Delete|xfce4-session-logout
<Primary><Alt>t|xfce4-terminal
K
echo '</property></property><property name="xfwm4" type="empty"><property name="custom" type="empty"><property name="override" type="bool" value="true"/>'
b <<'K'
<Super>Up|maximize_window_key
<Super>Down|hide_window_key
<Super>Left|tile_left_key
<Super>Right|tile_right_key
<Primary><Super>Left|left_workspace_key
<Primary><Super>Right|right_workspace_key
<Alt>Tab|cycle_windows_key
<Alt><Shift>Tab|cycle_reverse_windows_key
<Super>Tab|cycle_windows_key
<Alt>F4|close_window_key
<Alt>space|popup_menu_key
Up|up_key
Down|down_key
Left|left_key
Right|right_key
Escape|cancel_key
K
echo '</property></property><property name="providers" type="array"><value type="string" value="xfwm4"/><value type="string" value="commands"/></property></channel>'
} > $P/xfce4-keyboard-shortcuts.xml
echo '<?xml version="1.0" encoding="UTF-8"?><channel name="xfce4-session" version="1.0"><property name="general" type="empty"><property name="LockCommand" type="string" value="light-locker-command -l"/><property name="SaveOnExit" type="bool" value="false"/></property></channel>' > $P/xfce4-session.xml
