"""Boss des mondes 3 à 6 : mi mineur, 4/4, 152 à la noire, 80 mesures. Orchestre seul, aucune guitare.
Un motif grave obstiné (mi, sol, si bémol : le triton) porte un thème de cors découpé en 3+3+2 croches.
Au milieu, une vraie fugue à quatre entrées (altos, violons 2, violons 1, basses), puis le clavecin sur pédale de mi,
un grand chant désespéré aux violons et au chœur, et le thème à tout l'orchestre.
Forme : motif (8), thème (16), fugue (16), clavecin et pédale (8), chant (16), thème, tout l'orchestre (16)."""
from commun import *
from instruments import *

THEME1 = """B3:3 E4:3 F#4:2 | G4:5 F#4:1 E4:2 | C5:3 G4:3 E4:2 | A4:6 F4:2 | E4:3 A4:3 B4:2 | C5:5 B4:1 A4:2 | B4:3 A4:3 F#4:2 | D#4:6, F#4:2"""
THEME2 = """B4:3 E5:3 F#5:2 | G5:5 F#5:1 E5:2 | E5:3 G5:3 C6:2 | A5:5 G5:1 F#5:2 | B5:3 A5:3 G5:2 | A5:5 G5:1 F5:2 | D#5:3 F#5:3 A5:2 | G5:2 F#5:2 E5:4,"""
TROMP = THEME2.replace("C6:2", "C5:2").replace("B5:3 A5:3 G5:2", "D5:3 D5:3 B4:2")          # les trompettes ne montent pas au si
G1 = "Em | Em/G | C | F/A | Am | Am/C | B7 | B7/D#"
G2 = "Em | Em/G | C | D7/F# | G | F/A | B7 | Em"
GI = "Em | Em | Em | Em | Em | Em | F/E | B7/D#"
GF1 = "Em | F#ø:4 Em:2 B7:2 | Em:6 Am:2 | Em:4 F#7:4"
GF2 = "Bm | C#ø:4 Bm:2 F#7:2 | Bm:6 Em:2 | Bm:4 B7:4"
GC_ = "Em | Em | F/E | F/E | Em | Dm/E | F/E | B7"
GB = "C | D | Em | Em/G | C | D/F# | G | B7/D# | Am | Em/G | F | F/A | Em/B | F#ø/A | B7sus4 B7 | B7"

SUJET = "E4:2 B4:2 A4:1 G4:1 F#4:1 G4:1 | A4:2 F#4:1 G4:1 E4:2 D#4:2 | E4:1 F#4:1 G4:1 A4:1 B4:2 C5:2 | B4:1 A4:1 G4:1 F#4:1 E4:1 D4:1 C#4:2"
REPONSE = "B4:2 F#5:2 E5:1 D5:1 C#5:1 D5:1 | E5:2 C#5:1 D5:1 B4:2 A#4:2 | B4:1 C#5:1 D5:1 E5:1 F#5:2 G5:2 | F#5:1 E5:1 D5:1 C#5:1 B4:2 D#5:2"
CONTRE = "D4:3 C#4:1 B3:2 D4:2 | G4:4 F#4:2 E4:2 | D4:2 B3:2 D4:2 E4:2 | D4:4 F#4:2 A4:2"                       # contre-sujet, sur la réponse
CONTRE_MI = "G4:3 F#4:1 E4:2 G4:2 | C5:4 B4:2 A4:2 | G4:2 E4:2 G4:2 A4:2 | G4:4 A#4:4"                      # le même, sur le sujet en mi


