"""Musique de l'accueil de Lunacrypt : valse gothique en ré mineur, 3/4, 72 à la noire.
Intro de 4 mesures (orgue seul), puis une boucle de 16 mesures (clavecin, cordes, violoncelle, chœur).
Écrit un fichier MIDI ; rendu audio : rendre.py."""
import random, sys
from pathlib import Path
import mido

random.seed(7)
TPB = 480
Q = TPB          # noire
E = TPB // 2     # croche
H = TPB * 2      # blanche
HD = TPB * 3     # blanche pointée = une mesure
MES = HD
TEMPO = 72

N = {}
for o in range(1, 8):
    for i, n in enumerate(["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]):
        N[f"{n}{o}"] = 12 * (o + 1) + i
N.update({k.replace("C#", "Db"): v for k, v in list(N.items()) if "C#" in k})

# Accords (basse, notes de l'accord en position serrée)
ACC = {
    "Dm": ("D2", ["D3", "F3", "A3"]), "Bb": ("Bb1", ["D3", "F3", "Bb3"]),
    "Gm": ("G1", ["D3", "G3", "Bb3"]), "A": ("A1", ["C#3", "E3", "A3"]),
    "F": ("F2", ["C3", "F3", "A3"]), "C": ("C2", ["C3", "E3", "G3"]),
}
# Grille de la boucle : 16 mesures (les mesures à deux accords sont des tuples)
GRILLE = ["Dm", "Bb", "Gm", "A", "Dm", "F", ("Gm", "A"), "Dm",
          "Dm", "Bb", "Gm", "A", "Dm", "F", ("Gm", "A"), "Dm"]
# Mélodie : (note, durée) par mesure ; None = silence
MELO = [
    [("A4", Q), ("D5", Q), ("F5", Q)],
    [("D5", Q + E), ("C5", E), ("Bb4", Q)],
    [("G4", Q), ("Bb4", Q), ("D5", Q)],
    [("C#5", H), ("A4", Q)],
    [("A4", Q), ("D5", Q), ("F5", Q)],
    [("A5", Q + E), ("G5", E), ("F5", Q)],
    [("E5", Q), ("D5", E), ("E5", E), ("C#5", Q)],
    [("D5", HD)],
    [("F5", Q), ("E5", E), ("F5", E), ("A5", Q)],
    [("D6", Q + E), ("C6", E), ("Bb5", Q)],
    [("Bb5", Q), ("A5", E), ("G5", E), ("D5", Q)],
    [("E5", Q), ("C#5", Q), ("A4", Q)],
    [("D5", Q), ("F5", Q), ("A5", Q)],
    [("C6", Q + E), ("Bb5", E), ("A5", Q)],
    [("G5", Q), ("F5", E), ("E5", E), ("C#5", Q)],
    [("D5", H), (None, Q)],
]
# Contrechant des cordes (2e passage seulement)
CONTRE = [["F4"], ["F4"], ["D4"], ["E4"], ["F4"], ["A4"], ["Bb4", "A4"], ["A4"]]

events = {}  # canal -> liste (temps, type, note, vélocité)

def note(canal, t, n, d, v):
    if n is None:
        return
    p = N[n] if isinstance(n, str) else n
    v = max(1, min(127, v + random.randint(-6, 6)))
    dt = random.randint(-8, 8) if canal in (0,) else 0   # léger décalage humain au clavecin
    t0 = max(0, t + dt)
    events.setdefault(canal, []).append((t0, "on", p, v))
    events[canal].append((t0 + d - 10, "off", p, 0))

# Canaux / instruments General MIDI
CANAUX = {0: (6, "Clavecin"), 1: (19, "Orgue d'église"), 2: (48, "Cordes"), 3: (42, "Violoncelle"), 4: (52, "Choeur")}
VOL = {0: 100, 1: 62, 2: 70, 3: 78, 4: 58}

def accords_de(m):
    g = GRILLE[m]
    return [(g, MES)] if isinstance(g, str) else [(g[0], Q * 2), (g[1], Q)]

t = 0
# Intro : orgue seul, 4 mesures (Dm Bb Gm A)
for nom in ["Dm", "Bb", "Gm", "A"]:
    b, acc = ACC[nom]
    for n in acc:
        note(1, t, n, MES, 60)
    note(1, t, N[b] + 12, MES, 55)
    t += MES
debut_boucle = t

for m in range(16):
    deuxieme = m >= 8
    # mélodie au clavecin (une octave plus haut doublée au 2e passage, plus brillant)
    tt = t
    for n, d in MELO[m]:
        note(0, tt, n, d, 92 if not deuxieme else 98)
        tt += d
    # accompagnement de valse au clavecin : basse au 1er temps, accord aux 2e et 3e
    tt = t
    for nom, dur in accords_de(m):
        b, acc = ACC[nom]
        temps = dur // Q
        for k in range(temps):
            if k == 0 and tt % MES == 0 or (k == 0):
                note(0, tt, N[b] + 12, Q, 70)
            else:
                for n in acc:
                    note(0, tt, n, Q - 40, 52)
            tt += Q
    # violoncelle : basse tenue
    tt = t
    for nom, dur in accords_de(m):
        note(3, tt, N[ACC[nom][0]] + 12, dur, 70)
        tt += dur
    # orgue doux tenu
    tt = t
    for nom, dur in accords_de(m):
        for n in ACC[nom][1]:
            note(1, tt, n, dur, 45)
        tt += dur
    # cordes : contrechant au 2e passage
    if deuxieme:
        c = CONTRE[m - 8]
        tt = t
        for k, n in enumerate(c):
            d = MES if len(c) == 1 else (Q * 2 if k == 0 else Q)
            note(2, tt, n, d, 68)
            tt += d
    # chœur : à partir de la mesure 13, accords tenus
    if m >= 12:
        tt = t
        for nom, dur in accords_de(m):
            for n in ACC[nom][1]:
                note(4, tt, N[n] + 12, dur, 56)
            tt += dur
    t += MES

fin = t
mid = mido.MidiFile(ticks_per_beat=TPB)
t0 = mido.MidiTrack(); mid.tracks.append(t0)
t0.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(TEMPO), time=0))
t0.append(mido.MetaMessage("time_signature", numerator=3, denominator=4, time=0))
t0.append(mido.MetaMessage("marker", text=f"boucle {debut_boucle} {fin}", time=0))
for canal, (prog, nom) in CANAUX.items():
    tr = mido.MidiTrack(); mid.tracks.append(tr)
    tr.append(mido.MetaMessage("track_name", name=nom, time=0))
    tr.append(mido.Message("program_change", channel=canal, program=prog, time=0))
    tr.append(mido.Message("control_change", channel=canal, control=7, value=VOL[canal], time=0))
    tr.append(mido.Message("control_change", channel=canal, control=91, value=70, time=0))  # réverbération
    evs = sorted(events.get(canal, []), key=lambda e: (e[0], e[1] == "on"))
    der = 0
    for tm, ty, p, v in evs:
        tr.append(mido.Message("note_on" if ty == "on" else "note_off", channel=canal, note=p, velocity=v, time=tm - der))
        der = tm
sortie = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).with_name("accueil.mid"))
mid.save(sortie)
sec = lambda ticks: ticks / TPB * 60 / TEMPO
print(f"{sortie} : intro {sec(debut_boucle):.1f} s, boucle {sec(debut_boucle):.1f} -> {sec(fin):.1f} s")
