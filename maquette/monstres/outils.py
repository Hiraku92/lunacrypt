"""Atelier des petits sprites de Lunacrypt : dessins en texte, contour automatique, contrôle, rendu et export Swift.

Un dessin = des lignes de lettres ('.' = vide). Le contour sombre (lettre k) est ajouté tout seul autour des pixels
colorés, sauf autour des lettres de `nu` (lueurs, fils, éclats). Les images d'une même animation sont recadrées
ensemble : même largeur, même hauteur, donc aucun saut entre les deux."""
import re

CONTOUR = '#0d0a12'


class Dessin:
    def __init__(self, nom, monde, pal, images, contour=CONTOUR, nu='', noms=None, ensemble=True):
        self.nom, self.monde = nom, monde
        self.pal = lire_palette(pal)
        if contour and 'k' not in self.pal:
            self.pal['k'] = contour
        grilles = [grille(nom, im) for im in images]
        w = max(len(g[0]) for g in grilles)
        h = max(len(g) for g in grilles)
        # toutes les images posées sur la même toile (calées en haut à gauche), marge d'un pixel pour le contour
        toiles = []
        for g in grilles:
            t = [['.'] * (w + 2) for _ in range(h + 2)]
            for y, l in enumerate(g):
                for x, c in enumerate(l):
                    t[y + 1][x + 1] = c
            toiles.append(cerner(t, nu) if contour else t)
        # ensemble=False : deux objets différents (coffre fermé / ouvert), chacun recadré pour lui
        cadres = recadrer(toiles) if ensemble else [recadrer([t])[0] for t in toiles]
        self.images = [[''.join(l) for l in t] for t in cadres]
        self.noms = noms or [nom, nom + '2'][:len(images)]
        # palette réduite aux lettres employées, une palette par image
        self.pals = [{c: v for c, v in self.pal.items() if any(c in l for l in im)} for im in self.images]

    @property
    def taille(self):
        return len(self.images[0][0]), len(self.images[0])


def lire_palette(s):
    p = {}
    for bout in s.split():
        assert re.fullmatch(r'[A-Za-z0-9]:#[0-9a-f]{6}', bout), bout
        assert bout[0] not in p, 'lettre en double : ' + bout
        p[bout[0]] = bout[2:]
    return p


def grille(nom, texte):
    # seul le premier retour à la ligne est retiré : les lignes vides du haut comptent (raccord des deux images)
    l = [x.rstrip() for x in texte.removeprefix('\n').removesuffix('\n').split('\n')]
    w = max(len(x) for x in l)
    return [x.replace(' ', '.').ljust(w, '.') for x in l]


def cerner(t, nu):
    h, w = len(t), len(t[0])
    out = [l[:] for l in t]
    for y in range(h):
        for x in range(w):
            if t[y][x] != '.':
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                a, b = x + dx, y + dy
                if 0 <= a < w and 0 <= b < h and t[b][a] not in '.k' and t[b][a] not in nu:
                    out[y][x] = 'k'
                    break
    # '_' = vide voulu à l'intérieur (jamais de contour ici)
    return [['.' if c == '_' else c for c in l] for l in out]


def recadrer(toiles):
    h, w = len(toiles[0]), len(toiles[0][0])
    ys = [y for y in range(h) if any(c != '.' for t in toiles for c in t[y])]
    xs = [x for x in range(w) if any(t[y][x] != '.' for t in toiles for y in range(h))]
    return [[l[xs[0]:xs[-1] + 1] for l in t[ys[0]:ys[-1] + 1]] for t in toiles]


def controler(nom, lignes, pal):
    assert re.fullmatch(r'[A-Za-z][A-Za-z0-9]*', nom), 'nom : ' + nom
    assert lignes and len({len(l) for l in lignes}) == 1, nom + ' : lignes de longueurs différentes'
    for l in lignes:
        for c in l:
            assert c == '.' or (c.isascii() and c.isalnum()), (nom, 'caractère interdit', c)
            assert c == '.' or c in pal, (nom, 'lettre absente de la palette', c)
    for c, v in pal.items():
        assert len(c) == 1 and c.isascii() and c.isalnum() and re.fullmatch(r'#[0-9a-f]{6}', v), (nom, c, v)
    assert any(c != '.' for l in lignes for c in l), nom + ' : vide'


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def peindre(img, lignes, pal, x0, y0, e):
    from PIL import ImageDraw
    d = ImageDraw.Draw(img)
    for y, l in enumerate(lignes):
        for x, c in enumerate(l):
            if c != '.':
                d.rectangle((x0 + x * e, y0 + y * e, x0 + x * e + e - 1, y0 + y * e + e - 1), fill=rgb(pal[c]))


def swift(nom, lignes, pal):
    controler(nom, lignes, pal)
    p = ' '.join('%s:%s' % kv for kv in pal.items())
    return '    DessinBrut(nom: "%s", pal: "%s", lignes: """\n%s\n"""),\n' % (nom, p, '\n'.join(lignes))
