"""Monde 6, Crypte de la Lune : ré mineur, 3/2, 69 à la blanche, 52 mesures.
C'est la valse de l'accueil, devenue marche funèbre et triomphale : même mélodie, même tonalité et presque la même vitesse
de chant (69 au lieu de 72), mais sur un ostinato de cordes en croches et une basse pointée. Les quatre accords d'orgue du
début sont ceux de l'accueil. Au milieu, le thème retourné (il descend au lieu de monter) devient une berceuse au violoncelle,
accompagnée par le clavecin de la valse. La dernière mesure est en ré majeur : la lune ; puis la boucle retombe en mineur.
Forme : orgue (4), première phrase aux cors (8), deuxième phrase aux violons et chœur (8), berceuse (8),
montée chromatique (8), thème entier à tout l'orchestre (16)."""
from commun import *
from instruments import *

VALSE1 = """A4:4 D5:4 F5:4 | D5:6 C5:2 Bb4:4 | G4:4 Bb4:4 D5:4 | C#5:8 A4:4, | A4:4 D5:4 F5:4 | A5:6 G5:2 F5:4 | E5:4 D5:2 E5:2 C#5:4 | D5:12,"""
VALSE2 = """F5:4 E5:2 F5:2 A5:4 | D6:6 C6:2 Bb5:4 | Bb5:4 A5:2 G5:2 D5:4 | E5:4 C#5:4 A4:4, | D5:4 F5:4 A5:4 | C6:6 Bb5:2 A5:4 | G5:4 F5:2 E5:2 C#5:4 | D5:12,"""
GI = "Dm | Bb | Gm | A"
G1 = "Dm | Bb | Gm | A | Dm/F | F | Gm6:8 A7:4 | Dm"
G2 = "Dm | Bb | Gm | A7/C# | Dm | F/A | Gm6/Bb:8 A7:4 | Dm"
GC_ = "F | C/E | Dm | Bb/D | F/A | Gm | Bb | A7sus4 A7"
GD = "Dm | Eb | C7/E | F | D7/F# | Gm | G#o7 | A7"
G3 = "Dm | Bb/D | Gm | A7/E | Dm/F | F | Gm6/Bb:8 A7:4 | Dm:8 F/A:4"
G4 = "Bb | Gm | Eb:8 Gm/D:4 | A7/C# | Dm | F | Gm6/Bb:8 A7:4 | D"


