"""Musique de boss de Lunacrypt : metal symphonique en mi mineur, 4/4, 160 à la noire.
Intro de 4 mesures (orgue, chœur, timbales), puis une boucle de 24 mesures :
A riff galopant (guitares, double grosse caisse), B thème au chœur et à l'orgue, C solo de guitare et cordes."""
import random, sys
from pathlib import Path
import mido

random.seed(11)
TPB = 480
S, E, Q, H, W = TPB // 4, TPB // 2, TPB, TPB * 2, TPB * 4
MES = W
TEMPO = 160

NOMS = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
def p(n):
    if isinstance(n, int):
        return n
    nom, o = n[:-1], int(n[-1])
    nom = {"Db": "C#", "Eb": "D#", "Gb": "F#", "Ab": "G#", "Bb": "A#"}.get(nom, nom)
    return 12 * (o + 1) + NOMS.index(nom)

ev = {}
def note(c, t, n, d, v, jeu=0):
    k = p(n)
    v = max(1, min(127, v + random.randint(-5, 5)))
    t0 = max(0, t + (random.randint(-jeu, jeu) if jeu else 0))
    ev.setdefault(c, []).append((t0, 1, k, v))
    ev[c].append((t0 + max(20, d - 15), 0, k, 0))

# Canaux : 0 guitare rythmique G, 1 guitare rythmique D, 2 basse, 3 orgue, 4 chœur, 5 cordes, 6 timbales, 7 guitare solo, 9 batterie
INSTR = {0: (30, "Guitare G", 96, 30), 1: (30, "Guitare D", 96, 98), 2: (34, "Basse", 100, 64),
         3: (19, "Orgue", 70, 64), 4: (52, "Choeur", 78, 64), 5: (48, "Cordes", 72, 64),
         6: (47, "Timbales", 92, 64), 7: (30, "Guitare solo", 88, 64), 9: (0, "Batterie", 105, 64)}
KICK, SNARE, CRASH, RIDE, HHC, TOM_H, TOM_L, CHINA = 36, 38, 49, 51, 42, 50, 45, 52

def power(c, t, racine, d, v, mute=False):
    r = p(racine)
    for k in (r, r + 7, r + 12):
        note(c, t, k, d if not mute else min(d, S + 30), v, jeu=6)

def guitares(t, racine, d, v, mute=False):
    power(0, t, racine, d, v, mute)
    power(1, t + 8, racine, d, v - 4, mute)  # légèrement décalée : effet de double piste

ACC = {"Em": ["E3", "G3", "B3"], "C": ["C3", "E3", "G3"], "D": ["D3", "F#3", "A3"],
       "B": ["B2", "D#3", "F#3"], "Am": ["A2", "C3", "E3"]}
RAC = {"Em": "E2", "C": "C2", "D": "D2", "B": "B1", "Am": "A1"}

def tenu(c, t, nom, d, v, octave=0):
    for n in ACC[nom]:
        note(c, t, p(n) + 12 * octave, d, v)

t = 0
# ---------- Intro : 4 mesures ----------
for i, nom in enumerate(["Em", "C", "Am", "B"]):
    tenu(3, t, nom, MES, 80)
    tenu(3, t, nom, MES, 70, octave=1)
    tenu(4, t, nom, MES, 80, octave=1)
    note(6, t, p(RAC[nom]) + 12, Q, 110)
    for k in range(8):                      # roulement de timbales qui enfle
        note(6, t + H + k * S, p(RAC[nom]) + 12, S, 60 + k * 7)
    note(9, t, CRASH, H, 100)
    if i == 3:                               # mesure 4 : la batterie lance le combat
        for k in range(8):
            note(9, t + H + k * S, [SNARE, SNARE, TOM_H, TOM_H, TOM_L, TOM_L, SNARE, SNARE][k], S, 90 + k * 4)
        guitares(t + H, "B1", H, 105)
    t += MES
debut = t

def batterie_metal(t, mesures, double=True):
    for m in range(mesures):
        b = t + m * MES
        note(9, b, CRASH if m % 2 == 0 else CHINA, Q, 110)
        for k in range(16):
            if double:
                note(9, b + k * S, KICK, S, 92 if k % 4 == 0 else 78)
            elif k % 4 == 0:
                note(9, b + k * S, KICK, S, 100)
            if k % 2 == 0:
                note(9, b + k * S, RIDE if double else HHC, S, 74 if k % 4 == 0 else 60)
        note(9, b + Q, SNARE, E, 112)
        note(9, b + 3 * Q, SNARE, E, 112)

# ---------- A : riff galopant, 8 mesures ----------
RIFF_RAC = ["E2", "E2", "C2", "D2", "E2", "E2", "C2", "B1"]
for m, r in enumerate(RIFF_RAC):
    b = t + m * MES
    for beat in range(3):                    # galop : croche + 2 doubles, étouffé
        x = b + beat * Q
        guitares(x, r, E, 108, mute=True)
        guitares(x + E, r, S, 96, mute=True)
        guitares(x + E + S, r, S, 96, mute=True)
        note(2, x, p(r) - 12 + 12, E, 100)
        note(2, x + E, p(r), E, 90)
    x = b + 3 * Q                              # 4e temps : accents qui montent
    montee = {"E2": ["G2", "A#2"], "C2": ["D2", "D#2"], "D2": ["E2", "F2"], "B1": ["C2", "D#2"]}[r]
    guitares(x, montee[0], E, 115)
    guitares(x + E, montee[1], E, 118)
    note(2, x, p(montee[0]), E, 100); note(2, x + E, p(montee[1]), E, 100)
    # cordes en croches staccato sur la quinte et l'octave
    for k in range(8):
        note(5, b + k * E, p(r) + 24 + (7 if k % 2 else 0), E - 60, 70)
    if m in (3, 7):
        tenu(3, b, "B" if m == 7 else "D", MES, 72, octave=1)
