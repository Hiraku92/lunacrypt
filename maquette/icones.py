# Propositions d'icônes Lunacrypt : grille de 64 x 64 pixels agrandie x16 (1024 px), décor jusqu'au bas.
import math, random, sys, os
from PIL import Image, ImageDraw

N, ECH = 64, 16
SORTIE = sys.argv[1] if len(sys.argv) > 1 else "."

HEROS = ['.....kkkk.....', '...kkhhhhkk...', '..khhhhhhhhk..', '..khHhhhhHhk..', '..kHssssssHk..',
         '..kHsessesHk..', '..khssssssHk..', '.kkhHssdsHhkk.', 'kcCkkggggkkCck', 'kcCkwwrrwwkCck',
         'kcCkkwrrwkkCck', 'kccCkppppkCcck', 'kRcCkppppkCcRk', 'kRccCkppkCccRk', '.kRcckbkkbkcRk',
         '..kRkkbk.kbkk.', '...kk.bk.kb...', '......kk.kk...']
P_HEROS = dict(k='#0e0a16', h='#e6e2f2', H='#a7a0c8', s='#f0d2bc', d='#c99c86', e='#d0303f', c='#22305e',
               C='#3b4f94', R='#b3263a', g='#e3b44c', w='#e8e4f4', r='#b3263a', p='#2a1f45', b='#1a1426')
CHAUVE = ['k...........k', 'kk...kkk...kk', 'kpk.kpppk.kpk', 'kppkpepepkppk', '.kpppppppppk.',
          '..kpk.k.kpk..', '...k.....k...']
OSCAR = ['..bbbbb..', '.bbbbbbb.', 'bbbbbbbbb', 'bkkbbbkkb', 'bkkbbbkkb', 'bbbbkbbbb', '.bbbbbbb.',
         '..b.b.b..', '..bbbbb..']
DAGUE = ['.w.', '.w.', 'wWw', '.w.', '.g.', 'ggg', '.g.']


def hexa(c):
    c = c.lstrip('#')
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def melange(a, b, t):
    a, b = hexa(a) if isinstance(a, str) else a, hexa(b) if isinstance(b, str) else b
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


