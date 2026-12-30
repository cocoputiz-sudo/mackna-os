#!/bin/bash
# Tema, barra superior e dock
R=$1; X=$R/home/mackna/.config/xfce4; P=$X/xfconf/xfce-perchannel-xml; mkdir -p $P $X/panel
x(){ printf '<?xml version="1.0" encoding="UTF-8"?>\n<channel name="%s" version="1.0">\n%s\n</channel>\n' "$1" "$(cat)" > $P/$1.xml; }
x xsettings <<'E'
<property name="Net" type="empty"><property name="ThemeName" type="string" value="Arc-Dark"/><property name="IconThemeName" type="string" value="Papirus-Dark"/></property>
<property name="Gtk" type="empty"><property name="FontName" type="string" value="Inter 10"/><property name="CursorThemeName" type="string" value="Adwaita"/></property>
<property name="Xft" type="empty"><property name="Antialias" type="int" value="1"/><property name="HintStyle" type="string" value="hintslight"/><property name="RGBA" type="string" value="rgb"/></property>
E
x xfwm4 <<'E'
<property name="general" type="empty"><property name="theme" type="string" value="Arc-Dark"/><property name="title_font" type="string" value="Inter Semi-Bold 10"/><property name="button_layout" type="string" value="O|HMC"/><property name="use_compositing" type="bool" value="true"/><property name="workspace_count" type="int" value="2"/></property>
E
x xfce4-power-manager <<'E'
<property name="xfce4-power-manager" type="empty"><property name="show-panel-label" type="int" value="1"/><property name="show-tray-icon" type="bool" value="false"/><property name="critical-power-level" type="uint" value="10"/><property name="critical-power-action" type="uint" value="3"/></property>
E
x xfce4-panel <<'E'
<property name="configver" type="int" value="2"/>
<property name="panels" type="array"><value type="int" value="1"/><value type="int" value="2"/>
<property name="dark-mode" type="bool" value="true"/>
<property name="panel-1" type="empty"><property name="position" type="string" value="p=6;x=0;y=0"/><property name="length" type="double" value="100"/><property name="position-locked" type="bool" value="true"/><property name="size" type="uint" value="30"/><property name="icon-size" type="uint" value="18"/>
<property name="background-style" type="uint" value="1"/><property name="background-rgba" type="array"><value type="double" value="0.07"/><value type="double" value="0.10"/><value type="double" value="0.18"/><value type="double" value="0.82"/></property>
<property name="plugin-ids" type="array"><value type="int" value="1"/><value type="int" value="2"/><value type="int" value="3"/><value type="int" value="4"/><value type="int" value="5"/><value type="int" value="6"/><value type="int" value="7"/><value type="int" value="8"/><value type="int" value="9"/></property></property>
<property name="panel-2" type="empty"><property name="position" type="string" value="p=10;x=0;y=0"/><property name="length" type="double" value="1"/><property name="position-locked" type="bool" value="true"/><property name="size" type="uint" value="52"/><property name="icon-size" type="uint" value="38"/><property name="autohide-behavior" type="uint" value="1"/>
<property name="background-style" type="uint" value="1"/><property name="background-rgba" type="array"><value type="double" value="0.07"/><value type="double" value="0.10"/><value type="double" value="0.18"/><value type="double" value="0.70"/></property>
<property name="plugin-ids" type="array"><value type="int" value="21"/><value type="int" value="22"/><value type="int" value="23"/><value type="int" value="24"/><value type="int" value="25"/></property></property>
</property>
<property name="plugins" type="empty">
<property name="plugin-1" type="string" value="whiskermenu"><property name="button-icon" type="string" value="view-app-grid-symbolic"/><property name="show-button-title" type="bool" value="false"/><property name="favorites" type="array"><value type="string" value="com.anthropic.Claude.desktop"/><value type="string" value="chatgpt.desktop"/><value type="string" value="firefox-esr.desktop"/><value type="string" value="mackna-pjeoffice.desktop"/><value type="string" value="libreoffice-writer.desktop"/><value type="string" value="libreoffice-calc.desktop"/><value type="string" value="atril.desktop"/><value type="string" value="thunar.desktop"/><value type="string" value="xfce4-settings-manager.desktop"/></property></property>
<property name="clipman" type="empty"><property name="settings" type="empty"><property name="save-on-quit" type="bool" value="false"/><property name="max-texts-in-history" type="uint" value="25"/></property></property>
<property name="plugin-2" type="string" value="tasklist"><property name="grouping" type="uint" value="1"/><property name="flat-buttons" type="bool" value="true"/></property>
<property name="plugin-3" type="string" value="separator"><property name="expand" type="bool" value="true"/><property name="style" type="uint" value="0"/></property>
<property name="plugin-4" type="string" value="systray"><property name="square-icons" type="bool" value="true"/><property name="symbolic-icons" type="bool" value="true"/><property name="icon-size" type="int" value="18"/></property>
<property name="plugin-5" type="string" value="pulseaudio"><property name="enable-keyboard-shortcuts" type="bool" value="true"/></property>
<property name="plugin-6" type="string" value="power-manager-plugin"/>
<property name="plugin-7" type="string" value="notification-plugin"/>
<property name="plugin-8" type="string" value="clock"><property name="mode" type="uint" value="2"/><property name="digital-layout" type="uint" value="3"/><property name="digital-time-format" type="string" value="%a %d %b  %H:%M"/><property name="digital-time-font" type="string" value="Inter Medium 10"/></property>
<property name="plugin-9" type="string" value="actions"><property name="appearance" type="uint" value="0"/><property name="items" type="array"><value type="string" value="+logout-dialog"/></property></property>
<property name="plugin-21" type="string" value="launcher"><property name="items" type="array"><value type="string" value="a.desktop"/></property></property>
<property name="plugin-22" type="string" value="launcher"><property name="items" type="array"><value type="string" value="a.desktop"/></property></property>
<property name="plugin-23" type="string" value="launcher"><property name="items" type="array"><value type="string" value="a.desktop"/></property></property>
<property name="plugin-24" type="string" value="launcher"><property name="items" type="array"><value type="string" value="a.desktop"/></property></property>
<property name="plugin-25" type="string" value="launcher"><property name="items" type="array"><value type="string" value="a.desktop"/></property></property>
</property>
E
n=21; for a in com.anthropic.Claude chatgpt firefox-esr thunar xfce4-terminal; do mkdir -p $X/panel/launcher-$n; cp $R/usr/share/applications/$a.desktop $X/panel/launcher-$n/a.desktop; n=$((n+1)); done
M=""; for m in eDP-1 eDP LVDS-1 LVDS1 eDP1 Virtual-1 HDMI-1 DP-1 VGA-1; do M="$M<property name=\"monitor$m\" type=\"empty\">"; for w in 0 1; do M="$M<property name=\"workspace$w\" type=\"empty\"><property name=\"image-style\" type=\"int\" value=\"5\"/><property name=\"last-image\" type=\"string\" value=\"/usr/share/mackna/fundo.png\"/></property>"; done; M="$M</property>"; done
echo "<property name=\"backdrop\" type=\"empty\"><property name=\"screen0\" type=\"empty\">$M</property></property><property name=\"desktop-icons\" type=\"empty\"><property name=\"icon-size\" type=\"uint\" value=\"44\"/><property name=\"file-icons\" type=\"empty\"><property name=\"show-filesystem\" type=\"bool\" value=\"false\"/><property name=\"show-home\" type=\"bool\" value=\"false\"/><property name=\"show-trash\" type=\"bool\" value=\"false\"/><property name=\"show-removable\" type=\"bool\" value=\"false\"/></property></property>" | x xfce4-desktop
printf '[greeter]\nbackground=/usr/share/mackna/fundo.png\ntheme-name=Arc-Dark\nicon-theme-name=Papirus-Dark\nfont-name=Inter 11\nuser-background=false\n' > $R/etc/lightdm/lightdm-gtk-greeter.conf

echo '<property name="autobrowse" type="empty"><property name="enabled" type="bool" value="true"/></property><property name="automount-drives" type="empty"><property name="enabled" type="bool" value="true"/></property><property name="automount-media" type="empty"><property name="enabled" type="bool" value="true"/></property>' | x thunar-volman
mkdir -p $R/home/mackna/.config/autostart
printf '[Desktop Entry]\nType=Application\nName=Historico do Win+V\nExec=xfce4-clipman\nHidden=true\n' > $R/home/mackna/.config/autostart/xfce4-clipman-plugin-autostart.desktop
