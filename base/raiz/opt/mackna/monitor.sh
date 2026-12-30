#!/bin/sh
# Monitor do sistema: processador, memoria, temperatura, rede, disco e programas abertos.
if wmctrl -l | grep -q ' Monitor do sistema$'; then exec wmctrl -a 'Monitor do sistema'; fi
exec xfce4-terminal --disable-server --title='Monitor do sistema' --geometry=140x40 --hide-menubar --hide-toolbar --hide-scrollbar -x btop --utf-force