class Toile:
    def __init__(self):
        self.px = [[(0, 0, 0)] * N for _ in range(N)]

    def pt(self, x, y, c):
        if 0 <= x < N and 0 <= y < N:
            self.px[y][x] = hexa(c) if isinstance(c, str) else c

    def degrade(self, bandes):  # bandes : liste de couleurs du haut vers le bas, par paliers (pixel art)
        n = len(bandes)
        for y in range(N):
            c = bandes[min(n - 1, y * n // N)]
            for x in range(N):
                self.pt(x, y, c)

    def disque(self, cx, cy, r, c):
        for y in range(N):
            for x in range(N):
                if (x + .5 - cx) ** 2 + (y + .5 - cy) ** 2 <= r * r:
                    self.pt(x, y, c)

    def sprite(self, rows, pal, x0, y0, e=1, miroir=False):
        for j, ligne in enumerate(rows):
            if miroir:
                ligne = ligne[::-1]
            for i, ch in enumerate(ligne):
                if ch != '.':
                    for a in range(e):
                        for b in range(e):
                            self.pt(x0 + i * e + a, y0 + j * e + b, pal[ch])

    def rect(self, x, y, w, h, c):
        for j in range(h):
            for i in range(w):
                self.pt(x + i, y + j, c)

    def sauver(self, nom):
        img = Image.new('RGB', (N, N))
        img.putdata([c for ligne in self.px for c in ligne])
        img = img.resize((N * ECH, N * ECH), Image.NEAREST)
        img.save(os.path.join(SORTIE, nom))
        return img


def lune(t, cx, cy, r, coeur='#e85a4a', bord='#d0453c', halo='#5a2238', taches='#b83a36'):
    t.disque(cx, cy, r + 5, halo)
    t.disque(cx, cy, r + 2, melange(halo, bord, .5))
    t.disque(cx, cy, r, bord)
    t.disque(cx - 1, cy - 1, r - 1, coeur)
    for dx, dy, rr in ((-5, -4, 3), (4, 3, 2.2), (-2, 6, 1.6), (7, -6, 1.4)):
        t.disque(cx + dx * r / 14, cy + dy * r / 14, rr * r / 14, taches)


def etoiles(t, n, ymax, graine=3, c='#d8d4f0'):
    rnd = random.Random(graine)
    for _ in range(n):
        t.pt(rnd.randrange(N), rnd.randrange(ymax), c)


# 1. Buste serré : le héros en portrait devant la lune, coupé net par le cadre (cadrage voulu, pas une bande noire)
def buste():
    t = Toile()
    t.degrade(['#0b0718', '#140b26', '#1f0f30', '#2c1236', '#3a1538', '#4a1a3a'])
    etoiles(t, 26, 40)
    lune(t, 32, 26, 20)
    t.sprite(HEROS[:14], P_HEROS, 4, 10, e=4)  # 14 lignes x 4 = 56 : il touche le bas
    t.rect(0, 62, 64, 2, '#0e0a16')
    t.sprite(CHAUVE, dict(k='#0d0a12', p='#5b3a7a', e='#ff3b4f'), 2, 6)
    t.sprite(CHAUVE, dict(k='#0d0a12', p='#5b3a7a', e='#ff3b4f'), 49, 12)
    return t.sauver('icone-1-buste.png')


# 2. Cimetière : héros en pied sur une colline de tombes, herbe violette et brume rouge jusqu'au bas
def cimetiere():
    t = Toile()
    t.degrade(['#0b0718', '#120a24', '#1c0e2e', '#2a1236', '#3d1638', '#561c3a', '#6e2238', '#8a2a36'])
    etoiles(t, 22, 30, 5)
    lune(t, 44, 18, 13)
    # colline
    for x in range(N):
        h = 44 + int(3 * math.sin(x / 9) + 2 * math.sin(x / 4 + 1))
        for y in range(h, N):
            t.pt(x, y, melange('#3a1d4a', '#1d0f2a', min(1, (y - h) / 18)))
        t.pt(x, h, '#6a3a7a')
    # tombes
    for x, y, w, hh in ((4, 40, 6, 8), (14, 43, 5, 6), (50, 41, 6, 8), (58, 44, 4, 5)):
        t.rect(x, y, w, hh, '#5a5470')
        t.rect(x + 1, y - 1, w - 2, 1, '#5a5470')
        t.rect(x, y, 1, hh, '#7c7694')
        t.rect(x + w // 2, y + 2, 1, 3, '#2e2a3c')
        t.rect(x + w // 2 - 1, y + 3, 3, 1, '#2e2a3c')
    # croix
    t.rect(44, 36, 2, 12, '#4a4460'); t.rect(41, 39, 8, 2, '#4a4460')
    # brume rouge
    rnd = random.Random(9)
    for _ in range(140):
        x, y = rnd.randrange(N), rnd.randrange(50, N)
        t.pt(x, y, '#7a2a4a')
    t.sprite(HEROS, P_HEROS, 18, 9, e=2)
    t.sprite(OSCAR, dict(b='#e9e2c8', k='#14120c'), 38, 51)
    t.sprite(CHAUVE, dict(k='#0d0a12', p='#5b3a7a', e='#ff3b4f'), 6, 10)
    return t.sauver('icone-2-cimetiere.png')


# 3. Croissant de lune en forme de L, dagues qui tournent, sans personnage (logo)
def croissant():
    t = Toile()
    for y in range(N):
        for x in range(N):
            d = math.hypot(x - 32, y - 32) / 45
            t.pt(x, y, melange('#5a1a3a', '#0d0718', min(1, d)))
    etoiles(t, 30, 64, 11)
    t.disque(32, 32, 24, '#3a1430')
    t.disque(32, 32, 22, '#e85a4a')
    t.disque(31, 31, 21, '#f06a56')
    t.disque(42, 24, 20, melange('#5a1a3a', '#2a0f2a', .35))  # la nuit mange la lune : croissant
    for i in range(6):
        a = i * math.pi / 3 + .3
        x, y = 32 + 27 * math.cos(a), 32 + 27 * math.sin(a)
        t.sprite(DAGUE, dict(w='#dfe6ff', W='#ffffff', g='#e3b44c'), int(x) - 1, int(y) - 3)
    t.sprite(CHAUVE, dict(k='#0d0a12', p='#6a2a5a', e='#ff3b4f'), 33, 22, e=2)
    return t.sauver('icone-3-croissant.png')


# 4. Vue de dessus, comme en jeu : dalles de la crypte, héros au centre, lames en orbite, ennemis autour
def crypte():
    t = Toile()
    for y in range(N):
        for x in range(N):
            dalle = ((x // 8) + (y // 8)) % 2
            c = '#2a2038' if dalle else '#241a30'
            if x % 8 == 0 or y % 8 == 0:
                c = '#1a1224'
            t.pt(x, y, c)
    # lumière de lune sur le sol
    for y in range(N):
        for x in range(N):
            d = math.hypot(x - 32, y - 34)
            if d < 26:
                c = t.px[y][x]
                t.pt(x, y, melange(c, (150, 60, 80), .45 * (1 - d / 26)))
    for a in range(0, 360, 60):
        r = math.radians(a + 20)
        t.sprite(['.a.', 'aWa', '.a.'], dict(a='#7fffb0', W='#ffffff'), int(32 + 15 * math.cos(r)) - 1, int(34 + 15 * math.sin(r)) - 1)
    t.sprite(HEROS, P_HEROS, 18, 16, e=2)
    t.sprite(CHAUVE, dict(k='#0d0a12', p='#5b3a7a', e='#ff3b4f'), 3, 5, e=2)
    t.sprite(CHAUVE, dict(k='#120608', p='#7a2a3a', e='#ffd27a'), 40, 48, e=2)
    t.sprite(OSCAR, dict(b='#e9e2c8', k='#14120c'), 50, 6, e=1)
    for x, y in ((6, 50), (52, 28)):
        t.disque(x, y, 3, '#ff3b4f'); t.disque(x, y, 1.6, '#ffd0d6')
    return t.sauver('icone-4-crypte.png')


# 5. Oscar en gros plan, crâne-mascotte devant la lune, bougies en bas
def oscar():
    t = Toile()
    t.degrade(['#170a24', '#220d2e', '#2e1034', '#3c1338', '#4c173a', '#5e1c3a'])
    etoiles(t, 20, 30, 7)
    lune(t, 32, 28, 22)
    t.sprite(OSCAR, dict(b='#e9e2c8', k='#14120c'), 14, 10, e=4)
    # yeux rouges dans les orbites
    t.rect(22, 26, 3, 3, '#ff3b4f'); t.rect(42, 26, 3, 3, '#ff3b4f')
    # autel et bougies
    t.rect(0, 50, 64, 14, '#3a2a40'); t.rect(0, 50, 64, 2, '#5a4660')
    for x in (6, 14, 48, 56):
        t.rect(x, 42, 3, 8, '#e9e2c8'); t.rect(x + 1, 39, 1, 3, '#ffd27a'); t.pt(x + 1, 38, '#fff2b0')
    return t.sauver('icone-5-oscar.png')


if __name__ == '__main__':
    imgs = [buste(), cimetiere(), croissant(), crypte(), oscar()]
    # planche de comparaison, avec les coins arrondis d'iOS
    taille, marge = 300, 30
    planche = Image.new('RGB', (len(imgs) * (taille + marge) + marge, taille + 2 * marge), (24, 24, 28))
    masque = Image.new('L', (taille, taille), 0)
    ImageDraw.Draw(masque).rounded_rectangle((0, 0, taille - 1, taille - 1), radius=int(taille * .2237), fill=255)
    for i, im in enumerate(imgs):
        planche.paste(im.resize((taille, taille), Image.LANCZOS), (marge + i * (taille + marge), marge), masque)
    planche.save(os.path.join(SORTIE, 'planche-icones.png'))