batterie_metal(t, 8)
t += 8 * MES

# ---------- B : thème au chœur et à l'orgue, 8 mesures ----------
GRILLE_B = ["Em", "Em", "C", "C", "D", "D", "B", "B"]
THEME = [[("E5", H), ("F#5", Q), ("G5", Q)], [("B5", H + Q), ("A5", Q)],
         [("G5", Q), ("E5", Q), ("C5", H)], [("E5", H), ("G5", Q), ("E5", Q)],
         [("F#5", H), ("A5", Q), ("F#5", Q)], [("D5", H + Q), ("E5", Q)],
         [("F#5", Q), ("D#5", Q), ("B4", H)], [("D#5", H), ("F#5", H)]]
for m, nom in enumerate(GRILLE_B):
    b = t + m * MES
    x = b
    for n, d in THEME[m]:
        note(4, x, n, d, 96)                   # chœur
        note(3, x, n, d, 80)                   # orgue en doublure
        note(3, x, p(n) - 12, d, 70)
        x += d
    tenu(3, b, nom, MES, 62)
    for k in range(8):                         # guitares en croches pleines
        guitares(b + k * E, RAC[nom], E, 100 if k % 2 == 0 else 90, mute=(k % 2 == 1))
        note(2, b + k * E, p(RAC[nom]), E, 95)
    note(6, b, p(RAC[nom]) + 12, Q, 115)       # timbales sur chaque temps fort
    note(6, b + H, p(RAC[nom]) + 12, Q, 100)
    for k in range(4):                         # cordes en trémolo sur l'accord
        tenu(5, b + k * Q, nom, Q, 60, octave=1)
batterie_metal(t, 8, double=False)
t += 8 * MES

# ---------- C : solo de guitare, 8 mesures ----------
GRILLE_C = ["Em", "C", "D", "B", "Em", "C", "Am", "B"]
SOLO = [
    ["E5", "G5", "B5", "G5", "E5", "G5", "B5", "E6"], ["E6", "D6", "C6", "B5", "A5", "G5", "E5", "G5"],
    ["F#5", "A5", "D6", "A5", "F#5", "A5", "D6", "F#6"], ["F#6", "E6", "D#6", "B5", "A5", "F#5", "D#5", "F#5"],
    ["G5", "B5", "E6", "B5", "G5", "B5", "E6", "G6"], ["G6", "E6", "C6", "G5", "E6", "C6", "G5", "E5"],
    ["A5", "C6", "E6", "C6", "A5", "C6", "E6", "A6"], ["F#6", "D#6", "B5", "F#5", "D#5", "B4", "D#5", "F#5"],
]
for m, nom in enumerate(GRILLE_C):
    b = t + m * MES
    for k, n in enumerate(SOLO[m]):            # arpèges en croches, dernière note tenue en fin de section
        note(7, b + k * E, n, E if not (m == 7 and k == 7) else E, 104 if k % 2 == 0 else 94)
    for k in range(4):
        guitares(b + k * Q, RAC[nom], E, 104)
        guitares(b + k * Q + E, RAC[nom], S, 92, mute=True)
        note(2, b + k * Q, p(RAC[nom]), Q, 98)
    tenu(5, b, nom, MES, 74, octave=1)
    tenu(4, b, nom, MES, 66, octave=1)
batterie_metal(t, 8)
# relance vers la boucle : roulement de toms sur le dernier temps
for k in range(4):
    note(9, t + 7 * MES + 3 * Q + k * S, [TOM_H, TOM_H, TOM_L, TOM_L][k], S, 110)
t += 8 * MES
fin = t

mid = mido.MidiFile(ticks_per_beat=TPB)
t0 = mido.MidiTrack(); mid.tracks.append(t0)
t0.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(TEMPO), time=0))
t0.append(mido.MetaMessage("marker", text=f"boucle {debut} {fin}", time=0))
for c, (prog, nom, vol, pan) in INSTR.items():
    tr = mido.MidiTrack(); mid.tracks.append(tr)
    tr.append(mido.MetaMessage("track_name", name=nom, time=0))
    if c != 9:
        tr.append(mido.Message("program_change", channel=c, program=prog, time=0))
    tr.append(mido.Message("control_change", channel=c, control=7, value=vol, time=0))
    tr.append(mido.Message("control_change", channel=c, control=10, value=pan, time=0))
    tr.append(mido.Message("control_change", channel=c, control=91, value=25 if c in (0, 1, 2, 9) else 70, time=0))
    der = 0
    for tm, on, k, v in sorted(ev.get(c, []), key=lambda e: (e[0], e[1])):
        tr.append(mido.Message("note_on" if on else "note_off", channel=c, note=k, velocity=v, time=tm - der))
        der = tm
sortie = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).with_name("boss.mid"))
mid.save(sortie)
sec = lambda x: x / TPB * 60 / TEMPO
print(f"{sortie} : intro {sec(debut):.1f} s, boucle {sec(debut):.1f} -> {sec(fin):.1f} s")
