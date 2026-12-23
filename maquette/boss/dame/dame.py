# La Dame aux ronces (monde 4, jardin de nuit).
import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(ICI))
from atelier_plus import *

MATS = {
    "peau": ["#4e3f63", "#8d7fa0", "#c9bdd2", "#f7eff4"],
    "chev": ["#140e20", "#251a38", "#43325e", "#6d558c"],
    "robe": ["#1c0a1e", "#371233", "#5a1f50", "#83306f", "#b44c92"],
    "tige": ["#122019", "#28463a", "#477558", "#83b077"],
    "feui": ["#10201d", "#22473c", "#3c7559", "#6fae77"],
    "rose": ["#4a0f36", "#8e1f5c", "#d63c86", "#ff7db6", "#ffd3e6"],
    "noir": ["#171024", "#32254a", "#574378", "#9a86ba"],
    "epin": ["#e9d3c0"],
    "raci": ["#1c1418", "#3f2c35", "#6b4c52", "#9a7770"],
    "rose5": ["#4a0f36", "#8e1f5c", "#d63c86", "#ff7db6"],
    "gorge": ["#2a0618", "#7a0f3c", "#ff5fa2"],
    "epine": ["#3f5a48", "#8fae84", "#e9d3c0"],
    "dent": ["#c9b8a8", "#fff6e6"],
}
R = {"D": ("rose", 0), "d": ("rose", 1), "m": ("rose", 2), "p": ("rose", 3), "w": ("rose", 4), "k": ("k", 0)}
N = {"D": ("noir", 0), "d": ("noir", 0), "m": ("noir", 1), "p": ("noir", 2), "w": ("noir", 3), "k": ("k", 0)}
ROSE11 = ["...mpp.pm..", "..mpwpDppm.", ".mpwpDmpwpd", "mppDDmmDppd", "mpDmpwpmDmd",
          "dDmpDDpmDpd", "mpDmpmmDmpd", "mppDDDDmpmd", ".dmppDmpmd.", "..dmmDmmd.."]
ROSE9 = ["..mpDpp..", ".mpwDpwpd", "mpwDDDppd", "ppDmpmDDd", "DDmpDpmpd", "ppDmmmDpm", "mppDDDpmd", ".dmpDmpd.", "..ddDdd.."]
ROSE8 = ["..mppm..", ".pwpDppd", "mpDDDmpd", "pDmwpDmd", "pDpDmDpd", "mmDDDpmd", "dmppmmd.", "..ddd..."]
ROSE7 = [".ppDpm.", "pwpDppd", "ppmDmmd", "DDpwmDd", "mpmmDpd", "mppDmmd", ".dmDdd."]
ROSE5 = [".ppm.", "pwDpd", "pDwDm", "mpDmd", ".ddd."]
ROSE3 = ["mpd",
         "pDm",
         "dmD"]
F = {"a": ("feui", 3), "b": ("feui", 2), "c": ("feui", 1), "d": ("feui", 0)}
FEUILLES = [["..aaa.", ".aabb.", "aabcc.", "abcc..", ".c...."],
            [".aaa..", ".bbaa.", ".ccbaa", "..ccba", "....c."],
            ["..aa..", ".aabb.", "aabbc.", ".bbcc.", "..c..."]]


def mir(pts, W):
    return [(W - p[0],) + tuple(p[1:]) for p in pts]


