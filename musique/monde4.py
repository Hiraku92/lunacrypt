"""Monde 4, Jardin des ronces : si mineur, valse vénéneuse à 3/4, 150 à la noire, 96 mesures.
Le violon solo s'ouvre comme une fleur (saut de quinte), avec une « épine » (petit ornement au demi-ton) à chaque reprise, et
culmine sur un accord de do majeur qui n'a rien à faire là : c'est le poison.
Forme : harpe et célesta (8), thème au violon seul (16), thème au hautbois et guirlande du violon (16), éclosion en ré majeur (16),
les ronces, à deux temps contre trois (16), thème à tout l'orchestre (16), la fleur se referme (8)."""
from commun import *
from instruments import *

THEME = """B4:1 F#5:2 | G5:0.5 F#5:0.5 D5:1 C#5:1 | D5:3 | B4:1 D5:1 G5:1 | F#5:2> E5:1 | G5:2 E5:1 | C#5:2 E5:1 | A#4:3, |
           B4:1 F#5:2 | B5:0.5 A5:0.5 G5:1 F#5:1 | E5:1 G5:1 B5:1 | C6:2> G5:1 | F#5:2 D5:1 | E5:1 C#5:1 A#4:1 | B4:3 | """
GA = "Bm | Bm | G | G/B | Em | Em/G | F#7 | F#7 | Bm/D | B7/D# | Em | C | Bm/F# | F#7 | Bm | Bm"
GA3 = "Bm | Bm | G | G/B | Em | Em/G | F#7 | F#7 | Bm/D | B7/D# | Em | C | Bm/F# | F#7 | G | G"
GB = "D | D/A | A7/C# | A7/E | Bm | Bm/A | G | Gm/Bb | D | D/F# | Bb | Bb/D | Em7 | A7 | F#7/A# | F#7"
GC_ = "Bm | Bm | C/G | C/G | Bm | Bm | D#o7/C | D#o7/C | Em | Em | F/C | F/C | C#o7 | C#o7 | F#7sus4 | F#7"
GI = "Bm | Bm | Em | Em/G | Bm/F# | Bm | F#7 | F#7/A#"
GZ = "Em6 | Em6/G | Bm/F# | Bm | C | C/G | F#7 | F#7/A#"


