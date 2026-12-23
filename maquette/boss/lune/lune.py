# La Lune (dernier boss) : astre-sculpture à visage, façon gravure ancienne.
# Le relief (sphère + traits + cratères) est une carte de hauteurs calculée en ×6, éclairée d'en haut à gauche,
# puis réduite à 80 × 80 et ramenée à une rampe de 8 tons, avec des tailles (hachures courbes) dans les passages.
# Les yeux, les lignes de paupières, la bouche et les larmes sont posés au pixel par-dessus.
import math
import os
import sys

import numpy as np

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(ICI))

N, SS, C, R = 80, 6, 40.0, 38.6

JOUR = ["#15152b", "#2b2e50", "#474d78", "#6b739b", "#949dbb", "#bfc6d6", "#e2e4e2", "#fffbe6"]
NUIT = ["#0a0a1a", "#101228", "#181b3a", "#222750", "#2f386c", "#434e8a"]
LARME = ["#4fa8d8", "#9fe8ff", "#f2ffff"]
ROUGE = ["#4a0a1c", "#a8142c", "#ff3b4f", "#ffd6c4"]
CONTOUR = "#0a0a18"


def grille(n=N, ss=SS, c=C, r=R):
    a = (np.arange(n * ss) + .5) / ss
    X, Y = np.meshgrid(a, a)
    return (X - c) / r, (Y - c) / r


