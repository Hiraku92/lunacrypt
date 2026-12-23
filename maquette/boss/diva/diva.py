# La Diva noyée (monde 5, opéra englouti).
import math
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(ICI))
from atelier_plus import *

MATS = {
    "peau": ["#1f5160", "#5f9ea6", "#b8e2dd", "#f3fffb"],
    "chev": ["#0d2230", "#1a4456", "#327484", "#66b4b6"],
    "or": ["#2a2620", "#6e5226", "#b4873a", "#e8c46a", "#fff2bc"],
    "soie": ["#0d1e2a", "#173a4a", "#25606c", "#3f8f92"],
    "gant": ["#101528", "#222c54", "#41539a", "#7f93d0"],
    "eau": ["#0b2c3a", "#135666", "#1f929a", "#58e0d0", "#d8fff6"],
    "algue": ["#12281c", "#2c5a34", "#5c9448"],
    "perle": ["#7ea8b0", "#ffffff"],
    "levre": ["#5a1030", "#c2486a"],
    "nacre": ["#5d7f8c", "#a9ccd0", "#eafaf4"],
}
CONTOUR = "#081018"
V = {"w": ("peau", 3), "a": ("peau", 3), "b": ("peau", 2), "c": ("peau", 1), "d": ("peau", 0), "k": ("k", 0),
     "e": ("eau", 3), "E": ("eau", 4), "m": ("eau", 1), "r": ("levre", 1), "R": ("levre", 0)}

VISAGE = ["..aaaaa..",
          ".waaaaab.",
          "waaaaaaab",
          "waaaaaabb",
          "wccaaaccb",
          "wkkkakkkb",
          "wkeEaEekb",
          "wadcacdbb",
          "wadaabdbb",
          ".aaccbbb.",
          ".aarRrbb.",
          "..accbb..",
          "...abb..."]
CHANTE = ["..aaaaa..",
          ".waaaaab.",
          "waaaaaaab",
          "wccaaaccb",
          "wkkkakkkb",
          "wkEEaEEkb",
          "wadcccdbb",
          "wadrrrdbb",
          ".aakkkbb.",
          ".aakkkbb.",
          "..akRkb..",
          "..abcbb..",
          "...abb..."]


def mir(pts, W):
    return [(W - p[0],) + tuple(p[1:]) for p in pts]


def perles(t, pts, pas=2):
    vus = []
    P = courbe(pts)
    der = None
    for x, y in P:
        q = (int(math.floor(x)), int(math.floor(y)))
        if der is None or max(abs(q[0] - der[0]), abs(q[1] - der[1])) >= pas:
            t.pt(q[0], q[1], "perle", 1)
            der = q
        elif q != der and q not in vus:
            t.pt(q[0], q[1], "perle", 0)
        vus.append(q)


def eventail(t, cx, cy, r, a0, a1, n=7):
    """éventail ouvert : feuille nacrée, bordure d'or, brins."""
    sec = lambda r0, r1: [(cx + math.cos(a0 + (a1 - a0) * i / 24) * r1, cy + math.sin(a0 + (a1 - a0) * i / 24) * r1) for i in range(25)] + \
                         [(cx + math.cos(a1 - (a1 - a0) * i / 24) * r0, cy + math.sin(a1 - (a1 - a0) * i / 24) * r0) for i in range(25)]
    t.forme("or", sec(0, r), lisse=False, ton=1, bord="k")
    m = t.masque(sec(r * .42, r - 1.1), False)
    Y, X = np.mgrid[0:t.H, 0:t.W]
    an = (np.arctan2(Y + .5 - cy, X + .5 - cx) - a0) % math.tau
    pli = (an / (a1 - a0) * n) % 1
    t.mat[m] = "eau"
    t.ton[m] = np.where(pli < .34, 1, np.where(pli < .72, 3, 2))[m]
    b = t.masque(sec(r - 1.3, r), False)
    t.mat[b] = "or"
    t.ton[b] = np.where((an / (a1 - a0)) < .55, 4, 3)[b]
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        t.ligne("or", [(cx, cy), (cx + math.cos(a) * r * .5, cy + math.sin(a) * r * .5)], 3 if i < n * .6 else 2, lisse=False)


