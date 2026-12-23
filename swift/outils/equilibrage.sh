#!/usr/bin/env bash
# Mesures d'équilibrage : des parties entières jouées par le joueur automatique, sur tous les processeurs.
#   equilibrage.sh <outil> <parties par monde et par arme> <dossier de sortie> [part] [nombre de parts]
set -u
OUTIL="$1"; N="$2"; SORTIE="$3"; PART="${4:-0}"; PARTS="${5:-1}"
mkdir -p "$SORTIE/parties"
{
  for g in $(seq 1 "$N"); do for ch in 0 1 2 3 4 5; do for a in dagues arbalete faux orbe; do echo "bot $ch 1 $a $((g * 100 + ch))"; done; done; done
  for g in $(seq 1 $((N / 2 + 2))); do echo "campagne $g"; done
} | awk -v p="$PART" -v n="$PARTS" 'NR % n == p' > "$SORTIE/travaux.txt"
export OUTIL SORTIE
jouer() { timeout 420 "$OUTIL" $1 > "$SORTIE/parties/${1// /-}.txt" 2>&1 || echo "ARRÊT $1 (code $?)" | tee -a "$SORTIE/parties/${1// /-}.txt"; }
export -f jouer
xargs -a "$SORTIE/travaux.txt" -d '\n' -P "$(nproc)" -I{} bash -c 'jouer "$1"' _ {}
echo "$(wc -l < "$SORTIE/travaux.txt") travaux finis"
