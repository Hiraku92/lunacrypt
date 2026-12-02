# Atelier de dessin des propositions du Roi des Ossements.
# Dessine chaque proposition avec des formes (ellipses, polygones, traits, tampons),
# applique un ombrage automatique (lumière en haut à gauche), un contour sombre,
# puis écrit sprites.py au format du jeu (lignes de lettres + palette).
import math, os

ICI = os.path.dirname(os.path.abspath(__file__))

# Matières : lettres (clair -> sombre) et couleurs.
MATS = {
    "os":    ("wbcd", ["#f6efd6", "#d6c9a0", "#a3966c", "#625839"]),
    "vert":  ("Ggv",  ["#e2fff0", "#7fffb0", "#239960"]),
    "or":    ("yonN", ["#ffe48a", "#dba23a", "#9c6026", "#553014"]),
    "rouge": ("rRmM", ["#d4505c", "#9e2438", "#661630", "#360a1a"]),
    "robe":  ("pPqQ", ["#6c6488", "#463e60", "#2b2642", "#18142a"]),
    "fer":   ("iIjJ", ["#a9a295", "#746c62", "#4e4640", "#2a2422"]),
    "rouille": ("uU", ["#c4703a", "#7c3a1e"]),
    "noir":  ("k",    ["#0b0909"]),
}
LETTRE = {}
for m, (ls, cs) in MATS.items():
    for i, l in enumerate(ls):
        LETTRE[l] = (m, i, cs[i])
LUMIERE = (-0.42, -0.91)