def boucle(t, pts, r0, r1, mat="chev", base=0.0, bord="k", rm=None):
    return t.trait(mat, pts, r0, r1, rm=rm, prof=max(1.5, r0), contraste=1.35, base=base, bord=bord)


def diva(f=0):
    W, H = 59, 56
    t = Toile(W, H, MATS, CONTOUR)
    c = 29.5
    S = lambda pts: mir(pts, W)
    ch = f == 1                    # elle chante
    hy = -1 if ch else 0
    # ---- cheveux : longues mèches mouillées dans le dos
    t.dy = hy
    for q, b in (([(c - 4, 10), (c - 8, 16), (c - 8, 23), (c - 11, 29), (c - 10, 35 + ch)], .0),
                 ([(c + 4, 10), (c + 8, 16), (c + 8, 23), (c + 11, 29), (c + 9.5, 36 - ch)], -.1),
                 ([(c - 3, 12), (c - 6, 20), (c - 6, 28)], .1), ([(c + 3, 12), (c + 6, 20), (c + 6, 28)], -.1)):
        boucle(t, q, 2.6, .6, base=b)
    t.dy = 0
    # ---- jupe de soie sombre, plis verticaux
    jupe = [(c - 4.5, 31), (c - 8, 36), (c - 8.6, 42), (c - 11, 47), (c - 16, 53), (c, 54), (c + 16, 53), (c + 11, 47), (c + 8.6, 42), (c + 8, 36), (c + 4.5, 31)]

    def plis(x, y):
        u = (x - c) / (4.6 + max(0, y - 31) * .42)
        w = u * 7.4 + .8 + (.35 if ch else 0) * (y - 31) / 20
        return .28 * (abs((w / math.pi) % 2 - 1) * 2 - 1) * min(1, (y - 29) / 6) - .14 * u + .02
    mj = t.forme("soie", jupe, val=np.full((H, W), .56), plis=plis, bord="k")
    # ---- le bas se dissout en eau
    import random
    al = random.Random(3)
    hauteurs = {}
    for x in range(W):
        u = (x + .5 - c)
        hauteurs[x] = 46.8 - 2.6 * math.cos(u * .85 + (1.1 if ch else 0)) - .02 * u * u * .6
    nap = t.masque([(c - 10, 41), (c - 14, 46), (c - 20, 51), (c - 25, 53.2), (c - 14, 54.6), (c, 54.9), (c + 14, 54.6), (c + 25, 53.2), (c + 20, 51), (c + 14, 46), (c + 10, 41)])
    m = nap.copy()
    for x in range(W):
        for y in range(H):
            if y < hauteurs[x]:
                m[y, x] = False
    t.peins(m, "eau", ton=1, bord=None)
    for y, x in zip(*np.nonzero(m)):
        d = y - hauteurs[x]
        w = math.sin((x - c) * .62 + y * .9 + (1.4 if ch else 0)) + .5 * math.sin((x - c) * .31 - y * .5)
        tt = 4 if d < 1.0 else 3 if d < 2.2 else (3 if w > .95 else 2 if w > .1 else 1)
        if x > c + 12 and d > 2:
            tt = max(0, tt - 1)
        t.ton[y, x] = tt
    # vagues enroulées de chaque côté
    for s in (0, 1):
        g = lambda q: S(q) if s else q
        k = 1.2 if ch else 0
        boucle(t, g([(c - 8, 52.6), (c - 16, 51.8), (c - 22, 49 - k), (c - 24.2, 44.4 - k), (c - 21.6, 42 - k), (c - 19.2, 44.5 - k), (c - 20.6, 46.4 - k)]), 2.6, .8, "eau", base=.10 - .14 * s)
        boucle(t, g([(c - 7, 50), (c - 12.5, 49), (c - 16, 45 + k), (c - 15.6, 41 + k), (c - 13, 41.4 + k)]), 1.7, .6, "eau", base=.12 - .14 * s)
    # ---- tablier d'or drapé en vagues, plus long d'un côté, bordé de perles
    tab = [(c - 4, 30.5), (c - 7.6, 34), (c - 9.4, 38), (c - 10.6, 43.4), (c - 7, 45.6), (c - 2, 44), (c + 3, 41), (c + 7, 38.4), (c + 9.4, 36.6), (c + 7.4, 33.4), (c + 4, 30.5)]

    def drape(x, y):
        # plis en guirlande, de la hanche droite vers le bas à gauche
        w = (y - 30) * 1.0 + (x - c) * .46 - .035 * (x - c + 3) ** 2
        return .27 * math.cos(w * 1.75) - .030 * (x - c) + .07
    t.forme("or", tab, val=np.full((H, W), .56), plis=drape, bord="k")
    perles(t, [(c - 10.4, 43), (c - 7, 45), (c - 2, 43.6), (c + 3, 40.6), (c + 7, 38), (c + 9, 36.4)])
    # algues accrochées
    t.trait("algue", [(c + 5.4, 38), (c + 6.4, 42), (c + 4.8, 46), (c + 6, 50)], .9, .5, prof=1.2, contraste=1.3, bord=None)
    t.trait("algue", [(c - 8, 33.6), (c - 9.4, 37), (c - 8, 41), (c - 9, 45)], .8, .5, prof=1.2, contraste=1.3, bord=None)
    # ---- buste
    t.forme("or", [(c - 6, 22.4), (c - 6, 25), (c - 3.8, 30), (c - 4.8, 33.5), (c, 37.5, 1), (c + 4.8, 33.5), (c + 3.8, 30), (c + 6, 25), (c + 6, 22.4), (c, 24)],
            prof=4, base=.13, contraste=1.1, bord="k")
    for x0, y0, x1, y1 in ((-3, 27, -1.4, 34), (3, 27, 1.4, 34)):
        t.ligne("or", [(c + x0, y0), (c + x1, y1)], 1, lisse=False, si=True)
    for y in (28, 30, 32, 34):
        t.pt(c - .5, y, "perle", 1)
    # décolleté, cou
    t.trait("peau", [(c, 17 + hy), (c, 22)], 1.8, 1.8, prof=2, base=-.05, bord=None)
    t.forme("peau", [(c - 6.8, 21.6), (c - 3, 20.2), (c + 3, 20.2), (c + 6.8, 21.6), (c + 5.4, 25), (c, 26.6), (c - 5.4, 25)], prof=3, base=.14, bord="sombre")
    t.ligne("or", [(c - 5.8, 24.6), (c - 3, 26), (c, 25.4), (c + 3, 26), (c + 5.6, 24.6)], 4, si=True)
    for i in range(-2, 3):
        t.pt(c + i - .5, 20, "perle", 1 if i % 2 == 0 else 0)
    for x, y, k in ((-3, 21, 0), (-2, 22, 1), (-1, 23, 0), (0, 24, 1), (1, 23, 0), (2, 22, 1), (3, 21, 0)):
        t.pt(c + x - .5, y, "perle", k)
    t.pt(c - .5, 25, "eau", 3)
    # ---- bras gantés
    if not ch:
        t.trait("peau", [(c - 6.6, 22.6), (c - 10, 26)], 1.8, 1.7, prof=2, base=.08, bord="k")
        t.trait("gant", [(c - 9.6, 25.6), (c - 12.6, 29.4), (c - 16, 27.5)], 1.8, 1.2, prof=2, contraste=1.3, base=.04, bord="k")
        eventail(t, c - 16.5, 27, 10.4, math.radians(188), math.radians(322))
        t.ell("gant", c - 16, 27.6, 1.9, 1.7, prof=1.8, base=.1, bord="k")
        t.trait("peau", [(c + 6.6, 22.6), (c + 10, 26.4)], 1.8, 1.7, prof=2, base=-.04, bord="k")
        t.trait("gant", [(c + 9.6, 26), (c + 13, 29.4), (c + 18.4, 28.4)], 1.8, 1.1, prof=2, contraste=1.3, base=.04, bord="k")
        t.tampon(c + 17.5, 25, ["...g", "g.gg", "ggg.", "GgGG", ".GG."], {"g": ("gant", 3), "G": ("gant", 2)}, "k")
    else:
        t.trait("peau", [(c - 6.4, 22.6), (c - 11, 21.6)], 1.8, 1.7, prof=2, base=.08, bord="k")
        t.trait("gant", [(c - 10.6, 21.8), (c - 14.6, 19.4), (c - 16.4, 14.4)], 1.9, 1.2, prof=2, contraste=1.3, base=.06, bord="k")
        eventail(t, c - 17, 12.6, 9.8, math.radians(196), math.radians(330))
        t.ell("gant", c - 16.6, 13, 1.9, 1.7, prof=1.8, base=.1, bord="k")
        t.trait("peau", [(c + 6.4, 22.6), (c + 11, 21.6)], 1.8, 1.7, prof=2, base=-.04, bord="k")
        t.trait("gant", [(c + 10.6, 21.8), (c + 15, 19.4), (c + 18.4, 12.6)], 1.9, 1.1, prof=2, contraste=1.3, base=.0, bord="k")
        t.tampon(c + 16.5, 6, ["g..g..", "g.g..g", "gg.gg.", ".ggg..", ".gg..."], {"g": ("gant", 3)}, "k")
    # ---- tête
    t.dy = hy
    masse = [(c, 1.6), (c - 5, 2.6), (c - 8.4, 6.6), (c - 7.6, 12), (c - 6, 17), (c, 18), (c + 6, 17), (c + 7.6, 12), (c + 8.4, 6.6), (c + 5, 2.6)]
    t.forme("chev", masse, prof=5, contraste=1.15, base=.04, bord="k")
    t.ell("chev", c + .5, 2.4, 4.4, 3.0, prof=3, contraste=1.3, base=.06, bord="sombre")
    # mèches relevées, du front vers le chignon
    for q, k in (([(c - 6.6, 11), (c - 7, 7), (c - 4, 4)], 0), ([(c - 4.6, 7.4), (c - 4.6, 5.4), (c - 2.4, 3.6)], 0), ([(c + 6.4, 11), (c + 6.8, 7), (c + 4, 4)], 0),
                 ([(c + 4.4, 7.4), (c + 4.4, 5.4), (c + 2.4, 3.6)], 0), ([(c - 5.8, 9), (c - 5.8, 6.2), (c - 3.6, 4)], 3), ([(c - 2.6, 2), (c, .8), (c + 2, 1.6)], 3)):
        t.ligne("chev", q, k, si=True)
    t.tampon(c - 4.5, 7, CHANTE if ch else VISAGE, V, "k")
    boucle(t, [(c - 5, 8), (c - 6.2, 12), (c - 5.4, 17), (c - 7, 20.4), (c - 6, 24)], 1.3, .6, base=.1, bord="sombre")
    boucle(t, [(c + 5, 8), (c + 6.2, 12), (c + 5.4, 17), (c + 7.4, 21), (c + 6.4, 25)], 1.3, .6, base=-.06, bord="sombre")
    # diadème de perles et d'or
    t.tampon(c - 5.5, 3, ["....y.y....", ".y..ywy..y.", ".yy.yey.yo.", "oyoyoyoyooo", ".w.w.w.w.w."],
             {"y": ("or", 3), "w": ("perle", 1), "o": ("or", 2), "e": ("eau", 3)}, None)
    t.dy = 0
    # gouttes
    for x, y in ((9, 36), (50, 35), (6, 39), (53, 40)) if not ch else ((10, 34), (49, 33), (6, 36), (53, 37)):
        t.pt(x, y, "eau", 4), t.pt(x, y + 1, "eau", 3)
    t.lisser()
    return t.couleurs()