def partition():
    m = Morceau("monde6", "Crypte de la Lune", u=12, bpm=276, mesures=52, temps=4, rt=3.0, salle_db=-7.5)
    og, og2 = pupitre(m, "orgue", -23), pupitre(m, "orgue", -24, titre="orgue pédale", eq=[("eta", 500, 4)])
    co, tb_, tp = pupitre(m, "cors", -20), pupitre(m, "trombones", -26), pupitre(m, "trompettes", -21.5)
    tu = pupitre(m, "tuba", -24)
    v1l, v1 = pupitre(m, "violons", -16), pupitre(m, "violons vifs", -23)
    v2, alv = pupitre(m, "violons2", -26), pupitre(m, "altos vifs", -26)
    vcs = pupitre(m, "violoncelle solo", -18.5)
    ce, cb = pupitre(m, "celles vifs", -23), pupitre(m, "contrebasses vives", -21.5)
    ch = pupitre(m, "choeur", -23)
    vx = pupitre(m, "voix", -25)
    cl, ha, cel = pupitre(m, "clavecin", -27), pupitre(m, "harpe", -28), pupitre(m, "celesta", -29)
    hb = pupitre(m, "hautbois", -25)
    cls = pupitre(m, "cloches", -30)
    ti, pc = pupitre(m, "timbales", -24), pupitre(m, "percussions", -28)
    u = 12
    I, A, B, C, D, E1, E2 = 0, 4, 12, 20, 28, 36, 44
    sec_ = {I: grille(GI, u), A: grille(G1, u), B: grille(G2, u), C: grille(GC_, u), D: grille(GD, u), E1: grille(G3, u), E2: grille(G4, u)}
    m.accords = list(sec_.items())
    m.eq_finale = [("cloche", 330, -2, 1.6), ("eta", 3000, 3)]
    m.chants = [(I, A, "orgue", ["orgue"]), (A, B, "valse 1 aux cors", ["cors"]), (B, C, "valse 2 aux violons", ["violons", "voix"]),
                (C, D, "berceuse", ["violoncelle solo"]), (D, E1, "montée", ["cors", "trompettes", "violons"]),
                (E1, E2, "tout l'orchestre 1", ["violons", "cors", "trompettes"]), (E2, 52, "tout l'orchestre 2", ["violons", "trompettes", "voix"])]
    seul = lambda g: [x[0] for x in g]
    os_ = {a: conduire(seul(g), *r, 3) for (a, g), r in zip(sec_.items(), [("D4", "D5"), ("D4", "D5"), ("A3", "Bb4"), ("A3", "A4"), ("D4", "Eb5"), ("D4", "D5"), ("C4", "D5")])}
    ac = {a: conduire(seul(g), "D3", "D4", 3) for a, g in sec_.items()}

    O1 = [(q, 1, i, 9 if q % 4 == 0 else -5) for q, i in enumerate([0, 2, 1, 2, 0, 2, 1, 2, 0, 2, 1, 2])]
    O2 = [(q, 1, i, 9 if q % 4 == 0 else -5) for q, i in enumerate([2, 1, 0, 1, 2, 3, 2, 1, 2, 1, 0, 1])]
    O3 = [(q, 1, i, 9 if q % 4 == 0 else -5) for q, i in enumerate([0, 1, 2, 3, 2, 1, 0, 1, 2, 3, 2, 1])]

    def pointee(a, vel, mes=None, bas=("D2", "D2")):
        """basse pointée (longue-brève) sur la basse écrite, avec la quinte au troisième temps quand l'accord dure"""
        g = sec_[a]
        for k in range(int((g[-1][1] + g[-1][2]) // u)):
            if mes is not None and k not in mes:
                continue
            for pos, d, dv, haut in ((0, 3, 6, 0), (3, 1, -10, 0), (4, 3, 0, 0), (7, 1, -10, 0), (8, 2, 2, 1), (10, 2, -6, 0)):
                t = k * u + pos
                acc = next(x[0] for x in g if x[1] <= t < x[1] + x[2])
                n = acc.b("A2")
                if haut and acc.basse == acc.fond:
                    n = min((z for z in range(n - 7, n + 8) if z % 12 == acc.pcs[2]), key=lambda z: abs(z - h("A2")))
                ce.note(a * u + t, n, d, vel + dv, "" if d > 1 else ".")
                nb = n - 12 if n - 12 >= h("E1") else n
                cb.note(a * u + t, nb, d, vel + dv, "" if d > 1 else ".")

    # ---- l'orgue de l'accueil
    for k, (b, acc) in enumerate([("D2", "D3 F3 A3"), ("Bb2", "D3 F3 Bb3"), ("G2", "D3 G3 Bb3"), ("A2", "C#3 E3 A3")]):
        for n in acc.split():
            og.note((I + k) * u, n, u, 88)
            og.note((I + k) * u, h(n) + 12, u, 74)
        og2.note((I + k) * u, b, u, 88)
    figure(alv, I, sec_[I], os_[I], O1, 66, mesures=(2, 3)); figure(v2, I, sec_[I], os_[I], O1, 60, mesures=(3,))
    cls.ecrire(I, "D4:12 | r:12 | D4:12 | r:12", v=84)
    pointee(I, 70, (2, 3))
    ti.ecrire(I, "D3:4 r:8 | r:12 | r:4 r:4 D3:4 | A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1", v=70)
    pc.note(0, GC, 4, 70); pc.note(3 * u + 8, CYMBALE2, 4, 34)

    # ---- A : première phrase aux cors
    co.ecrire(A, VALSE1, v=104, octave=-1)
    figure(alv, A, sec_[A], os_[A], O1, 80)
    figure(v2, A, sec_[A], os_[A], O2, 76, mesures=(4, 5, 6, 7))
    pointee(A, 84)
    nappe(og, A, sec_[A], ac[A], 50)
    tb_.ecrire(A, "r:12 | r:12 | r:12 | A2+E3:8 G3:4 | D3+A3:12 | F3+C4:12 | D3+Bb3:8 C#3+G3:4 | D3+F3:12", v=80)
    ti.ecrire(A, """D3:3> r:4 A2:1 D3:4 | Bb2:4 r:8 | G2:4 r:3 G2:1 G2:4 | A2:4 r:4 A2:1 A2:1 A2:1 A2:1 |
                    F2:4 r:3 F2:1 F2:4 | F2:4 r:4 C3:2 C3:2 | G2:4 r:4 A2:1 A2:1 A2:1 A2:1 | D3:3> A2:1 D3:4 r:4""", v=80)
    v1.ecrire(A + 3, "r:4 E5:1 F5:1 E5:1 D5:1 C#5:2 E5:2 | r:12 | r:12 | r:12 | r:4 A5:1 G5:1 F5:1 E5:1 D5:2 E5:2", v=80)
    for k in range(8):
        pc.note((A + k) * u, GC, 4, 76 if k % 2 == 0 else 62)
    pc.note(A * u, CYMBALE, 12, 62)

    # ---- B : deuxième phrase, violons et voix
    v1l.ecrire(B, VALSE2, v=100)
    vx.ecrire(B, VALSE2, v=84, octave=-1)
    nappe(ch, B, sec_[B], ac[B], 78)
    figure(alv, B, sec_[B], os_[B], O3, 82)
    figure(v2, B, sec_[B], os_[B], O1, 78)
    pointee(B, 90)
    co.ecrire(B, """D4:8 F4:4 | F4:6 Eb4:2 D4:4 | D4:4 Bb3:4 G4:4 | G4:4 E4:4 C#4:4 | F4:4 D4:4 F4:4 | A4:6 G4:2 F4:4 | D4:8 E4:4 | F4:4 A3:4 D4:4""", v=84)
    ti.ecrire(B, """D3:3> r:4 A2:1 D3:4 | Bb2:4 r:3 F2:1 Bb2:4 | G2:4 r:3 G2:1 G2:4 | C#3:4 r:4 A2:1 A2:1 A2:1 A2:1 |
                    D3:3> r:4 A2:1 D3:4 | A2:4 r:3 A2:1 A2:4 | Bb2:4 r:4 A2:1 A2:1 A2:1 A2:1 | D3:4> A2:4 D3:4""", v=84)
    for k in range(8):
        pc.note((B + k) * u, GC, 4, 80 if k % 2 == 0 else 66)
    pc.note(B * u, CYMBALE, 12, 74); pc.note((B + 1) * u, CYMBALE2, 8, 56); pc.note((B + 5) * u, CYMBALE, 8, 66)
    og2.ecrire(B, "D2:12 | Bb2:12 | G2:12 | C#2:12 | D2:12 | A2:12 | Bb2:8 A2:4 | D2:12", v=66)

    # ---- C : la berceuse, thème à l'envers, avec le clavecin de la valse
    vcs.ecrire(C, """F4:4 C4:4 A3:4 | C4:6 D4:2 E4:4 | F4:6 E4:2 D4:4 | Bb3:8 D4:4, | C4:4 F4:4 A4:4 | Bb4:6 A4:2 G4:4 | F4:4 G4:2 F4:2 D4:4 | D4:6 C#4:6,""", v=94)
    for acc, t, d in sec_[C]:
        cl.note(C * u + t, acc.b("D3"), 4, 84)
        cl.note(C * u + t, acc.b("D2"), 4, 72)
    figure(cl, C, sec_[C], os_[C], [(4, 3, (0, 1, 2), 0), (8, 3, (0, 1, 2), -8)], 66, mesures=range(7))
    figure(cl, C, sec_[C], os_[C], [(3, 3, (0, 1, 2), 0), (9, 3, (0, 1, 2), -4)], 64, mesures=(7,))
    figure(ha, C, sec_[C], ac[C], [(q, 1, i, 0 if q % 4 == 0 else -8) for q, i in enumerate([0, 1, 2, 3, 4, 5, 4, 3, 2, 3, 2, 1])], 76)
    cel.ecrire(C, "r:12 | r:4 G5:2 C6:2 E6:4 | r:12 | r:8 F6:2 D6:2 | r:12 | r:12 | r:8 Bb5:2 D6:2 | r:6 E6:2 C#6:2 A5:2", v=74)
    hb.ecrire(C + 4, "A5:6 G5:2 F5:4 | D5:8 Bb4:4 | D5:6 E5:2 F5:4 | E5:12,", v=78)
    v1.ecrire(C + 4, "C5:12 | D5:12 | Bb4:12 | D5:6 C#5:6", v=62)
    alv.ecrire(C + 4, "F4:12 | Bb3:8 D4:4 | D4:12 | A4:6 G4:6", v=60)
    cb.ecrire(C, "F2:12 | E2:12 | D2:12 | D2:12 | A1:12 | G1:12 | Bb1:12 | A1:12", v=70)
    ti.ecrire(C + 6, "r:12 | A2:2 r:2 A2:2 r:2 A2:1 A2:1 A2:1 A2:1", v=60)

    # ---- D : la montée. Basse chromatique de ré à la, la tête du thème passe de pupitre en pupitre
    co.ecrire(D, "A3:4 D4:4 F4:4 | Bb3:4 Eb4:4 G4:4 | C4:4 E4:4 G4:4 | F4:4 A4:4 C5:4 | A4:4 F#4:4 D4:4 | D4:4 G4:4 Bb4:4 | B3:4 D4:4 F4:4 | E4:4 C#4:4 E4:4", v=96)
    tp.ecrire(D + 2, "C5:4 Bb4:2 G4:2 Bb4:4 | C5:4 F5:4 A5:4 | r:12 | r:12 | F5:4 B4:4 D5:4 | E5:4 G5:4 A5:4", v=98)
    v1l.ecrire(D, "F5:12 | G5:8 Bb5:4 | r:12 | r:12 | C6:6> Bb5:2 A5:4 | Bb5:6 A5:2 G5:4 | F5:4 B5:4 D6:4 | C#6:8> A5:4,", v=100)
    figure(alv, D, sec_[D], os_[D], O1, 84)
    figure(v2, D, sec_[D], os_[D], O3, 80)
    BC = ["D", "Eb", "E", "F", "F#", "G", "G#", "A"]
    for k, n in enumerate(BC):
        g = f"{n}2"
        for pos, d, dv in ((0, 3, 6), (3, 1, -8), (4, 3, 0), (7, 1, -8), (8, 1, 4), (9, 1, -6), (10, 1, 0), (11, 1, -4)):
            ce.note((D + k) * u + pos, h(g) + (12 if pos >= 8 and k < 6 else 0), d, 90 + dv + k, "" if d > 1 else ".")
            cb.note((D + k) * u + pos, h(g) - (12 if k >= 2 else 0), d, 88 + dv + k, "" if d > 1 else ".")
        tu.note((D + k) * u, g, u, 82 + 2 * k)
    nappe(ch, D, sec_[D], conduire(seul(sec_[D]), "F3", "F4", 3), 80)
    nappe(tb_, D, sec_[D][2:], ac[D][2:], 84)
    ti.ecrire(D, """D3:4 r:8 | Eb3:4 r:8 | E3:4 r:4 E3:4 | F3:4 r:4 F3:2 F3:2 | F#3:4 r:4 F#3:2 F#3:2 | G3:4 r:2 G3:2 G3:2 G3:2 |
                    G#3:4 r:2 G#3:2 G#3:1 G#3:1 G#3:1 G#3:1 | A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1 A2:1""", v=84)
    for k in range(8):
        pc.note((D + k) * u, GC, 4, 66 + 3 * k)
        if k >= 4:
            pc.note((D + k) * u + 8, GC, 4, 60 + 3 * k)
    for q in range(8):
        pc.note((D + 7) * u + 4 + q, CLAIRE, 1, 40 + 7 * q)

    # ---- E : la valse entière, tout l'orchestre
    v1l.ecrire(E1, VALSE1, v=108); v1l.ecrire(E2, VALSE2, v=112)
    co.ecrire(E1, VALSE1, v=104, octave=-1)
    tp.ecrire(E1, """r:12 | r:12 | r:12 | r:8 A4:2. A4:1. A4:1. | D5:8 F5:4 | A5:6 G5:2 F5:4 | E5:4 D5:2 E5:2 C#5:4 | D5:8 F5:4""", v=98)
    tp.ecrire(E2, VALSE2.replace("D6:6 C6:2 Bb5:4", "D5:6 C5:2 Bb4:4").replace("C6:6 Bb5:2 A5:4", "C5:6 Bb4:2 A4:4").replace("Bb5:4 A5:2 G5:2 D5:4", "Bb4:4 A4:2 G4:2 D5:4"), v=100)
    vx.ecrire(E1, VALSE1, v=88); vx.ecrire(E2, VALSE2, v=96, octave=-1)
    co.ecrire(E2, """D4:4 F4:4 A4:4 | Bb4:6 A4:2 G4:4 | G4:8 Bb4:4 | C#5:4 A4:4 G4:4 | F4:4 A4:4 D5:4 | C5:6 D5:2 C5:4 | Bb4:8 G4:4 | F#4:4 A4:4 D5:4""", v=100)
    for a in (E1, E2):
        nappe(ch, a, sec_[a], ac[a], 92)
        nappe(tb_, a, sec_[a], ac[a], 90)
        nappe(tu, a, sec_[a], [(x.b("A2"),) for x in seul(sec_[a])], 88)
        nappe(og, a, sec_[a], os_[a], 78)
        figure(alv, a, sec_[a], os_[a], O1 if a == E1 else O3, 92)
        figure(v2, a, sec_[a], os_[a], O2 if a == E1 else O1, 90)
        pointee(a, 100, None if a == E1 else range(7))
        for acc, t, d in sec_[a]:
            og2.note(a * u + t, acc.b("A2") - (12 if acc.b("A2") - 12 >= h("C2") else 0), d, 84)
    ce.ecrire(E2 + 7, "D3:4 A2:4 D2:4", v=100); cb.ecrire(E2 + 7, "D2:4 A1:4 D2:4", v=100)
    ti.ecrire(E1, """D3:3> D3:1 r:3 A2:1 D3:4 | D3:4 r:3 D3:1 D3:4 | G2:4> r:3 D3:1 G2:4 | E3:4 r:4 A2:1 A2:1 A2:1 A2:1 |
                     F2:3> F2:1 r:3 F2:1 F2:4 | A2:4 r:3 A2:1 A2:4 | Bb2:4 r:4 A2:1 A2:1 A2:1 A2:1 | D3:4> r:3 A2:1 A2:1 A2:1 A2:1 A2:1""", v=96)
    ti.ecrire(E2, """Bb2:3> Bb2:1 r:3 F2:1 Bb2:4 | G2:4 r:3 D3:1 G2:4 | Eb3:4> r:4 D3:4 | C#3:4 r:4 A2:1 A2:1 A2:1 A2:1 |
                     D3:3> D3:1 r:3 A2:1 D3:4 | F2:4> r:3 C3:1 F2:4 | Bb2:4 r:4 A2:1 A2:1 A2:1 A2:1 | D3:4> A2:2 A2:2 D3:4""", v=100)
    for k in range(16):
        t = (E1 + k) * u
        pc.note(t, GC, 4, 96 if k % 2 == 0 else 80); pc.note(t + 8, GC, 4, 68)
        if k in (0, 4, 8, 9, 12, 13):
            pc.note(t, CYMBALE, 12, {0: 96, 4: 80, 8: 100, 9: 84, 12: 88, 13: 98}[k])
        if k in (3, 7, 11, 14):
            for q in range(4):
                pc.note(t + 8 + q, CLAIRE, 1, 56 + 10 * q)
    pc.note((E2 + 7) * u, CYMBALE, 12, 92)
    cls.ecrire(E1, "D4:12 | r:12 | D4:12 | r:12 | F4:12 | r:12 | r:12 | D4:12 | r:12 | D4:12 | r:12 | r:12 | D4:12 | r:12 | r:12 | D4:12", v=92)
    figure(cl, E2, sec_[E2], os_[E2], [(q, 1, i, 0 if q % 4 == 0 else -8) for q, i in enumerate([2, 1, 0, 1, 2, 3, 4, 3, 2, 1, 0, 1])], 84)
    cel.ecrire(E2 + 7, "r:4 F#5:1 A5:1 D6:1 F#6:1 A6:2 D7:2", v=84)
    ha.ecrire(E2 + 7, "D3:1 F#3:1 A3:1 D4:1 F#4:1 A4:1 D5:1 F#5:1 A5:4", v=90)

    # nuances
    og.nuance("0:96 3:104 4:=80 12:84 36:=88 44:92 49.5:110 51:100 52:90")
    og2.nuance("0:96 4:90 36:=92 49.5:108 52:88")
    co.nuance("4:106 9.3:124 11:108 12:=84 17.3:102 20:86 28:=84 35:114 36:=98 41.3:116 44:100 49.4:122 51:100 52:86")
    v1l.nuance("12:92 13.4:114 16:92 17.4:118 19.5:92 28:=84 35:120 36:=98 41.3:116 43:98 44:104 45.4:124 47:104 49.4:127 51.3:104 52:84")
    vx.nuance("12:86 13.4:106 16:88 17.4:112 20:84 36:=94 41.3:112 44:98 49.4:124 52:82")
    ch.nuance("12:82 17.4:104 20:80 28:=72 35:114 36:=92 41.3:110 44:98 49.4:122 51.5:100 52:80")
    vcs.nuance("20:92 21.5:104 23.5:92 25.5:118 27.5:94 28:90")
    tb_.nuance("4:88 12:84 30:=80 35:114 36:=88 44:94 49.4:116 52:84")
    tp.nuance("28:92 35:118 36:=90 41.3:112 44:94 49.4:116 52:88")
    tu.nuance("28:84 35:112 36:=92 49.4:114 52:86")
    alv.nuance("2:76 4:92 9.3:104 12:94 17.4:110 20:84 28:=80 35:114 36:=98 44:102 49.4:118 52:84")
    v2.nuance("3:74 4:90 9.3:104 12:92 17.4:110 20:84 28:=80 35:114 36:=98 44:102 49.4:118 52:84")
    ce.nuance("2:78 4:96 12:98 17.4:110 20:=90 28:=86 35:114 36:=102 49.4:120 52:90")
    cb.nuance("2:78 4:96 12:98 17.4:110 20:=84 28:=86 35:114 36:=102 49.4:120 52:90")
    v1.nuance("4:90 12:88 24:=76 25.5:96 28:80")
    hb.nuance("24:88 25.5:104 27.8:86")
    m.frottement(44, 45, "si bémol majeur avec la septième au chant (la5)")
    for a, f in ((0, .96), (3.5, .97), (4, 1), (19.2, 1), (19.9, .93), (20, .96), (27, .96), (27.8, .9), (28, 1), (35, 1.03), (35.8, .95), (36, 1), (49, 1), (49.4, .94), (50, .98), (51, .95), (51.9, .88), (52, .96)):
        m.tempo(a, f)
    return m


if __name__ == "__main__":
    from preparer import preparer
    preparer(partition())
