"""Monde 3, Catacombes : sol mineur, 12/8, 96 à la noire pointée, 48 mesures.
Le basson marche sur la pointe des pieds et descend, pendant que la basse remonte à tâtons (sol, la, si bémol, si, do, ré) ;
marimba, xylophone et blocs creux pour les os. Oscar (mesures 20 à 27) claque des dents au xylophone, le basson lui répond.
Forme : pas dans le noir (4), thème au basson (8), thème à la clarinette et contrechant (8), Oscar (8),
psaume des morts (8), thème à tout l'orchestre (8), sortie (4)."""
from commun import *
from instruments import *

THEME = """G3:2. A3:1. Bb3:2. G3:1. F#3:3- D3:3- | G3:2. A3:1. Bb3:2 C4:1 D4:6 |
           Eb4:2. D4:1. C4:2. Eb4:1. D4:3- Bb3:3- | C4:2. Bb3:1. A3:2 F#3:1 D3:5, D3:1. |
           G3:2. A3:1. Bb3:2. G3:1. Eb4:3> Bb3:3- | C4:2. Bb3:1. Ab3:2. C4:1. Eb4:3> C4:3- |
           Bb3:2 A3:1 G3:2 Bb3:1 A3:2 G3:1 F#3:2 A3:1 | G3:3- D3:3- G2:4, r:2"""
GA = """Gm D7/A | Gm/Bb G7/B | Cm Gm/D | D7 | Gm Eb | Ab | Gm/D D7 | Gm"""
GB = """Eb | Bb7/D | Eb | G7/D | Cm | Ab | Ao7/C | D7"""
GC_ = """Gm | Eb/G | Ab | Fm/Ab | Db | Bbm/Db | Cm Ao7/C | D7sus4 D7"""
GI = """Gm | Ab/C | Gm | D7"""
GZ = """Gm | Ab/C | Cm/Eb Ao7/Eb | D7"""