# ---------------------------------------------------------------- phase 2
CRI = ["..aaaaa..",
       ".waaaaab.",
       "waaaaaaab",
       "waaaaaabb",
       "wcddaddcb",
       "wkkkakkkb",
       "keEkakEek",
       "keekakeek",
       "wkkkckkkb",
       "wadacadbb",
       ".aRrrrRb.",
       ".akkkkkb.",
       ".akkkkkb.",
       ".akRRRkb.",
       "..akRkb..",
       "..abcbb..",
       "...abb..."]


def rage(f=0):
    W, H = 69, 56
    t = Toile(W, H, MATS, CONTOUR)
    c = 34.5
    o = 1 if f else 0
    k = 1.6 * o
    g = lambda q, s: mir(q, W) if s else q
    # ---- grandes vagues dressées derrière elle
    for s in (0, 1):
        z = k if s else -k
        boucle(t, g([(c - 6, 51), (c - 19, 49), (c - 28.4, 41), (c - 30, 30 + z), (c - 25.6, 22 + z), (c - 20.6, 25 + z), (c - 21, 31 + z), (c - 24.2, 31.4 + z)], s),
               4.2, 1.0, "eau", base=.06 - .12 * s, rm=3.4)
        # filet d'écume sur la crête
        t.ligne("eau", g([(c - 25.6, 43), (c - 31, 34 + z), (c - 29.4, 24 + z), (c - 25, 20.6 + z)], s), 4 if not s else 3, si=True)
    # ---- chevelure déployée, mèches d'eau
    for i, (q, r0, b) in enumerate((
            ([(c - 3, 8), (c - 10, 4), (c - 16, 6 + k), (c - 21, 2 + k), (c - 25, 4 + k)], 2.6, .10),
            ([(c - 4, 11), (c - 12, 10), (c - 18, 14 - k), (c - 24, 11 - k), (c - 29, 14 - k)], 2.6, .04),
            ([(c - 4, 14), (c - 11, 17), (c - 15, 22 + k), (c - 20, 20 + k)], 2.4, .0),
            ([(c - 4, 16), (c - 8, 23), (c - 9, 31), (c - 13, 36 + k)], 2.2, .0),
            ([(c - 2, 6), (c - 5, 1.5), (c - 10, 1 + o)], 2.0, .1))):
        for s in (0, 1):
            q2 = [(x, y + (k * .8 if j > 1 else 0) * (1 if i % 2 else -1)) for j, (x, y) in enumerate(q)] if s else q
            boucle(t, g(q2, s), r0, .6, base=b + .06 - .08 * s)
    # ---- colonne d'eau : la robe n'est plus que vague
    jupe = [(c - 4.5, 34), (c - 8, 39), (c - 10, 45), (c - 17, 50), (c - 28, 53.4), (c - 14, 54.6), (c, 54.9), (c + 14, 54.6), (c + 28, 53.4), (c + 17, 50), (c + 10, 45), (c + 8, 39), (c + 4.5, 34)]
    m = t.masque(jupe)
    t.peins(m, "eau", ton=1, bord="k")
    for y, x in zip(*np.nonzero(m)):
        u = (x + .5 - c) / (4.6 + max(0, y - 33) * .9)
        w = math.sin(u * 7 + y * .22 + 1.2 * o) + .45 * math.sin(u * 13 - y * .5)
        v = w - .5 * u
        t.ton[y, x] = 4 if v > 1.22 else 3 if v > .62 else 2 if v > -.25 else 1 if v > -1.05 else 0
    for s in (0, 1):
        boucle(t, g([(c - 8, 52.6), (c - 17, 51.6), (c - 23, 48.4 + k * .5), (c - 21, 44 + k * .5), (c - 17.6, 45.6 + k * .5)], s), 2.3, .7, "eau", base=.10 - .14 * s)
        boucle(t, g([(c - 5, 50), (c - 11, 49), (c - 14, 44 - k * .5), (c - 11.4, 41.4 - k * .5)], s), 1.8, .6, "eau", base=.10 - .14 * s)
    # ---- robe d'or en lambeaux, que l'eau dévore
    robe = [(c - 4, 33), (c - 8, 36.4), (c - 11, 42), (c - 13.4, 47, 1), (c - 9.4, 44.6), (c - 7.4, 50, 1), (c - 4.6, 44.6), (c - 1, 48.4, 1),
            (c + 1.6, 43.6), (c + 5.4, 48.6, 1), (c + 7.4, 43.6), (c + 12.6, 46, 1), (c + 11, 42), (c + 8, 36.4), (c + 4, 33)]

    def plis(x, y):
        u = (x - c) / (4.4 + max(0, y - 33) * .62)
        return .30 * (abs(((u * 8.2 + 1.0 + .5 * o) / math.pi) % 2 - 1) * 2 - 1) * min(1, (y - 31) / 5) - .20 * u + .03
    t.forme("or", robe, val=np.full((H, W), .56), plis=plis, bord="k")
    t.trait("algue", [(c + 6, 38), (c + 7, 42), (c + 5.4, 46), (c + 6.6, 50)], .9, .5, prof=1.2, contraste=1.3, bord=None)
    # ---- buste
    t.forme("or", [(c - 6, 25.4), (c - 6, 28), (c - 3.8, 33), (c - 4.6, 36), (c, 40, 1), (c + 4.6, 36), (c + 3.8, 33), (c + 6, 28), (c + 6, 25.4), (c, 27)],
            prof=4, base=.13, contraste=1.1, bord="k")
    for x0, y0, x1, y1 in ((-3, 30, -1.4, 37), (3, 30, 1.4, 37)):
        t.ligne("or", [(c + x0, y0), (c + x1, y1)], 1, lisse=False, si=True)
    for y in (31, 33, 35, 37):
        t.pt(c - .5, y, "perle", 1)
    t.trait("peau", [(c, 21), (c, 25)], 1.8, 1.8, prof=2, base=-.05, bord=None)
    t.forme("peau", [(c - 6.8, 24.6), (c - 3, 23.2), (c + 3, 23.2), (c + 6.8, 24.6), (c + 5.4, 28), (c, 29.6), (c - 5.4, 28)], prof=3, base=.14, bord="sombre")
    t.ligne("or", [(c - 5.8, 27.6), (c - 3, 29), (c, 28.4), (c + 3, 29), (c + 5.6, 27.6)], 4, si=True)
    for x, y in ((-3, 24), (-2, 25), (-1, 26), (2, 24)):
        t.pt(c + x - .5, y, "perle", 1)
    # ---- bras tendus, mains crispées
    for s in (0, 1):
        z = -k if s else k
        t.trait("peau", g([(c - 6.4, 25.6), (c - 10.6, 26.6)], s), 1.8, 1.7, prof=2, base=.08 - .12 * s, bord="k")
        t.trait("gant", g([(c - 10.4, 26.6), (c - 15.6, 28.4 + z * .4), (c - 20, 24.6 + z)], s), 1.9, 1.2, prof=2, contraste=1.3, base=.08 - .1 * s, bord="k")
        main = ["g..g..", ".g.g.g", "g.ggg.", ".gggg.", "..ggg."]
        t.tampon((c - 24.5) if not s else (c + 18.5), 19 + round(z), main if not s else [l[::-1] for l in main], {"g": ("gant", 3 if not s else 2)}, "k")
    # ---- tête : cri
    masse = [(c, 1.8), (c - 5, 2.8), (c - 7.8, 7), (c - 7, 13), (c - 5.6, 19), (c, 20), (c + 5.6, 19), (c + 7, 13), (c + 7.8, 7), (c + 5, 2.8)]
    t.forme("chev", masse, prof=5, contraste=1.15, base=.04, bord="k")
    for q, kk in (([(c - 6.2, 11), (c - 6.4, 7), (c - 3.6, 3.6)], 0), ([(c + 6.0, 11), (c + 6.2, 7), (c + 3.6, 3.6)], 0), ([(c - 5.2, 9), (c - 5.2, 6), (c - 2.8, 3.4)], 3)):
        t.ligne("chev", q, kk, si=True)
    t.tampon(c - 4.5, 6, CRI, V, "k")
    t.tampon(c - 5.5, 2, ["....y.y....", ".y..ywy..y.", ".yy.yey.yo.", "oyoyoyoyooo", ".w.w.w.w.w."],
             {"y": ("or", 3), "w": ("perle", 1), "o": ("or", 2), "e": ("eau", 3)}, None)
    # ---- collier rompu : perles qui volent, embruns
    for i, (x, y) in enumerate(((c - 12, 31), (c + 11, 32), (c - 16, 35), (c + 15.5, 36), (c + 26, 17), (c - 30, 17))):
        y += o if i % 2 else -o * (y > 1)
        t.pt(x, y, "perle", 1), t.pt(x + 1, y, "perle", 0)
    for x, y in ((5, 14), (62, 15), (11, 9), (57, 8)):
        y += -o
        t.pt(x, y, "eau", 4), t.pt(x, y + 1, "eau", 3)
    t.lisser()
    return t.couleurs()


