# Barra unica embaixo (menu, atalhos, janelas, avisos e relogio) e meia tela ao arrastar para o lado.
q(){ xfconf-query -c "$@"; }
q xfwm4 -p /general/wrap_windows -n -t bool -s false
q xfwm4 -p /general/wrap_workspaces -n -t bool -s false
q xfwm4 -p /general/tile_on_move -n -t bool -s true
ids(){ q xfce4-panel -p "/panels/$1/plugin-ids" 2>/dev/null | grep -E '^[0-9]+$'; }
if q xfce4-panel -p /panels/panel-2/plugin-ids >/dev/null 2>&1; then
  a=$(ids panel-1); b=$(ids panel-2); [ -n "$a" ] || exit 1
  xfce4-panel --quit >/dev/null 2>&1; n=0; while pgrep -u "$(id -u)" -x xfce4-panel >/dev/null && [ $n -lt 20 ]; do sleep 0.5; n=$((n+1)); done
  args=(); for i in $(head -1 <<<"$a") $b $(tail -n +2 <<<"$a"); do args+=(-t int -s "$i"); done
  q xfce4-panel -p /panels/panel-1/plugin-ids -r; q xfce4-panel -p /panels/panel-1/plugin-ids -n -a "${args[@]}"
  q xfce4-panel -p /panels/panel-1/position -n -t string -s 'p=10;x=0;y=0'
  q xfce4-panel -p /panels/panel-1/size -n -t uint -s 44; q xfce4-panel -p /panels/panel-1/icon-size -n -t uint -s 28
  q xfce4-panel -p /panels -r; q xfce4-panel -p /panels -n -a -t int -s 1; q xfce4-panel -p /panels/panel-2 -r -R
  (setsid xfce4-panel >/dev/null 2>&1 &)
fi
exit 0