def partition():
    m = Morceau("monde3", "Catacombes", u=12, bpm=288, mesures=48, temps=3, rt=2.6, salle_db=-8)
    bn, cl = pupitre(m, "basson", -21), pupitre(m, "clarinette", -21.5)
    xy = pupitre(m, "xylophone", -24)
    ma = pupitre(m, "marimba", -26)
    pb = pupitre(m, "pizz basses", -22.5)
    pz = pupitre(m, "pizz", -30)
    vc, al = pupitre(m, "violoncelles", -25), pupitre(m, "altos", -26.5)
    cb = pupitre(m, "contrebasses", -28)
    ch = pupitre(m, "choeur", -23)
    tr = pupitre(m, "tremolo", -33)
    cls = pupitre(m, "cloches", -31)
    bl = pupitre(m, "blocs", -31)
    tb = pupitre(m, "timbales", -27)
    pc = pupitre(m, "percussions", -28)
    I, A1, A2, B, C, A3, Z = 0, 4, 12, 20, 28, 36, 44
    u = 12
    ga, gb, gc, gi, gz = (grille(g, u) for g in (GA, GB, GC_, GI, GZ))
    m.eq_finale = [("cloche", 330, -2, 1.6), ("eta", 3000, 3)]
    m.accords = [(I, gi), (A1, ga), (A2, ga), (B, gb), (C, gc), (A3, ga), (Z, gz)]
    seul = lambda g: [x[0] for x in g]
    OS = [(2, 1, 0, -8), (3, 2, (1, 2), 6), (5, 1, 0, -10), (8, 1, 1, -8), (9, 2, (0, 2), 4), (11, 1, 1, -10)]

    # ---- pas dans le noir
    dm = conduire(seul(gi) + seul(ga) + seul(ga), "Bb3", "Bb4", 3)
    figure(ma, I, gi, dm[:4], OS, 74)
    pb.ecrire(I, "G2:3 r:3 D2:3 r:2 G2:1 | C2:3 r:3 Ab1:3 r:2 Ab1:1 | G1:3 r:3 D2:3 r:2 G2:1 | D2:3 r:3 D2:2 F#2:1 A2:2 F#2:1", v=84)
    cls.ecrire(I, "G3:12 | r:12 | D4:12 | r:12", v=74)
    bn.ecrire(I, "r:12 | r:6 Eb3:2. C3:1. Ab2:3- | r:12 | r:3 C4:2. Bb3:1. A3:2 F#3:1 D3:3,", v=72)
    xy.ecrire(I, "r:9 D5:1 D5:1 D5:1 | r:12 | r:9 G5:1 G5:1 D5:1 | r:12", v=62)
    for k in range(4):
        bl.ecrire(I + k, "r:3 C4:2 Bb3:1 r:3 D4:2 C4:1", v=62 + 3 * k)

    # ---- A1 : le basson seul
    bn.ecrire(A1, THEME, v=88)
    pb.ecrire(A1, """G2:3 r:3 A2:3 r:2 A2:1 | Bb2:3 r:3 B2:3 r:2 G2:1 | C3:3 r:3 D3:3 r:2 D2:1 | D2:3 r:3 C2:2 D2:1 F#2:3 |
                     G2:3 r:3 Eb2:3 r:2 G2:1 | Ab2:3 r:3 Eb2:3 r:2 C2:1 | D2:3 r:3 D2:3 r:2 D2:1 | G2:3 Bb2:3 G1:3 r:3""", v=86)
    figure(ma, A1, ga, dm[4:4 + len(ga)], OS, 66)
    xy.ecrire(A1, "r:12 | r:6 r:3 D5:1 D5:1 D5:1 | r:12 | r:6 r:2 A5:1 F#5:2 D5:1 | r:12 | r:12 | r:12 | r:6 G5:1 D5:1 Bb4:1 G4:3", v=60)
    for k in range(8):
        bl.ecrire(A1 + k, "r:3 C4:2 Bb3:1 r:3 D4:2 C4:1" if k % 4 != 3 else "r:3 D4:1 C4:1 Bb3:1 r:3 D4:1 D4:1 Bb3:1", v=58)
    vc.ecrire(A1 + 4, "D3:6 Bb2:6 | C3:12 | D3:6 C3:6 | Bb2:9 r:3", v=60)

    # ---- A2 : clarinette et altos au thème, contrechant du basson, basse qui marche
    cl.ecrire(A2, THEME, v=84, octave=1)
    al.ecrire(A2, THEME.replace(".", "").replace("-", "").replace("G2:4", "G3:4"), v=66)
    bn.ecrire(A2, """Bb2:6 C3:6 | D3:6 G3:2. F3:1. D3:2. G3:1. | G3:3 Eb3:3 Bb3:3 G3:3 | F#3:6 A3:2. C4:1. Bb3:2 A3:1 |
                     Bb3:6 G3:6 | Ab3:6 C4:2. Bb3:1. Ab3:2. Eb3:1. | D3:6 C3:6 | Bb2:3- D3:3- G2:3, r:3""", v=76)
    pb.ecrire(A2, """G2:3 D2:3 A2:3 F#2:3 | Bb2:3 G2:3 B2:3 G2:3 | C3:3 Eb3:3 D3:3 G2:3 | D2:3 A2:3 C3:3 F#2:3 |
                     G2:3 F2:3 Eb2:3 G2:3 | Ab2:3 C3:3 Ab2:3 Eb2:3 | D2:3 G2:3 D2:3 A2:3 | G2:3 Bb2:3 G1:3 r:3""", v=86)
    OS2 = [(1, 1, 0, -10), (2, 1, 1, -8), (3, 1, (1, 2), 6), (5, 1, 0, -8), (7, 1, 0, -10), (8, 1, 1, -8), (9, 1, (0, 2), 5), (11, 1, 2, -8)]
    figure(ma, A2, ga, dm[4 + len(ga):], OS2, 68)
    for k in range(8):
        bl.ecrire(A2 + k, "r:3 C4:2 Bb3:1 r:3 D4:2 C4:1" if k % 4 != 3 else "r:3 D4:1 C4:1 Bb3:1 r:3 D4:1 C4:1 Bb3:1", v=62)
        pc.note((A2 + k) * u, GC, 3, 64); pc.note((A2 + k) * u + 6, GC, 3, 52)
    cls.ecrire(A2, "G3:12 | r:12 | r:12 | D4:12 | r:12 | r:12 | r:12 | r:12", v=66)

    # ---- B : Oscar
    xy.ecrire(B, """Bb5:1 Bb5:1 Bb5:1> G5:2 Eb5:1 Bb5:2 C6:1 Bb5:3> | Ab5:1 Ab5:1 Ab5:1> F5:2 D5:1 Ab5:2 Bb5:1 Ab5:3> |
                    G5:2 Ab5:1 Bb5:2 C6:1 D6:2 C6:1 Eb6:3> | D6:1 D6:1 D6:1> B5:2 G5:1 F5:3> r:3 |
                    Eb6:1 Eb6:1 Eb6:1> C6:2 G5:1 Eb5:2 F5:1 G5:3> | C6:1 C6:1 C6:1> Ab5:2 Eb5:1 C5:2 D5:1 Eb5:3> |
                    F#5:2 A5:1 C6:2 Eb6:1 F#6:2 Eb6:1 C6:2 A5:1 | F#6:1> D6:1 C6:1 A5:1 F#5:1 D5:1 Eb5:1 D5:1 C#5:1 D5:3>""", v=88)
    bn.ecrire(B, """r:9 Eb3:1. D3:1. Bb2:1. | r:9 D3:1. C3:1. Bb2:1. | Eb2:3. r:3 G3:3. r:3 | r:9 G2:1. B2:1. D3:1. |
                    r:9 C3:1. D3:1. Eb3:1. | r:9 Ab2:1. Bb2:1. C3:1. | Eb3:3- C3:3- A2:3- C3:3- | D3:3. r:6 D3:2 D3:1.""", v=92)
    pb.ecrire(B, """Eb2:3 r:3 Bb1:3 r:3 | D2:3 r:3 Bb1:3 r:3 | Eb2:3 r:3 G2:3 r:3 | D2:3 r:3 G1:3 r:3 |
                    C2:3 r:3 G2:3 r:3 | Ab1:3 r:3 Eb2:3 r:3 | C2:3 Eb2:3 F#2:3 Eb2:3 | D2:3 r:3 r:3 D2:2 F#2:1""", v=86)
    db = conduire(seul(gb), "G3", "Bb4", 3)
    figure(pz, B, gb, db, [(3, 1, (0, 1, 2), 0), (5, 1, (1, 2), -14), (9, 1, (0, 1, 2), 0)], 84, mesures=range(7))
    figure(ma, B, gb, db, [(3, 1, (0, 2), 0), (9, 1, (0, 2), 0)], 62, mesures=range(7))
    cl.ecrire(B, """r:12 | r:12 | r:6 Bb4:2. Ab4:1. G4:3- | r:6 B4:2. D5:1. G5:3- | r:12 | r:12 | C5:6 Eb5:3 F#5:3 | F#5:3- r:9""", v=74)
    for k in range(7):
        bl.ecrire(B + k, "C4:1 C4:1 D4:1 r:9" if k in (0, 1, 3, 4, 5) else "r:3 D4:2 C4:1 r:3 D4:2 Bb3:1", v=74)
    pc.ecrire(B, "r:12 | r:12 | r:12 | r:12", v=60)
    tb.ecrire(B + 6, "C3:3 r:9 | D3:3> r:6 D3:1 D3:1 D3:1", v=74)

    # ---- C : psaume des morts
    psaume = """D4:9 Eb4:3 | Eb4:6 D4:3 Bb3:3 | C4:9 Db4:3 | C4:6 Bb3:3 Ab3:3 | Ab3:6 Db4:3 F4:3 | F4:6 Eb4:3 Db4:3 | Eb4:6 C4:3 A3:3 | G3:6 F#3:6"""
    ch.ecrire(C, psaume, v=88)
    vc.ecrire(C, psaume, v=58)
    d3 = conduire(seul(gc), "G2", "Bb3", 2, dessus=["Bb3", "Bb3", "Ab3", "Ab3", "F3", "F3", "G3", "F#3", "D3", "C3"])
    nappe(ch, C, gc, d3, 76)
    cb.ecrire(C, "G2:12 | G2:12 | Ab2:12 | Ab2:12 | Db2:12 | Db2:12 | C2:12 | D2:12", v=74)
    pb.ecrire(C, """G1:2 G1:1 r:3 r:6 | G1:2 G1:1 r:3 r:6 | Ab1:2 Ab1:1 r:3 r:6 | Ab1:2 Ab1:1 r:3 r:6 |
                    Db2:2 Db2:1 r:3 r:6 | Db2:2 Db2:1 r:3 r:6 | C2:2 C2:1 r:3 Eb2:2 C2:1 r:3 | D2:2 D2:1 r:3 D2:2 D2:1 F#2:3""", v=82)
    for k in range(8):
        pc.ecrire(C + k, f"{'r'}:12", v=60)
        pc.note((C + k) * u, GC, 2, 78); pc.note((C + k) * u + 2, GC, 2, 58)
    cls.ecrire(C, "G3:12 | r:12 | Ab3:12 | r:12 | Db4:12 | r:12 | C4:12 | D4:12", v=88)
    dt = conduire(seul(gc), "C5", "Ab5", 2)
    nappe(tr, C, gc, dt, 62)
    ma.ecrire(C, """r:12 | r:6 G4:1 Bb4:1 Eb5:1 D5:2 Bb4:1 | r:12 | r:6 F4:1 Ab4:1 C5:1 Bb4:2 Ab4:1 | r:12 | r:6 Db5:1 F5:1 Bb5:1 Ab5:2 F5:1 |
                    r:3 Eb5:2 C5:1 r:3 C5:2 A4:1 | r:3 G4:2 A4:1 D5:1 C5:1 A4:1 F#4:1 A4:1 C5:1""", v=72)
    xy.ecrire(C, "r:12 | r:12 | r:9 Ab5:1 Ab5:1 Ab5:1 | r:12 | r:12 | r:12 | r:12 | r:9 D5:1 D5:1 D5:1", v=66)
    bn.ecrire(C + 6, "r:6 F#3:3 A3:3 | D3:6, r:3 D3:2. D3:1.", v=74)

    # ---- A3 : tout l'orchestre
    vc.ecrire(A3, THEME.replace(".", "").replace("-", ""), v=92)
    cl.ecrire(A3, THEME, v=86, octave=1)
    bn.ecrire(A3, THEME, v=84)
    xy.ecrire(A3, """r:6 A5:1 A5:1 F#5:1 D5:3 | r:6 r:3 B5:1 G5:1 F5:1 | r:6 G5:1 Bb5:1 D6:1 Bb5:3 | r:6 D6:1 C6:1 A5:1 F#5:1 A5:1 D6:1 |
                     r:6 G5:1 Bb5:1 Eb6:1 Bb5:3 | r:6 Ab5:1 C6:1 Eb6:1 Ab6:3 | G6:2 D6:1 Bb5:2 G5:1 F#5:2 A5:1 C6:2 D6:1 | Bb5:1 Bb5:1 G5:1 D5:3 G5:3> r:3""", v=78)
    d4 = conduire(seul(ga), "D3", "D4", 3)
    nappe(ch, A3, ga, d4, 78)
    d5 = conduire(seul(ga), "Bb3", "Bb4", 3)
    figure(ma, A3, ga, d5, OS2, 74)
    figure(pz, A3, ga, d5, [(3, 1, (0, 1, 2), 0), (9, 1, (0, 1, 2), 0)], 78)
    pb.ecrire(A3, """G2:3 D2:3 A2:3 F#2:2 A2:1 | Bb2:3 G2:3 B2:3 G2:2 B2:1 | C3:3 Eb3:3 D3:3 G2:3 | D2:3 A2:3 C3:3 F#2:2 D2:1 |
                     G2:3 F2:3 Eb2:3 G2:2 Eb2:1 | Ab2:3 C3:3 Ab2:3 Eb2:3 | D2:3 G2:3 D2:3 A2:2 F#2:1 | G2:3 Bb2:3 G1:3 r:2 G1:1""", v=92)
    cb.ecrire(A3, "G1:6 A1:6 | Bb1:6 B1:6 | C2:6 D2:6 | D2:12 | G1:6 Eb2:6 | Ab1:12 | D2:12 | G1:9 r:3", v=74)
    tb.ecrire(A3, """G2:3> r:9 | r:9 D3:2 D3:1 | r:6 D3:3 r:3 | D3:3 r:3 D3:1 D3:1 D3:1 D3:3 | G2:3> r:9 | r:9 C3:2 C3:1 | D3:3 r:3 D3:1 D3:1 D3:1 D3:1 D3:1 D3:1 | G2:3> D3:3 G2:3 r:3""", v=80)
    for k in range(8):
        t = (A3 + k) * u
        pc.note(t, GC, 3, 80); pc.note(t + 6, GC, 3, 64)
        bl.ecrire(A3 + k, "r:3 C4:2 Bb3:1 r:3 D4:2 C4:1" if k % 2 == 0 else "r:3 D4:1 C4:1 Bb3:1 r:3 D4:1 C4:1 Bb3:1", v=72)
    pc.note(A3 * u, CYMBALE, 9, 62)
    al.ecrire(A3, """Bb3:6 C4:6 | D4:6 F4:6 | Eb4:3 G4:3 G4:6 | F#4:6 A4:3 F#4:3 | D4:6 G4:6 | Ab4:6 Eb4:3 Ab4:3 | G4:6 F#4:6 | G4:9 r:3""", v=72)

    # ---- petites choses qui brillent : œuf, castagnettes, triangle
    for k in range(48):
        t = k * u
        fort = 26 if 12 <= k < 20 else 24 if 20 <= k < 27 else 32 if 36 <= k < 44 else 0
        if fort and k % 4 != 3:
            for q in range(4):
                pc.note(t + 3 * q, OEUF, 1, fort + (6 if q % 2 else 0)); pc.note(t + 3 * q + 2, OEUF, 1, fort - 12)
    for k, v in ((7, 50), (15, 52), (19, 56), (39, 62), (43, 62)):                                     # os qui dégringolent
        for q in range(6):
            pc.note(k * u + 6 + q, CASTAGNETTE, 1, v + 4 * q)
    for k in (0, 12, 28, 32, 36, 40):
        pc.note(k * u, TRIANGLE, 6, 58)

    # ---- sortie : le thème passe de main en main
    cl.ecrire(Z, "r:6 G4:2. A4:1. Bb4:2. G4:1. | Ab4:3- r:9 | r:6 r:6 | r:6 F#4:2 G4:1 A4:3,", v=74)
    bn.ecrire(Z, "G3:2. A3:1. Bb3:2. G3:1. D3:3- r:3 | r:6 C3:2. Eb3:1. Ab3:2. Eb3:1. | G3:3- Eb3:3- C3:3- A2:3- | D3:6 r:6", v=80)
    xy.ecrire(Z, "r:12 | r:3 Ab5:1 Ab5:1 Eb5:1 C5:3 r:3 | r:6 r:3 Eb5:1 C5:1 A4:1 | D5:3 r:9", v=66)
    dz = conduire(seul(gz), "Bb3", "Bb4", 3)
    figure(ma, Z, gz, dz, OS, 66)
    pb.ecrire(Z, "G2:3 r:3 D2:3 r:2 G2:1 | C2:3 r:3 Ab1:3 r:2 C2:1 | Eb2:3 r:3 Eb2:3 r:2 Eb2:1 | D2:3 r:3 D2:2 F#2:1 A2:2 F#2:1", v=80)
    for k in range(4):
        bl.ecrire(Z + k, "r:3 C4:2 Bb3:1 r:3 D4:2 C4:1", v=58 - 3 * k)
    cls.ecrire(Z, "G3:12 | r:12 | r:12 | D4:12", v=68)
    ch.nuance("0:100 27.9:100 28:78 30:90 31.9:80 33.5:104 35:96 36:=84 40:96 43:100 44:90")
    vc.nuance("4:85 11:92 27.9:90 28:80 33.5:100 36:=100 48:100")
    tr.nuance("28:60 33.5:104 36:70")
    bn.nuance("0:92 4:100 7:92 9.5:108 12:94 20:100 36:=100 44:98 48:88")
    cl.nuance("12:98 17.5:110 20:96 36:=100 44:92")
    al.nuance("12:92 17.5:104 20:90 36:=92 41.5:104 44:90")
    cb.nuance("28:84 33.5:102 36:=92 44:90")
    m.chants = [(I, A1, "pas dans le noir", ["basson", "marimba"]), (A1, A2, "thème au basson", ["basson"]), (A2, B, "clarinette et altos", ["clarinette", "altos"]),
                (B, C, "Oscar", ["xylophone"]), (C, A3, "psaume", ["choeur", "violoncelles"]), (A3, Z, "tout l'orchestre", ["violoncelles", "clarinette", "basson"]),
                (Z, 48, "sortie", ["basson", "clarinette"])]
    m.frottement(28, 36, "psaume : retards et notes de passage du chœur")
    return m


if __name__ == "__main__":
    from preparer import preparer
    preparer(partition())
