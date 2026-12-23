#!/bin/bash
# Musiques de l'iPhone (AAC) -> WAV IMA ADPCM pour la version Windows : musique.sh <dossier mp4> <dossier wav>
# (toutes en 44 100 Hz.) Vérifie que chaque piste garde exactement sa longueur : la boucle doit rester sans coupure.
set -euo pipefail
mkdir -p "$2"
for f in "$1"/*.mp4; do
  nom=$(basename "$f" .mp4)
  attendu=$(ffprobe -v error -select_streams a:0 -show_entries stream=duration_ts -of csv=p=0 "$f")
  # ffmpeg garde le remplissage du dernier paquet AAC : on coupe à la longueur annoncée par le fichier
  ffmpeg -v error -y -i "$f" -map_metadata -1 -af "atrim=end_sample=$attendu" -ar 44100 -ac 2 -c:a adpcm_ima_wav "$2/$nom.wav"
  python3 - "$2/$nom.wav" "$attendu" <<'P'
import struct, sys
d = open(sys.argv[1], 'rb').read()
i = d.index(b'fact')
n = struct.unpack('<I', d[i + 8:i + 12])[0]
print(sys.argv[1], n, 'images,', len(d) // 1024, 'Ko')
assert n == int(sys.argv[2]), f'longueur attendue : {sys.argv[2]}'
P
done
