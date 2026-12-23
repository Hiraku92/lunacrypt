"""Musique de boss de Lunacrypt, version orchestrale épique : mi mineur, 4/4, 160 à la noire.
Intro de 4 mesures (orgue, chœur, timbales), puis une boucle de 24 mesures :
A ostinato de cordes et accents de cuivres, B thème aux cors et trombones avec le chœur,
C thème aux violons et trompettes, chœur fortissimo, montée des timbales."""
import random, sys
from pathlib import Path
import mido

random.seed(23)
TPB = 480
S, E, Q, H, W = TPB // 4, TPB // 2, TPB, TPB * 2, TPB * 4
MES = W
TEMPO = 160
NOMS = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

def p(n):
    if isinstance(n, int):
        return n
    nom, o = n[:-1], int(n[-1])
    return 12 * (o + 1) + NOMS.index(nom)

ev = {}
def note(c, t, n, d, v, jeu=0):
    k = p(n)
    v = max(1, min(127, v + random.randint(-5, 5)))
    t0 = max(0, t + (random.randint(-jeu, jeu) if jeu else 0))
    ev.setdefault(c, []).append((t0, 1, k, v))
    ev[c].append((t0 + max(20, d - 15), 0, k, 0))

# canal : (programme GM, nom, volume, panoramique, réverbération)
INSTR = {0: (40, "Violons", 96, 40, 60), 1: (48, "Cordes", 88, 80, 70), 2: (42, "Violoncelles", 98, 84, 55),
         3: (60, "Cors", 92, 50, 70), 4: (57, "Trombones", 90, 78, 65), 5: (56, "Trompettes", 84, 60, 65),
         6: (52, "Choeur", 92, 64, 85), 7: (19, "Orgue", 70, 64, 85), 8: (47, "Timbales", 104, 64, 60),
         9: (48, "Percussions", 104, 64, 60), 10: (43, "Contrebasses", 92, 70, 55)}
GC, CAISSE, CYMB, CYMB2, TAM = 36, 38, 49, 57, 52

ACC = {"Em": ["E3", "G3", "B3"], "C": ["C3", "E3", "G3"], "D": ["D3", "F#3", "A3"],
       "B": ["B2", "D#3", "F#3"], "Am": ["A2", "C3", "E3"]}
RAC = {"Em": "E2", "C": "C2", "D": "D2", "B": "B1", "Am": "A1"}
# ostinato des violons (8 croches) en degrés autour de la tonique de l'accord : nerveux, en zigzag
OST = [0, 12, 7, 12, 3, 12, 7, 12]
def tierce(nom):
    return 4 if nom in ("C", "D", "B") else 3

def tenu(c, t, nom, d, v, octave=0):
    for n in ACC[nom]:
        note(c, t, p(n) + 12 * octave, d, v)

def ostinato(t, nom, v=80):
    r = p(RAC[nom]) + 24      # violons une octave au-dessus de la basse + 1
    for k, deg in enumerate(OST):
        dd = tierce(nom) if deg == 3 else deg
        note(0, t + k * E, r + 12 + dd, E - 40, v + (10 if k % 4 == 0 else 0), jeu=4)

def basses(t, nom, v=95):
    r = p(RAC[nom])
    for k in range(8):
        note(2, t + k * E, r + 12, E - 30, v if k % 2 == 0 else v - 12)
        note(10, t + k * E, r, E - 30, v - 8 if k % 2 == 0 else v - 20)

def percu(t, fort=False):
    note(9, t, GC, Q, 115)
    note(9, t + H, GC, Q, 105)
    note(9, t + H + Q + E, GC, E, 95)
    if fort:
        note(9, t, CYMB, H, 105)
    for k in range(2):
        note(9, t + Q + k * H, CAISSE, E, 100)

def timbales(t, nom, motif):
    r = p(RAC[nom]) + 12
    for pos, d, v in motif:
        note(8, t + pos, r if pos % (2 * Q) == 0 else r + 7 - 12 + 12, d, v)

