"""Aperçu de travail : python apercu.py sortie.png echelle nom1 nom2 ... (sans nom : tout)"""
import sys
from PIL import Image, ImageDraw
from outils import peindre, rgb, controler, Dessin

SOL = {1: '#2a2d48', 2: '#2f1920', 3: '#2b2a1f', 4: '#1c2a22', 5: '#14282e', 6: '#1b1b30', 0: '#2a2d48', 9: '#07050c'}
HEROS = """
.....kkkk.....
...kkhhhhkk...
..khhhhhhhhk..
..khHhhhhHhk..
..kHssssssHk..
..kHsessesHk..
..khssssssHk..
.kkhHssdsHhkk.
kcCkkggggkkCck
kcCkwwrrwwkCck
kcCkkwrrwkkCck
kccCkppppkCcck
kRcCkppppkCcRk
kRccCkppkCccRk
.kRcckbkkbkcRk
..kRkkbk.kbkk.
...kk.bk.kb...
......kk.kk...
""".strip().split('\n')
PAL_HEROS = {"k": "#0e0a16", "h": "#e6e2f2", "H": "#a7a0c8", "s": "#f0d2bc", "d": "#c99c86", "e": "#d0303f", "c": "#22305e",
             "C": "#3b4f94", "R": "#b3263a", "g": "#e3b44c", "w": "#e8e4f4", "r": "#b3263a", "p": "#2a1f45", "b": "#1a1426"}


def planche(dessins, sortie, e, large=1800, heros=True):
    from PIL import ImageFont
    pol = ImageFont.load_default()
    cases = []
    for d in dessins:
        w, h = d.taille
        n = len(d.images)
        cases.append((d, (w * n + 3 * (n - 1) + 4 + (17 if heros else 0)) * e, (max(h, 18 if heros else 0) + 4) * e + 14))
    x = y = hl = 0
    pos = []
    for d, w, h in cases:
        if x + w > large:
            x, y, hl = 0, y + hl + 4, 0
        pos.append((x, y))
        x += w + 4
        hl = max(hl, h)
    img = Image.new('RGB', (large, y + hl), '#000000')
    dr = ImageDraw.Draw(img)
    for (d, w, h), (x, y) in zip(cases, pos):
        dr.rectangle((x, y, x + w - 1, y + h - 1), fill=rgb(SOL[d.monde]))
        X = x + 2 * e
        bas = y + h - 14 - 2 * e
        if heros:
            peindre(img, HEROS, PAL_HEROS, X, bas - 18 * e, e)
            X += 17 * e
        for im, p in zip(d.images, d.pals):
            peindre(img, im, p, X, bas - len(im) * e, e)
            X += (len(im[0]) + 3) * e
        dr.text((x + 3, y + h - 13), '%s %dx%d' % ((d.nom,) + d.taille), fill='#c8c0e0', font=pol)
    img.save(sortie)


if __name__ == '__main__':
    import monstres
    tous = list(monstres.D)
    try:
        import icones
        tous += icones.D
    except ImportError:
        pass
    noms = sys.argv[3:]
    if noms == ['icones']:
        ds = icones.D
    elif noms == ['monstres']:
        ds = monstres.D
    else:
        ds = [d for d in tous if d.nom in noms] if noms else tous
    for d in ds:
        for n, im, p in zip(d.noms, d.images, d.pals):
            controler(n, im, p)
    planche(ds, sys.argv[1], int(sys.argv[2]), heros=not all(d.monde == 9 for d in ds))