def lisse(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def relief(U, V, bouche=0.0, oeil=0.0):
    r2 = U * U + V * V
    z = np.sqrt(np.clip(1.0 - r2 * .93, 0.0, 1)) * .50
    A = np.abs(U)

    def g(u0, v0, su, sv, a, ang=0.0, sym=True):
        uu = (A if sym else U) - u0
        vv = V - v0
        c, s = math.cos(ang), math.sin(ang)
        p, q = uu * c + vv * s, -uu * s + vv * c
        return a * np.exp(-(p / su) ** 2 - (q / sv) ** 2)

    h = z.copy()
    # arcades : deux arcs en accent circonflexe adouci, mélancoliques (remontent vers le centre)
    arc = np.where(A > .16, -.41 + .34 * np.clip(A - .16, 0, None) ** 1.5, -.41 + 1.2 * np.clip(.16 - A, 0, None) ** 1.3)
    h += .062 * np.exp(-((V - arc) / .060) ** 2) * lisse(.03, .16, A) * (1 - lisse(.52, .74, A))
    # orbites creuses
    h += g(.355, -.165, .235, .13, -.095)
    # globes et paupières bombées
    e = ((A - .355) / .205) ** 2 + ((V + .135) / .125) ** 2
    h += .085 * np.sqrt(np.clip(1 - e, 0, 1))
    # poches sous les yeux
    vp = .125 - .9 * (A - .35) ** 2
    h += .030 * np.exp(-((V - vp + .055) / .035) ** 2) * np.exp(-((A - .35) / .19) ** 4)
    h += -.013 * np.exp(-((V - vp) / .026) ** 2) * np.exp(-((A - .35) / .19) ** 4)
    # nez long
    larg = np.where(V < .1, .052 + .03 * lisse(-.35, .1, V), .082)
    h += .115 * np.exp(-(A / larg) ** 2) * lisse(-.46, -.18, V) * (1 - lisse(.17, .27, V)) * (.72 + .5 * lisse(-.3, .17, V))
    h += g(0, .175, .075, .06, .055, sym=False)
    h += g(.095, .195, .045, .045, .05)
    h += g(.05, .262, .05, .02, -.05)
    # pommettes, joues creuses
    h += g(.50, .17, .17, .10, .06, -.35)
    h += g(.46, .43, .13, .14, -.055, .3)
    # sillons du nez à la bouche
    d = np.abs(A - (.15 + .17 * np.sin(np.clip((V - .2) / .36, 0, 1.25) * 1.45)))
    h += -.020 * np.exp(-(d / .030) ** 2) * lisse(.17, .26, V) * (1 - lisse(.5, .62, V))
    # museau, lèvres
    b = bouche
    h += g(0, .43, .21, .13, .05, sym=False)
    h += g(0, .335, .025, .05, -.02, sym=False)
    h += g(.055, .405, .085, .030, .030)
    h += g(0, .505 + .20 * b, .12, .038, .038, sym=False)
    h += g(0, .575 + .20 * b, .13, .035, -.035, sym=False)
    # menton
    h += g(0, .70 + .1 * b, .15, .09, .07, sym=False)
    # tempes
    h += g(.74, -.22, .12, .25, -.04)

    def cratere(u0, v0, r, prof=.03, sym=False):
        d = np.sqrt((U - u0) ** 2 + (V - v0) ** 2) / r
        return -prof * np.exp(-(d / .72) ** 4) + prof * .75 * np.exp(-((d - 1.0) / .24) ** 2)

    for (u0, v0, r, p) in CRATERES:
        h += cratere(u0, v0, r, p)
    return h


CRATERES = [
    (-.30, -.73, .13, .024), (.13, -.81, .06, .020), (.36, -.69, .095, .024), (-.06, -.62, .04, .016),
    (-.63, -.52, .045, .016), (.60, -.52, .045, .018), (.845, -.10, .065, .022), (-.85, .06, .055, .018),
    (-.72, .42, .09, .024), (.73, .40, .05, .020), (.52, .68, .105, .026), (-.42, .75, .055, .020),
    (.82, .22, .035, .016), (-.55, .60, .035, .014), (-.14, -.91, .035, .014),
    (.22, -.63, .03, .014), (-.80, .30, .03, .012),
]


def albedo(U, V):
    """Mers : grandes taches sombres qui soutiennent les traits (front, tempe, joue)."""
    a = np.ones_like(U)

    def mer(u0, v0, su, sv, f, ang=0.0):
        nonlocal a
        c, s = math.cos(ang), math.sin(ang)
        uu, vv = U - u0, V - v0
        p, q = uu * c + vv * s, -uu * s + vv * c
        d = np.sqrt((p / su) ** 2 + (q / sv) ** 2) + .10 * np.sin(9 * U + 4 * V) + .08 * np.sin(13 * V - 6 * U)
        a = a * (1 - f * (1 - lisse(.78, 1.12, d)))
    mer(.42, -.50, .30, .13, .20, .25)
    mer(-.50, -.42, .22, .10, .14, -.4)
    mer(.62, .04, .17, .13, .16, .2)
    mer(-.66, .16, .13, .10, .12)
    mer(-.24, .80, .20, .08, .16, .2)
    mer(.33, .40, .12, .10, .12, .5)
    mer(-.02, -.74, .16, .07, .10)
    mer(.37, -.12, .30, .20, .13)
    mer(-.37, -.12, .30, .20, .12)
    return a


def flou(a, r):
    if r < 1:
        return a
    k = np.exp(-(np.arange(-2 * r, 2 * r + 1) / r) ** 2)
    k /= k.sum()
    b = np.pad(a, 2 * r, mode='edge')
    b = np.apply_along_axis(lambda m: np.convolve(m, k, 'valid'), 0, b)
    return np.apply_along_axis(lambda m: np.convolve(m, k, 'valid'), 1, b)


def lumiere(bouche=0.0, n=N, ss=SS, c=C, r=R):
    U, V = grille(n, ss, c, r)
    h = relief(U, V, bouche)
    pas = 1.0 / (r * ss)
    hy, hx = np.gradient(h, pas)
    hx, hy = np.clip(hx, -2.2, 2.2), np.clip(hy, -2.2, 2.2)
    nz = 1 / np.sqrt(hx * hx + hy * hy + 1)
    L = np.array([-.50, -.58, .645])
    L = L / np.linalg.norm(L)
    lam = np.clip((-hx * L[0] - hy * L[1] + L[2]) * nz, 0, 1)
    ao = np.clip((h - flou(h, int(ss * 3.2))) * 5.0, -.30, .16)
    v = (.10 + .86 * lam) * albedo(U, V) + ao
    dedans = (U * U + V * V) <= 1.0
    q = np.sqrt(U * U + V * V)
    v = v + .20 * lisse(.86, 1.0, q) * lisse(.15, .8, (U * .55 + V * .83))      # lumière réfléchie au bord sombre
    v = np.where(dedans, v, np.nan)
    m = v.reshape(n, ss, n, ss).transpose(0, 2, 1, 3).reshape(n, n, -1)
    couv = dedans.reshape(n, ss, n, ss).transpose(0, 2, 1, 3).reshape(n, n, -1).mean(-1)
    val = np.nansum(m, -1) / np.maximum(1, (~np.isnan(m)).sum(-1))
    return val, couv >= .5


# ---------------------------------------------------------------- mise en tons
def hachure(x, y):
    """Tailles de graveur : une ligne sur deux, courbées comme les parallèles de l'astre."""
    u = (x + .5 - C) / R
    return (y - int(round(9 * u * u))) % 2


def ton(v, x, y, nb, force=.30):
    """valeur 0..1 -> indice de ton, avec hachures dans le passage d'un ton à l'autre."""
    q = v * nb
    i = math.floor(q)
    f = q - i
    if f > 1 - force and hachure(x, y):
        i += 1
    elif f < 0:
        i -= 1
    return max(0, min(nb - 1, i))


class Image80:
    def __init__(s, n=N):
        s.n = n
        s.p = [[None] * n for _ in range(n)]

    def pose(s, x, y, c):
        if 0 <= x < s.n and 0 <= y < s.n:
            s.p[y][x] = c


def terminateur(phase, y):
    """abscisse de la limite jour / nuit sur la ligne y. phase = 1 pleine, 0 quartier, -1 nouvelle."""
    v = (y + .5 - C) / R
    return C + phase * R * math.sqrt(max(0.0, 1 - v * v))


PHASES = [1.0, .52, .02, -.52, -1.0]


def oeil(I, cx, cy, sens, etat, J, limite, rouge=False, W=9.0):
    """Un œil au pixel. cx, cy : centre ; sens = -1 œil gauche de l'image, +1 droit.
    etat : 'las' (paupière lourde à mi-hauteur) ou 'ouvert' ; J : cet œil est-il au soleil ?"""
    ouvert = etat != 'las'
    haut, bas = (5.2, 4.4) if ouvert else (2.1, 3.3)
    rI = 3.7 if ouvert else 3.9
    icx, icy = cx - .2 * sens, cy + (.2 if ouvert else .5)
    pup = 1.3 if ouvert else 1.7
    for x in range(int(cx - W) - 2, int(cx + W) + 3):
        t = (x + .5 - cx) / W
        if abs(t) > 1.12:
            continue
        k = max(0.0, 1 - t * t)
        chute = 1.9 * max(0.0, t * sens) ** 2 - .3 * max(0.0, -t * sens) ** 2   # coin externe tombant
        yh = cy + chute - haut * k ** (.62 if ouvert else .8)
        yb = cy + chute + bas * k ** .75
        for y in range(int(yh) - 7, int(yb) + 5):
            yc = y + .5
            if abs(t) <= 1 and yh <= yc <= yb:
                d = math.hypot(x + .5 - icx, yc - icy)
                ombre = yc - yh < (1.0 if ouvert else 1.3)
                if rouge:
                    c = ROUGE[0] if d > rI + .9 else ROUGE[1] if d > rI else ROUGE[2] if d > rI - 1.3 else ROUGE[3]
                    if d <= pup:
                        c = CONTOUR
                elif J:
                    c = JOUR[6]
                    if ombre or abs(t) > .86:
                        c = JOUR[4]
                    if limite(y) - x < 7:
                        c = JOUR[4] if limite(y) - x > 3.5 else JOUR[3]
                    if d <= rI:
                        c = JOUR[1]
                        if d <= rI - 1:
                            c = JOUR[3] if yc > icy + .4 else JOUR[2]
                            if ouvert:
                                c = LARME[1] if yc > icy + .4 else LARME[0]
                        if d <= pup:
                            c = CONTOUR
                else:
                    c = NUIT[2] if not ombre else NUIT[1]
                    if d <= rI:
                        c = LARME[0] if d > rI - 1.1 else LARME[1]
                        if ouvert and d <= rI - 1.1:
                            c = LARME[2] if yc > icy else LARME[1]
                        if d <= pup:
                            c = NUIT[0]
                I.pose(x, y, c)
            elif abs(t) <= 1.06 and yh - (1.4 if ouvert else 2.0) <= yc < yh:
                I.pose(x, y, CONTOUR if rouge or not J else JOUR[0])
            elif abs(t) <= .92 and yb < yc <= yb + 1.0:
                I.pose(x, y, CONTOUR if rouge else JOUR[2] if J else NUIT[0])
        # paupière supérieure : dôme lisse entre le pli et les cils
        ypl = yh - (2.2 if ouvert else 2.6) - (1.6 if ouvert else 4.0) * k ** .5
        if abs(t) <= .96:
            fin = int(yh - (1.4 if ouvert else 2.0) + .5)
            for y in range(int(ypl) + 1, fin):
                p = (y - ypl) / max(1, fin - ypl)
                e = -t * .55 + .55 - p * .55 - (.16 if sens > 0 else 0)
                if J:
                    I.pose(x, y, JOUR[6 if e > .55 else 5 if e > .18 else 4 if e > -.15 else 3])
                elif not rouge:
                    I.pose(x, y, NUIT[4 if e > .5 else 3 if e > 0 else 2])
                else:
                    I.pose(x, y, NUIT[2 if e > .3 else 1])
            I.pose(x, int(ypl), JOUR[1] if J else NUIT[0])
    if J:
        for dx, dy in ((-2, -1), (-1, -1), (-2, 0)) if not ouvert else ((-2, -2), (-1, -2), (-2, -1)):
            I.pose(int(icx) + dx, int(icy) + dy, JOUR[7])


def larme(I, pts, jour, goutte=True, rouge=False, large=2):
    """Coulée de lumière : filet qui suit la joue, puis une goutte."""
    cl, mi, so = (ROUGE[3], ROUGE[2], ROUGE[1]) if rouge else (LARME[2], LARME[1], LARME[0])
    ch = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        for y in range(y0, y1):
            ch.append((int(round(x0 + (x1 - x0) * (y - y0) / (y1 - y0))), y))
    n = len(ch)
    for i, (x, y) in enumerate(ch):
        J = jour(x, y)
        if J:
            I.pose(x - 1, y, JOUR[3])
            I.pose(x + large, y, JOUR[2])
        I.pose(x, y, cl if J or i % 5 < 3 else mi)
        if large > 1:
            I.pose(x + 1, y, mi if J else so)
    if goutte:
        x, y = pts[-1]
        for dy, l in enumerate((".sms.", "smcms", "scccs", "smcms", ".sss.")):
            for dx, ch_ in enumerate(l):
                if ch_ != '.':
                    I.pose(x - 1 + dx - (0 if large > 1 else 1), y + dy, {'s': so, 'm': mi, 'c': cl}[ch_])


def bouche(I, ouv, jour, rouge=False):
    if ouv <= 0:
        cy, W = 56.4, 8.6
        for x in range(int(C - W) - 1, int(C + W) + 2):
            t = (x + .5 - C) / W
            if abs(t) > 1:
                continue
            y = int(cy + 2.6 * abs(t) ** 2.4 - .8 * (abs(t) < .14))
            I.pose(x, y, JOUR[0] if jour(x, y) else NUIT[0])
            if .55 < abs(t) < .9:
                I.pose(x, y + 1, JOUR[2] if jour(x, y) else NUIT[1])
        return
    cx, cy, rx, ry = C, 60.6, 6.7, 7.3
    for y in range(int(cy - ry) - 2, int(cy + ry) + 3):
        for x in range(int(cx - rx) - 2, int(cx + rx) + 3):
            ny = (y + .5 - cy) / ry
            l = rx * (1 - .16 * max(0, -ny))          # plus étroite en haut
            d = math.hypot((x + .5 - cx) / l, ny)
            J = jour(x, y)
            if d <= 1:
                c = CONTOUR
                g = math.hypot((x + .5 - cx) / 3.6, (y + .5 - cy - 1.2) / 3.6)
                P = (ROUGE[0], ROUGE[1], ROUGE[2], ROUGE[3]) if rouge else (JOUR[1], LARME[0], LARME[1], LARME[2])
                if g < 1.32:
                    c = P[0]
                if g < 1.0:
                    c = P[1]
                if g < .72:
                    c = P[2]
                if g < .40:
                    c = P[3]
                I.pose(x, y, c)
            elif d <= 1.17:
                # lèvres tendues : claires en haut à gauche, sombres en bas à droite
                e = -(x + .5 - cx) / rx * .5 - ny * .6
                if J:
                    I.pose(x, y, JOUR[6 if e > .35 else 5 if e > 0 else 4])
                elif rouge:
                    I.pose(x, y, ROUGE[0])
                else:
                    I.pose(x, y, NUIT[4 if e > .1 else 3])


FISSURES = [
    [(57, 9), (55, 13), (58, 17), (56, 21), (59, 25)], [(58, 17), (62, 19), (63, 22)],
    [(13, 60), (17, 58), (19, 61), (24, 62)],
]


def fissure(I, pts, jour, masque):
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(n):
            x, y = int(round(x0 + (x1 - x0) * i / n)), int(round(y0 + (y1 - y0) * i / n))
            J = jour(x, y)
            if I.p[y][x] is None:
                continue
            I.pose(x, y, JOUR[1] if J else CONTOUR)
            if J and I.p[y][x + 1] in JOUR and jour(x + 1, y):
                I.pose(x + 1, y, JOUR[min(6, JOUR.index(I.p[y][x + 1]) + 1)])


def lisser(I):
    """Retire les poussières : pixel dont le ton s'écarte de deux crans de tous ses voisins directs."""
    for rampe in (JOUR, NUIT):
        ch = []
        for y in range(1, N - 1):
            for x in range(1, N - 1):
                c = I.p[y][x]
                if c not in rampe:
                    continue
                t = rampe.index(c)
                vs = sorted(rampe.index(I.p[y + b][x + a]) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if I.p[y + b][x + a] in rampe)
                if len(vs) == 4 and (all(q - t >= 1 for q in vs) or all(t - q >= 1 for q in vs)):
                    ch.append((x, y, rampe[vs[1] if vs[0] > t else vs[2]]))
        for x, y, c in ch:
            I.p[y][x] = c


def lune(phase, attaque=False):
    ph = PHASES[phase]
    val, masque = lumiere(.9 if attaque else 0.0)
    I = Image80()
    nouvelle = phase == 4

    def jour(x, y):
        return x + .5 < terminateur(ph, y) and not nouvelle

    for y in range(N):
        tx = terminateur(ph, y)
        for x in range(N):
            if not masque[y, x]:
                continue
            v = float(val[y, x])
            d = tx - (x + .5)
            if jour(x, y):
                if phase:
                    v = v * (.30 + .70 * min(1, max(0, d) / 9.0) ** .7)
                I.pose(x, y, JOUR[ton(max(0, (v - .04) * 1.0), x, y, 8)])
            else:
                n = .03 + .70 * v
                if nouvelle:
                    n = n * .62
                I.pose(x, y, NUIT[ton(n, x, y, 6, .25)])
    lisser(I)
    for f in FISSURES:
        fissure(I, f, jour, masque)
    for sens in (-1, 1):
        cx = C + sens * 14.2
        oeil(I, cx, 35.6, sens, 'ouvert' if attaque or nouvelle else 'las', jour(int(cx), 35),
             lambda y: terminateur(ph, y) if 0 < phase < 4 else 999, nouvelle)
    # larmes
    r = nouvelle
    if attaque:
        larme(I, [(24, 41), (22, 48), (22, 55), (24, 63)], jour, rouge=r)
        larme(I, [(54, 41), (56, 48), (56, 55), (54, 61)], jour, rouge=r)
    else:
        larme(I, [(24, 40), (22, 47), (22, 53)], jour, rouge=r)
        larme(I, [(54, 40), (56, 47), (55, 58)], jour, rouge=r)
    bouche(I, 1 if attaque else 0, jour, nouvelle)
    # liseré du bord dans l'ombre (lumière cendrée), pâle et net pour la nouvelle lune
    for y in range(N):
        for x in range(N):
            if masque[y, x] and not jour(x, y):
                dx, dy = x + .5 - C, y + .5 - C
                q = math.hypot(dx, dy)
                a = (-dx * .55 - dy * .83) / max(1, q)     # 1 en haut à gauche
                if nouvelle:
                    ep = 1.0 + 1.3 * max(0, a)
                    if q > R - ep:
                        I.pose(x, y, JOUR[6] if a > .55 else JOUR[5] if a > .1 else JOUR[4] if a > -.35 else JOUR[3] if a > -.75 else JOUR[2])
                    elif q > R - ep - 1:
                        I.pose(x, y, JOUR[2] if a > .1 else NUIT[5] if a > -.5 else NUIT[3])
                elif any(not (0 <= x + a_ < N and 0 <= y + b_ < N and masque[y + b_, x + a_]) for a_, b_ in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    I.pose(x, y, NUIT[5] if abs(a) < .8 else NUIT[4])
    for y in range(N):
        for x in range(N):
            if I.p[y][x] is None and any(0 <= x + a < N and 0 <= y + c < N and masque[y + c, x + a]
                                         for a, c in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                I.pose(x, y, CONTOUR)
    return I.p


# ---------------------------------------------------------------- portrait
OEIL_P = [".22222.",
          "2566653",
          "0000000",
          "0637163",
          ".53135.",
          "..333.."]


def portrait():
    """la gibbeuse en petit : mêmes traits, plus gros dans le disque."""
    global CRATERES
    n, c, r = 30, 15.0, 14.2
    garde = CRATERES
    CRATERES = [(-.34, -.72, .15, .03), (.40, -.70, .11, .03), (-.76, .44, .11, .03), (.55, .68, .12, .03), (.84, -.04, .08, .03)]
    val, masque = lumiere(0.0, n, 12, c, r)
    CRATERES = garde
    P = [[None] * n for _ in range(n)]
    lim = lambda y: c + .66 * r * math.sqrt(max(0, 1 - ((y + .5 - c) / r) ** 2))
    for y in range(n):
        for x in range(n):
            if masque[y, x]:
                v = float(val[y, x])
                d = lim(y) - x - .5
                if d > 0:
                    v *= .40 + .60 * min(1, d / 4) ** .7
                    P[y][x] = JOUR[max(0, min(7, int((v - .02) * 8)))]
                else:
                    P[y][x] = NUIT[max(0, min(5, int((.06 + .70 * v) * 6)))]
    for x0, m in ((6, 0), (17, 1)):
        for j, l in enumerate(OEIL_P):
            for i, ch in enumerate(l[::-1] if m else l):
                if ch != '.':
                    P[11 + j][x0 + i] = JOUR[max(0, int(ch) - (1 if m and ch in '56' else 0))]
        P[14][x0 + 3] = CONTOUR
        P[14][x0 + 2] = JOUR[7]
    # bouche
    for x, y in ((11, 23), (12, 22), (13, 22), (14, 22), (15, 22), (16, 22), (17, 22), (18, 23)):
        P[y][x] = JOUR[0]
    for x in (13, 14, 15, 16):
        P[24][x] = JOUR[2]
    # larmes
    for x, y0, y1 in ((8, 17, 21), (21, 17, 22)):
        for y in range(y0, y1):
            P[y][x] = LARME[2] if y % 3 else LARME[1]
            P[y][x + 1] = JOUR[3] if x < 15 else JOUR[2]
        for dx, dy, k in ((0, 0, 2), (0, 1, 2), (-1, 1, 1), (1, 1, 1), (0, 2, 0)):
            P[y1 + dy][x + dx] = LARME[k]
    for y in range(n):
        for x in range(n):
            if P[y][x] is None and any(0 <= x + a < n and 0 <= y + b < n and masque[y + b, x + a] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                P[y][x] = CONTOUR
    return P


IMAGES = [("bossLune%d%s" % (p, "b" if a else ""), (lambda k, p=p, a=a: lune(p, a), 0)) for a in (False, True) for p in range(5)] + [("portraitLune", (portrait, None))]
REPERES = {"bossLune%d%s" % (p, "b" if a else ""): ((40, 40), (40, 61 if a else 57)) for a in (0, 1) for p in range(5)}
SOL, ACCENT = "#1b1b30", "#cfe8ff"