t = 0
# ---------- Intro : 4 mesures ----------
for i, nom in enumerate(["Em", "C", "Am", "B"]):
    tenu(7, t, nom, MES, 88); tenu(7, t, nom, MES, 76, octave=1)
    tenu(6, t, nom, MES, 70 + i * 8, octave=1)
    tenu(1, t, nom, MES, 60 + i * 8, octave=1)
    note(10, t, p(RAC[nom]), MES, 85)
    note(8, t, p(RAC[nom]) + 12, Q, 115)
    for k in range(8):
        note(8, t + H + k * S, p(RAC[nom]) + 12, S, 55 + k * 8)
    note(9, t, TAM if i == 0 else CYMB, H, 95)
    if i == 3:
        for k in range(8):
            note(9, t + H + k * S, CAISSE, S, 80 + k * 5)
        for n in ["B3", "D#4", "F#4"]:                 # cuivres qui annoncent le combat
            note(3, t + H, n, H, 100); note(4, t + H, p(n) - 12, H, 100)
    t += MES
debut = t

# ---------- A : ostinato et accents de cuivres, 8 mesures ----------
for m, nom in enumerate(["Em", "Em", "C", "D", "Em", "Em", "C", "B"]):
    b = t + m * MES
    ostinato(b, nom)
    basses(b, nom)
    percu(b, fort=(m % 4 == 0))
    for pos in (0, Q + E, 3 * Q):                     # accents syncopés des cuivres
        for n in ACC[nom]:
            note(3, b + pos, p(n) + 12, E + S, 108)
            note(4, b + pos, p(n), E + S, 108)
    tenu(1, b, nom, MES, 62, octave=1)
    note(8, b, p(RAC[nom]) + 12, Q, 112)
    note(8, b + Q + E, p(RAC[nom]) + 12, E, 98)
    if m == 7:
        tenu(7, b, nom, MES, 80, octave=1)
t += 8 * MES

# ---------- B : thème aux cors et trombones, chœur, 8 mesures ----------
THEME = [[("E4", H), ("F#4", Q), ("G4", Q)], [("B4", H + Q), ("A4", Q)],
         [("G4", Q), ("E4", Q), ("C4", H)], [("E4", H), ("G4", Q), ("E4", Q)],
         [("F#4", H), ("A4", Q), ("F#4", Q)], [("D4", H + Q), ("E4", Q)],
         [("F#4", Q), ("D#4", Q), ("B3", H)], [("D#4", H), ("F#4", H)]]
for m, nom in enumerate(["Em", "Em", "C", "C", "D", "D", "B", "B"]):
    b = t + m * MES
    x = b
    for n, d in THEME[m]:
        note(3, x, n, d, 112)                          # cors
        note(4, x, p(n) - 12, d, 104)                  # trombones à l'octave grave
        note(6, x, p(n) + 12, d, 100)                  # chœur à l'octave aiguë
        x += d
    ostinato(b, nom, v=72)
    basses(b, nom, v=90)
    percu(b, fort=(m % 2 == 0))
    tenu(7, b, nom, MES, 66)
    note(8, b, p(RAC[nom]) + 12, Q, 112); note(8, b + H, p(RAC[nom]) + 12, Q, 100)
t += 8 * MES

# ---------- C : thème aux violons et trompettes, chœur fortissimo, 8 mesures ----------
REPONSE = [[("B5", H), ("A5", Q), ("G5", Q)], [("E5", H + Q), ("G5", Q)],
           [("A5", H), ("B5", Q), ("C6", Q)], [("B5", H + Q), ("F#5", Q)],
           [("G5", Q), ("A5", Q), ("B5", H)], [("C6", H), ("B5", Q), ("A5", Q)],
           [("A5", Q), ("G5", Q), ("A5", Q), ("C6", Q)], [("B5", W)]]
