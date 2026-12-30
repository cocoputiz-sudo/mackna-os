#!/bin/bash
# Backup criptografado (restic) dos arquivos pessoais em HD externo.
set -uo pipefail
C=$HOME/.config/mackna; CF=$C/backup.conf; SN=$C/backup.senha; mkdir -p $C; chmod 700 $C; umask 077
fim(){ echo; read -rp "Enter para fechar" _; exit "${1:-0}"; }
ponto(){ local d=/dev/disk/by-uuid/$UUID m; [ -e "$d" ] || return 1; m=$(findmnt -nro TARGET -S "$(readlink -f $d)" | head -1 | sed 's/\\x20/ /g'); [ -n "$m" ] || { udisksctl mount -b "$d" >/dev/null 2>&1; m=$(findmnt -nro TARGET -S "$(readlink -f $d)" | head -1 | sed 's/\\x20/ /g'); }; [ -n "$m" ] && echo "$m"; }
fazer(){ local m; m=$(ponto) || { echo "O HD do backup nao esta ligado."; return 2; }
 export RESTIC_REPOSITORY="$m/MackNa-Backup" RESTIC_PASSWORD_FILE=$SN
 [ -f "$RESTIC_REPOSITORY/config" ] || { echo "Nao achei o backup neste HD."; return 1; }
 restic backup --quiet "$HOME" --exclude "$HOME/.cache" --exclude "$HOME/.local/share/Trash" --exclude "$HOME/.config/*/Cache*" --exclude "$HOME/.config/*/Code Cache" --exclude "$HOME/.config/Claude/vm_bundles" || return 1
 restic forget --quiet --prune --keep-daily 7 --keep-weekly 4 --keep-monthly 12 || return 1
 date '+%d/%m/%Y %H:%M' > $C/backup.ultimo; echo "Backup concluido em $(cat $C/backup.ultimo)."; }
[ -f $CF ] && UUID=$(cat $CF)
if [ "${1:-}" = auto ]; then [ -f $CF ] || exit 0; fazer; r=$?; [ $r = 1 ] && notify-send -u critical "Backup falhou" "Abra o icone Backup para ver."; [ $r = 2 ] && exit 0; exit $r; fi
if [ ! -f $CF ]; then
 echo "PRIMEIRO USO"; echo "Ligue o HD externo e abra-o no gerenciador de arquivos. Nada do que ja esta nele sera apagado."; read -rp "Enter quando estiver pronto" _
 mapfile -t L < <(findmnt -nro TARGET,UUID | awk '$1 ~ /^\/media\//' )
 [ ${#L[@]} -gt 0 ] || { echo "Nenhum HD externo encontrado."; fim 1; }
 i=1; for l in "${L[@]}"; do echo "  $i) $(cut -d' ' -f1 <<<"$l" | sed 's/\\x20/ /g')"; i=$((i+1)); done
 read -rp "Numero: " n; [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le ${#L[@]} ] || { echo "Numero invalido."; fim 1; }
 UUID=$(cut -d' ' -f2 <<<"${L[$((n-1))]}"); [ -n "$UUID" ] || { echo "HD sem identificacao."; fim 1; }
 echo; echo "Crie a senha do backup. ANOTE FORA DO NOTEBOOK: sem ela ninguem recupera os arquivos."
 while :; do read -rsp "Senha (minimo 8): " a; echo; read -rsp "Repita: " b; echo; [ "$a" = "$b" ] && [ ${#a} -ge 8 ] && break; echo "Diferente ou curta."; done
 printf '%s' "$a" > $SN; m=$(ponto) || { echo "O HD saiu."; rm -f $SN; fim 1; }
 export RESTIC_REPOSITORY="$m/MackNa-Backup" RESTIC_PASSWORD_FILE=$SN
 if [ -f "$RESTIC_REPOSITORY/config" ]; then restic cat config >/dev/null 2>&1 || { echo "Ja existe um backup neste HD e a senha nao confere."; rm -f $SN; fim 1; }
 else restic init --quiet || { rm -f $SN; fim 1; }; fi
 echo "$UUID" > $CF; systemctl --user enable --now mackna-backup.timer >/dev/null 2>&1
fi
echo; echo "Ultimo backup: $(cat $C/backup.ultimo 2>/dev/null || echo nenhum)"; echo "  1) Fazer agora"; echo "  2) Recuperar arquivos"; read -rp "Opcao [1]: " o
if [ "${o:-1}" = 2 ]; then m=$(ponto) || { echo "Ligue o HD."; fim 1; }
 export RESTIC_REPOSITORY="$m/MackNa-Backup" RESTIC_PASSWORD_FILE=$SN
 mapfile -t V < <(restic snapshots --json | python3 -c 'import json,sys
for s in reversed(json.load(sys.stdin) or []): t=s["time"]; print(s["id"], t[8:10]+"/"+t[5:7]+"/"+t[:4], t[11:16])')
 [ ${#V[@]} -gt 0 ] || { echo "Nenhuma copia encontrada."; fim 1; }
 echo; echo "Copias disponiveis (a 1 e a mais recente):"; i=1; for l in "${V[@]}"; do echo "  $i) ${l#* }"; i=$((i+1)); done
 read -rp "Qual copia recuperar? " k; [[ "$k" =~ ^[0-9]+$ ]] && [ "$k" -ge 1 ] && [ "$k" -le ${#V[@]} ] || { echo "Numero invalido."; fim 1; }
 D="$HOME/Recuperado $(date +%d-%m-%Y_%H%M%S)"; restic restore --quiet "${V[$((k-1))]%% *}" --target "$D" && echo "Arquivos em: $D"
else echo "Copiando..."; fazer; fi
fim
