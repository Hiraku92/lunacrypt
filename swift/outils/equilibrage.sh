#!/usr/bin/env bash
# Mesures d'équilibrage : des parties entières jouées par le joueur automatique, sur tous les processeurs.
#   equilibrage.sh <outil> <fichier des réglages> <dossier de sortie> [part] [nombre de parts]
set -u
export OUTIL="$1" SORTIE="$3"
PART="${4:-0}"; PARTS="${5:-1}"
mkdir -p "$SORTIE/parties"
N=$(grep -v '^#' "$2" | head -1)
ARMES=(dagues arbalete faux orbe)
grep -v '^#' "$2" | tail -n +2 | while read -r nom pv deg fin nb boss ref att plus; do
  env="VARIANTE=$nom REGLAGE_PV=$pv REGLAGE_DEG=$deg REGLAGE_DEGFIN=$fin REGLAGE_NB=$nb REGLAGE_BOSS=$boss"
  for g in $(seq 1 "$N"); do for ch in 0 1 2 3 4 5; do echo "$env|bot $ch 1 ${ARMES[$(((g + ch) % 4))]} $((g * 100 + ch)) $ref $att"; done; done
  if [ -n "${plus:-}" ]; then for g in 1 2 3 4 5 6; do echo "$env|campagne $g $ref $att"; done; fi
done | awk -v p="$PART" -v n="$PARTS" 'NR % n == p' > "$SORTIE/travaux.txt"
jouer() {
  local r="${1%%|*}" c="${1#*|}" v; v="${r%% *}"; v="${v#VARIANTE=}"
  local f="$SORTIE/parties/${c%% *}-$v-${c//[ .]/-}.txt"
  env $r timeout 600 "$OUTIL" $c > "$f" 2>&1 || echo "ARRÊT $v $c (code $?)" | tee -a "$f"
}
export -f jouer
xargs -a "$SORTIE/travaux.txt" -d '\n' -P "$(nproc)" -I{} bash -c 'jouer "$1"' _ {}
echo "$(wc -l < "$SORTIE/travaux.txt") travaux finis"