for m, nom in enumerate(["Em", "C", "D", "B", "Em", "C", "Am", "B"]):
    b = t + m * MES
    x = b
    for n, d in REPONSE[m]:
        note(0, x, n, d, 108)                          # violons
        note(5, x, p(n) - 12, d, 100)                  # trompettes
        x += d
    tenu(6, b, nom, MES, 104, octave=1)                # chœur fortissimo
    tenu(1, b, nom, MES, 80, octave=1)
    tenu(7, b, nom, MES, 74, octave=1)
    for k in range(4):                                 # cuivres graves en noires
        note(4, b + k * Q, p(RAC[nom]) + 12, Q - 40, 102)
    basses(b, nom, v=98)
    percu(b, fort=True)
    if m >= 6:                                         # montée des timbales en doubles
        for k in range(16):
            note(8, b + k * S, p(RAC[nom]) + 12, S, 70 + k * 3 + (m - 6) * 10)
    else:
        note(8, b, p(RAC[nom]) + 12, Q, 115); note(8, b + H, p(RAC[nom]) + 12, Q, 105)
for k in range(8):                                     # roulement de caisse qui relance la boucle
    note(9, t + 7 * MES + H + k * S, CAISSE, S, 85 + k * 4)
t += 8 * MES
fin = t

# ---------- Guitares électriques (option GUITARES=1) : canaux 11 (gauche) et 12 (droite) ----------
import os
if os.environ.get("GUITARES") == "1":
    INSTR[11] = (27, "Guitare G", 100, 0, 0)
    INSTR[12] = (27, "Guitare D", 100, 127, 0)
    def power(tt, racine, d, v, mute):
        r = p(racine)
        for c, dec in ((11, 0), (12, 9)):
            for k in (r, r + 7, r + 12):
                note(c, tt + dec, k, min(d, S + 40) if mute else d, v, jeu=5)
    b = debut - MES                                   # dernière mesure d'intro : accord tenu
    power(b + H, "B1", H, 110, False)
    for m, nom in enumerate(["Em", "Em", "C", "D", "Em", "Em", "C", "B"]):   # A
        b = debut + m * MES
        for k in range(8):
            accent = k * E in (0, Q + E, 3 * Q)
            power(b + k * E, RAC[nom], E if accent else S, 112 if accent else 92, mute=not accent)
    for m, nom in enumerate(["Em", "Em", "C", "C", "D", "D", "B", "B"]):     # B
        b = debut + (8 + m) * MES
        power(b, RAC[nom], H, 108, False)
        for k in range(4):
            power(b + H + k * E, RAC[nom], S, 90, True)
    for m, nom in enumerate(["Em", "C", "D", "B", "Em", "C", "Am", "B"]):    # C
        b = debut + (16 + m) * MES
        for k in range(8):
            power(b + k * E, RAC[nom], E if k % 4 == 0 else S, 110 if k % 4 == 0 else 94, mute=(k % 4 != 0))

mid = mido.MidiFile(ticks_per_beat=TPB)
t0 = mido.MidiTrack(); mid.tracks.append(t0)
t0.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(TEMPO), time=0))
t0.append(mido.MetaMessage("marker", text=f"boucle {debut} {fin}", time=0))
for c, (prog, nom, vol, pan, rev) in INSTR.items():
    tr = mido.MidiTrack(); mid.tracks.append(tr)
    tr.append(mido.MetaMessage("track_name", name=nom, time=0))
    tr.append(mido.Message("program_change", channel=c, program=prog, time=0))
    for cc, v in ((7, vol), (10, pan), (91, rev)):
        tr.append(mido.Message("control_change", channel=c, control=cc, value=v, time=0))
    der = 0
    for tm, on, k, v in sorted(ev.get(c, []), key=lambda e: (e[0], e[1])):
        tr.append(mido.Message("note_on" if on else "note_off", channel=c, note=k, velocity=v, time=tm - der))
        der = tm
sortie = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).with_name("boss_orchestre.mid"))
mid.save(sortie)
sec = lambda x: x / TPB * 60 / TEMPO
print(f"{sortie} : intro {sec(debut):.1f} s, boucle {sec(debut):.1f} -> {sec(fin):.1f} s")
