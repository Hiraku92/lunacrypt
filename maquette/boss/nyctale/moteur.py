# Petit moteur de dessin pixel art : formes ombrées (lumière de la lune en haut à gauche),
# traits internes, contour sombre automatique, puis export en lignes de lettres + palette.
import math

LUM = (-0.55, -0.65, 0.52)  # direction de la lumière (x, y, vers l'écran)
_n = math.sqrt(sum(c * c for c in LUM))
LUM = tuple(c / _n for c in LUM)


class Toile:
    def __init__(self, w, h, contour='#0d0a14'):
        self.w, self.h = w, h
        self.g = [[None] * w for _ in range(h)]  # (matière, ton) ou None
        self.mat = {}  # nom -> liste de couleurs, du plus sombre au plus clair
        self.contour = contour
        self.mat['k'] = [contour]

    # ---------- matières ----------
    def matiere(self, nom, rampe):
        self.mat[nom] = rampe

    def n(self, m):
        return len(self.mat[m])

    # ---------- bas niveau ----------
    def dedans(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h

    def pt(self, x, y, m, t=None):
        x, y = int(x), int(y)
        if not self.dedans(x, y):
            return
        if m is None:
            self.g[y][x] = None
            return
        if t is None:
            t = self.n(m) - 1
        t = max(0, min(self.n(m) - 1, t))
        self.g[y][x] = (m, t)

    def get(self, x, y):
        return self.g[y][x] if self.dedans(x, y) else None

    def miroir(self, x):
        return self.w - x

    # ---------- formes ----------
    def _peindre(self, pix, m, ton, trait, garder=None):
        """pix : dict (x,y)->valeur de lumière dans [-1,1]. ton : fonction lumière->indice."""
        avant = {p: self.get(*p) for p in pix}
        nb = self.n(m)
        for (x, y), l in pix.items():
            if garder and avant[(x, y)] is not None and avant[(x, y)][0] in garder:
                continue
            self.pt(x, y, m, ton(l, nb))
        if trait:
            for (x, y) in pix:
                if garder and avant[(x, y)] is not None and avant[(x, y)][0] in garder:
                    continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = (x + dx, y + dy)
                    if q not in pix and self.get(*q) is not None:
                        v = self.get(*q)
                        if trait == 'fort' or v[0] != m:
                            self.pt(x, y, 'k' if trait == 'fort' else m, 0)
                        break

    @staticmethod
    def ton_defaut(l, nb, biais=0.0):
        l = l + biais
        # l dans [-1, 1] -> indice
        seuils = {2: [0.25], 3: [-0.05, 0.55], 4: [-0.25, 0.25, 0.7], 5: [-0.4, 0.0, 0.4, 0.75]}[nb]
        i = 0
        for s in seuils:
            if l > s:
                i += 1
        return i

    def ellipse(self, cx, cy, rx, ry, m, biais=0.0, trait=None, plat=None, sym=False, garder=None):
        for (a, b) in ([(cx, 1), (self.miroir(cx), -1)] if sym else [(cx, 1)]):
            pix = {}
            for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
                for x in range(int(a - rx) - 1, int(a + rx) + 2):
                    nx = (x + 0.5 - a) / rx
                    ny = (y + 0.5 - cy) / ry
                    r2 = nx * nx + ny * ny
                    if r2 <= 1.0 and self.dedans(x, y):
                        nz = math.sqrt(max(0.0, 1 - r2))
                        pix[(x, y)] = nx * LUM[0] + ny * LUM[1] + nz * LUM[2]
            self._peindre(pix, m, (lambda l, nb: plat) if plat is not None else
                          (lambda l, nb: self.ton_defaut(l, nb, biais)), trait, garder)

    def poly(self, pts, m, biais=0.0, trait=None, plat=None, sym=False, garder=None, dir_=None):
        jeux = [pts]
        if sym:
            jeux.append([(self.miroir(x), y) for x, y in pts])
        for P in jeux:
            xs = [p[0] for p in P]
            ys = [p[1] for p in P]
            pix = {}
            for y in range(int(min(ys)) - 1, int(max(ys)) + 2):
                for x in range(int(min(xs)) - 1, int(max(xs)) + 2):
                    if self.dedans(x, y) and _dans_poly(x + 0.5, y + 0.5, P):
                        pix[(x, y)] = 0
            if not pix:
                continue
            d = dir_ or (LUM[0], LUM[1])
            cx = sum(p[0] for p in pix) / len(pix)
            cy = sum(p[1] for p in pix) / len(pix)
            proj = {p: (p[0] + 0.5 - cx) * d[0] + (p[1] + 0.5 - cy) * d[1] for p in pix}
            e = max(1e-6, max(abs(v) for v in proj.values()))
            for p in pix:
                pix[p] = proj[p] / e
            self._peindre(pix, m, (lambda l, nb: plat) if plat is not None else
                          (lambda l, nb: self.ton_defaut(l, nb, biais)), trait, garder)

    def ligne(self, x0, y0, x1, y1, m, t=None, sym=False, epais=1):
        jeux = [(x0, y0, x1, y1)]
        if sym:
            jeux.append((self.miroir(x0) - 1, y0, self.miroir(x1) - 1, y1))
        for (a0, b0, a1, b1) in jeux:
            a0, b0, a1, b1 = int(round(a0)), int(round(b0)), int(round(a1)), int(round(b1))
            dx, dy = abs(a1 - a0), -abs(b1 - b0)
            sx, sy = (1 if a0 < a1 else -1), (1 if b0 < b1 else -1)
            err = dx + dy
            while True:
                self.pt(a0, b0, m, t)
                if epais == 2:
                    self.pt(a0, b0 + 1, m, (t - 1) if t else 0)
                if a0 == a1 and b0 == b1:
                    break
                e2 = 2 * err
                if e2 >= dy:
                    err += dy
                    a0 += sx
                if e2 <= dx:
                    err += dx
                    b0 += sy

    def points(self, liste, m, t=None, sym=False):
        for x, y in liste:
            self.pt(x, y, m, t)
            if sym:
                self.pt(self.w - 1 - x, y, m, t)

    def effacer_ellipse(self, cx, cy, rx, ry, sym=False):
        for a in ([cx, self.miroir(cx)] if sym else [cx]):
            for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
                for x in range(int(a - rx) - 1, int(a + rx) + 2):
                    if ((x + 0.5 - a) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1:
                        self.pt(x, y, None)

    def effacer_poly(self, pts, sym=False):
        jeux = [pts] + ([[(self.miroir(x), y) for x, y in pts]] if sym else [])
        for P in jeux:
            xs = [p[0] for p in P]
            ys = [p[1] for p in P]
            for y in range(int(min(ys)) - 1, int(max(ys)) + 2):
                for x in range(int(min(xs)) - 1, int(max(xs)) + 2):
                    if self.dedans(x, y) and _dans_poly(x + 0.5, y + 0.5, P):
                        self.pt(x, y, None)

    def assombrir(self, m, x0, y0, x1, y1, de=1):
        for y in range(y0, y1):
            for x in range(x0, x1):
                v = self.get(x, y)
                if v and v[0] == m:
                    self.pt(x, y, m, v[1] - de)

    # ---------- finition ----------
    def nettoyer(self):
        """Retire les pixels isolés (sans voisin 4-connexe)."""
        for y in range(self.h):
            for x in range(self.w):
                if self.g[y][x] is not None and self.g[y][x][0] != 'k':
                    if all(self.get(x + dx, y + dy) is None for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                        self.g[y][x] = None

    def finir(self, contour=True):
        self.mat.setdefault('k', [self.contour])
        if contour:
            ajout = []
            for y in range(self.h):
                for x in range(self.w):
                    if self.g[y][x] is None and any(
                            self.get(x + dx, y + dy) is not None
                            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                        ajout.append((x, y))
            for x, y in ajout:
                self.g[y][x] = ('k', 0)

    def exporter(self):
        """-> (lignes, palette) recadrées, une lettre par couleur."""
        ys = [y for y in range(self.h) if any(self.g[y])]
        xs = [x for x in range(self.w) if any(self.g[y][x] for y in range(self.h))]
        x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
        utilises = []
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                v = self.g[y][x]
                if v and v not in utilises:
                    utilises.append(v)
        lettres = {}
        pal = {}
        pool = iter('abcdefghijlmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789')
        coul_lettre = {}
        for v in sorted(utilises, key=lambda v: (v[0] != 'k', v[0], v[1])):
            c = self.mat[v[0]][v[1]]
            if c in coul_lettre:
                lettres[v] = coul_lettre[c]
                continue
            l = 'k' if v[0] == 'k' else next(pool)
            lettres[v] = l
            coul_lettre[c] = l
            pal[l] = c
        lignes = []
        for y in range(y0, y1 + 1):
            lignes.append(''.join(lettres[self.g[y][x]] if self.g[y][x] else '.' for x in range(x0, x1 + 1)))
        return lignes, pal


def _dans_poly(x, y, P):
    dedans = False
    j = len(P) - 1
    for i in range(len(P)):
        xi, yi = P[i]
        xj, yj = P[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            dedans = not dedans
        j = i
    return dedans


def aile(T, epaule, poignet, bouts, m_memb, m_os, creux=0.35, sym=True, biais=0.0, trous=(), lambeaux=False,
         os_ton=None, avant_bras=True):
    """Aile de chauve-souris : panneaux de membrane entre les doigts, bord de fuite festonné."""
    ex, ey = epaule
    wx, wy = poignet
    pts_bord = []
    prec = epaule
    panneaux = []
    tous = [epaule] + list(bouts)
    # panneau entre l'avant-bras et le 1er doigt, puis entre doigts, puis entre dernier doigt et le corps
    suite = list(bouts) + [(ex, ey + (bouts[-1][1] - ey) * 0.55 + 2)]
    a = bouts[0]
    # bord d'attaque : épaule -> poignet -> 1er bout
    panneaux.append([epaule, poignet, a])
    for b in suite[1:]:
        mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
        cx, cy = mx + (wx - mx) * creux, my + (wy - my) * creux
        panneaux.append([poignet, a, (cx, cy), b])
        a = b
    panneaux.append([poignet, a, epaule])
    for i, P in enumerate(panneaux):
        T.poly(P, m_memb, biais=biais - 0.15 * i, sym=sym)
    for (cx, cy, rx, ry) in trous:
        T.effacer_ellipse(cx, cy, rx, ry, sym=sym)
    # os
    ot = os_ton
    if avant_bras:
        T.ligne(ex, ey, wx, wy, m_os, ot, sym=sym)
        T.ligne(ex, ey + 1, wx, wy + 1, m_os, (ot - 1) if ot else max(0, T.n(m_os) - 2), sym=sym)
    for b in bouts:
        T.ligne(wx, wy, b[0], b[1], m_os, ot if ot is not None else max(0, T.n(m_os) - 2), sym=sym)