class Toile:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.m = [[None] * w for _ in range(h)]  # (mat, ton|None, part)
        s.z = 0
        s.sep = {}
        s.dx = 0  # marge à gauche (et à droite) ajoutée autour du dessin

    def part(s, sep=True):
        s.z += 1
        s.sep[s.z] = sep
        return s.z

    def put(s, x, y, mat, ton=None, p=None, miroir=False):
        lw = s.w - 2 * s.dx
        for xx in ([x + s.dx, lw - 1 - x + s.dx] if miroir else [x + s.dx]):
            if 0 <= xx < s.w and 0 <= y < s.h:
                s.m[y][xx] = (mat, ton, p)

    def efface(s, x, y, miroir=False):
        lw = s.w - 2 * s.dx
        for xx in ([x + s.dx, lw - 1 - x + s.dx] if miroir else [x + s.dx]):
            if 0 <= xx < s.w and 0 <= y < s.h:
                s.m[y][xx] = None

    # --- formes ---
    def ellipse(s, cx, cy, rx, ry, mat, ton=None, miroir=False, sep=True, p=None):
        p = p or s.part(sep)
        for y in range(s.h):
            for x in range(-s.dx, s.w):
                if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1:
                    s.put(x, y, mat, ton, p, miroir)
        return p

    def poly(s, pts, mat, ton=None, miroir=False, sep=True, p=None):
        p = p or s.part(sep)
        n = len(pts)
        for y in range(s.h):
            for x in range(-s.dx, s.w):
                px, py = x + .5, y + .5
                dedans = False
                for i in range(n):
                    x1, y1 = pts[i]; x2, y2 = pts[(i + 1) % n]
                    if (y1 > py) != (y2 > py):
                        xi = x1 + (py - y1) * (x2 - x1) / (y2 - y1)
                        if px < xi:
                            dedans = not dedans
                if dedans:
                    s.put(x, y, mat, ton, p, miroir)
        return p

    def rect(s, x, y, w, h, mat, ton=None, miroir=False, sep=True, p=None):
        p = p or s.part(sep)
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                s.put(xx, yy, mat, ton, p, miroir)
        return p

    def trait(s, x0, y0, x1, y1, mat, ton=None, ep=1, miroir=False, sep=True, p=None):
        p = p or s.part(sep)
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        while True:
            for a in range(ep):
                for b in range(ep):
                    s.put(x0 + a, y0 + b, mat, ton, p, miroir)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy; x0 += sx
            if e2 <= dx:
                err += dx; y0 += sy
        return p

    def tampon(s, x, y, lignes, miroir=False, sep=False, p=None, auto="", cerne=False):
        """Lettres du jeu posées telles quelles ; lettres dans `auto` = ombrage auto.
        cerne=True : entoure le tampon d'un trait sombre (pour détacher un crâne d'un tas)."""
        p = p or s.part(sep)
        if cerne:
            H, W = len(lignes), len(lignes[0])
            plein = lambda i, j: 0 <= j < H and 0 <= i < W and lignes[j][i] not in '. '
            for j in range(-1, H + 1):
                for i in range(-1, W + 1):
                    if not plein(i, j) and any(plein(i + a, j + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                        s.put(x + i, y + j, "noir", 0, p, miroir)
        for j, l in enumerate(lignes):
            for i, ch in enumerate(l):
                if ch == '.':
                    continue
                if ch == ' ':
                    s.efface(x + i, y + j, miroir)
                    continue
                m, t, _ = LETTRE[ch]
                s.put(x + i, y + j, m, None if ch in auto else t, p, miroir)
        return p

    # --- rendu ---
    def rendu(s, contour=True):
        w, h, m = s.w, s.h, s.m
        tons = [[None] * w for _ in range(h)]

        def meme(x, y, p):
            return 0 <= x < w and 0 <= y < h and m[y][x] is not None and m[y][x][2] == p

        for y in range(h):
            for x in range(w):
                c = m[y][x]
                if c is None:
                    continue
                mat, ton, p = c
                if ton is not None:
                    tons[y][x] = ton; continue
                nb = len(MATS[mat][0])
                if mat == "vert":
                    cnt = sum(meme(x + a, y + b, p) for a in (-1, 0, 1) for b in (-1, 0, 1))
                    tons[y][x] = 0 if cnt >= 9 else (1 if cnt >= 6 else 2)
                    continue
                nx = ny = 0
                for b in range(-2, 3):
                    for a in range(-2, 3):
                        if (a or b) and not meme(x + a, y + b, p):
                            nx += a; ny += b
                d = nx * LUMIERE[0] + ny * LUMIERE[1]
                if d >= 7: t = 0
                elif d <= -9: t = 3
                elif d <= -3: t = 2
                else: t = 1
                tons[y][x] = min(t, nb - 1)
        # séparation : la partie de derrière prend son ton le plus sombre au contact de celle de devant
        sombre = [[False] * w for _ in range(h)]
        for y in range(h):
            for x in range(w):
                c = m[y][x]
                if c is None or c[0] in ("vert", "noir") or c[1] is not None:
                    continue
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + a, y + b
                    if 0 <= xx < w and 0 <= yy < h and m[yy][xx] is not None:
                        q = m[yy][xx]
                        if q[2] > c[2] and s.sep.get(q[2], True) and q[0] != "vert":
                            sombre[y][x] = True
        out = [['.'] * w for _ in range(h)]
        for y in range(h):
            for x in range(w):
                c = m[y][x]
                if c is None:
                    continue
                mat = c[0]
                t = tons[y][x]
                if sombre[y][x]:
                    t = len(MATS[mat][0]) - 1 if mat != "os" else 3
                out[y][x] = MATS[mat][0][t]
        if contour:
            ajout = []
            for y in range(h):
                for x in range(w):
                    if out[y][x] != '.':
                        continue
                    voisins = []
                    for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        xx, yy = x + a, y + b
                        if 0 <= xx < w and 0 <= yy < h and out[yy][xx] != '.':
                            voisins.append(m[yy][xx][0] if m[yy][xx] else "noir")
                    if voisins:
                        ajout.append((x, y, 'v' if all(v == "vert" for v in voisins) else 'k'))
            for x, y, l in ajout:
                out[y][x] = l
        return ["".join(r) for r in out]


def palette(lignes):
    ls = sorted({ch for l in lignes for ch in l if ch != '.'})
    return {l: LETTRE[l][2] for l in ls}


# ============================================================ tampons communs
CRANE_ROI = [  # 11 x 11, crâne de face, arcades sévères, orbites vertes
    "...wwwww...",
    ".wwwbbbbbc.",
    "wwbbbbbbbbc",
    "wbbbbbbbbcc",
    "bkkbbbbbkkc",
    "bkkkkbkkkkd",
    "bkvGkbkGvkd",
    "cbkkbkbkkcd",
    ".cbbkkkbbd.",
    ".cbkbkbkbd.",
    "..dkdkdkd..",
]
CRANE_ROI_12 = [  # variante 12 de large (axe entre deux pixels)
    "...wwwwww...",
    ".wwwbbbbbbc.",
    "wwbbbbbbbbbc",
    "wbbbbbbbbbcc",
    "bkkbbbbbbkkc",
    "bkkkkbbkkkkd",
    "bkvGkbbkGvkd",
    "cbkkbkkbkkcd",
    ".cbbbbbbbbd.",
    ".cbkbkbkbkd.",
    "..dkdkdkdk..",
]
PETIT_CRANE = [  # 5 x 5
    ".wbb.",
    "wbbbc",
    "kgbgk",
    "cbkbd",
    ".dkd.",
]
PETIT_CRANE_NOIR = [
    ".wbb.",
    "wbbbc",
    "kkbkk",
    "cbkbd",
    ".dkd.",
]
CRANE_MOYEN = [  # 7 x 7
    "..wbb..",
    ".wbbbbc",
    "wbbbbbc",
    "bkkbkkd",
    "bkgbgkd",
    ".cbkbd.",
    "..dkd..",
]


def couronne(t, x, y, larg, haut=5, gemmes=True, miroir=False):
    """Couronne dorée à pointes posée avec x = bord gauche."""
    p = t.part()
    for i in range(larg):
        for j in range(2):
            t.put(x + i, y + haut - 2 + j, "or", None, p)
    n = larg
    for i in range(0, n, 2 if larg < 9 else 3):
        hh = haut - 2 if (i // (2 if larg < 9 else 3)) % 2 == 0 else haut - 3
        for j in range(hh):
            t.put(x + i, y + haut - 3 - j, "or", None, p)
    t.put(x + larg - 1, y + 1, "or", None, p)
    for j in range(haut - 2):
        t.put(x + larg - 1, y + haut - 3 - j, "or", None, p)
    if gemmes:
        q = t.part(False)
        mid = x + larg // 2
        t.put(mid, y + haut - 2, "vert", 0, q)
        if larg >= 9:
            t.put(x + 2, y + haut - 2, "vert", 1, q)
            t.put(x + larg - 3, y + haut - 2, "vert", 1, q)
    return p


def L_petit(larg):
    return larg <= 12


def crane(t, cx, haut, larg, yeux="vert", machoire=True, p=None, ouverte=False):
    """Crâne menaçant (arcades en V, pommettes, mâchoire) : cx = axe, haut = 1re ligne, larg = largeur."""
    if L_petit(larg):
        x0 = round(cx - 5.5) if (cx * 2) % 2 == 1 else int(cx) - 6
        modele = CRANE_ROI if (cx * 2) % 2 == 1 else CRANE_ROI_12
        return t.tampon(x0, haut, modele, p=p)
    p = p or t.part()
    L = larg
    H = L * (1.05 if machoire else .9)
    t.ellipse(cx, haut + L * .4, L / 2, L * .4, "os", p=p)
    # face : pommettes puis mâchoire plus étroite
    t.poly([(cx - L * .5, haut + L * .42), (cx + L * .5, haut + L * .42), (cx + L * .44, haut + L * .7),
            (cx + L * .3, haut + L * .78), (cx - L * .3, haut + L * .78), (cx - L * .44, haut + L * .7)], "os", p=p)
    if machoire:
        dj = 1 if ouverte else 0
        dj = 3 if ouverte else 0
        t.poly([(cx - L * .32, haut + L * .76), (cx + L * .32, haut + L * .76), (cx + L * .27, haut + H + dj),
                (cx - L * .27, haut + H + dj)], "os", p=t.part() if ouverte else p)
    q = t.part(False)
    # orbites en amande inclinées (air sévère)
    for sgn in (-1, 1):
        if L >= 13:
            pts = [(cx + sgn * L * .43, haut + L * .44), (cx + sgn * L * .07, haut + L * .54),
                   (cx + sgn * L * .08, haut + L * .66), (cx + sgn * L * .2, haut + L * .7),
                   (cx + sgn * L * .38, haut + L * .62)]
        else:
            pts = [(cx + sgn * L * .42, haut + L * .45), (cx + sgn * L * .07, haut + L * .5),
                   (cx + sgn * L * .07, haut + L * .7), (cx + sgn * L * .4, haut + L * .7)]
        t.poly(pts, "noir", 0, p=q)
    yy = int(haut + L * .6)
    if yeux == "vert":
        for sgn in (-1, 1):
            x = int(cx + sgn * L * .17 - (0 if sgn < 0 else 1) + (.5 if L % 2 else 0))
            t.put(x, yy, "vert", 0, q)
            if L >= 12:
                t.put(x - sgn, yy, "vert", 1, q)
            if L >= 17:
                t.put(x, yy - 1, "vert", 1, q); t.put(x - sgn * 2, yy, "vert", 2, q)
    # nez
    n = int(haut + L * .7)
    c0 = int(cx - .5) if L % 2 == 0 else int(cx)
    c1 = int(cx + .5) if L % 2 == 0 else int(cx)
    t.put(c0, n + 1, "noir", 0, q); t.put(c1, n + 1, "noir", 0, q)
    if L >= 13:
        t.put(c0, n + 2, "noir", 0, q); t.put(c1, n + 2, "noir", 0, q)
    # dents
    yd = int(haut + L * .82)
    if ouverte and machoire:
        x0, x1 = int(cx - L * .24), int(cx + L * .24)
        for x in range(x0, x1 + 1):
            for j in (1, 2):
                t.put(x, yd + j, "noir", 0, q)
            if (x - x0) % 2 == 0:
                t.put(x, yd, "os", 1, q)
                t.put(x, yd + 3, "os", 2, q)
        for x in range(x0 + 2, x1 - 1):
            t.put(x, yd + 2, "vert", 2, q)
        for x in range(x0 + 4, x1 - 3):
            t.put(x, yd + 1, "vert", 1, q)
    else:
        for x in range(int(cx - L * .24), int(cx + L * .24) + 1):
            if (x - int(cx)) % 2 == 0:
                t.put(x, yd, "noir", 0, q)
    return p
