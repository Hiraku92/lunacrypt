# Planche des 10 propositions : python planche.py -> planche.png
import math, os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from sprites import SPRITES

# héros du jeu (copie de swift/Sources/LunacryptMoteur/Sprites.swift)
HEROS = [
    ".....kkkk.....",
    "...kkhhhhkk...",
    "..khhhhhhhhk..",
    "..khHhhhhHhk..",
    "..kHssssssHk..",
    "..kHsessesHk..",
    "..khssssssHk..",
    ".kkhHssdsHhkk.",
    "kcCkkggggkkCck",
    "kcCkwwrrwwkCck",
    "kcCkkwrrwkkCck",
    "kccCkppppkCcck",
    "kRcCkppppkCcRk",
    "kRccCkppkCccRk",
    ".kRcckbkkbkcRk",
    "..kRkkbk.kbkk.",
    "...kk.bk.kb...",
    "......kk.kk...",
]
PAL_HEROS = {"k": "#0e0a16", "h": "#e6e2f2", "H": "#a7a0c8", "s": "#f0d2bc", "d": "#c99c86", "e": "#d0303f",
             "c": "#22305e", "C": "#3b4f94", "R": "#b3263a", "g": "#e3b44c", "w": "#e8e4f4", "r": "#b3263a",
             "p": "#2a1f45", "b": "#1a1426"}

E = 4
CASE_L, CASE_H = 460, 340
SOL, JOINT = (0x2b, 0x2a, 0x1f), (0x1c, 0x1b, 0x13)


def hexrgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def image_sprite(lignes, pal, e=E):
    w, h = len(lignes[0]), len(lignes)
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for y, l in enumerate(lignes):
        for x, ch in enumerate(l):
            if ch != '.':
                im.putpixel((x, y), hexrgb(pal[ch]) + (255,))
    return im.resize((w * e, h * e), Image.NEAREST)


def sol(w, h):
    im = Image.new("RGB", (w, h), SOL)
    d = ImageDraw.Draw(im)
    t = 8 * E
    for j in range(0, h // t + 2):
        y = j * t
        d.rectangle([0, y, w, y + E - 1], fill=JOINT)
        dec = (t // 2) if j % 2 else 0
        for i in range(-1, w // t + 2):
            x = i * t + dec
            d.rectangle([x, y, x + E - 1, y + t], fill=JOINT)
    return im


def case(nom, num, lignes, pal, police, police_num):
    im = sol(CASE_L, CASE_H).convert("RGBA")
    spr = image_sprite(lignes, pal)
    her = image_sprite(HEROS, PAL_HEROS)
    zone_h = CASE_H - 70
    bx = (CASE_L - spr.width - her.width - 30) // 2
    by = zone_h - spr.height - 10
    cx, cy = bx + spr.width // 2, by + spr.height // 2
    # pénombre + halo de bougie / lueur verte
    lum = Image.new("L", im.size, 0)
    dl = ImageDraw.Draw(lum)
    r = max(spr.width, spr.height) * 0.85
    for k in range(40, 0, -1):
        rr = r * k / 40
        dl.ellipse([cx - rr, cy - rr * .85, cx + rr, cy + rr * .85], fill=int(255 * (1 - k / 40) ** .7))
    noir = Image.new("RGBA", im.size, (6, 6, 4, 255))
    im = Image.composite(im, noir, lum.point(lambda v: 70 + v * 185 // 255))
    vert = Image.new("RGBA", im.size, (108, 255, 158, 0))
    vert.putalpha(lum.point(lambda v: v * 38 // 255))
    im = Image.alpha_composite(im, vert)
    # ombre au sol
    om = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(om).ellipse([cx - spr.width * .38, by + spr.height - 14, cx + spr.width * .38, by + spr.height + 8],
                               fill=(0, 0, 0, 120))
    im = Image.alpha_composite(im, om.filter(ImageFilter.GaussianBlur(4)))
    # lueur verte autour des pixels verts
    glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    masque = Image.new("L", spr.size, 0)
    vs = {k for k, v in pal.items() if v.lower() in ("#7fffb0", "#e2fff0", "#239960")}
    for y, l in enumerate(lignes):
        for x, ch in enumerate(l):
            if ch in vs:
                ImageDraw.Draw(masque).rectangle([x * E, y * E, x * E + E - 1, y * E + E - 1], fill=255)
    g = Image.new("RGBA", spr.size, (108, 255, 158, 0))
    g.putalpha(masque)
    glow.alpha_composite(g, (bx, by))
    glow = glow.filter(ImageFilter.GaussianBlur(10))
    im = Image.alpha_composite(im, glow)
    im = Image.alpha_composite(im, glow)
    im.alpha_composite(spr, (bx, by))
    im.alpha_composite(her, (bx + spr.width + 30, by + spr.height - her.height))
    d = ImageDraw.Draw(im)
    d.rectangle([0, zone_h, CASE_L, CASE_H], fill=(14, 13, 10, 255))
    d.text((18, zone_h + 14), str(num), font=police_num, fill=(127, 255, 176))
    d.text((84, zone_h + 22), nom, font=police, fill=(230, 224, 200))
    w, h = len(lignes[0]), len(lignes)
    d.text((84, zone_h + 46), f"{w}×{h} px · {len(pal)} couleurs", font=police_petite, fill=(140, 136, 110))
    d.rectangle([0, 0, CASE_L - 1, CASE_H - 1], outline=(40, 38, 28))
    return im


def police_ou(nom, taille):
    for f in (nom, "arialbd.ttf", "arial.ttf"):
        try:
            return ImageFont.truetype(f, taille)
        except OSError:
            pass
    return ImageFont.load_default()


police = police_ou("georgiab.ttf", 22)
police_num = police_ou("georgiab.ttf", 40)
police_petite = police_ou("arial.ttf", 14)

if __name__ == "__main__":
    cols = 5
    rangs = math.ceil(len(SPRITES) / cols)
    planche = Image.new("RGB", (CASE_L * cols, CASE_H * rangs), (10, 10, 8))
    for i, (nom, l, pal) in enumerate(SPRITES):
        c = case(nom, i + 1, l, pal, police, police_num)
        planche.paste(c.convert("RGB"), ((i % cols) * CASE_L, (i // cols) * CASE_H))
    sortie = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ICI, "planche.png")
    planche.save(sortie)
    print(sortie, planche.size)
