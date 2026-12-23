#!/usr/bin/env bash
# Mesures d'équilibrage : des parties entières jouées par le joueur automatique, sur tous les processeurs.
#   equilibrage.sh <outil> <parties par monde et par arme> <dossier de sortie>
set -u
OUTIL="$1"; N="$2"; SORTIE="$3"; P=$(nproc)
mkdir -p "$SORTIE/parties"
{
  for g in $(seq 1 "$N"); do for ch in 0 1 2 3 4 5; do for a in dagues arbalete faux orbe; do echo "bot $ch 1 $a $((g * 100 + ch))"; done; done; done
  for g in $(seq 1 $((N / 2 + 1))); do echo "campagne $g"; done
} > "$SORTIE/travaux.txt"
xargs -a "$SORTIE/travaux.txt" -P "$P" -I{} bash -c 'set -- {}; timeout 240 '"$OUTIL"' "$@" > "'"$SORTIE"'/parties/$(echo "$@" | tr " " "-").txt" 2>&1 || echo "ÉCHEC $*"'
cat "$SORTIE"/parties/bot-*.txt > "$SORTIE/bot.jsonl"
cat "$SORTIE"/parties/campagne-*.txt > "$SORTIE/campagnes.txt"
python3 "$(dirname "$0")/bilan.py" "$SORTIE" | tee "$SORTIE/bilan.txt"