# ---------------------------------------------------------------- portrait
GRAND = ["....aaaaa....",
         "..waaaaaaab..",
         ".waaaaaaaaab.",
         "waaaaaaaaaabb",
         "waddaaaaaddbb",
         "waaaddaddaabb",
         "wakkkkakkkkab",
         "wkdEewaweEdkb",
         "wakmekakemkbb",
         "waadccaccdabb",
         "waadaaabadbbb",
         ".aadaabcadbb.",
         ".waaacccabkb.",
         ".waadbbbabbb.",
         "..warrRrrbb..",
         "..waaRrRbbb..",
         "...waacbbb...",
         "....aabbb...."]


def portrait():
    W, H = 31, 30
    t = Toile(W, H, MATS, CONTOUR)
    c = 15.5
    for q, b in (([(c - 5, 8), (c - 11, 15), (c - 10.5, 22), (c - 13, 31)], .08), ([(c + 5, 8), (c + 11, 15), (c + 10.5, 22), (c + 13, 31)], -.06)):
        boucle(t, q, 4.0, 2.0, base=b)
    t.trait("peau", [(c, 22), (c, 29)], 2.8, 2.8, prof=3, base=-.10, bord="k")
    t.forme("peau", [(c - 11, 31, 1), (c - 10, 27.6), (c - 4, 26), (c + 4, 26), (c + 10, 27.6), (c + 11, 31, 1)], prof=4, base=.12, bord="sombre")
    perles(t, [(c - 5, 26.2), (c - 2, 28.6), (c + 2, 28.6), (c + 5, 26.2)])
    masse = [(c, 1.4), (c - 6, 2.6), (c - 10, 7.4), (c - 9.4, 14), (c - 7.6, 21), (c, 22), (c + 7.6, 21), (c + 9.4, 14), (c + 10, 7.4), (c + 6, 2.6)]
    t.forme("chev", masse, prof=6, contraste=1.15, base=.04, bord="k")
    t.ell("chev", c + .5, 2.6, 5.4, 3.2, prof=3, contraste=1.3, base=.06, bord="sombre")
    for q, k in (([(c - 8, 14), (c - 8.4, 9), (c - 5, 5)], 0), ([(c + 7.8, 14), (c + 8.2, 9), (c + 5, 5)], 0),
                 ([(c - 7, 11), (c - 7, 8), (c - 4, 4.6)], 3), ([(c - 9, 12), (c - 9, 8)], 3)):
        t.ligne("chev", q, k, si=True)
    t.tampon(c - 6.5, 7, GRAND, V, "k")
    boucle(t, [(c - 6.4, 8), (c - 7.6, 13), (c - 6.8, 20), (c - 8.6, 25), (c - 7.4, 30)], 1.5, .8, base=.1, bord="sombre")
    boucle(t, [(c + 6.4, 8), (c + 7.6, 13), (c + 6.8, 20), (c + 8.8, 25), (c + 7.6, 30)], 1.5, .8, base=-.06, bord="sombre")
    t.tampon(c - 7.5, 2, [".......y.......", "...y..ywy..y...", "y..yy.yey.yy..o", "yy.yoyyyyyoyo.o", "oyyoyoyoyoyoooo", ".w..w..w..w..w."],
             {"y": ("or", 3), "w": ("perle", 1), "o": ("or", 2), "e": ("eau", 3)}, None)
    t.lisser()
    return t.couleurs()


IMAGES = [("bossDiva", (diva, 0)), ("bossDiva2", (diva, 1)), ("bossDivaRage", (rage, 0)), ("bossDivaRage2", (rage, 1)), ("portraitDiva", (portrait, None))]
# repères en pixels de la toile (avant rognage) : visage, bouche
REPERES = {"bossDiva": ((29, 13), (29, 17)), "bossDiva2": ((29, 12), (29, 15)), "bossDivaRage": ((34, 13), (34, 18)), "bossDivaRage2": ((34, 13), (34, 18))}
SOL, ACCENT = "#14282e", "#e8c46a"