def partition():
    m = Morceau("boss", "Boss des profondeurs", u=8, bpm=304, mesures=80, temps=2, rt=2.0, salle_db=-10)
    ce, cb = pupitre(m, "celles vifs", -22), pupitre(m, "contrebasses vives", -23)
    alv, v2, v1 = pupitre(m, "altos vifs", -23), pupitre(m, "violons2", -22.5), pupitre(m, "violons vifs", -18.5)
    v1l = pupitre(m, "violons", -17.5)
    co, tb_, tp = pupitre(m, "cors", -19.5), pupitre(m, "trombones", -23), pupitre(m, "trompettes", -21)
    tu = pupitre(m, "tuba", -26)
    bn, hb = pupitre(m, "basson", -26), pupitre(m, "hautbois", -25)
    ch, vx = pupitre(m, "choeur", -23), pupitre(m, "voix", -25)
    og, cl = pupitre(m, "orgue", -27), pupitre(m, "clavecin", -19.5)
    pz = pupitre(m, "pizz", -27)
    tr = pupitre(m, "tremolo", -28)
    ti, pc = pupitre(m, "timbales", -22.5), pupitre(m, "percussions", -24.5)
    u = 8
    I, A1, A2, F, C, B, T1, T2 = 0, 8, 16, 24, 40, 48, 64, 72
    gf = grille(" | ".join([GF1, GF2, GF1, GF2]), u)
    sec_ = {I: grille(GI, u), A1: grille(G1, u), A2: grille(G2, u), F: gf, C: grille(GC_, u), B: grille(GB, u), T1: grille(G1, u), T2: grille(G2, u)}
    m.accords = list(sec_.items())
    m.eq_finale = [("cloche", 330, -1.5, 1.6), ("eta", 3000, 2.5)]
    m.chants = [(I, A1, "motif", ["celles vifs", "contrebasses vives", "cors"]), (A1, A2, "thème aux cors", ["cors"]), (A2, F, "thème aux trompettes", ["trompettes", "violons vifs"]),
                (F, F + 4, "fugue, altos", ["altos vifs"]), (F + 4, F + 8, "fugue, violons 2", ["violons2"]), (F + 8, F + 12, "fugue, violons 1", ["violons vifs"]),
                (F + 12, C, "fugue, basses", ["celles vifs", "contrebasses vives", "trombones", "basson"]), (C, B, "clavecin", ["clavecin"]), (B, T1, "chant", ["violons", "voix"]),
                (T1, 80, "tout l'orchestre", ["trompettes", "violons vifs", "cors"])]
    seul = lambda g: [x[0] for x in g]

    # ---- le motif obstiné : exact sur mi mineur, transposé sur les notes de l'accord ailleurs
    MOTIF = ["E2 E2 G2 E2 E2 Bb2 A2 G2", "E2 E2 G2 A2 B2 A2 G2 F#2"]

    def grave(a, vel, mes=None, moitie=False):
        g = sec_[a]
        n = int((g[-1][1] + g[-1][2]) // u)
        for k in range(n):
            if mes is not None and k not in mes:
                continue
            acc = g[_place(g, k * u)][0]
            if acc.texte == "Em":
                L = [h(x) for x in MOTIF[k % 2].split()]
            else:
                r = acc.b("G2" if acc.basse in (7, 8, 9) else "D2")
                r = r if r >= h("D2") or acc.basse in (0, 2) else r + 12
                haut = [z for z in range(r + 1, r + 13) if z % 12 in acc.pcs]
                x, y = haut[0], haut[1 % len(haut)]
                L = [r, r, x, r, y, r, x, r] if k % 2 == 0 else [r, r, x, r, r, y, x, y]
            for q, z in enumerate(L):
                dv = {0: 10, 3: 2, 6: 6}.get(q, -6)
                if moitie and q in (1, 4, 7):
                    continue
                ce.note((a + k) * u + q, z + (12 if z < h("C2") else 0), 1, vel + dv, ".")
                b = z - 12 if z - 12 >= h("D1") else z
                cb.note((a + k) * u + q, b, 1, vel + dv, ".")

    def _place(g, t):
        return next(i for i, (_, x, d) in enumerate(g) if x - 1e-9 <= t < x + d - 1e-9)

    def coups(a, n, motif, inst, vel, disp):
        """accords brefs des cuivres ou des cordes sur un rythme donné"""
        for k in range(n):
            for pos, d, dv in motif[k % len(motif)]:
                for z in disp[_place(sec_[a], k * u + pos)]:
                    inst.note((a + k) * u + pos, z, d, vel + dv, "." if d <= 1 else "-")

    def batterie(a, n, vel, plein=False, breaks=()):
        for k in range(n):
            t = (a + k) * u
            pc.note(t, GC, 2, vel + 8); pc.note(t + 3, GC, 1, vel - 8); pc.note(t + 6 if k % 2 else t + 5, GC, 1, vel - 4)
            if plein:
                pc.note(t + 2, CLAIRE, 1, vel - 8); pc.note(t + 6, CLAIRE, 1, vel - 2)
                if k % 4 == 1:
                    pc.note(t + 7, CLAIRE, 0.5, vel - 24); pc.note(t + 7.5, CLAIRE, 0.5, vel - 20)
            if k in breaks:
                for q in range(8):
                    pc.note(t + 4 + q / 2, CLAIRE, 0.5, vel - 30 + 4 * q)

    # ---- motif nu, puis l'orchestre s'éveille
    grave(I, 104, mes=range(7))
    ce.ecrire(I + 7, "D#2:1. D#2:1. F#2:1. D#2:1. B2:1. A2:1. F#2:1. D#2:1.", v=100); cb.ecrire(I + 7, "D#2:1. D#2:1. F#2:1. D#2:1. B1:1. B1:1. B1:1. B1:1.", v=100)
    ti.ecrire(I, """E3:2> r:6 | r:8 | E3:2> r:4 B2:1 B2:1 | r:8 | E3:3 E3:3 E3:2 | r:4 B2:1 B2:1 B2:1 B2:1 | E3:3 E3:3 E3:2 | B2:1 B2:1 B2:1 B2:1 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5""", v=88)
    co.ecrire(I + 2, "r:8 | r:4 B3:3- C4:1 | B3:6, r:2 | r:3 B3:3- C4:2 | F4:3- C4:3- A3:2- | B3:3 D#4:3 F#4:2", v=94)
    pc.note(0, CYMBALE, 8, 84); pc.note(4 * u, CYMBALE, 8, 66)
    batterie(I + 4, 4, 74, breaks=(3,))
    og.ecrire(I, "E3+B3+E4:32", v=74)
    tr.ecrire(I + 4, "B4+E5:8 | B4+G5:8 | C5+F5:8 | B4+F#5:8", v=76)
    bn.ecrire(I + 4, "E3:1. E3:1. G3:1. E3:1. E3:1. Bb3:1. A3:1. G3:1. | E3:1. E3:1. G3:1. A3:1. B3:1. A3:1. G3:1. F#3:1. | F3:3- A3:3- C4:2- | B3:3- A3:3- F#3:2-", v=88)

    # ---- A1 : le thème aux cors
    grave(A1, 90)
    co.ecrire(A1, THEME1, v=106)
    tb_.ecrire(A1, "r:8 | E3+B3:3- r:5 | r:8 | F3+C4:3- r:3 F3+C4:2- | r:8 | A2+E3:3- r:3 A3+E3:2- | r:8 | B2+F#3:3 B2+F#3:3 A3+D#3:2", v=88)
    d1 = conduire(seul(sec_[A1]), "E4", "F#5", 3)
    figure(v2, A1, sec_[A1], d1, [(q, 1, i, 6 if q in (0, 3, 6) else -8, ".") for q, i in enumerate([0, 2, 1, 0, 2, 1, 2, 1])], 80)
    figure(alv, A1, sec_[A1], [tuple(z - 12 for z in x) for x in d1], [(q, 1, i, 6 if q in (0, 3, 6) else -8, ".") for q, i in enumerate([2, 1, 0, 2, 1, 0, 1, 0])], 80)
    v1.ecrire(A1 + 3, "r:4 C6:1 A5:1 F5:1 C5:1 | r:8 | r:8 | r:4 F#5:1 A5:1 B5:1 A5:1 | F#5:1 D#5:1 F#5:1 A5:1 B5:2- r:2", v=92)
    ti.ecrire(A1, "E3:3 E3:3 E3:2 | E3:2 r:6 | C3:3 C3:3 C3:2 | A2:2 r:6 | A2:3 A2:3 A2:2 | C3:2 r:6 | B2:3 B2:3 B2:2 | B2:2 r:2 B2:1 B2:1 B2:1 B2:1", v=86)
    batterie(A1, 8, 78, breaks=(7,))
    pc.note(A1 * u, CYMBALE, 8, 88)

    # ---- A2 : trompettes et violons
    grave(A2, 96)
    tp.ecrire(A2, TROMP, v=104)
    v1.ecrire(A2, THEME2, v=104)
    hb.ecrire(A2, THEME2, v=92)
    co.ecrire(A2, "G3:3 B3:3 A3:2 | B3:6 G3:2 | G3:3 C4:3 E4:2 | D4:6 A3:2 | D4:3 B3:3 B3:2 | C4:6 A3:2 | B3:3 D#4:3 F#4:2 | E4:4 B3:4", v=96)
    d2 = conduire(seul(sec_[A2]), "G4", "G5", 3)
    figure(v2, A2, sec_[A2], [tuple(z - 12 if z > 76 else z for z in x) for x in d2], [(q, 1, i, 6 if q in (0, 3, 6) else -8, ".") for q, i in enumerate([0, 1, 2, 0, 1, 2, 1, 2])], 84)
    figure(alv, A2, sec_[A2], [tuple(z - 12 for z in x) for x in d2], [(q, 1, i, 6 if q in (0, 3, 6) else -8, ".") for q, i in enumerate([2, 0, 1, 2, 0, 1, 0, 1])], 84)
    nappe(ch, A2, sec_[A2], conduire(seul(sec_[A2]), "D3", "E4", 3), 80)
    CUI = [[(0, 2, 6)], [(3, 1, 0), (6, 2, 4)]]
    d3 = conduire(seul(sec_[A2]), "A2", "G3", 2)
    coups(A2, 8, CUI, tb_, 92, d3)
    ti.ecrire(A2, "E3:3 E3:3 E3:2 | E3:2 r:4 B2:1 B2:1 | C3:3 C3:3 C3:2 | D3:2 r:4 D3:1 D3:1 | G2:3 G2:3 G2:2 | A2:2 r:4 A2:1 A2:1 | B2:3 B2:3 B2:2 | E3:2 r:2 E3:2 r:2", v=90)
    batterie(A2, 8, 84, plein=True, breaks=(7,))
    pc.note(A2 * u, CYMBALE, 8, 92); pc.note((A2 + 4) * u, CYMBALE2, 8, 78)

    # ---- F : la fugue
    alv.ecrire(F, SUJET, v=106)
    v2.ecrire(F + 4, REPONSE, v=106); alv.ecrire(F + 4, CONTRE, v=88)
    v1.ecrire(F + 8, SUJET, v=108, octave=1); v2.ecrire(F + 8, CONTRE_MI, v=84)
    alv.ecrire(F + 8, "B3:6 B3:2 | E4:6 F#4:2 | B3:6 E4:2 | E4:4 F#4:4", v=84)
    ce.ecrire(F + 12, REPONSE, v=112, octave=-2); cb.ecrire(F + 12, REPONSE, v=110, octave=-3)
    tb_.ecrire(F + 12, REPONSE, v=100, octave=-2); bn.ecrire(F + 12, REPONSE, v=100, octave=-2)
    v1.ecrire(F + 12, CONTRE, v=98, octave=1)
    v2.ecrire(F + 12, "F#4:6 F#4:2 | B4:4 F#4:4 | F#4:6 B4:2 | F#4:4 F#4:4", v=88)
    alv.ecrire(F + 12, "B3:6 B3:2 | G4:4 D4:2 C#4:2 | D4:6 G3:2 | B3:4 A3:4", v=88)
    # basses légères sous les entrées du haut : elles marquent les temps
    ce.ecrire(F + 2, "E3:2. r:2 G3:2. A3:2. | E3:2. r:2 F#3:2. r:2", v=80)
    ce.ecrire(F + 4, "B2:2. r:2 B2:2. r:2 | C#3:2. r:2 D3:2. F#2:2. | B2:2. r:2 D3:2. E3:2. | B2:2. r:2 B2:2. D#3:2.", v=84)
    ce.ecrire(F + 8, "E3:2. E2:2. E3:2. E2:2. | A2:2. A2:2. G2:2. B2:2. | E2:2. G2:2. E2:2. A2:2. | B2:2. G2:2. F#2:2. A#2:2.", v=90)
    cb.ecrire(F + 8, "E2:4- r:4 | A1:4- G1:2. B1:2. | E2:4- r:2 A1:2. | B1:4- F#1:4-", v=84)
    ti.ecrire(F, "E3:2> r:6 | r:8 | r:8 | r:6 F#3:1 F#3:1 | B2:2 r:6 | r:8 | r:8 | B2:1 B2:1 r:4 B2:1 B2:1 | E3:2> r:4 B2:1 B2:1 | r:8 | E3:2 r:6 | F#3:1 F#3:1 r:2 F#3:1 F#3:1 F#3:1 F#3:1", v=84)
    ti.ecrire(F + 12, "B2:2> r:2 B2:2 r:2 | r:6 F#3:2 | B2:2 r:2 B2:2 r:2 | B2:1 B2:1 B2:1 B2:1 B2:1 B2:1 B2:1 B2:1", v=94)
    figure(pz, F, sec_[F], conduire(seul(sec_[F]), "B3", "E5", 3), [(0, 1, (0, 1, 2), 6), (3, 1, (0, 1, 2), -4), (6, 1, (0, 1, 2), 0)], 82, mesures=range(8))
    d5 = conduire(seul(sec_[F]), "F#3", "F#4", 3)
    for k in range(12, 16):
        for pos in (0, 3, 6):
            t = k * u + pos
            for z in d5[_place(sec_[F], t)]:
                co.note(F * u + t, z, 2, 96, "-")
    for k in range(8):
        pc.note((F + k) * u, GC, 2, 66); pc.note((F + k) * u + 6, TAMBOURIN, 1, 46)
    batterie(F + 8, 4, 76); batterie(F + 12, 4, 84, plein=True, breaks=(3,))
    pc.note((F + 12) * u, CYMBALE, 8, 90)

    # ---- C : clavecin sur pédale de mi, chœur qui murmure en 3+3+2
    cl.ecrire(C, """E5:0.5 F#5:0.5 G5:0.5 F#5:0.5 E5:1 B4:1 E5:0.5 F#5:0.5 G5:0.5 A5:0.5 B5:1 G5:1 | A5:0.5 G5:0.5 F#5:0.5 E5:0.5 D#5:1 F#5:1 E5:1 B4:1 G4:1 B4:1 |
                    F5:0.5 G5:0.5 A5:0.5 G5:0.5 F5:1 C5:1 F5:0.5 G5:0.5 A5:0.5 B5:0.5 C6:1 A5:1 | B5:0.5 A5:0.5 G5:0.5 F5:0.5 E5:1 G5:1 F5:1 C5:1 A4:1 C5:1 |
                    E5:0.5 F#5:0.5 G5:0.5 F#5:0.5 E5:1 B4:1 G5:0.5 A5:0.5 B5:0.5 A5:0.5 G5:1 E5:1 | D5:0.5 E5:0.5 F5:0.5 E5:0.5 D5:1 A4:1 F5:0.5 G5:0.5 A5:0.5 G5:0.5 F5:1 D5:1 |
                    A5:0.5 B5:0.5 C6:0.5 B5:0.5 A5:1 F5:1 C6:0.5 B5:0.5 A5:0.5 G5:0.5 F5:1 A5:1 | D#5:0.5 E5:0.5 F#5:0.5 G5:0.5 A5:0.5 B5:0.5 C6:0.5 A5:0.5 F#5:0.5 A5:0.5 F#5:0.5 D#5:0.5 B4:2""", v=92)
    cl.ecrire(C, """E3:2 E3:1 E3:2 E3:1 E3:2 | E3:2 E3:1 E3:2 E3:1 E3:2 | E3:2 E3:1 E3:2 E3:1 E3:2 | E3:2 E3:1 E3:2 E3:1 E3:2 |
                    E3:2 E3:1 E3:2 E3:1 E3:2 | E3:2 E3:1 E3:2 E3:1 E3:2 | E3:2 E3:1 E3:2 E3:1 E3:2 | B2:2 B2:1 B2:2 B2:1 D#3:2""", v=78)
    d6 = conduire(seul(sec_[C]), "G3", "A4", 3)
    coups(C, 8, [[(0, 2, 6), (3, 2, 0), (6, 1, 2)]], ch, 88, d6)
    figure(pz, C, sec_[C], [tuple(z + 12 for z in x) for x in d6], [(0, 1, (0, 1, 2), 6), (3, 1, (0, 1, 2), -2), (6, 1, (0, 1, 2), 2)], 70)
    cb.ecrire(C, "E1:8 | E1:8 | E1:8 | E1:8 | E1:8 | E1:8 | E1:8 | B1:8", v=84)
    ce.ecrire(C + 4, "E2:1. E2:1. G2:1. E2:1. E2:1. Bb2:1. A2:1. G2:1. | D2:1. D2:1. F2:1. D2:1. A2:1. D2:1. F2:1. D2:1. | F2:1. F2:1. A2:1. F2:1. C3:1. A2:1. F2:1. A2:1. | B2:1. B2:1. D#3:1. B2:1. A2:1. F#2:1. D#2:1. F#2:1.", v=86)
    ti.ecrire(C, "E3:3 E3:3 E3:2 | r:8 | E3:3 E3:3 E3:2 | r:8 | E3:3 E3:3 E3:2 | E3:3 E3:3 E3:2 | E3:3 E3:3 E3:2 | B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5", v=80)
    for k in range(8):
        for pos in (0, 3, 6):
            pc.note((C + k) * u + pos, TAIKO_COURT, 1, 62 + 2 * k + (8 if pos == 0 else 0))
    nappe(tr, C + 0, sec_[C][4:], [tuple(z + 12 for z in x[1:]) for x in d6[4:]], 74)
    hb.ecrire(C + 2, "r:4 C5:2 A4:2 | F5:3- E5:3- C5:2- | r:8 | r:4 A4:2 D5:2 | F5:3- C5:3- A4:2- | F#5:4 A5:4", v=86)

    # ---- B : le chant désespéré
    CHANT = """E5:6 G5:2 | F#5:6 A5:2 | G5:4 B5:4 | B5:6 A5:1 G5:1 | C6:6 B5:2 | A5:6 F#5:2 | B5:4 G5:4 | F#5:6, B4:2 |
               C5:4 E5:4 | G5:6 F#5:1 E5:1 | A5:6 G5:2 | F5:4 C6:4 | B5:6 G5:2 | A5:4 E5:4 | E5:4 D#5:4 | F#5:4 A5:4,"""
    v1l.ecrire(B, CHANT, v=110)
    vx.ecrire(B, CHANT, v=92, octave=-1)
    co.ecrire(B, """G3:3 C4:3 E4:2 | D4:6 A3:2 | B3:3 E4:3 G4:2 | G4:6 E4:2 | E4:3 G4:3 E4:2 | D4:6 A3:2 | D4:3 G4:3 B4:2 | A4:6 F#4:2 |
                    E4:3 A4:3 C5:2 | B4:6 G4:2 | C4:3 F4:3 A4:2 | A4:6 F4:2 | G4:3 E4:3 B3:2 | C4:6 A3:2 | A3:4 A3:4 | B3:4 D#4:4""", v=92)
    db = conduire(seul(sec_[B]), "D4", "E5", 3)
    figure(v2, B, sec_[B], db, [(q, 1, i, 6 if q % 4 == 0 else -6) for q, i in enumerate([0, 1, 2, 1, 0, 1, 2, 1])], 84)
    figure(alv, B, sec_[B], [tuple(z - 12 for z in x) for x in db], [(q, 1, i, 6 if q % 4 == 0 else -6) for q, i in enumerate([2, 1, 0, 1, 2, 1, 0, 1])], 84)
    nappe(ch, B, sec_[B], conduire(seul(sec_[B]), "D3", "E4", 3), 88)
    nappe(og, B, sec_[B], db, 70)
    grave(B, 92, mes=range(15), moitie=True)
    ce.ecrire(B + 15, "B2:1. B2:1. D#3:1. B2:1. F#2:1. A2:1. B2:1. D#3:1.", v=104); cb.ecrire(B + 15, "B1:1. B1:1. D#2:1. B1:1. F#1:1. A1:1. B1:1. D#2:1.", v=104)
    nappe(tu, B, sec_[B], [(x.b("A2"),) for x in seul(sec_[B])], 82)
    ti.ecrire(B, """C3:2 r:6 | D3:2 r:4 D3:2 | E3:2 r:6 | G2:2 r:4 G2:2 | C3:2 r:6 | F#3:2 r:4 F#3:2 | G2:2 r:4 G2:2 | D#3:2 r:2 B2:1 B2:1 B2:1 B2:1 |
                    A2:2 r:6 | G2:2 r:4 G2:2 | F2:2 r:4 F2:2 | A2:2 r:4 A2:2 | B2:3 B2:3 B2:2 | A2:3 A2:3 A2:2 | B2:3 B2:3 B2:2 | B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5 B2:0.5""", v=88)
    batterie(B, 16, 78, plein=False, breaks=(7, 15))
    for k, v in ((0, 92), (4, 74), (8, 84), (12, 90)):
        pc.note((B + k) * u, CYMBALE, 8, v)

    # ---- T : le thème, tout l'orchestre
    grave(T1, 104); grave(T2, 106)
    tp.ecrire(T1, THEME1, v=106); co.ecrire(T1, THEME1, v=108)
    v1.ecrire(T1, THEME1, v=108, octave=1); hb.ecrire(T1, THEME1, v=94, octave=1)
    tp.ecrire(T2, TROMP, v=110); v1.ecrire(T2, THEME2, v=112); hb.ecrire(T2, THEME2, v=98)
    co.ecrire(T2, "G4:3 B4:3 A4:2 | B4:6 G4:2 | G4:3 E4:3 E4:2 | D4:6 A4:2 | D5:3 B4:3 B4:2 | C5:6 A4:2 | B4:3 D#4:3 F#4:2 | E4:3 B3:3 E4:2", v=106)
    vx.ecrire(T2, THEME2, v=94, octave=-1)
    dt1, dt2 = conduire(seul(sec_[T1]), "D3", "E4", 3), conduire(seul(sec_[T2]), "D3", "E4", 3)
    nappe(ch, T1, sec_[T1], dt1, 94); nappe(ch, T2, sec_[T2], dt2, 98)
    ac1, ac2 = conduire(seul(sec_[T1]), "E4", "F#5", 3), conduire(seul(sec_[T2]), "D4", "E5", 3)
    CR = lambda L: [(q, 1, i, 6 if q in (0, 3, 6) else -8, ".") for q, i in enumerate(L)]
    figure(v2, T1, sec_[T1], ac1, CR([0, 1, 2, 0, 1, 2, 1, 2]), 90); figure(v2, T2, sec_[T2], ac2, CR([2, 1, 0, 2, 1, 0, 1, 2]), 92)
    figure(alv, T1, sec_[T1], [tuple(z - 12 for z in x) for x in ac1], CR([2, 0, 1, 2, 0, 1, 0, 1]), 90)
    figure(alv, T2, sec_[T2], [tuple(z - 12 if z - 12 >= 48 else z for z in x) for x in ac2], CR([0, 2, 1, 0, 2, 1, 2, 1]), 92)
    CUI2 = [[(0, 2, 6), (3, 2, 0), (6, 2, 2)], [(0, 3, 6), (6, 1, 0), (7, 1, 4)]]
    coups(T1, 8, CUI2, tb_, 98, [x[:2] for x in dt1]); coups(T2, 8, CUI2, tb_, 100, [x[:2] for x in dt2])
    nappe(tu, T1, sec_[T1], [(x.b("A2"),) for x in seul(sec_[T1])], 92); nappe(tu, T2, sec_[T2], [(x.b("A2"),) for x in seul(sec_[T2])], 94)
    nappe(og, T2, sec_[T2], ac2, 80)
    figure(cl, T1, sec_[T1], ac1, [(q / 2, 0.5, i, 4 if q % 4 == 0 else -8) for q, i in enumerate([0, 1, 2, 3, 4, 3, 2, 1, 2, 3, 4, 5, 4, 3, 2, 1])], 66)
    ti.ecrire(T1, "E3:3> E3:3 E3:2 | G2:2 r:4 G2:1 G2:1 | C3:3> C3:3 C3:2 | A2:2 r:4 A2:1 A2:1 | A2:3> A2:3 A2:2 | C3:2 r:4 C3:1 C3:1 | B2:3> B2:3 B2:2 | D#3:2 r:2 B2:1 B2:1 B2:1 B2:1", v=96)
    ti.ecrire(T2, "E3:3> E3:3 E3:2 | G2:2 r:4 B2:1 B2:1 | C3:3> C3:3 C3:2 | D3:2 r:4 D3:1 D3:1 | G2:3> G2:3 G2:2 | A2:2 r:4 A2:1 A2:1 | B2:1 B2:1 B2:1 B2:1 B2:1 B2:1 B2:1 B2:1 | E3:2> r:2 E3:2> B2:1 B2:1", v=100)
    batterie(T1, 8, 90, plein=True, breaks=(7,)); batterie(T2, 8, 94, plein=True, breaks=(6,))
    for k, v in ((0, 104), (4, 84), (8, 108), (10, 80), (12, 92), (15, 90)):
        pc.note((T1 + k) * u, CYMBALE if k % 8 == 0 else CYMBALE2, 8, v)

    # nuances
    ce.nuance("0:108 6:112 8:98 24:=92 36:=112 40:=92 47:112 48:=96 60:108 63.9:116 64:=108 80:104")
    cb.nuance("0:108 6:112 8:98 24:=92 36:=112 40:=84 47:112 48:=96 60:108 63.9:116 64:=108 80:104")
    co.nuance("2:90 7:112 8:104 13.5:118 15:100 16:=88 23:98 36:=108 40:96 48:=84 59.5:106 63.9:118 64:=106 77:122 80:100")
    tp.nuance("16:102 21:116 23:102 64:=100 77:124 80:104")
    v1.nuance("8:96 16:=100 21:116 23:102 32:=120 36:104 40:114 64:=106 77:124 80:104")
    v2.nuance("8:88 16:94 24:=100 28:108 32:98 40:110 48:=88 59.5:108 63.9:118 64:=98 77:116 80:98")
    alv.nuance("8:88 16:94 24:=112 28:102 40:110 48:=88 59.5:108 63.9:118 64:=98 77:116 80:98")
    v1l.nuance("48:94 52.5:114 55.5:94 59.7:122 61:112 62.5:100 64:122")
    vx.nuance("48:88 52.5:104 55.5:90 59.7:116 62.5:98 63.9:116 72:=98 77:118 80:96")
    ch.nuance("16:84 21:100 24:90 40:=72 47:100 48:=88 59.7:114 62:100 63.9:116 64:=98 77:118 80:96")
    og.nuance("0:80 3.8:100 48:=80 59.7:104 63.9:112 72:=98 80:96")
    tr.nuance("4:70 7.9:112 44:=70 47.9:114")
    tb_.nuance("8:92 16:92 36:=110 40:100 64:=100 80:100")
    hb.nuance("16:92 23:100 42:=88 47.9:108 64:=100 80:100")
    tu.nuance("48:86 63.9:112 64:=100 80:98")
    cl.nuance("0:100")
    m.frottement(C, B, "pédale de mi sous fa majeur (napolitaine)")
    return m


if __name__ == "__main__":
    from preparer import preparer
    preparer(partition())
