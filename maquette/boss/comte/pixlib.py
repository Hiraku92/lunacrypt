# Petite bibliothèque de dessin pixel art : formes par « pièces », ombrage directionnel (lumière en haut à gauche),
# contour extérieur sombre et contours intérieurs sélectifs, puis export en lignes de caractères + palette.
import math

LETTRES = "abcdefghijmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"


class Toile:
    def __init__(s, W, H, mats, contour="#0a0610", ox=0):
        # ox : décalage horizontal de tous les dessins (pour élargir la toile autour du personnage, ex. ailes)
        s.W, s.H, s.ox = W + 2 * ox, H, ox
        s.mats = mats            # nom -> liste de tons (sombre -> clair)
        s.px = {}                # (x, y) -> (piece, mat, ton ou None)
        s.pieces = {}            # piece -> dict(masque, z, ol, base, grad, gx)
        s.contour = contour
        s.forces = {}
        s.flotte = 0             # lignes vides gardées sous le personnage (il flotte)            # pixels posés après coup (ex. yeux) : (x, y) -> (mat, ton)

    # ---------- pièces ----------
    def piece(s, nom, ol=None, base=0.5, grad=0.0, gx=0.0, rim=0.38, ombre=0.34, prof=2):
        if nom not in s.pieces:
            s.pieces[nom] = dict(masque=set(), z=len(s.pieces), ol=ol, base=base, grad=grad, gx=gx,
                                 rim=rim, ombre=ombre, prof=prof)
        return s.pieces[nom]

    def _pose(s, pc, mat, x, y, ton):
        if 0 <= x < s.W and 0 <= y < s.H:
            s.piece(pc)["masque"].add((x, y))
            s.px[(x, y)] = (pc, mat, ton)

    def _sym(s, x):
        return s.W - 1 - x

    # ---------- formes ----------
    def poly(s, pc, mat, pts, sym=False, ton=None):
        pts = [(p[0] + s.ox, p[1]) for p in pts]
        for P in ([pts, [(s.W - p[0], p[1]) for p in pts]] if sym else [pts]):
            xs = [p[0] for p in P]; ys = [p[1] for p in P]
            for y in range(max(0, int(min(ys)) - 1), min(s.H, int(max(ys)) + 2)):
                for x in range(max(0, int(min(xs)) - 1), min(s.W, int(max(xs)) + 2)):
                    if _dedans(x + 0.5, y + 0.5, P):
                        s._pose(pc, mat, x, y, ton)

    def ell(s, pc, mat, cx, cy, rx, ry, sym=False, ton=None):
        cx += s.ox
        for C in ([cx, s.W - cx] if sym else [cx]):
            for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
                for x in range(int(C - rx) - 1, int(C + rx) + 2):
                    if ((x + 0.5 - C) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1.0:
                        s._pose(pc, mat, x, y, ton)

    def rect(s, pc, mat, x0, y0, x1, y1, sym=False, ton=None):
        x0 += s.ox; x1 += s.ox
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                s._pose(pc, mat, x, y, ton)
                if sym:
                    s._pose(pc, mat, s._sym(x), y, ton)

    def ligne(s, pc, mat, x0, y0, x1, y1, sym=False, ton=None):
        x0 += s.ox; x1 += s.ox
        for (x, y) in _bresenham(x0, y0, x1, y1):
            s._pose(pc, mat, x, y, ton)
            if sym:
                s._pose(pc, mat, s._sym(x), y, ton)

    def pts(s, pc, mat, liste, sym=False, ton=None):
        for (x, y) in [(a + s.ox, b) for a, b in liste]:
            s._pose(pc, mat, x, y, ton)
            if sym:
                s._pose(pc, mat, s._sym(x), y, ton)

    def peint(s, mat, liste, ton, sym=False):
        """Repeint des pixels déjà posés (garde leur pièce) : plis, reflets, détails."""
        for (x, y) in [(a + s.ox, b) for a, b in liste]:
            for X in ([x, s._sym(x)] if sym else [x]):
                if (X, y) in s.px:
                    pc = s.px[(X, y)][0]
                    s.px[(X, y)] = (pc, mat, ton)

    def peint_ligne(s, mat, x0, y0, x1, y1, ton, sym=False):
        s.peint(mat, _bresenham(x0, y0, x1, y1), ton, sym)

    def force(s, mat, liste, ton, sym=False):
        """Pose par-dessus tout, après contours (yeux, éclats)."""
        for (x, y) in [(a + s.ox, b) for a, b in liste]:
            for X in ([x, s._sym(x)] if sym else [x]):
                s.forces[(X, y)] = (mat, ton)

    def efface(s, liste, sym=False):
        for (x, y) in [(a + s.ox, b) for a, b in liste]:
            for X in ([x, s._sym(x)] if sym else [x]):
                s.px.pop((X, y), None)

    # ---------- rendu ----------
    def couleurs(s):
        out = {}
        z = {k: v["z"] for k, v in s.pieces.items()}
        for (x, y), (pc, mat, ton) in s.px.items():
            tons = s.mats[mat]
            if ton is None:
                P = s.pieces[pc]
                v = _ombre(P, x, y)
                i = max(0, min(len(tons) - 1, int(round(v * (len(tons) - 1)))))
                col = tons[i]
            else:
                col = tons[ton if ton >= 0 else len(tons) + ton]
            out[(x, y)] = col
        # contours intérieurs : la pièce de devant se borde là où elle touche une pièce de derrière
        # (le trait est posé sur la pièce de derrière, pour ne pas manger les formes fines de devant)
        nouv = {}
        for (x, y), (pc, mat, ton) in s.px.items():
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = s.px.get((x + dx, y + dy))
                if q and q[0] != pc and z[q[0]] > z[pc]:
                    ol = s.pieces[q[0]]["ol"]
                    if ol:
                        nouv[(x, y)] = s.contour if ol == "k" else s.mats[q[1]][0]
                        break
        out.update(nouv)
        # contour extérieur
        for (x, y) in list(s.px.keys()):
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                p = (x + dx, y + dy)
                if p not in s.px and 0 <= p[0] < s.W and 0 <= p[1] < s.H:
                    out[p] = s.contour
        for p, (mat, ton) in s.forces.items():
            tons = s.mats[mat]
            out[p] = tons[ton if ton >= 0 else len(tons) + ton]
        return out

    def exporter(s):
        out = s.couleurs()
        cols = []
        for c in out.values():
            if c not in cols:
                cols.append(c)
        # tri du sombre au clair pour une palette lisible
        cols.sort(key=lambda c: sum(int(c[i:i + 2], 16) for i in (1, 3, 5)))
        pal = {}
        lettre = {}
        lettre[s.contour] = "k"
        pal["k"] = s.contour
        reste = [l for l in LETTRES if l != "k"]
        for c in cols:
            if c not in lettre:
                l = reste.pop(0)
                lettre[c] = l
                pal[l] = c
        lignes = []
        for y in range(s.H):
            lignes.append("".join(lettre[out[(x, y)]] if (x, y) in out else "." for x in range(s.W)))
        lignes = _rogne(lignes)
        lignes += ["." * len(lignes[0])] * s.flotte
        return lignes, pal


def _rogne(lignes):
    """Retire les lignes et colonnes vides en gardant le personnage centré horizontalement."""
    while lignes and set(lignes[0]) == {"."}:
        lignes = lignes[1:]
    while lignes and set(lignes[-1]) == {"."}:
        lignes = lignes[:-1]
    W = len(lignes[0])
    g = min(len(l) - len(l.lstrip(".")) for l in lignes)
    d = min(len(l) - len(l.rstrip(".")) for l in lignes)
    m = min(g, d)
    return [l[m:W - m] for l in lignes]


def _ombre(P, x, y):
    M = P["masque"]
    v = P["base"]
    prof = P["prof"]
    # bord tourné vers la lumière (haut gauche)
    lum = 0
    for d in range(1, prof + 1):
        if (x - d, y) not in M or (x, y - d) not in M or (x - d, y - d) not in M:
            lum = (prof + 1 - d) / prof
            break
    omb = 0
    for d in range(1, prof + 1):
        if (x + d, y) not in M or (x, y + d) not in M or (x + d, y + d) not in M:
            omb = (prof + 1 - d) / prof
            break
    v += P["rim"] * lum - P["ombre"] * omb
    if P["grad"] or P["gx"]:
        ys = [p[1] for p in M]; xs = [p[0] for p in M]
        y0, y1 = min(ys), max(ys); x0, x1 = min(xs), max(xs)
        if P["grad"]:
            v += P["grad"] * (0.5 - (y - y0) / max(1, y1 - y0))
        if P["gx"]:
            v += P["gx"] * (0.5 - (x - x0) / max(1, x1 - x0))
    return max(0.0, min(1.0, v))


def _dedans(x, y, P):
    c = False
    n = len(P)
    j = n - 1
    for i in range(n):
        xi, yi = P[i]; xj, yj = P[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            c = not c
        j = i
    return c


def _bresenham(x0, y0, x1, y1):
    pts = []
    dx, dy = abs(x1 - x0), -abs(y1 - y0)
    sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
    e = dx + dy
    while True:
        pts.append((x0, y0))
        if x0 == x1 and y0 == y1:
            break
        e2 = 2 * e
        if e2 >= dy:
            e += dy; x0 += sx
        if e2 <= dx:
            e += dx; y0 += sy
    return pts
