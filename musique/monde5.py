"""Monde 5, Opéra englouti : fa mineur, 12/8, 76 à la noire pointée, 40 mesures.
Un grand air d'opéra chanté sous l'eau : la voix (cor anglais, puis violon doublé d'un chœur lointain) commence par un
gruppetto, monte jusqu'à mi bémol et retombe par la sixte napolitaine. La harpe est l'eau ; la basse remonte par demi-tons.
Forme : prélude (4), air au cor anglais (8), air au violon et voix (8), la tempête : fa mineur, ré bémol mineur, la mineur (8),
le lustre au fond de l'eau (4), air à tout l'orchestre (8)."""
from commun import *
from instruments import *

AIR = """C5:5 Db5:1 C5:3 F5:3 | Ab5:5 G5:1 F5:5, Eb5:1 | Db5:5 Eb5:1 F5:3 Bb4:3 | Db5:2 C5:1 Bb4:2 C5:1 E5:3 G5:3, |
         C5:5 Db5:1 C5:3 Ab5:3 | C6:5> Eb6:1 Db6:3 Bb5:3 | Bb5:2 Ab5:1 Gb5:3 E5:3 G5:3 | F5:9, r:3"""
GA = "Fm | Db | Bbm | C7 | Fm/Ab | F7/A Bbm | Gb/Bb C7 | Fm"
GI = "Fm | Db/F | Bbm6/F | C7/E"
GB = "Fm | Fm/C | C#m | C#m/G# | Am | Am/C | Bbm/Db Eo7/Db | C7"
GC_ = "Db | Gb/Bb | Bbm | C7sus4 C7"