def liane(t, pts, r0, r1, epines=6, mat="tige", bord="k", phase=0, long=1):
    """liane effilée, épines alternées qui partent du bord de la tige."""
    m = t.trait(mat, pts, r0, r1, prof=max(1.6, r0), contraste=1.35, base=.04, bord=bord)
    P = courbe(pts)
    n = len(P)
    if epines:
        for i in range(4 + phase, n - 5, epines * 2):
            (x0, y0), (x1, y1) = P[max(0, i - 3)], P[min(n - 1, i + 3)]
            l = math.hypot(x1 - x0, y1 - y0) or 1
            s = 1 if (i // (epines * 2)) % 2 else -1
            nx, ny = -(y1 - y0) / l * s, (x1 - x0) / l * s
            x, y = P[i]
            q = 0
            while q < 5:
                X, Y = int(math.floor(x + nx * q)), int(math.floor(y + ny * q))
                if not (0 <= X < t.W and 0 <= Y < t.H) or not m[Y, X]:
                    break
                q += .5
            # crochet : base verte puis pointe claire, inclinée vers le bout de la tige
            if long > 1:
                t.pt(X, Y, mat, -1)
                X, Y = int(math.floor(x + nx * (q + 1) + (x1 - x0) / l * .7)), int(math.floor(y + ny * (q + 1) + (y1 - y0) / l * .7))
            t.pt(X, Y, "epin", 0)


def feuillage(t, masque, graine, bas=52):
    """couvre un masque de feuilles en écailles, éclairées en haut à gauche."""
    import random
    al = random.Random(graine)
    ys, xs = np.nonzero(masque)
    if not len(ys):
        return
    t.peins(masque, "feui", ton=0, bord="k")
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    pos = []
    for j, y in enumerate(range(y0 - 1, y1 + 1, 3)):
        for x in range(x0 - 2 + (j % 2) * 3, x1 + 1, 6):
            pos.append((x + al.randint(-1, 1), y + al.randint(0, 1)))
    for x, y in pos:
        cx, cy = min(t.W - 1, max(0, x + 3)), min(t.H - 1, y + 2)
        haut = cy < 2 or not masque[cy - 3:cy, cx].all()
        dec = (0 if haut else 1) + (1 if cx > x0 + (x1 - x0) * .72 else 0)
        f = al.choice(FEUILLES)
        for b, l in enumerate(f):
            for a, c in enumerate(l):
                if c != "." and 0 <= y + b < t.H and 0 <= x + a < t.W and masque[y + b, x + a]:
                    ton = max(0, F[c][1] - dec)
                    if ton or c == "c":
                        t.mat[y + b, x + a], t.ton[y + b, x + a] = "feui", ton


VISAGE = ["..aaaaa..",
          ".waaaaab.",
          "waaaaaaab",
          "waaaaaaab",
          "wahaaahbb",
          "wkkkakkkb",
          "wceVaVecb",
          "wabcabcbb",
          ".avaabvb.",
          ".waaccab.",
          "..arrsb..",
          "..abbab..",
          "...abb..."]
V = {"w": ("peau", 3), "a": ("peau", 3), "b": ("peau", 2), "c": ("peau", 1), "k": ("k", 0), "h": ("peau", 1),
     "e": ("rose", 2), "v": ("rose", 1), "V": ("rose", 3), "r": ("rose", 1), "s": ("rose", 0), "t": ("rose", 4)}


COURONNE = ["....e.........e....",
            "e...ee.......ee...e",
            "eg..gg.......GG..Ge",
            ".gg..gG.....GD..GD.",
            "..gG.gG.....GD.GD..",
            "..ggGggG...GGDGDD..",
            "...gGDgGgGgGDGDD...",
            "...GgGDGDGDGGDDD...",
            "..GG...........DD..",
            "..G.............D.."]
CR = {"e": ("epin", 0), "g": ("tige", 3), "G": ("tige", 2), "D": ("tige", 1)}


def dame(f=0):
    W, H = 61, 57
    t = Toile(W, H, MATS)
    c = 30.5
    o = 1 if f else 0            # ondulation
    hx = 1 if f else 0           # tête légèrement déplacée
    S = lambda pts: mir(pts, W)

    def deux(fn, pts, *a, **k):
        fn(a[0], pts, *a[1:], **k)
        fn(a[0], S(pts), *a[1:], **k)
    # ---- lianes dressées de part et d'autre : elle les tient comme deux sceptres
    a = 1.4 * o
    gau = [(15, 46), (9, 41 - a), (8, 34), (9, 27), (7.5 + a, 19), (5.5 + a, 13), (2.2 + a, 12.5 + a), (2.4 + a, 16 + a)]
    dro = [(46, 46), (52, 41 - a), (53, 34), (52, 27), (53 + a, 19), (54.6 + a, 12.4), (57.6 + a, 11.6 + a), (58 + a, 15 + a)]
    liane(t, gau, 1.7, .7, 7, long=2)
    liane(t, dro, 1.7, .7, 7, phase=5, long=2)
    # ---- grand col : pétales d'une rose ouverte derrière la tête
    for pts, base in (([(c, 24), (c - 6, 18), (c - 10, 10), (c - 12, 5), (c - 15.6, 3.6, 1), (c - 17, 9), (c - 13, 17), (c - 6, 23)], -.10),
                      ([(c - 1, 25), (c - 9, 24.5), (c - 16, 21), (c - 19.4, 15), (c - 18, 11.4, 1), (c - 11, 14), (c - 3, 20)], .0)):
        for q in (pts, S(pts)):
            t.forme("robe", q, prof=5, base=base, bord="k")
    for q in ([(c - 13, 15), (c - 16.6, 9), (c - 15.8, 4.2)], [(c - 13, 23), (c - 18.6, 17), (c - 18.2, 12)]):
        t.ligne("rose", q, 2, si=True)
        t.ligne("rose", [(W - x - .01, y) for x, y in q], 1, si=True)
    for q in ([(c - 8, 14), (c - 11, 10), (c - 13.4, 7)], [(c - 8, 20.6), (c - 12, 18), (c - 15.6, 15)]):
        t.ligne("robe", q, 1, si=True)
        t.ligne("robe", [(W - x - .01, y) for x, y in q], 0, si=True)
    # ---- jupe en cloche, plissée
    jupe = [(c - 3.5, 31), (c - 8, 35), (c - 14, 40), (c - 20, 46), (c - 23, 52), (c - 12, 53), (c, 53.5),
            (c + 12, 53), (c + 23, 52), (c + 20, 46), (c + 14, 40), (c + 8, 35), (c + 3.5, 31)]

    def plis(x, y):
        u = (x - c) / (3.5 + (y - 30) * .86)
        w = u * 8.5 + 1.0 + .5 * o * (y - 30) / 25
        return .30 * (abs((w / math.pi) % 2 - 1) * 2 - 1) * min(1, (y - 28) / 6) - .20 * u - .06
    t.forme("robe", jupe, val=np.full((H, W), .56), plis=plis, bord="k")
    # ---- ronces et feuillage de l'ourlet
    haut = [(-1, 58, 1), (c - 28, 50), (c - 26.5, 44), (c - 22, 41.4), (c - 16.5, 43.5), (c - 12, 47.5), (c - 5, 49), (c, 50),
            (c + 5, 48.5), (c + 11, 47.5), (c + 16.5, 43.5), (c + 22, 41.4), (c + 26.5, 44), (c + 28, 50), (62, 58, 1)]
    ourlet = t.masque([(0, 57, 1), (0, 51)] + [(x, 53.2 - (1.4 if (i + o) % 2 else 0)) for i, x in enumerate(range(5, 58, 5))] + [(61, 51), (61, 57, 1)])
    feuillage(t, t.masque(haut) & ~ourlet, 5)
    # ---- guirlande de ronces en travers de la jupe
    liane(t, [(c + 20, 47), (c + 15, 42.5), (c + 8, 42), (c - 1, 40), (c - 7, 35.5)], 1.2, .7, 7)
    # ---- roses
    for x, y, r, col in ((48, 41 + o, ROSE7, N), (5, 41 - o, ROSE7, N), (8, 44 + o, ROSE9, R), (23, 46 - o, ROSE5, N), (42, 43 - o, ROSE11, R),
                         (29, 45 + o, ROSE7, R),
                         (c - 9, 33, ROSE5, R), (c + 6, 39, ROSE5, N),
                         (0 + round(a), 15 + o, ROSE5, R), (54 + round(a), 15 + o, ROSE5, R)):
        t.tampon(x, y, r, col, "k" if y < 44 else "sombre")
    # ---- cheveux derrière
    t.dx = hx
    t.forme("chev", [(c, 6), (c - 6, 7), (c - 7.4, 13), (c - 7, 20), (c - 8.5, 28, 1), (c - 4, 26), (c, 22),
                     (c + 4, 26), (c + 8.5, 28, 1), (c + 7, 20), (c + 7.4, 13), (c + 6, 7)], prof=4, contraste=1.1, bord="k")
    t.dx = 0
    # ---- bras ouverts, manches évasées qui pendent
    man = [(c - 4.5, 22), (c - 8, 22.5), (c - 13, 25.6), (c - 19.5, 27, 1), (c - 19, 33), (c - 15.5, 40, 1), (c - 12.5, 35), (c - 8, 31), (c - 4.5, 28)]
    for g in (1, 0):
        q = man if g else S(man)
        t.forme("robe", q, prof=3.4, base=.10 if g else -.04, contraste=1.25, bord="k")
        if g:
            t.ligne("rose", [(c - 18.6, 31), (c - 18.2, 35), (c - 15.8, 39.2)], 2, si=True)
            t.ligne("robe", [(c - 8, 26), (c - 12, 30), (c - 14.5, 35)], 1, si=True)
            t.tampon(c - 23.5, 25, [".aa.", "waab", "accb", "waab", "bccb", ".bb."], V, "k")
        else:
            t.ligne("rose", [(c + 18.2, 31), (c + 17.8, 35), (c + 15.4, 39.2)], 1, si=True)
            t.ligne("robe", [(c + 7.6, 26), (c + 11.6, 30), (c + 14, 35)], 0, si=True)
            t.tampon(c + 19.5, 25, [".ab.", "waab", "bcca", "waab", "bccb", ".bb."], V, "k")
    # ---- buste corseté
    t.forme("noir", [(c - 6, 21.5), (c - 6, 25), (c - 3.8, 30), (c - 4.6, 33), (c, 37.5, 1), (c + 4.6, 33), (c + 3.8, 30), (c + 6, 25),
                     (c + 6, 21.5), (c, 23.5)], prof=4, base=-.10, contraste=1.2, bord="k")
    for i, y in enumerate((26, 28, 30, 32, 34)):
        t.pt(c - 1.5 + (i % 2), y, "rose", 2), t.pt(c + .5 - (i % 2), y, "rose", 2)
        t.pt(c - .5, y + 1, "rose", 1)
    t.trait("peau", [(c + hx * .5, 18), (c, 22)], 1.8, 1.8, prof=2, base=-.05, bord=None)
    t.forme("peau", [(c - 6, 21.6), (c - 3, 20.4), (c + 3, 20.4), (c + 6, 21.6), (c + 3.5, 24), (c, 25.6), (c - 3.5, 24)], prof=3, base=.14, bord="sombre")
    # ---- tête
    t.dx = hx
    t.tampon(c - 4.5, 7, VISAGE, V, "k")
    # mèches de devant
    for q, b in (([(c - .5, 7.8), (c - 4, 9), (c - 5.2, 13), (c - 5.4, 19), (c - 7.4, 25)], .1),
                 ([(c + .5, 7.8), (c + 4, 9), (c + 5.2, 13), (c + 5.4, 19), (c + 7.4, 25)], -.05)):
        t.trait("chev", q, 1.2, .7, prof=1.6, contraste=1.3, base=b, bord=None)
    # couronne de ronces : longues épines dressées, une rose au front
    t.tampon(c - 9.5, 0, COURONNE, CR, "k")
    t.tampon(c - 2.5, 2, ROSE5, R, "k")
    t.dx = 0
    t.lisser()
    return t.couleurs()


# ---------------------------------------------------------------- phase 2
DEMI = ["...aa",
        "..aaa",
        ".waaa",
        "waaab",
        "wahhk",
        "whkkk",
        "wkVtV",
        "waccb",
        "wavab",
        ".aabb",
        ".wabc",
        "..abc",
        "...bc"]


def rage(f=0):
    W, H = 71, 54
    t = Toile(W, H, MATS)
    c = 35.5
    o = 1 if f else 0
    S = lambda pts: mir(pts, W)
    al = 1.8 * o
    # ---- lianes de derrière
    liane(t, [(c - 5, 30), (c - 15, 34), (c - 23, 31 + al), (c - 30, 34 + al), (c - 33, 40 - al), (c - 30.4, 45 - al), (c - 28, 43 - al)], 2.2, .7, 6, long=2)
    liane(t, [(c + 5, 30), (c + 15, 34), (c + 23, 31 - al), (c + 30, 34 - al), (c + 33, 40 + al), (c + 30.4, 45 + al), (c + 28, 43 + al)], 2.2, .7, 6, phase=5, long=2)
    # ---- racines arrachées
    q_ = lambda pts: [(x, 37 + (y - 38) * .84) for x, y in pts]
    for k, (q, r0, r1) in enumerate((
            ([(c - 2, 38), (c - 13, 41), (c - 22, 48 - o), (c - 28, 50), (c - 32, 55)], 2.6, .6),
            ([(c + 2, 38), (c + 13, 41), (c + 22, 48), (c + 28, 49 - o), (c + 32, 54)], 2.6, .6),
            ([(c - 2, 39), (c - 9, 45), (c - 13, 51), (c - 19, 55.5)], 2.6, .7),
            ([(c + 2, 39), (c + 9, 45), (c + 12, 51), (c + 18, 55.5)], 2.6, .7),
            ([(c - 1, 40), (c - 3, 47), (c - 7 - o, 52), (c - 6, 56)], 2.4, .7),
            ([(c + 1, 40), (c + 4, 47), (c + 3, 52), (c + 7 + o, 56)], 2.4, .7))):
        t.trait("raci", q_(q), r0, r1, prof=2.2, contraste=1.4, base=.04 if k % 2 == 0 else -.06, bord="k")
    for q in ([(c - 23, 48), (c - 25, 53), (c - 24, 56)], [(c + 22, 48), (c + 24, 53), (c + 22, 56)], [(c - 12, 49), (c - 10, 53), (c - 12, 56)]):
        t.trait("raci", q_(q), 1.0, .5, prof=1.4, contraste=1.3, bord="k")
    # ---- lambeaux de robe
    for q, b in (([(c - 3, 34), (c - 9, 35), (c - 15, 40), (c - 18, 46, 1), (c - 12, 45), (c - 10, 48, 1), (c - 6, 42)], .05),
                 ([(c + 3, 34), (c + 9, 35), (c + 15, 40), (c + 17, 47, 1), (c + 12, 44), (c + 9, 48, 1), (c + 6, 42)], -.08),
                 ([(c - 4, 34), (c - 6, 41), (c - 3, 45), (c - .5, 50, 1), (c + 2, 45), (c + 5.5, 41), (c + 4, 34)], .0)):
        t.forme("robe", q, prof=4, base=b, contraste=1.2, bord="k")
    for q, g in (([(c - 14.6, 40), (c - 17.6, 45.6)], 2), ([(c + 14.4, 40), (c + 16.6, 46.4)], 1), ([(c - 5.4, 41), (c - 3, 45), (c - .8, 49.6)], 2)):
        t.ligne("rose", q, g, si=True)
    # ---- bras devenus lianes
    bg = [(c - 4, 27), (c - 13, 27), (c - 21, 21 - al), (c - 26, 12 - al), (c - 31, 8 + al), (c - 33.6, 13 + al), (c - 31, 17 + al)]
    bd = [(c + 4, 27), (c + 13, 27), (c + 21, 21 + al), (c + 26, 12 + al), (c + 31, 8 - al), (c + 33.6, 13 - al), (c + 31, 17 - al)]
    liane(t, bg, 2.9, .8, 5, long=3)
    liane(t, bd, 2.9, .8, 5, phase=4, long=3)
    # ---- buste
    t.forme("noir", [(c - 6, 26), (c - 6, 29), (c - 3.8, 34), (c - 4.6, 37), (c, 41, 1), (c + 4.6, 37), (c + 3.8, 34), (c + 6, 29),
                     (c + 6, 26), (c, 25)], prof=4, base=-.10, contraste=1.2, bord="k")
    for i, y in enumerate((30, 32, 34, 36, 38)):
        t.pt(c - 1.5 + (i % 2), y, "rose", 2), t.pt(c + .5 - (i % 2), y, "rose", 2)
        t.pt(c - .5, y + 1, "rose", 1)
    # ---- roses sur les lianes
    for x, y, r, col in ((c - 24.5, 13 - round(al), ROSE7, R), (c + 18, 13 + round(al), ROSE7, R), (c - 24, 30, ROSE5, N), (c + 20, 30, ROSE5, N),
                         (c - 17, 38, ROSE5, R), (c + 12, 37, ROSE7, N)):
        t.tampon(x, y, r, col, "k")
    # ---- la rose ouverte en gueule
    cx, cy = c, 14.6
    rot = .10 * o
    for n, rad, rx, ry, dec, haut in ((7, 7.4, 6.0, 5.4, .22, 2), (6, 5.2, 5.4, 4.8, .75, 3)):
        for i in range(n):
            i = (i * 3) % n if n % 3 else (i * 5) % n
            an = math.tau * i / n + dec + rot
            ux, uy = math.cos(an), math.sin(an)
            px, py = cx + ux * rad * 1.06, cy + uy * rad
            m = t.peins(t.masque_ell(px, py, rx, ry), "rose5", prof=5, base=-.04 if haut == 2 else .06, contraste=1.0, bord="sombre")
            t.ton[m & (t.ton == 0)] = 1
            t.ton[m & (t.ton > haut - 1)] = haut - 1
            # bord retourné du pétale, plus clair
            lev = m & ~t.masque_ell(px - ux * 1.2, py - uy * 1.2, rx, ry)
            t.ton[lev] = haut if -ux * .6 - uy * .7 > -.45 else haut - 1
    # visage fendu en deux, ouvert comme deux pétales
    e = o
    t.ell("k", cx, cy, 6.6 + e, 9.4, ton=0, bord=None)
    t.tampon(cx - 8.5 - e, cy - 7, DEMI, V, "k")
    t.tampon(cx + 3.5 + e, cy - 7, [l[::-1] for l in DEMI], {**V, "w": ("peau", 2), "b": ("peau", 1)}, "k")
    # gorge et crocs
    m = t.masque_ell(cx, cy, 3.6 + e, 8.6)
    t.peins(m, "gorge", ton=0, bord=None)
    t.ell("gorge", cx, cy + .6, 2.2 + e, 6.0, ton=1, bord=None)
    t.ell("gorge", cx, cy + 1, 1.1 + e, 3.4, ton=2, bord=None)
    for y in range(int(cy) - 6, int(cy) + 6, 3):
        for x, s_, d in ((cx - 3.5 - e, 1, 0), (cx + 2.5 + e, -1, 1)):
            t.pt(x, y + d, "dent", 1), t.pt(x + s_, y + d, "dent", 1), t.pt(x, y + d + 1, "dent", 0)
    # pétales qui volent
    for i, (x, y) in enumerate(((7, 26), (62, 25), (16, 3), (56, 3))):
        y += o
        x += o if i % 2 else -o
        t.pt(x, y, "rose", 3), t.pt(x + 1, y, "rose", 2), t.pt(x + 1, y + 1, "rose", 1)
    t.lisser()
    return t.couleurs()


# ---------------------------------------------------------------- portrait
GRAND = ["....aaaaa....",
         "..waaaaaaab..",
         ".waaaaaaaaab.",
         "waaaaaaaaaabb",
         "waaacaaacaabb",
         "waccaaaaaccbb",
         "wakkkkakkkkab",
         "wkwekwawkewkb",
         "waaVeaaaeVabb",
         "waabcaaacbabb",
         "waavaabbavabb",
         ".aavaabcavbb.",
         ".waaacccabbb.",
         ".waaabbbabbb.",
         "..waarrsbbb..",
         "..waacscbbb..",
         "...waabbbb...",
         "....aabbb...."]


def portrait():
    W, H = 31, 30
    t = Toile(W, H, MATS)
    c = 15.5
    S = lambda pts: mir(pts, W)
    for pts, base in (([(c, 26), (c - 7, 20), (c - 11, 11), (c - 13, 5.6), (c - 15.4, 4.4, 1), (c - 16, 12), (c - 14, 20), (c - 8, 26)], -.06),
                      ([(c - 1, 29), (c - 9, 28.6), (c - 16, 26), (c - 17, 19), (c - 16, 15.4, 1), (c - 10, 18), (c - 3, 24)], .04)):
        for q in (pts, S(pts)):
            t.forme("robe", q, prof=5, base=base, bord="k")
    for q in ([(c - 13, 6), (c - 14.6, 4.8)], [(c - 9, 18.4), (c - 13, 16.4), (c - 15.4, 16)]):
        t.ligne("rose", q, 2, si=True)
        t.ligne("rose", [(W - x - .01, y) for x, y in q], 1, si=True)
    t.forme("noir", [(c - 13, 31, 1), (c - 12, 27.4), (c - 6, 25.6), (c + 6, 25.6), (c + 12, 27.4), (c + 13, 31, 1)], prof=4, base=-.05, contraste=1.2, bord="k")
    t.forme("chev", [(c, 4), (c - 7, 5), (c - 9.6, 11), (c - 9.4, 20), (c - 11, 31, 1), (c + 11, 31, 1), (c + 9.4, 20), (c + 9.6, 11), (c + 7, 5)], prof=5, contraste=1.15, bord="k")
    t.trait("peau", [(c, 23), (c, 30)], 2.6, 2.6, prof=3, base=-.12, bord="k")
    t.forme("peau", [(c - 7, 31, 1), (c - 6, 28), (c - 2.6, 26.6), (c + 2.6, 26.6), (c + 6, 28), (c + 7, 31, 1)], prof=3, base=.10, bord="sombre")
    t.tampon(c - 6.5, 8, GRAND, V, "k")
    for q, b in (([(c - .5, 7.6), (c - 5.4, 9), (c - 7.6, 14), (c - 7.6, 21), (c - 9.4, 30)], .1),
                 ([(c + .5, 7.6), (c + 5.4, 9), (c + 7.6, 14), (c + 7.6, 21), (c + 9.4, 30)], -.05)):
        t.trait("chev", q, 1.5, 1.0, prof=1.8, contraste=1.3, base=b, bord="sombre")
    t.tampon(c - 11.5, 1, ["......e.........e......",
                           ".e....ee.......ee....e.",
                           ".ee...gg.......GG...ee.",
                           "..gg..gG.......GD..GG..",
                           "...gG.ggG.....GGD.GD...",
                           "...ggGggGG...GGGDGGD...",
                           "....gGDgGgGgGgGDGGD....",
                           "....GgGDGDGDGDGGDDD....",
                           "...GG.D.D.....D.D.DD..."], CR, "k")
    t.tampon(c - 3.5, 1, ROSE7, R, "k")
    t.lisser()
    return t.couleurs()


IMAGES = [("bossDame", (dame, 0)), ("bossDame2", (dame, 1)), ("bossDameRage", (rage, 0)), ("bossDameRage2", (rage, 1)), ("portraitDame", (portrait, None))]
# repères en pixels de la toile (avant rognage) : visage, bouche
REPERES = {"bossDame": ((30, 13), (30, 17)), "bossDame2": ((31, 13), (31, 17)), "bossDameRage": ((35, 14), (35, 15)), "bossDameRage2": ((35, 14), (35, 15))}
SOL, ACCENT, CONTOUR = "#1c2a22", "#ff5fa2", "#0d0a14"
