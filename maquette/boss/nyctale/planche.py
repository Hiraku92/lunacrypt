# Planche des propositions de boss « La Nyctale » : grille 5 x 2, sprites x4 sur le sol du monde 1,
# héros du jeu à la même échelle pour comparer la taille.
import os, sys
from PIL import Image, ImageDraw, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from sprites import SPRITES  # noqa: E402

HEROS = [".....kkkk.....", "...kkhhhhkk...", "..khhhhhhhhk..", "..khHhhhhHhk..", "..kHssssssHk..",
         "..kHsessesHk..", "..khssssssHk..", ".kkhHssdsHhkk.", "kcCkkggggkkCck", "kcCkwwrrwwkCck",
         "kcCkkwrrwkkCck", "kccCkppppkCcck", "kRcCkppppkCcRk", "kRccCkppkCccRk", ".kRcckbkkbkcRk",
         "..kRkkbk.kbkk.", "...kk.bk.kb...", "......kk.kk..."]
P_HEROS = {"k": "#0e0a16", "h": "#e6e2f2", "H": "#a7a0c8", "s": "#f0d2bc", "d": "#c99c86", "e": "#d0303f",
           "c": "#22305e", "C": "#3b4f94", "R": "#b3263a", "g": "#e3b44c", "w": "#e8e4f4", "r": "#b3263a",
           "p": "#2a1f45", "b": "#1a1426"}

ECH = 4
CW, CH = 440, 300  # taille d'une case
COLS, ROWS = 5, 2


def hexa(c):
    c = c.lstrip('#')
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def image(lignes, pal, ech=ECH):
    w, h = len(lignes[0]), len(lignes)
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    for y, l in enumerate(lignes):
        assert len(l) == w, (y, l)
        for x, c in enumerate(l):
            if c != '.':
                im.putpixel((x, y), hexa(pal[c]))
    return im.resize((w * ech, h * ech), Image.NEAREST)


def sol(w, h):
    im = Image.new('RGBA', (w, h), hexa('#2a2d48'))
    d = ImageDraw.Draw(im)
    t = 16 * ECH // 2  # dalles de 32 px
    for y in range(0, h, t):
        d.line([(0, y), (w, y)], fill=hexa('#1b1d33'), width=2)
        dec = (y // t) % 2 * (t // 2)
        for x in range(-dec, w, t):
            d.line([(x, y), (x, y + t)], fill=hexa('#1b1d33'), width=2)
        d.line([(0, y + 2), (w, y + 2)], fill=hexa('#33375a'), width=2)  # arête éclairée
    # halo de lune en haut à gauche
    voile = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    dv = ImageDraw.Draw(voile)
    for i in range(6):
        r = 260 - i * 40
        dv.ellipse([-r // 2, -r // 2, r, r], fill=(127, 180, 255, 8))
    return Image.alpha_composite(im, voile)


def police(t):
    for nom in ('consolab.ttf', 'consola.ttf', 'arialbd.ttf', 'DejaVuSans-Bold.ttf'):
        try:
            return ImageFont.truetype(nom, t)
        except OSError:
            pass
    return ImageFont.load_default()


def main(sortie=os.path.join(ICI, 'planche.png')):
    P = Image.new('RGBA', (CW * COLS, CH * ROWS), hexa('#0e0a16'))
    f1, f2 = police(26), police(18)
    heros = image(HEROS, P_HEROS)
    for i, (nom, lignes, pal) in enumerate(SPRITES):
        cx, cy = (i % COLS) * CW, (i // COLS) * CH
        case = sol(CW - 6, CH - 6)
        sp = image(lignes, pal)
        zone_h = CH - 6 - 44
        ox = (CW - 6 - sp.width - heros.width - 24) // 2
        oy = (zone_h - sp.height) // 2 + 4
        # ombre portée
        om = Image.new('RGBA', case.size, (0, 0, 0, 0))
        ImageDraw.Draw(om).ellipse([ox + sp.width * 0.25, oy + sp.height + 6, ox + sp.width * 0.75,
                                    oy + sp.height + 18], fill=(5, 4, 12, 110))
        case = Image.alpha_composite(case, om)
        case.alpha_composite(sp, (ox, oy))
        hx = ox + sp.width + 24
        hy = oy + sp.height - heros.height
        case.alpha_composite(heros, (hx, hy))
        d = ImageDraw.Draw(case)
        d.rectangle([0, CH - 6 - 40, CW - 6, CH - 6], fill=hexa('#141024'))
        d.text((14, CH - 6 - 36), f"{i + 1}", font=f1, fill=hexa('#7fb4ff'))
        d.text((52, CH - 6 - 33), nom, font=f2, fill=hexa('#e6e2f2'))
        d.text((CW - 6 - 90, CH - 6 - 30), f"{len(lignes[0])}x{len(lignes)}", font=police(14),
               fill=hexa('#8a84a8'))
        P.alpha_composite(case, (cx + 3, cy + 3))
    P.convert('RGB').save(sortie)
    print(sortie, P.size)


if __name__ == '__main__':
    main(*sys.argv[1:])