def partition():
    m = Morceau("monde5", "Opéra englouti", u=12, bpm=228, mesures=40, temps=3, rt=3.2, salle_db=-6.5)
    ca, vs = pupitre(m, "cor anglais", -20.5), pupitre(m, "violon solo", -20)
    vx, ch = pupitre(m, "voix", -23), pupitre(m, "choeur", -25)
    hb = pupitre(m, "hautbois", -25)
    v1l, v1 = pupitre(m, "violons", -16.5), pupitre(m, "violons vifs", -22)
    v2 = pupitre(m, "violons2", -27)
    al, alv = pupitre(m, "altos", -28), pupitre(m, "altos vifs", -26)
    vc, cb = pupitre(m, "violoncelles", -23), pupitre(m, "contrebasses", -22.5)
    tr, trg = pupitre(m, "tremolo", -27), pupitre(m, "tremolo graves", -29)
    pb = pupitre(m, "pizz basses", -22.5)
    ha, ce = pupitre(m, "harpe", -23), pupitre(m, "celesta", -27)
    og = pupitre(m, "orgue", -31)
    co, tb_, tu = pupitre(m, "cors", -25), pupitre(m, "trombones", -25), pupitre(m, "tuba", -25)
    ti, pc = pupitre(m, "timbales", -25), pupitre(m, "percussions", -29)
    u = 12
    I, A1, A2, B, C, A3 = 0, 4, 12, 20, 28, 32
    sec_ = {I: grille(GI, u), A1: grille(GA, u), A2: grille(GA, u), B: grille(GB, u), C: grille(GC_, u), A3: grille(GA, u)}
    m.accords = list(sec_.items())
    m.eq_finale = [("cloche", 330, -2, 1.6), ("eta", 3000, 4)]
    m.chants = [(I, A1, "prélude", ["cor anglais", "harpe"]), (A1, A2, "air au cor anglais", ["cor anglais"]), (A2, B, "air au violon et voix", ["violon solo", "voix"]),
                (B, C, "tempête", ["violoncelles", "violons vifs", "trombones"]), (C, A3, "le lustre", ["voix", "harpe"]), (A3, 40, "air, tout l'orchestre", ["violons", "voix"])]
    seul = lambda g: [x[0] for x in g]
    tout = sum((seul(g) for g in sec_.values()), [])
    dh, dc = conduire(tout, "C3", "Ab4", 4, boucle=True), conduire(tout, "Ab3", "Ab4", 3, boucle=True)
    H, D, k = {}, {}, 0
    for a, g in sec_.items():
        H[a], D[a] = dh[k:k + len(g)], dc[k:k + len(g)]
        k += len(g)

    # ---- la harpe : l'eau
    VAGUE = [(q, 1, i, dv) for q, (i, dv) in enumerate([(0, 4), (1, -8), (2, -4), (3, 0), (4, -4), (5, -2), (6, 2), (5, -6), (4, -8), (3, -4), (2, -8), (1, -10)])]
    VAGUE2 = [(q, 1, i, dv) for q, (i, dv) in enumerate([(0, 4), (2, -8), (1, -6), (3, 0), (2, -6), (4, -4), (3, 0), (5, -6), (4, -8), (2, -2), (3, -8), (1, -10)])]
    FLOTS = [(q / 2, 0.5, i, (4 if q % 6 == 0 else -6)) for q, i in enumerate([0, 1, 2, 3, 4, 5, 6, 5, 4, 5, 6, 7, 8, 7, 6, 5, 4, 5, 6, 5, 4, 3, 2, 1])]
    figure(ha, I, sec_[I], H[I], VAGUE, 80)
    figure(ha, A1, sec_[A1], H[A1], VAGUE, 74, mesures=(0, 1, 2, 4, 5, 6))
    figure(ha, A1, sec_[A1], H[A1], VAGUE2, 76, mesures=(3, 7))
    figure(ha, A2, sec_[A2], H[A2], VAGUE2, 76)
    figure(ha, C, sec_[C], H[C], FLOTS, 80)
    figure(ha, A3, sec_[A3], H[A3], FLOTS, 82)
    for a in (I, A1, A2, C, A3):
        for acc, t, d in sec_[a]:
            ha.note(a * u + t, acc.b("Eb2"), d, 84)
    ha.ecrire(B, "r:12 | r:12 | r:12 | r:12 | r:12 | r:12 | r:12 | C3:1 E3:1 G3:1 Bb3:1 C4:1 E4:1 G4:1 Bb4:1 C5:1 E5:1 G5:1 Bb5:1", v=84)

    # ---- prélude : l'orgue au loin, le cor anglais appelle
    nappe(og, I, sec_[I], D[I], 70)
    og.ecrire(I, "F3:12 | F3:12 | F3:12 | E3:12", v=62)
    ca.ecrire(I, "r:6 C4:2 Db4:1 C4:3 | F4:5 E4:1 F4:3 Ab4:3 | G4:6 F4:3 Db4:3 | C4:6, r:3 E4:2 G4:1", v=80)
    nappe(tr, I, sec_[I], [tuple(n + 12 for n in x[1:]) for x in D[I]], 54)
    pb.ecrire(I, "F2:3 r:3 C2:3 r:3 | F2:3 r:3 Db2:3 r:3 | F2:3 r:3 Bb1:3 r:3 | E2:3 r:3 C2:3 r:3", v=78)
    ti.ecrire(I, "F2:3 r:9 | r:12 | r:12 | r:6 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1", v=62)

    # ---- A1 : l'air au cor anglais (une octave plus bas)
    ca.ecrire(A1, AIR, v=92, octave=-1)
    LB = """F2:3 r:3 C2:3 r:3 | Db2:3 r:3 Ab2:3 r:3 | Bb1:3 r:3 F2:3 r:3 | C2:3 r:3 E2:3 G2:3 |
            Ab2:3 r:3 F2:3 r:3 | A1:3 r:3 Bb1:3 r:3 | Bb1:3 Db2:3 C2:3 E2:3 | F2:3 C2:3 F1:3 r:3"""
    pb.ecrire(A1, LB, v=82)
    al.ecrire(A1, "Ab3:12 | Ab3:12 | F3:12 | G3:12 | Ab3:12 | A3:6 Bb3:6 | Gb3:6 G3:6 | Ab3:12", v=60)
    nappe(og, A1, sec_[A1][4:], D[A1][4:], 56)
    ce.ecrire(A1, "r:12 | r:9 Ab5:1 Db6:1 F6:1 | r:12 | r:9 G5:1 C6:1 E6:1 | r:12 | r:12 | r:12 | r:3 F6:1 C6:1 Ab5:1 F5:6", v=66)
    vc.ecrire(A1 + 7, "r:3 C3:2 Db3:1 C3:3 F3:3", v=82)

    # ---- A2 : l'air au violon, la voix en écho dessous, accords répétés comme à l'opéra
    vs.ecrire(A2, AIR, v=94)
    vx.ecrire(A2, AIR, v=78, octave=-1)
    ca.ecrire(A2, """r:3 Ab4:2 G4:1 F4:3 Ab4:3 | r:3 F4:2 Ab4:1 Db5:3 Ab4:3 | F4:3 Db4:3 Bb3:3 F4:3 | G4:6 C5:3 Bb4:3 |
                     Ab4:6 F4:3 C4:3 | Eb4:6 F4:6 | Gb4:3 Db4:3 C4:6 | C4:3 F4:2 G4:1 Ab4:6""", v=76)
    POUM = [(p + q, 1, (0, 1, 2), (-2 if q == 1 else -8), ".") for p in (0, 3, 6, 9) for q in (1, 2)]
    figure(alv, A2, sec_[A2], [(x[0], x[1]) for x in D[A2]], [(a, b, (0, 1), d, e) for a, b, _, d, e in POUM], 74)
    figure(v2, A2, sec_[A2], [(x[1], x[2]) for x in D[A2]], [(a, b, (0, 1), d, e) for a, b, _, d, e in POUM], 72)
    pb.ecrire(A2, """F2:3 F2:3 C2:3 C2:3 | Db2:3 Db2:3 Ab2:3 F2:3 | Bb1:3 Bb1:3 F2:3 Db2:3 | C2:3 C2:3 E2:3 G2:3 |
                     Ab2:3 Ab2:3 F2:3 C2:3 | A1:3 C2:3 Bb1:3 F2:3 | Bb1:3 Db2:3 C2:3 E2:3 | F2:3 C2:3 F1:3 r:3""", v=86)
    vc.ecrire(A2, """F3:6 C3:6 | Db3:6 F3:6 | Bb2:6 Db3:6 | C3:6 Bb2:3 E3:3 | F3:6 C3:6 | C3:6 Db3:3 F3:3 | Db3:6 C3:6 | C3:3 F2:2 G2:1 Ab2:3 C3:3""", v=72)
    cb.ecrire(A2 + 4, "Ab1:12 | A1:6 Bb1:6 | Bb1:6 C2:6 | F1:12", v=70)
    ti.ecrire(A2 + 3, "C3:3 r:3 C3:1 C3:1 C3:1 C3:3 | r:12 | r:12 | r:6 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 | F2:3 r:3 F2:3 r:3", v=66)
    ce.ecrire(A2 + 1, "r:9 Ab5:1 Db6:1 F6:1 | r:12 | r:9 G5:1 C6:1 E6:1 | r:12 | r:12 | r:12 | r:3 F6:1 C6:1 Ab5:1 F5:6", v=62)

    # ---- B : la tempête. Le grave attaque, les violons répondent en tombant
    APPEL = {0: "F3:3> r:2 C3:1 F3:2 G3:1 Ab3:3>", 2: "C#3:3> r:2 G#2:1 C#3:2 D#3:1 E3:3>", 4: "A3:3> r:2 E3:1 A3:2 B3:1 C4:3>"}
    REP = {1: "C6:2> Bb5:1 Ab5:2 G5:1 F5:3 C5:3", 3: "E6:2> D#6:1 C#6:2 B5:1 G#5:3 E5:3", 5: "E6:2> D6:1 C6:2 B5:1 A5:3 E5:3"}
    for k, x in APPEL.items():
        vc.ecrire(B + k, x, v=104); tb_.ecrire(B + k, x, v=100)
        cb.ecrire(B + k, x.replace("F3", "F2").replace("C3:1", "C2:1").replace("G3", "G2").replace("Ab3", "Ab2") if k == 0 else
                  x.replace("C#3", "C#2").replace("G#2:1", "G#1:1").replace("D#3", "D#2").replace("E3", "E2") if k == 2 else
                  x.replace("A3", "A2").replace("E3", "E2").replace("B3", "B2").replace("C4", "C3"), v=92)
    for k, x in REP.items():
        v1.ecrire(B + k, x, v=106); hb.ecrire(B + k, x, v=92)
        g = sec_[B][k][0]
        for q in range(4):                                                     # basse qui gronde sous la réponse
            n = g.b("C2")
            cb.note((B + k) * u + 3 * q, n, 2, 88); cb.note((B + k) * u + 3 * q + 2, n, 1, 74)
            vc.note((B + k) * u + 3 * q, n + 12, 2, 88); vc.note((B + k) * u + 3 * q + 2, n + 12, 1, 74)
    haut = "Db6:3 Bb5:3 Db6:3 E6:3 | G6:3> E6:3 C6:3 Bb5:3,"
    v1.ecrire(B + 6, haut, v=110); hb.ecrire(B + 6, haut, v=96)
    vc.ecrire(B + 6, "Db3:3 F3:3 E3:3 G3:3 | C3:3 r:2 G2:1 C3:3 E3:3", v=100)
    tb_.ecrire(B + 6, "F3+Bb3:6 G3+Bb3:6 | G3+Bb3:6 E3+C4:6", v=96)
    cb.ecrire(B + 6, "Db2:6 Db2:6 | C2:3 C2:3 C2:3 C2:3", v=92)
    db = conduire(seul(sec_[B]), "C4", "C5", 3)
    REMOUS = [(q, 1, i, (8 if q % 3 == 0 else -6)) for q, i in enumerate([2, 0, 1] * 4)]
    figure(alv, B, sec_[B], db, REMOUS, 86)
    figure(v2, B, sec_[B], db, [(q, 1, i, (8 if q % 3 == 0 else -6)) for q, i in enumerate([0, 1, 2, 1, 2, 0] * 2)], 84)
    nappe(co, B, sec_[B], [(x[0], x[1]) for x in db], 86)
    nappe(tr, B, sec_[B], [tuple(n + 12 for n in x[1:]) for x in db], 78)
    nappe(tu, B, sec_[B], [(a.b("F2"),) for a in seul(sec_[B])], 88)
    ti.ecrire(B, """F2:3> r:3 F2:3 F2:1 F2:1 F2:1 | C3:3 r:3 C3:3 r:3 | C#3:3> r:3 C#3:3 C#3:1 C#3:1 C#3:1 | G#2:3 r:3 G#2:3 r:3 |
                    A2:3> r:3 A2:3 A2:1 A2:1 A2:1 | C3:3 r:3 C3:3 C3:3 | C#3:3 r:3 C#3:3 C#3:3 | C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1""", v=88)
    for k in range(8):
        t = (B + k) * u
        pc.note(t, GC, 3, 88 if k % 2 == 0 else 70); pc.note(t + 6, GC, 3, 66)
        if k in (0, 2, 4, 7):
            pc.note(t, CYMBALE, 9, 74 + 3 * k)

    # ---- C : le lustre au fond de l'eau
    vx.ecrire(C, "Ab4:6 F4:6 | Gb4:6 Db5:3 Eb5:3 | F5:6 Eb5:3 Db5:3 | C5:6 E5:6,", v=90)
    vs.ecrire(C, "r:6 r:3 F6:3 | Eb6:3 Db6:3 Bb5:6 | r:6 F5:3 Bb5:3 | G5:6 Bb5:3 G5:3", v=66)
    nappe(og, C, sec_[C], D[C], 70)
    nappe(ch, C, sec_[C], [(x[0], x[1]) for x in conduire(seul(sec_[C]), "F3", "Db4", 2)], 70)
    cb.ecrire(C, "Db2:12 | Bb1:12 | Bb1:12 | C2:12", v=78)
    vc.ecrire(C, "Db3:12 | Db3:12 | Db3:6 F3:6 | F3:6 E3:6", v=72)
    ce.ecrire(C, "F6:3 r:3 Db6:3 Ab5:3 | r:3 Gb6:3 r:3 Bb5:3 | F6:3 r:3 Db6:3 r:3 | r:3 G5:3 r:3 E6:3", v=74)
    ti.ecrire(C + 3, "r:6 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1", v=60)
    pc.note((C + 3) * u + 6, CYMBALE2, 6, 34)

    # ---- A3 : tout l'orchestre
    v1l.ecrire(A3, AIR, v=108)
    hb.ecrire(A3, AIR, v=94)
    vx.ecrire(A3, AIR, v=92, octave=-1)
    co.ecrire(A3, """Ab4:6 F4:3 Ab4:3 | Db5:6 Ab4:6 | F4:6 Db4:3 F4:3 | G4:6 Bb4:3 C5:3 |
                     Ab4:6 F4:3 C5:3 | C5:3 Eb5:3 Db5:3 F4:3 | Gb4:3 Db4:3 G4:3 Bb4:3 | Ab4:3 C4:2 Db4:1 C4:3 F4:3""", v=96)
    da = conduire(seul(sec_[A3]), "Eb3", "Ab4", 4)
    nappe(ch, A3, sec_[A3], da, 84)
    nappe(tb_, A3, sec_[A3], [x[:2] for x in da], 78)
    figure(alv, A3, sec_[A3], D[A3], POUM, 84)
    figure(v2, A3, sec_[A3], D[A3], [(a, b, c, d + 2, e) for a, b, c, d, e in POUM], 82)
    nappe(og, A3, sec_[A3], D[A3], 72)
    vc.ecrire(A3, """F3:3 C3:2 F3:1 Ab3:3 F3:3 | Db3:3 F3:2 Ab3:1 Db4:3 Ab3:3 | Bb2:3 F3:2 Bb3:1 Db4:3 Bb3:3 | C3:3 G3:2 Bb3:1 C4:3 Bb3:3 |
                     Ab2:3 F3:2 Ab3:1 C4:3 Ab3:3 | A2:3 Eb3:2 F3:1 Bb2:3 F3:3 | Bb2:3 Gb3:3 C3:3 Bb3:3 | F3:3 C3:2 Db3:1 C3:3 F2:3""", v=92)
    cb.ecrire(A3, "F2:6 F1:6 | Db2:12 | Bb1:12 | C2:6 E2:6 | Ab1:12 | A1:6 Bb1:6 | Bb1:6 C2:6 | F1:12", v=92)
    nappe(tu, A3, sec_[A3], [(a.b("F2"),) for a in seul(sec_[A3])], 82)
    ti.ecrire(A3, """F2:3> r:3 F2:3 r:3 | C#3:3 r:3 C#3:3 r:3 | Bb2:3 r:3 Bb2:3 Bb2:1 Bb2:1 Bb2:1 | C3:3 r:3 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 |
                     Ab2:3> r:3 Ab2:3 r:3 | A2:3 r:3 Bb2:3 Bb2:1 Bb2:1 Bb2:1 | Bb2:3 r:3 C3:1 C3:1 C3:1 C3:1 C3:1 C3:1 | F2:3> C3:3 F2:3 r:3""", v=88)
    for k in range(8):
        t = (A3 + k) * u
        pc.note(t, GC, 3, 84); pc.note(t + 6, GC, 3, 66)
        if k in (0, 2, 5):
            pc.note(t, CYMBALE, 9, {0: 84, 2: 60, 5: 92}[k])

    # nuances
    ca.nuance("0:88 4:92 5.5:104 7:92 9.4:116 11:90 12:=88 20:88")
    vs.nuance("12:94 13.5:108 15:94 17.4:120 19:92 28:=90 32:90")
    vx.nuance("12:88 13.5:100 15:88 17.4:112 19:86 28:=92 30:110 32:=98 33.5:110 35:98 37.4:122 39:92 40:80")
    v1l.nuance("32:98 33.5:112 35:100 37.4:124 39:100 40:82")
    hb.nuance("20:90 26:96 28:112 32:=94 37.4:114 40:84")
    v1.nuance("20:92 24:100 28:118")
    ch.nuance("28:78 30:96 32:=94 37.4:116 39:96 40:78")
    og.nuance("0:92 3:96 8:=74 12:80 28:=84 32:=92 37.4:106 39.3:92 40:86")
    tr.nuance("0:70 2:86 4:66 20:=78 27.7:116")
    al.nuance("4:80 9.4:104 12:82")
    alv.nuance("12:84 17.4:104 20:=90 27.7:114 32:=94 37.4:112 40:84")
    v2.nuance("12:84 17.4:104 20:=90 27.7:114 32:=94 37.4:112 40:84")
    vc.nuance("11:92 12:88 17.4:104 20:=98 27.7:114 28:=80 32:=96 37.4:114 40:90")
    cb.nuance("16:84 20:=94 27.7:112 28:=80 32:=94 37.4:112 40:82")
    co.nuance("20:84 27.7:112 32:=94 37.4:118 40:84")
    tb_.nuance("20:96 27.7:114 32:=84 37.4:106 40:78")
    tu.nuance("20:92 27.7:110 32:=88 37.4:108 40:80")
    for a, f in ((0, 1), (3.2, 1), (3.9, .95), (4, 1), (11.3, 1), (11.9, .96), (12, 1), (17, 1), (17.5, .95), (18, 1), (27, 1.03), (27.8, .96), (28, .97), (31, .97), (31.9, .92), (32, 1),
                 (37, 1), (37.5, .93), (38, 1), (39.2, 1), (39.9, .95), (40, 1)):
        m.tempo(a, f)
    return m


if __name__ == "__main__":
    from preparer import preparer
    preparer(partition())
