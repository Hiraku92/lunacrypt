# Rendu des planches : dalles du monde 2, sprites agrandis en pixels nets, héros du jeu à la même échelle.
import os
from PIL import Image, ImageDraw, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))

HEROS = [".....kkkk.....", "...kkhhhhkk...", "..khhhhhhhhk..", "..khHhhhhHhk..", "..kHssssssHk..",
         "..kHsessesHk..", "..khssssssHk..", ".kkhHssdsHhkk.", "kcCkkggggkkCck", "kcCkwwrrwwkCck",
         "kcCkkwrrwkkCck", "kccCkppppkCcck", "kRcCkppppkCcRk", "kRccCkppkCccRk", ".kRcckbkkbkcRk",
         "..kRkkbk.kbkk.", "...kk.bk.kb...", "......kk.kk..."]
P_HEROS = {"k": "#0e0a16", "h": "#e6e2f2", "H": "#a7a0c8", "s": "#f0d2bc", "d": "#c99c86", "e": "#d0303f",
           "c": "#22305e", "C": "#3b4f94", "R": "#b3263a", "g": "#e3b44c", "w": "#e8e4f4", "r": "#b3263a",
           "p": "#2a1f45", "b": "#1a1426"}


def hexa(c):
    c = c.lstrip("#")
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def image_sprite(lignes, pal, e):
    W, H = len(lignes[0]), len(lignes)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for y, l in enumerate(lignes):
        assert len(l) == W, (y, len(l), W)
        for x, ch in enumerate(l):
            if ch != ".":
                im.putpixel((x, y), hexa(pal[ch]) + (255,))
    return im.resize((W * e, H * e), Image.NEAREST)


def sol(w, h, e, graine=0):
    """Dalles rouge sombre du monde 2 (#2f1920, joints #1a0c11), dalle de 8 px natifs."""
    import random
    r = random.Random(graine)
    T = 8
    nat = Image.new("RGB", (w // e + T, h // e + T), hexa("#2f1920"))
    d = ImageDraw.Draw(nat)
    for ty in range(0, nat.height, T):
        dec = (ty // T) % 2 * (T // 2)
        for tx in range(-T, nat.width, T):
            x0 = tx + dec
            v = r.choice(["#2f1920", "#2f1920", "#331b23", "#2b171d"])
            d.rectangle([x0, ty, x0 + T - 1, ty + T - 1], fill=hexa(v))
            d.line([x0, ty, x0 + T - 1, ty], fill=hexa("#1a0c11"))
            d.line([x0, ty, x0, ty + T - 1], fill=hexa("#1a0c11"))
            d.point((x0 + 1, ty + 1), fill=hexa("#3d2129"))
            if r.random() < 0.25:
                cx, cy = x0 + r.randint(2, 5), ty + r.randint(2, 5)
                d.line([cx, cy, cx + 1, cy + 1], fill=hexa("#1f0f14"))
    return nat.resize((nat.width * e, nat.height * e), Image.NEAREST).crop((0, 0, w, h))


def police(t):
    for f in ["C:/Windows/Fonts/consolab.ttf", "C:/Windows/Fonts/arialbd.ttf"]:
        if os.path.exists(f):
            return ImageFont.truetype(f, t)
    return ImageFont.load_default()


def ombre_sol(im, cx, y, rx, e):
    o = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(o)
    d.ellipse([cx - rx * e, y - 2 * e, cx + rx * e, y + 2 * e], fill=(8, 2, 6, 120))
    im.alpha_composite(o)


def planche(items, chemin, e=4, cols=5, titre=None):
    """items : liste de (numero, nom, lignes, palette) ; lignes None = case vide."""
    vrais = [it for it in items if it[2]]
    maxw = max(len(it[2][0]) for it in vrais)
    maxh = max(len(it[2]) for it in vrais)
    hw = len(HEROS[0])
    cw = (maxw + hw + 10) * e
    ch = (maxh + 10) * e + 34
    lig = (len(items) + cols - 1) // cols
    W, H = cw * cols, ch * lig + (40 if titre else 0)
    im = Image.new("RGBA", (W, H), (14, 8, 12, 255))
    d = ImageDraw.Draw(im)
    f = police(20)
    oy = 0
    if titre:
        d.text((12, 8), titre, fill=(227, 180, 76), font=police(22))
        oy = 40
    heros = image_sprite(HEROS, P_HEROS, e)
    for i, (num, nom, lignes, pal) in enumerate(items):
        X, Y = (i % cols) * cw, oy + (i // cols) * ch
        case = sol(cw - 4, ch - 4, e, graine=i).convert("RGBA")
        sol_y = (maxh + 6) * e
        if lignes:
            sp = image_sprite(lignes, pal, e)
            sx = (cw - 4 - sp.width - heros.width - 3 * e) // 2
            sy = sol_y - sp.height
            ombre_sol(case, sx + sp.width // 2, sol_y - e, len(lignes[0]) * 0.36, e)
            case.alpha_composite(sp, (sx, sy))
            hx = sx + sp.width + 3 * e
            ombre_sol(case, hx + heros.width // 2, sol_y - e, 5, e)
            case.alpha_composite(heros, (hx, sol_y - heros.height))
        im.alpha_composite(case, (X + 2, Y + 2))
        bande = Image.new("RGBA", (cw - 4, 30), (10, 5, 8, 215))
        im.alpha_composite(bande, (X + 2, Y + ch - 32))
        d.text((X + 10, Y + ch - 29), f"{num}. {nom}", fill=(236, 230, 244), font=f)
        if lignes:
            d.text((X + 10, Y + 8), f"{len(lignes[0])}x{len(lignes)} px", fill=(150, 120, 140), font=police(14))
    im.convert("RGB").save(chemin)
    return W, H
