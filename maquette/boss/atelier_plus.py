# Atelier commun des boss des mondes 4 à 6 : formes courbes (Catmull-Rom), volumes ombrés par inflation,
# plis de tissu, lianes et mèches effilées, tampons dessinés à la main, contours, contrôle du format et planche.
import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFont

LETTRES = "abcdefghijlmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
SS = 8
_l = np.array([-.55, -.62, .56])
LUM = _l / np.linalg.norm(_l)


def courbe(pts, ferme=False, pas=14):
    """Catmull-Rom passant par les points. Un point (x, y, 1) est un coin vif."""
    P = [(p[0], p[1]) for p in pts]
    coin = [len(p) > 2 and p[2] for p in pts]
    n = len(P)
    out = []
    for i in range(n if ferme else n - 1):
        p1, p2 = P[i], P[(i + 1) % n]
        p0 = P[(i - 1) % n] if (ferme or i > 0) else p1
        p3 = P[(i + 2) % n] if (ferme or i + 2 < n) else p2
        if coin[i]:
            p0 = p1
        if coin[(i + 1) % n]:
            p3 = p2
        for k in range(pas):
            t = k / pas
            t2, t3 = t * t, t * t * t
            out.append(tuple(.5 * (2 * p1[a] + (p2[a] - p0[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t2
                                   + (3 * p1[a] - p0[a] - 3 * p2[a] + p3[a]) * t3) for a in (0, 1)))
    if not ferme:
        out.append(P[-1])
    return out


class Toile:
    def __init__(s, W, H, mats, contour="#0d0a14"):
        s.W, s.H, s.mats, s.contour = W, H, {**mats, "k": [contour]}, contour
        s.mat = np.full((H, W), None, dtype=object)
        s.ton = np.zeros((H, W), int)
        s.piece = np.full((H, W), -1, int)
        s.bord = {}
        s.n = 0
        s.dx = s.dy = 0

    # ------------------------------------------------------------ masques
    def masque(s, pts, lisse=True, seuil=.5):
        P = courbe(pts, True) if lisse else [(p[0], p[1]) for p in pts]
        im = Image.new("L", (s.W * SS, s.H * SS), 0)
        ImageDraw.Draw(im).polygon([((x + s.dx) * SS, (y + s.dy) * SS) for x, y in P], fill=255)
        return s._reduit(im, seuil)

    def _reduit(s, im, seuil):
        a = np.asarray(im, float) / 255
        return a.reshape(s.H, SS, s.W, SS).mean((1, 3)) >= seuil

    def masque_ell(s, cx, cy, rx, ry):
        Y, X = np.mgrid[0:s.H, 0:s.W]
        return ((X + .5 - cx - s.dx) / rx) ** 2 + ((Y + .5 - cy - s.dy) / ry) ** 2 <= 1

    def masque_trait(s, pts, r0, r1, lisse=True, seuil=.42, rm=None):
        """trait effilé : rayon r0 au départ, r1 au bout (rm au milieu si donné)."""
        P = courbe(pts) if lisse else [(p[0], p[1]) for p in pts]
        im = Image.new("L", (s.W * SS, s.H * SS), 0)
        d = ImageDraw.Draw(im)
        n = len(P)
        for i in range(n - 1):
            for k in range(3):
                t = (i + k / 3) / (n - 1)
                r = (r0 + (r1 - r0) * t) if rm is None else (r0 + (rm - r0) * 2 * t if t < .5 else rm + (r1 - rm) * (2 * t - 1))
                x = P[i][0] + (P[i + 1][0] - P[i][0]) * k / 3 + s.dx
                y = P[i][1] + (P[i + 1][1] - P[i][1]) * k / 3 + s.dy
                d.ellipse([(x - r) * SS, (y - r) * SS, (x + r) * SS, (y + r) * SS], fill=255)
        return s._reduit(im, seuil)

    # ------------------------------------------------------------ peinture
    def volume(s, m, prof=4.0, doux=1):
        """lumière 0..1 d'une forme gonflée comme un coussin."""
        d = np.zeros(m.shape)
        cur = np.pad(m, 1)
        k = 0
        while cur.any() and k < prof + 3:
            d += cur[1:-1, 1:-1]
            c = cur
            e = c.copy()
            e[1:-1, 1:-1] = c[1:-1, 1:-1] & c[:-2, 1:-1] & c[2:, 1:-1] & c[1:-1, :-2] & c[1:-1, 2:]
            if k % 2:
                e[1:-1, 1:-1] &= c[:-2, :-2] & c[2:, 2:] & c[:-2, 2:] & c[2:, :-2]
            cur = e
            k += 1
        t = np.clip(d / prof, 0, 1)
        h = np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1)) * prof * .8
        for _ in range(doux):
            q = np.pad(h, 1, mode="edge")
            h = (q[1:-1, 1:-1] * 2 + q[:-2, 1:-1] + q[2:, 1:-1] + q[1:-1, :-2] + q[1:-1, 2:]) / 6
        hy, hx = np.gradient(np.pad(h, 1))
        hy, hx = hy[1:-1, 1:-1], hx[1:-1, 1:-1]
        nz = 1 / np.sqrt(hx * hx + hy * hy + 1)
        return np.clip((-hx * LUM[0] - hy * LUM[1] + LUM[2]) * nz, 0, 1)

    def peins(s, m, mat, val=None, prof=4.0, base=0.0, contraste=1.0, ton=None, bord="sombre", plis=None, neuve=True, doux=1):
        """m : masque. val : lumière (sinon volume). plis(x, y) -> ajout. bord : 'k', 'sombre' ou None."""
        if neuve:
            s.n += 1
            s.bord[s.n] = bord
        nb = len(s.mats[mat])
        if ton is None:
            v = s.volume(m, prof, doux) if val is None else val
            v = .5 + (v - .56) * contraste + base
            if plis is not None:
                Y, X = np.mgrid[0:s.H, 0:s.W]
                v = v + np.vectorize(plis)(X + .5 - s.dx, Y + .5 - s.dy)
            t = np.clip(np.floor(v * nb), 0, nb - 1).astype(int)
        else:
            t = np.full(m.shape, ton if ton >= 0 else nb + ton)
        # séparation : la pièce de derrière s'assombrit au contact de celle de devant
        if neuve and bord:
            q = np.pad(m, 1)
            vois = (q[:-2, 1:-1] | q[2:, 1:-1] | q[1:-1, :-2] | q[1:-1, 2:]) & ~m
            for y, x in zip(*np.nonzero(vois)):
                if s.mat[y, x] is not None:
                    if bord == "k":
                        s.mat[y, x] = "k"
                        s.ton[y, x] = 0
                    elif s.mat[y, x] != "k":
                        s.ton[y, x] = 0
        s.mat[m] = mat
        s.ton[m] = t[m]
        s.piece[m] = s.n
        return m

    def forme(s, mat, pts, lisse=True, **k):
        return s.peins(s.masque(pts, lisse), mat, **k)

    def ell(s, mat, cx, cy, rx, ry, **k):
        return s.peins(s.masque_ell(cx, cy, rx, ry), mat, **k)

    def trait(s, mat, pts, r0, r1, rm=None, lisse=True, seuil=.42, **k):
        return s.peins(s.masque_trait(pts, r0, r1, lisse, seuil, rm), mat, **k)

    def pt(s, x, y, mat, ton=0, si=False):
        x, y = int(x + s.dx), int(y + s.dy)
        if 0 <= x < s.W and 0 <= y < s.H and (not si or s.mat[y, x] is not None):
            s.mat[y, x] = mat
            s.ton[y, x] = ton if mat == "k" or ton >= 0 else len(s.mats[mat]) + ton

    def efface(s, m):
        s.mat[m] = None

    def ligne(s, mat, pts, ton, lisse=True, si=False):
        P = courbe(pts) if lisse else [(p[0], p[1]) for p in pts]
        vus = []
        for (x0, y0), (x1, y1) in zip(P, P[1:]):
            n = max(1, int(max(abs(x1 - x0), abs(y1 - y0)) * 3))
            for i in range(n + 1):
                q = (int(math.floor(x0 + (x1 - x0) * i / n)), int(math.floor(y0 + (y1 - y0) * i / n)))
                if not vus or vus[-1] != q:
                    # pas d'escalier en L : on retire le coin
                    if len(vus) >= 2 and abs(q[0] - vus[-2][0]) == 1 and abs(q[1] - vus[-2][1]) == 1:
                        vus.pop()
                    vus.append(q)
        for x, y in vus:
            s.pt(x, y, mat, ton, si)
        return vus

    def tampon(s, x, y, lignes, code, bord=None, si=False):
        """dessin à la main. code : lettre -> (matière, ton). bord='k' : cerné."""
        x, y = int(x), int(y)
        if bord:
            pl = lambda i, j: 0 <= j < len(lignes) and 0 <= i < len(lignes[j]) and lignes[j][i] != "."
            H, W = len(lignes), max(map(len, lignes))
            for j in range(-1, H + 1):
                for i in range(-1, W + 1):
                    if not pl(i, j) and any(pl(i + a, j + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                        if bord == "k":
                            s.pt(x + i, y + j, "k", 0)
                        elif 0 <= y + j + s.dy < s.H and 0 <= x + i + s.dx < s.W and s.mat[y + j + s.dy, x + i + s.dx] not in (None, "k"):
                            s.ton[y + j + s.dy, x + i + s.dx] = 0
        for j, l in enumerate(lignes):
            for i, c in enumerate(l):
                if c != ".":
                    s.pt(x + i, y + j, *code[c], si=si)

    # ------------------------------------------------------------ finition
    def lisser(s):
        """un pixel dont le ton n'a aucun voisin semblable (même matière) prend le ton médian."""
        ch = []
        for y in range(1, s.H - 1):
            for x in range(1, s.W - 1):
                m = s.mat[y, x]
                if m in (None, "k"):
                    continue
                v = sorted(s.ton[y + b, x + a] for a in (-1, 0, 1) for b in (-1, 0, 1) if (a or b) and s.mat[y + b, x + a] == m)
                if len(v) >= 6 and s.ton[y, x] not in v:
                    ch.append((x, y, v[len(v) // 2]))
        for x, y, t in ch:
            s.ton[y, x] = t

    def couleurs(s, contour=True):
        g = [[None] * s.W for _ in range(s.H)]
        for y in range(s.H):
            for x in range(s.W):
                m = s.mat[y, x]
                if m is not None:
                    g[y][x] = s.contour if m == "k" else s.mats[m][s.ton[y, x]]
        if contour:
            aj = []
            for y in range(s.H):
                for x in range(s.W):
                    if g[y][x] is None and any(0 <= x + a < s.W and 0 <= y + b < s.H and s.mat[y + b, x + a] is not None
                                               and s.mat[y + b, x + a] not in SANS_CONTOUR
                                               for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                        aj.append((x, y))
            for x, y in aj:
                g[y][x] = s.contour
        return g


SANS_CONTOUR = set()


def rogne(g):
    ys = [y for y, l in enumerate(g) if any(l)]
    xs = [x for x in range(len(g[0])) if any(l[x] for l in g)]
    return [l[min(xs):max(xs) + 1] for l in g[min(ys):max(ys) + 1]], min(xs), min(ys)


def cadre(gs, centre=False):
    """rogne plusieurs images d'une même animation avec le même cadre (superposables).
    centre : garde le personnage au milieu (rognage égal à gauche et à droite)."""
    ys = [y for g in gs for y, l in enumerate(g) if any(l)]
    xs = [x for g in gs for x in range(len(g[0])) if any(l[x] for l in g)]
    a, b, c, d = min(xs), max(xs) + 1, min(ys), max(ys) + 1
    if centre:
        W = len(gs[0][0])
        a = min(a, W - b)
        b = W - a
    return [[l[a:b] for l in g[c:d]] for g in gs], a, c


def en_lettres(g, contour):
    """grille de couleurs -> (lignes, palette), une lettre par couleur, contrôles compris."""
    cs = []
    for l in g:
        for c in l:
            if c and c != contour and c not in cs:
                cs.append(c)
    cs.sort(key=lambda c: sum(int(c[i:i + 2], 16) for i in (1, 3, 5)))
    assert len(cs) <= len(LETTRES), len(cs)
    let = {c: LETTRES[i] for i, c in enumerate(cs)}
    let[contour] = "k"
    lignes = ["".join(let[c] if c else "." for c in l) for l in g]
    util = {c for l in lignes for c in l if c != "."}
    return lignes, {v: k for k, v in let.items() if v in util}


def controle(nom, lignes, pal):
    assert len({len(l) for l in lignes}) == 1, (nom, "lignes de longueurs différentes")
    for l in lignes:
        for c in l:
            assert c == "." or (c in pal and c.isascii() and c.isalnum()), (nom, c)
    for k, v in pal.items():
        assert len(k) == 1 and k.isascii() and k.isalnum() and len(v) == 7 and v[0] == "#", (nom, k, v)
        int(v[1:], 16)


# ---------------------------------------------------------------- planche
HEROS = [".....kkkk.....", "...kkhhhhkk...", "..khhhhhhhhk..", "..khHhhhhHhk..", "..kHssssssHk..",
         "..kHsessesHk..", "..khssssssHk..", ".kkhHssdsHhkk.", "kcCkkggggkkCck", "kcCkwwrrwwkCck",
         "kcCkkwrrwkkCck", "kccCkppppkCcck", "kRcCkppppkCcRk", "kRccCkppkCccRk", ".kRcckbkkbkcRk",
         "..kRkkbk.kbkk.", "...kk.bk.kb...", "......kk.kk..."]
P_HEROS = {"k": "#0e0a16", "h": "#e6e2f2", "H": "#a7a0c8", "s": "#f0d2bc", "d": "#c99c86", "e": "#d0303f",
           "c": "#22305e", "C": "#3b4f94", "R": "#b3263a", "g": "#e3b44c", "w": "#e8e4f4", "r": "#b3263a",
           "p": "#2a1f45", "b": "#1a1426"}


def rvb(c):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))


def image(lignes, pal, e=1):
    im = Image.new("RGBA", (len(lignes[0]), len(lignes)), (0, 0, 0, 0))
    for y, l in enumerate(lignes):
        for x, c in enumerate(l):
            if c != ".":
                im.putpixel((x, y), rvb(pal[c]) + (255,))
    return im.resize((im.width * e, im.height * e), 0) if e > 1 else im


def fonce(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in (rvb(c) if isinstance(c, str) else c))


def sol(w, h, coul):
    """dalles du monde en pixels natifs."""
    im = Image.new("RGB", (w, h), rvb(coul))
    d = ImageDraw.Draw(im)
    for j in range(0, h // 16 + 2):
        for i in range(-1, w // 16 + 2):
            x, y = i * 16 + (8 if j % 2 else 0), j * 16
            if (i * 7 + j * 13) % 5 == 0:
                d.rectangle([x, y, x + 15, y + 15], fill=fonce(coul, 1.10))
            d.line([x, y, x + 15, y], fill=fonce(coul, .72))
            d.line([x, y, x, y + 15], fill=fonce(coul, .72))
            d.line([x + 1, y + 1, x + 15, y + 1], fill=fonce(coul, 1.16))
    return im


def police(t):
    for f in ("C:/Windows/Fonts/consolab.ttf", "C:/Windows/Fonts/arialbd.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, t)
    return ImageFont.load_default()


def planche(items, chemin, coul, accent, e=4, cols=4, ombre=True, heros=True):
    """items : (nom, lignes, pal). Chaque case : sol du monde, sprite, héros à la même échelle, légende."""
    Wm = max(len(i[1][0]) for i in items) + (24 if heros else 8)
    Hm = max(len(i[1]) for i in items) + 10
    rang = (len(items) + cols - 1) // cols
    bas = 26
    out = Image.new("RGB", (cols * (Wm * e + 4), rang * (Hm * e + bas + 4)), (10, 8, 16))
    d = ImageDraw.Draw(out)
    f = police(15)
    for k, (nom, li, pal) in enumerate(items):
        c = sol(Wm, Hm, coul).convert("RGBA")
        w, h = len(li[0]), len(li)
        x, y = (Wm - w - (18 if heros else 0)) // 2, Hm - h - 5
        if ombre:
            o = Image.new("RGBA", c.size, (0, 0, 0, 0))
            ImageDraw.Draw(o).ellipse([x + w * .16, y + h - 4, x + w * .84, y + h + 3], fill=(0, 0, 0, 110))
            c.alpha_composite(o)
        c.alpha_composite(image(li, pal), (x, y))
        if heros:
            c.alpha_composite(image(HEROS, P_HEROS), (Wm - 17, Hm - 23))
        X, Y = (k % cols) * (Wm * e + 4) + 2, (k // cols) * (Hm * e + bas + 4) + 2
        out.paste(c.convert("RGB").resize((Wm * e, Hm * e), 0), (X, Y))
        d.text((X + 6, Y + Hm * e + 5), nom, font=f, fill=accent)
        d.text((X + Wm * e - 130, Y + Hm * e + 5), "%dx%d  %d c." % (w, h, len(pal)), font=f, fill=(130, 130, 150))
    out.save(chemin)