def partition():
    m = Morceau("monde4", "Jardin des ronces", u=3, bpm=150, mesures=96, temps=3, rt=2.3, salle_db=-8.5)
    vs = pupitre(m, "violon solo", -20)
    hb = pupitre(m, "hautbois", -22)
    fl = pupitre(m, "flute", -26)
    v1, v1l = pupitre(m, "violons vifs", -20), pupitre(m, "violons", -18.5)
    v2, al = pupitre(m, "violons2 lents", -28), pupitre(m, "altos", -28)
    alv = pupitre(m, "altos vifs", -28)
    vc = pupitre(m, "violoncelles", -24.5)
    pz, pb = pupitre(m, "pizz", -28), pupitre(m, "pizz basses", -24)
    cb = pupitre(m, "contrebasses", -28)
    ha, ce = pupitre(m, "harpe", -24), pupitre(m, "celesta", -26)
    co = pupitre(m, "cors", -26)
    tr = pupitre(m, "tremolo", -31)
    tb, pc = pupitre(m, "timbales", -27), pupitre(m, "percussions", -31)
    u = 3
    I, A1, A2, B, C, A3, Z = 0, 8, 24, 40, 56, 72, 88
    gi, ga, gb, gc, ga3, gz = (grille(g, u) for g in (GI, GA, GB, GC_, GA3, GZ))
    m.accords = [(I, gi), (A1, ga), (A2, ga), (B, gb), (C, gc), (A3, ga3), (Z, gz)]
    m.eq_finale = [("cloche", 350, -1.5, 1.6), ("eta", 3500, 2)]
    m.chants = [(I, A1, "harpe et célesta", ["celesta", "harpe"]), (A1, A2, "violon solo", ["violon solo"]), (A2, B, "hautbois + guirlande", ["hautbois", "violon solo"]),
                (B, C, "éclosion", ["violons"]), (C, A3, "ronces", ["hautbois", "violon solo", "celesta"]), (A3, Z, "tout l'orchestre", ["violons vifs", "hautbois"]),
                (Z, 96, "la fleur se referme", ["violon solo", "celesta"])]
    seul = lambda g: [x[0] for x in g]
    sec_ = {I: gi, A1: ga, A2: ga, B: gb, C: gc, A3: ga3, Z: gz}
    # registre différent à chaque section, pour qu'aucune note tenue ne s'installe d'un bout à l'autre
    RH = {I: ("F#3", "G5"), A1: ("D3", "D5"), A2: ("B3", "B5"), B: ("A3", "A5"), C: ("E3", "E5"), A3: ("F#3", "G5"), Z: ("D3", "D5")}
    RP = {I: ("D4", "D5"), A1: ("A3", "B4"), A2: ("D4", "D5"), B: ("F#3", "G4"), C: ("E4", "E5"), A3: ("B3", "C5"), Z: ("G3", "G4")}
    H = {a: conduire(seul(g), *RH[a], 4) for a, g in sec_.items()}                          # harpe
    P_ = {a: conduire(seul(g), *RP[a], 3) for a, g in sec_.items()}                         # pizz, violons 2 et altos

    # ---- la harpe : vague de croches, dessin différent selon la section
    ONDE = [(0, 0.5, 0, 2), (0.5, 0.5, 1, -8), (1, 0.5, 2, -2), (1.5, 0.5, 3, -4), (2, 0.5, 2, -5), (2.5, 0.5, 1, -9)]
    ONDE2 = [(0, 0.5, 0, 2), (0.5, 0.5, 2, -8), (1, 0.5, 1, -4), (1.5, 0.5, 3, -2), (2, 0.5, 2, -6), (2.5, 0.5, 4, -4)]
    PLAQUE = [(1, 1, (1, 2, 3), 0), (2, 1, (1, 2, 3), -8)]
    figure(ha, I, gi, H[I], ONDE, 86)
    figure(ha, A1, ga, H[A1], ONDE, 66, mesures=[0, 1, 2, 4, 5, 6, 8, 9, 10, 11, 12, 13])
    figure(ha, A1, ga, H[A1], ONDE2, 68, mesures=[3, 7, 14, 15])
    figure(ha, A2, ga, H[A2], PLAQUE, 66)
    figure(ha, B, gb, H[B], [(q / 2, 0.5, q, -3 * (q % 2)) for q in range(6)], 74)       # grandes montées de l'éclosion
    figure(ha, C, gc, H[C], [(0, 1, (0, 2), 4), (2, 1, (1, 3), 0)], 72, mesures=range(0, 16, 2))
    figure(ha, C, gc, H[C], [(1, 1, (0, 3), 0)], 72, mesures=range(1, 16, 2))
    figure(ha, A3, ga3, H[A3], ONDE2, 78)
    figure(ha, Z, gz, H[Z], ONDE, 70, mesures=range(0, 6))
    figure(ha, Z, gz, H[Z], [(0, 1.5, 0, 0), (1.5, 1.5, 2, -4)], 64, mesures=(6, 7))
    for a, g in sec_.items():                                                              # basse de la harpe
        for acc, t, d in g:
            ha.note(a * u + t, acc.b("E2"), 3, 72 if a in (I, A1, Z) else 80)

    # ---- basse en pizzicato
    LA = """B1:2 r:1 | F#2:2 r:1 | G2:2 D2:1 | B1:2 r:1 | E2:2 r:1 | G2:2 E2:1 | F#2:2 r:1 | F#2:2 E2:1 |
            D2:2 r:1 | D#2:2 r:1 | E2:2 G2:1 | C2:2 E2:1 | F#2:2 r:1 | F#2:2 A#1:1 | B1:2 F#2:1 | B1:2 r:1"""
    pb.ecrire(I, "B1:2 r:1 | F#2:2 r:1 | E2:2 r:1 | G2:2 r:1 | F#2:2 r:1 | B1:2 r:1 | F#2:2 r:1 | A#1:2 C#2:1", v=86)
    pb.ecrire(A1, LA, v=78)
    pb.ecrire(A2, LA, v=86)
    pb.ecrire(C, """B1:2 B2:2 F#2:2 | G2:2 E2:2 C2:2 | B1:2 B2:2 F#2:2 | C2:2 D#2:2 F#2:2 | E2:2 G2:2 B2:2 | C2:2 F2:2 A2:2 |
                    C#2:2 E2:2 G2:2 | F#2:3 | F#2:1 A#2:1 C#3:1""", v=88)
    pb.ecrire(A3, LA.replace("B1:2 F#2:1 | B1:2 r:1", "G2:2 D2:1 | G2:2 D2:1"), v=92)
    pb.ecrire(Z, "E2:2 r:1 | G2:2 r:1 | F#2:2 r:1 | B1:2 r:1 | C2:2 r:1 | G2:2 r:1 | F#2:2 r:1 | A#1:2 C#2:1", v=76)

    # ---- introduction
    ce.ecrire(I, """F#5:0.5 G5:0.5 F#5:2 | B5:1.5 F#5:0.5 D5:1 | G5:0.5 A5:0.5 G5:2 | B5:1.5 G5:0.5 E5:1 |
                    F#5:0.5 G5:0.5 F#5:2 | D6:1.5 B5:0.5 F#5:1 | C#6:0.5 D6:0.5 C#6:1 A#5:1 | E6:1 C#6:1 A#5:1""", v=92)
    al.ecrire(I + 4, "D4:3 | F#4:3 | E4:3 | C#4:3", v=58)

    # ---- A1 : violon seul
    vs.ecrire(A1, THEME + "r:2 A#4:1", v=88)
    figure(pz, A1, ga, P_[A1], [(1, 1, (0, 1, 2), 0), (2, 1, (0, 1, 2), -10)], 70, mesures=range(15))
    vc.ecrire(A1 + 8, "D4:3 | B3:3 | G3:2 A3:1 | G3:1 E3:1 C3:1 | D3:2 F#3:1 | E3:2 C#3:1 | D3:2 C#3:1 | B2:3", v=72)
    ce.ecrire(A1, "r:3 | r:3 | r:1 B5:0.5 D6:0.5 G6:1 | r:3 | r:3 | r:3 | r:3 | r:1 C#6:0.5 E6:0.5 F#6:1 | r:3 | r:3 | r:3 | r:3 | r:3 | r:3 | r:1 F#6:0.5 G6:0.5 F#6:1 | D6:1 B5:1 r:1", v=66)

    # ---- A2 : hautbois, guirlande du violon
    hb.ecrire(A2, THEME + "r:3", v=88)
    vs.ecrire(A2, """r:1 D6:0.5 C#6:0.5 B5:1 | B5:3 | r:0.5 G5:0.5 B5:0.5 D6:0.5 G6:0.5 F#6:0.5 | E6:1 D6:1 B5:1 | B5:3 |
                     r:1 E6:0.5 F#6:0.5 G6:1 | F#6:1.5 E6:0.5 C#6:1 | r:0.5 F#5:0.5 A#5:0.5 C#6:0.5 E6:0.5 F#6:0.5 |
                     D6:1.5 C#6:0.5 B5:1 | F#6:2 A6:1 | G6:3 | E6:3 | D6:2 B5:1 | A#5:1 C#6:1 E6:1 | D6:1.5 C#6:0.5 B5:1 | F#5:1 G5:1 A5:1""", v=78)
    nappe(al, A2, ga, [(x[0], x[1]) for x in P_[A2]], 58)
    figure(alv, A2, ga, P_[A2], [(1, 1, (0, 1), 0, "."), (2, 1, (0, 1), -8, ".")], 66)
    vc.ecrire(A2, """B3:3 | F#3:2 A3:1 | G3:3 | D4:3 | E3:2 G3:1 | B3:3 | A#3:3 | C#4:2 E4:1 |
                     D4:3 | B3:3 | G3:2 A3:1 | G3:1 E3:1 C3:1 | D3:2 F#3:1 | E3:2 C#3:1 | D3:2 C#3:1 | B2:2 A2:1""", v=72)
    for k in range(16):
        pc.note((A2 + k) * u, TRIANGLE, 1, 40 if k % 4 else 56)

    # ---- B : éclosion
    EC = """A5:3 | D6:2 C#6:1 | E6:2 C#6:1 | A5:3, | F#6:2 E6:1 | D6:2 B5:1 | B5:2 C#6:1 | D6:2 Bb5:1 |
            A5:3 | F#5:1 A5:1 D6:1 | F6:3> | D6:2 Bb5:1 | G5:1 B5:1 E6:1 | C#6:2 A5:1 | F#5:1 A#5:1 C#6:1 | E6:2 C#6:1"""
    v1l.ecrire(B, EC, v=92)
    fl.ecrire(B, EC, v=80)
    CONTRE = """F#4:3 | F#4:2 A4:1 | G4:3 | C#4:1 E4:1 G4:1 | F#4:3 | D4:3 | D4:2 E4:1 | D4:3 |
                F#4:3 | D4:3 | D4:2 F4:1 | Bb3:3 | B3:2 D4:1 | E4:2 G4:1 | F#4:3 | E4:3"""
    co.ecrire(B, CONTRE, v=80)
    vc.ecrire(B, CONTRE, v=82)
    nappe(al, B, gb, [(x[0], x[1]) for x in P_[B]], 64)
    cb.ecrire(B, "D2:3 | A1:3 | C#2:3 | E2:3 | B1:3 | A1:3 | G1:3 | Bb1:3 | D2:3 | F#2:3 | Bb1:3 | D2:3 | E2:3 | A1:3 | A#1:3 | F#1:3", v=80)
    figure(alv, B, gb, P_[B], [(1, 1, (0, 1, 2), 0, "."), (2, 1, (0, 1, 2), -8, ".")], 68)
    vs.ecrire(B, """r:3 | r:3 | r:3 | r:0.5 E6:0.5 G6:0.5 F#6:0.5 E6:0.5 C#6:0.5 | r:3 | r:3 | r:3 | r:3 | r:0.5 D6:0.5 F#6:0.5 E6:0.5 D6:0.5 A5:0.5 | r:3 |
                    r:3 | r:0.5 F6:0.5 Bb6:0.5 A6:0.5 F6:0.5 D6:0.5 | r:3 | r:3 | r:3 | r:3""", v=76)
    for k in range(16):
        if k in (0, 4, 8, 10, 14):
            tb.note((B + k) * u, gb[k][0].b("E3"), 2, 78)
        pc.note((B + k) * u, TRIANGLE, 1, 58 if k % 4 == 0 else 38)
    ce.ecrire(B + 14, "r:0.5 A#5:0.5 C#6:0.5 E6:0.5 F#6:0.5 A#6:0.5 | C#7:1 A#6:1 F#6:1", v=74)

    # ---- C : les ronces (groupes de deux temps contre la mesure à trois)
    hb.ecrire(C, """D5:2 C#5:2 D5:2 | E5:2> D5:1 C5:1 G4:2 | F#5:2 E#5:2 F#5:2 | A5:2> G5:1 F#5:1 D#5:2 |
                    G5:2 F#5:2 G5:2 | A5:2> G5:1 F5:1 C5:2 | Bb5:2> A5:1 G5:1 E5:2 | F#5:1 G5:1 B5:1 | A#5:3,""", v=90)
    vs.ecrire(C, """r:4 F#6:0.5. G6:0.5. F#6:1. | r:4 G6:0.5. Ab6:0.5. G6:1. | r:4 F#6:0.5. G6:0.5. F#6:1. | r:4 A6:0.5. Bb6:0.5. A6:1. |
                    r:4 B6:0.5. C7:0.5. B6:1. | r:4 A6:0.5. Bb6:0.5. A6:1. | r:4 G6:0.5. Ab6:0.5. G6:1. | B5:1 C#6:1 E6:1 | F#6:1.5 E6:0.5 C#6:1""", v=82)
    EPINE = {0: "F#5 G5 F#5 B5 F#5 D5", 2: "G5 Ab5 G5 C6 G5 E5", 4: "F#5 G5 F#5 B5 F#5 D5", 6: "F#5 G5 F#5 C6 A5 D#5",
             8: "G5 A5 G5 B5 G5 E5", 10: "A5 Bb5 A5 C6 A5 F5", 12: "G5 Ab5 G5 Bb5 G5 E5", 14: "F#5 G5 F#5 B5 F#5 C#5", 15: "F#5 G5 F#5 A#5 F#5 C#5"}
    for k in range(16):
        n = EPINE.get(k) or EPINE[k - 1]
        n = n.split()
        if k % 2 and k < 14:
            n = n[3:] + n[:3]
        ce.ecrire(C + k, " ".join(f"{x}:0.5" for x in n), v=68 + (8 if k >= 12 else 0))
    HEM = [(0, 1, (0, 1, 2), 6), (2, 1, (0, 1, 2), 0), (4, 1, (0, 1, 2), 0)]
    figure(pz, C, gc, P_[C], HEM, 84, periode=6)
    figure(alv, C, gc, P_[C], [(1, 1, (0, 1), 0, "."), (3, 1, (0, 1), 0, "."), (5, 1, (0, 1), 0, ".")], 70, periode=6)
    dt = conduire(seul(gc), "B5", "A6", 2)
    nappe(tr, C, gc, dt, 60)
    vc.ecrire(C, "B2:6 | C3:6 | B2:6 | C3:6 | E3:6 | F3:6 | G3:6 | F#3:3 | F#3:3", v=74)
    for k in range(0, 14, 2):
        pc.note((C + k) * u + 4, CASTAGNETTE, 0.5, 58); pc.note((C + k) * u + 4.5, CASTAGNETTE, 0.5, 50); pc.note((C + k) * u + 5, CASTAGNETTE, 1, 66)
    tb.ecrire(C + 12, "C#3:3 | C#3:3 | F#3:1 F#3:1 F#3:1 | F#3:0.5 F#3:0.5 F#3:0.5 F#3:0.5 F#3:0.5 F#3:0.5", v=78)

    # ---- A3 : tout l'orchestre
    fin = "B5:3 | D5:1 E5:1 F#5:1"
    TH3 = THEME.rsplit("B4:3 |", 1)[0]
    v1.ecrire(A3, TH3 + fin, v=100)
    hb.ecrire(A3, TH3 + fin, v=90)
    fl.ecrire(A3, """r:1 D6:0.5 C#6:0.5 B5:1 | r:3 | r:0.5 G5:0.5 B5:0.5 D6:0.5 G6:0.5 F#6:0.5 | E6:1 D6:1 B5:1 | r:3 | r:1 E6:0.5 F#6:0.5 G6:1 | F#6:2 E6:1 |
                     r:0.5 F#5:0.5 A#5:0.5 C#6:0.5 E6:0.5 F#6:0.5 | D6:1.5 C#6:0.5 B5:1 | F#6:2 A6:1 | G6:3 | E6:0.5 G6:0.5 C7:1 G6:1 | D6:2 B5:1 | C#6:1 E6:1 F#6:1 | G6:3 | r:3""", v=84)
    CT3 = """D4:3 | F#4:2 A4:1 | G4:3 | D4:3 | E4:2 G4:1 | B4:3 | A#4:3 | C#4:2 E4:1 |
             D4:3 | F#4:2 A4:1 | G4:3 | E4:1 G4:1 C5:1 | D4:2 F#4:1 | E4:2 C#4:1 | D4:3 | B3:3"""
    co.ecrire(A3, CT3, v=90)
    vc.ecrire(A3, CT3.replace("B4:3", "B3:3").replace("A#4:3", "A#3:3").replace("C5:1", "C4:1"), v=88)
    nappe(v2, A3, ga3, [(x[1], x[2]) for x in P_[A3]], 72)
    figure(alv, A3, ga3, P_[A3], [(1, 1, (0, 1, 2), 4, "."), (2, 1, (0, 1, 2), -6, ".")], 84)
    cb.ecrire(A3, "B1:3 | F#1:3 | G1:3 | B1:3 | E2:3 | G2:3 | F#2:3 | F#2:2 E2:1 | D2:3 | D#2:3 | E2:3 | C2:3 | F#1:3 | F#1:3 | G1:3 | G1:3", v=86)
    for k in range(16):
        r = ga3[k][0].b("D3")
        if k % 2 == 0 or k in (7, 11, 13):
            tb.note((A3 + k) * u, r, 2, 86)
        if k in (7, 13):
            for q in range(4):
                tb.note((A3 + k) * u + 1 + q / 2, r, 0.5, 66 + 5 * q)
        pc.note((A3 + k) * u, TRIANGLE, 1, 60 if k % 4 == 0 else 42)
        pc.note((A3 + k) * u, GC, 1, 66 if k % 2 == 0 else 50)
    pc.note(A3 * u, CYMBALE, 6, 58); pc.note((A3 + 11) * u, CYMBALE, 6, 74)
    ce.ecrire(A3, """r:3 | r:3 | r:1 B5:0.5 D6:0.5 G6:1 | r:3 | r:3 | r:3 | r:3 | r:1 C#6:0.5 E6:0.5 F#6:1 | r:3 | r:3 | r:3 | C6:0.5 E6:0.5 G6:0.5 C7:0.5 G6:0.5 E6:0.5 |
                     r:3 | r:3 | B5:0.5 D6:0.5 G6:0.5 B6:0.5 G6:0.5 D6:0.5 | B5:1 G5:1 D5:1""", v=80)

    # ---- la fleur se referme
    vs.ecrire(Z, "G5:2 E5:1 | C#5:3, | F#5:2 D5:1 | B4:3, | E5:2 C5:1 | G4:3, | C#5:1 E5:1 F#5:1 | A#4:3,", v=82)
    ce.ecrire(Z, "r:3 | r:1 G6:0.5 E6:0.5 C#6:1 | r:3 | r:1 F#6:0.5 D6:0.5 B5:1 | r:3 | r:1 E6:0.5 C6:0.5 G5:1 | r:3 | r:1 C#6:0.5 E6:0.5 F#6:1", v=72)
    figure(pz, Z, gz, P_[Z], [(1, 1, (0, 1, 2), 0), (2, 1, (0, 1, 2), -10)], 66)
    vc.ecrire(Z, "B3:3 | B3:2 A#3:1 | B3:2 A3:1 | F#3:3 | G3:3 | E3:3 | F#3:3 | C#3:3", v=70)

    # nuances
    vs.nuance("0:92 8:92 12:106 13:96 16:90 19:114 22:92 24:88 34:104 40:88 56:=100 70:112 72:90 88:=100 94:82 96:88")
    hb.nuance("24:94 28:104 32:92 35:114 39:92 56:=88 64:98 70:114 72:=100 83:116 88:92")
    v1.nuance("72:98 76:108 80:98 83.5:120 88:96")
    v1l.nuance("40:88 45:112 48:94 50.5:118 52:104 56:98")
    fl.nuance("40:90 45:108 48:92 50.5:112 56:96 88:96")
    vc.nuance("0:88 24:=86 40:=92 50:108 56:=80 70:106 72:=100 88:84 96:76")
    co.nuance("40:88 50.5:108 56:92 72:96 83.5:116 88:92")
    al.nuance("0:80 24:88 40:92 50.5:106 56:92")
    alv.nuance("24:92 56:=84 70:110 72:=104 88:92")
    tr.nuance("56:62 64:84 70:112 72:80")
    cb.nuance("40:92 50.5:108 56:90 72:=104 88:92")
    v2.nuance("72:96 83.5:112 88:90")
    m.tempo(0, 1); m.tempo(83, 1); m.tempo(83.6, 0.93); m.tempo(85, 1); m.tempo(94, 1); m.tempo(95.7, 0.93); m.tempo(96, 1)
    return m


if __name__ == "__main__":
    from preparer import preparer
    preparer(partition())
