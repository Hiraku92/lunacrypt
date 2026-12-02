# Les 10 propositions du Comte Utarefson, dessinées par formes puis ombrées (lumière des vitraux en haut à gauche).
# Chaque fonction prend ailes=False/True : True = phase 2, la cape devient des ailes de chauve-souris (toile élargie).
from pixlib import Toile

# ---------- matières communes ----------
NOIR = ["#100914", "#1d1226", "#2e1e3c", "#4e3a6a"]
DOUBL = ["#3e0a18", "#7c1027", "#bc1d36", "#f0414e"]
PEAU = ["#5e5478", "#a89cc2", "#ece4f6"]
OR = ["#7a4e1a", "#c8922e", "#f6d672"]
YEUX = ["#ff2a3a"]
PAD = 22   # marge de chaque côté pour les ailes


def yeux(t, x, y, sym=True, larg=2, clair="peau"):
    """Yeux lumineux : iris rouge + point chaud clair côté nez."""
    t.force("yeux", [(x, y)], 0, sym)
    if larg == 2:
        t.force(clair, [(x + 1, y)], -1, sym)


def ailes_chauve(t, cx, sy, span, haut, mem="doubl", os_="noir", ton_os=2, dechire=False, creux=0.3,
                 leve=0.0, gouttes=False, nerv=True):
    """Ailes de chauve-souris symétriques derrière le personnage (bras, poignet griffu, 4 doigts, bord festonné).
    leve > 0 : ailes dressées en V ; leve < 0 : ailes tombantes ; gouttes : sang qui perle au bord."""
    t.piece("aile", base=0.48, grad=0.45, gx=-0.25, ol=None, rim=0.22, ombre=0.22)
    ep = (cx - 4, sy)
    po = (cx - span * 0.5, sy - haut * (0.44 + leve * 0.2))
    tips = [(cx - span, sy - haut * 0.2), (cx - span * 0.95, sy + haut * 0.24),
            (cx - span * 0.72, sy + haut * 0.54), (cx - span * 0.42, sy + haut * 0.64)]
    tips = [(x, y - leve * haut * (0.9 - 0.25 * i)) for i, (x, y) in enumerate(tips)]
    fin = (cx - 5, sy + haut * 0.5)
    pts = [ep, (po[0] + 1, po[1] - 1.5), po, tips[0]]
    for i, (a, b) in enumerate(zip(tips, tips[1:] + [fin])):
        m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        k = creux + (0.08 if dechire and i % 2 else 0)
        pts.append((m[0] + (po[0] - m[0]) * k, m[1] + (po[1] - m[1]) * k))
        if dechire:
            pts.append((m[0] + (po[0] - m[0]) * (k - 0.12) - 1, m[1] + (po[1] - m[1]) * (k - 0.12) + 1))
        pts.append(b)
    t.poly("aile", mem, pts, sym=True)
    if gouttes:
        for i, p_ in enumerate(pts[3:]):
            if i % 2 == 0:
                x, y = round(p_[0]), round(p_[1])
                L = 2 + (i * 7) % 4
                t.ligne("aile", mem, x, y, x, y + L, sym=True, ton=1)
                t.pts("aile", mem, [(x, y + L + 2)], sym=True, ton=2)
    t.piece("os_aile", base=0.6, ol=None)
    R = lambda p: (round(p[0]), round(p[1]))
    e, p = R(ep), R(po)
    t.ligne("os_aile", os_, e[0], e[1], p[0], p[1], sym=True, ton=ton_os)
    t.ligne("os_aile", os_, e[0], e[1] + 1, p[0], p[1] + 1, sym=True, ton=ton_os - 1)
    for tp in tips:
        q = R(tp)
        t.ligne("os_aile", os_, p[0], p[1], q[0], q[1], sym=True, ton=ton_os - 1)
    t.pts("os_aile", os_, [(p[0], p[1] - 1), (p[0] - 1, p[1] - 2), (p[0] - 1, p[1] - 1)], sym=True, ton=ton_os)
    # nervures plus claires dans la membrane
    for tp in (tips[1:3] if nerv else []):
        q = R(tp)
        m = ((p[0] + q[0]) // 2, (p[1] + q[1]) // 2)
        t.peint_ligne(mem, m[0], m[1], (m[0] + e[0]) // 2, (m[1] + e[1] + 6) // 2, -1, sym=True)


def doigt(t, pc, mat, pts, ton=None, ton_bout=0, sym=False):
    """Doigt griffu en ligne brisée ; le dernier pixel (ongle) plus sombre."""
    for a, b in zip(pts, pts[1:]):
        t.ligne(pc, mat, a[0], a[1], b[0], b[1], sym=sym, ton=ton)
    t.peint(mat, [pts[-1]], ton_bout, sym=sym)


# =====================================================================================
# 1. Le noble élancé : silhouette haute et fine, grand col dressé, mains griffues écartées
# =====================================================================================
def noble(ailes=False):
    t = Toile(44, 58, dict(noir=NOIR, doubl=DOUBL, peau=PEAU, or_=OR, yeux=YEUX), ox=PAD if ailes else 0)
    if ailes:
        ailes_chauve(t, 22, 22, 42, 40)
    t.piece("cape", base=0.42, grad=0.25, ol=None)
    if ailes:
        t.poly("cape", "noir", [(16, 17), (12, 20), (11, 34), (13, 44), (17, 47), (22, 47)], sym=True)
    else:
        t.poly("cape", "noir", [(16, 17), (11, 19), (8, 26), (5, 38), (2, 50), (1, 56), (6, 55), (10, 56), (15, 55), (22, 55)], sym=True)
        t.piece("doublure", base=0.45, grad=0.35)
        t.poly("doublure", "doubl", [(16, 24), (13, 36), (11, 46), (9, 55), (22, 55), (22, 30)], sym=True)
        for x0, x1 in ((7, 4), (10, 7)):
            t.peint_ligne("noir", x0 + 2, 30, x1 + 1, 54, 0, sym=True)
            t.peint_ligne("noir", x0 + 1, 31, x1, 54, 2, sym=True)
        t.peint_ligne("doubl", 14, 40, 13, 55, 0, sym=True)
    # col dressé derrière la tête
    t.piece("col", base=0.5, ol="dark")
    t.poly("col", "noir", [(17, 18), (8, 3), (11, 4), (17, 11), (19, 18)], sym=True)
    t.piece("colint", base=0.55, ol=None)
    t.poly("colint", "doubl", [(17.5, 16), (10.5, 5.5), (12, 6), (17.5, 12), (18.5, 16)], sym=True)
    # jambes
    t.piece("jambes", base=0.35, ol="k")
    t.poly("jambes", "noir", [(18, 40), (18, 53), (21.4, 53), (21.4, 40)], sym=True)
    t.piece("bottes", base=0.5, ol="k")
    t.poly("bottes", "noir", [(17.5, 50), (17, 55), (21.4, 55), (21.4, 50)], sym=True)
    t.peint("or_", [(18, 50), (19, 50), (20, 50)], 1, sym=True)
    # habit noir long
    t.piece("habit", base=0.45, ol="k", grad=0.2)
    t.poly("habit", "noir", [(22, 17), (17, 18), (14, 20), (14, 26), (16, 34), (15, 43), (19, 42), (22, 40)], sym=True)
    t.peint_ligne("noir", 19, 18, 17, 27, 3, sym=True)
    t.peint_ligne("noir", 18, 33, 17, 41, 0, sym=True)
    t.piece("chemise", base=0.6, ol="dark")
    t.poly("chemise", "peau", [(22, 18), (19.5, 18), (21, 26), (22, 28)], sym=True)
    t.peint("peau", [(21, 20), (21, 22), (20, 19)], 0, sym=True)
    t.rect("habit", "doubl", 17, 31, 21, 32, sym=True, ton=1)
    t.piece("med", base=0.6, ol="k")
    t.ell("med", "or_", 22, 24.5, 2.2, 2.2)
    t.pts("med", "doubl", [(21, 24), (22, 24), (21, 25), (22, 25)], ton=2)
    t.pts("med", "doubl", [(21, 24)], ton=3)
    # bras : coudes sortis, mains griffues basses (bras levés en phase 2)
    t.piece("bras", base=0.45, ol="k")
    if ailes:
        t.poly("bras", "noir", [(15, 19), (11, 18), (7, 13), (9, 11), (12, 15), (16, 17)], sym=True)
        t.rect("bras", "doubl", 7, 11, 9, 12, sym=True, ton=2)
        t.piece("mains", base=0.55, ol="k", prof=1)
        t.poly("mains", "peau", [(5, 7.5), (9, 8), (9, 11), (6, 11)], sym=True)
        for (a, b, c, d_) in ((5, 8, 3, 3), (6, 8, 5, 2), (7, 8, 7, 2), (8, 8, 9, 3)):
            t.ligne("mains", "peau", a, b, c, d_, sym=True)
        t.ligne("mains", "peau", 5, 10, 3, 11, sym=True)
        for p_ in ((3, 3), (5, 2), (7, 2), (9, 3), (3, 11)):
            t.peint("peau", [p_], 0, sym=True)
    else:
        t.poly("bras", "noir", [(15, 19), (11, 21), (8, 28), (9, 32), (12, 33), (11, 29), (13, 25), (16, 23)], sym=True)
        t.rect("bras", "doubl", 9, 31, 12, 32, sym=True, ton=2)
        t.pts("bras", "doubl", [(9, 32), (11, 32)], sym=True, ton=1)
        t.piece("mains", base=0.55, ol="k", prof=1)
        t.poly("mains", "peau", [(8.5, 33), (13, 33), (13, 36), (9, 36.5)], sym=True)
        for (a, b, c, d_) in ((9, 36, 7, 41), (10, 36, 9, 42), (11, 36, 11, 42), (12, 36, 13, 41)):
            t.ligne("mains", "peau", a, b, c, d_, sym=True)
        t.ligne("mains", "peau", 13, 34, 15, 36, sym=True)
        for p_ in ((7, 41), (9, 42), (11, 42), (13, 41), (15, 36)):
            t.peint("peau", [p_], 0, sym=True)
    # tête
    t.piece("tete", base=0.55, ol="k", rim=0.3, ombre=0.3)
    t.poly("tete", "peau", [(22, 5.5), (19.5, 6), (18, 8), (18, 13), (19, 15.5), (21, 17.5), (22, 17.8)], sym=True)
    t.poly("tete", "peau", [(18.2, 10), (15.6, 7.5), (18.2, 12.6)], sym=True)
    t.piece("cheveux", base=0.5, ol="k")
    t.poly("cheveux", "noir", [(22, 4.4), (19.2, 4.8), (17.6, 6.6), (17.4, 11.2), (18.4, 10.8), (18.8, 8.4), (20.4, 7.2), (22, 9.6)], sym=True)
    t.peint_ligne("noir", 18, 7, 20, 5, 3)
    t.peint("noir", [(21, 5)], 2)
    t.peint("peau", [(19, 12), (19, 13), (20, 14), (21, 16)], 0, sym=True)
    t.peint("noir", [(19, 9), (20, 10)], 0, sym=True)
    t.peint("noir", [(21, 15), (20, 15)], 0, sym=True)
    t.peint("peau", [(22, 13)], 1)
    t.force("peau", [(20, 16)], 2, sym=True)
    yeux(t, 19, 11)
    return t


# =====================================================================================
# 2. L'ancien : vampire millénaire momifié, crâne chauve, grandes oreilles, voûté, doigts interminables
# =====================================================================================
DRAP = ["#150f18", "#2c222e", "#483a4a", "#6e5c6c"]
CADAV = ["#34303c", "#77727e", "#b9b2aa", "#e6e0cf"]


def ancien(ailes=False):
    t = Toile(42, 56, dict(drap=DRAP, peau=CADAV, doubl=DOUBL, yeux=YEUX), ox=PAD if ailes else 0)
    c = 21
    if ailes:
        ailes_chauve(t, c, 20, 40, 44, mem="doubl", os_="peau", ton_os=2, dechire=True, creux=0.4, leve=-0.25)
    t.piece("manteau", base=0.5, grad=0.35, ol=None, rim=0.42)
    bas = [(21, 53), (19, 51), (17, 54), (15, 51), (13, 54), (11, 51), (9, 53), (8, 50)] if not ailes else \
          [(21, 52), (18, 50), (15, 52), (12, 50), (10, 52), (9, 49)]
    bas = [(21, 53), (19, 51), (17, 54), (15, 51), (13, 54), (11, 51), (9, 54), (7, 51), (5, 53)] if not ailes else bas
    t.poly("manteau", "drap", [(21, 13), (16, 13), (12.5, 14.5), (10.5, 18), (9.5, 24), (9, 34), (7, 44), (5, 51)] + bas[::-1], sym=True)
    t.piece("fente", base=0.45, grad=0.4, ol="k")
    if not ailes:
        t.poly("fente", "doubl", [(21, 29), (20, 40), (18.6, 53), (21, 53)], sym=True)
        t.peint_ligne("doubl", 20, 40, 19, 52, 0, sym=True)
    # plis + boutonnage croisé en os
    t.peint_ligne("drap", 14, 28, 12, 50, 0, sym=True)
    t.peint_ligne("drap", 13, 30, 11, 49, 2, sym=True)
    t.peint_ligne("drap", 20, 17, 20, 52, 0)
    for y in (19, 23, 27, 31):
        t.peint("peau", [(18, y)], 2, sym=True)
        t.peint("peau", [(18, y + 1)], 0, sym=True)
    # col haut et loqueteux
    t.piece("col", base=0.5, ol="k")
    t.poly("col", "drap", [(17, 16), (12, 7), (13.5, 8), (14, 4.5), (16, 9), (18.5, 15)], sym=True)
    t.piece("colint", base=0.5)
    t.poly("colint", "doubl", [(17, 14.5), (13.5, 9), (15, 10), (17.8, 14)], sym=True, ton=0)
    # bras : manches, mains levées de chaque côté, doigts démesurés
    t.piece("manche", base=0.5, ol="k")
    t.poly("manche", "drap", [(13, 16), (10, 18), (7.5, 25), (8, 31), (11, 31), (11, 26), (13, 21)], sym=True)
    t.rect("manche", "drap", 7, 24, 10, 25, sym=True, ton=3)
    t.piece("main", base=0.55, ol="k", prof=1)
    t.poly("main", "peau", [(6.5, 19.5), (10, 19.5), (10.5, 24), (7, 24)], sym=True)
    doigts = [((7, 20), (4, 15), (4, 12)), ((8, 19), (6, 13), (7, 10)), ((9, 19), (9, 13), (10, 11)), ((10, 20), (12, 15), (13, 14))]
    for a, b, d in doigts:
        t.ligne("main", "peau", a[0], a[1], b[0], b[1], sym=True)
        t.ligne("main", "peau", b[0], b[1], d[0], d[1], sym=True)
        t.peint("peau", [d], 0, sym=True)
    t.ligne("main", "peau", 10, 22, 12, 22, sym=True)
    # tête : crâne haut et chauve
    t.piece("tete", base=0.55, ol="k", rim=0.32, ombre=0.36)
    t.poly("tete", "peau", [(21, 1.6), (18.5, 2.2), (17, 4.5), (16.6, 9), (17.4, 12.5), (19, 15), (21, 16.6)], sym=True)
    t.poly("tete", "peau", [(17, 8), (12.5, 0.5), (13.4, 6), (17, 11.5)], sym=True)
    # modelé : orbites creuses, arcades, nez crochu, joues creuses, veines
    t.peint("peau", [(17, 8), (18, 8), (19, 8), (17, 10), (18, 10)], 0, sym=True)
    t.peint("peau", [(18, 7), (19, 7)], 3, sym=True)
    t.peint("peau", [(17, 11), (17, 12), (18, 13)], 0, sym=True)
    t.peint("peau", [(20, 9), (20, 10), (20, 11)], 2)
    t.peint("peau", [(21, 11), (21, 12), (20, 12)], 1)
    t.peint("peau", [(19, 13), (20, 13), (21, 13), (22, 13)], 0)
    t.peint_ligne("peau", 18, 3, 19, 5, 1)
    t.peint_ligne("peau", 23, 3, 22, 6, 1)
    t.peint("peau", [(14, 5), (14, 6), (15, 7), (15, 8)], 0, sym=True)
    t.force("peau", [(20, 14), (21, 14)], -1)
    t.force("peau", [(20, 15), (21, 15)], 1)
    yeux(t, 18, 9, larg=1)
    t.force("yeux", [(19, 9)], 0, sym=True)
    t.force("peau", [(18, 9)], -1, sym=True)
    return t


# =====================================================================================
# 3. Le seigneur en armure de cérémonie : couronne-heaume, épaulières, grande épée plantée, cape rouge
# =====================================================================================
ACIER = ["#16121e", "#2e2a3c", "#565470", "#9494b0"]


def seigneur(ailes=False):
    t = Toile(46, 58, dict(acier=ACIER, doubl=DOUBL, or_=OR, peau=PEAU, yeux=YEUX), ox=PAD if ailes else 0)
    c = 23
    if ailes:
        ailes_chauve(t, c, 22, 42, 38, mem="doubl", os_="acier", ton_os=3, leve=0.32, creux=0.24)
    t.piece("cape", base=0.5, grad=0.4, ol=None)
    if not ailes:
        t.poly("cape", "doubl", [(23, 15), (14, 17), (9, 23), (6, 36), (3, 48), (2, 56), (6, 54), (9, 56), (13, 54), (23, 55)], sym=True)
        t.peint_ligne("doubl", 10, 30, 6, 55, 0, sym=True)
        t.peint_ligne("doubl", 9, 31, 5, 54, 3, sym=True)
        t.peint_ligne("doubl", 13, 34, 11, 54, 0, sym=True)
    # jambes en armure
    t.piece("jambes", base=0.5, ol="k")
    t.poly("jambes", "acier", [(17.5, 42), (17, 51), (16, 55), (21.5, 55), (21.5, 42)], sym=True)
    t.peint("acier", [(18, 47), (19, 47), (20, 47)], 3, sym=True)
    t.peint("or_", [(18, 48), (19, 48), (20, 48)], 1, sym=True)
    # tassette
    t.piece("tasse", base=0.5, ol="k")
    t.poly("tasse", "acier", [(23, 34), (16, 34), (14, 43), (18, 44), (23, 43)], sym=True)
    t.peint_ligne("acier", 15, 38, 22, 38, 0, sym=True)
    # tabard rouge et or
    t.piece("tabard", base=0.42, grad=0.3, ol="k")
    t.poly("tabard", "doubl", [(23, 40), (19.5, 40), (19, 47), (21, 50), (23, 48)], sym=True)
    # cuirasse
    t.piece("cuir", base=0.52, ol="k", rim=0.42, ombre=0.4)
    t.poly("cuir", "acier", [(23, 16), (17, 17), (15, 21), (16, 29), (19, 33), (23, 34)], sym=True)
    t.peint_ligne("acier", 23, 18, 23, 33, 3)
    t.peint_ligne("or_", 17, 21, 21, 23, 2, sym=True)
    t.peint("or_", [(22, 23), (22, 24), (21, 24), (22, 22)], 1, sym=True)
    t.peint("or_", [(22, 25)], 2, sym=True)
    t.rect("cuir", "or_", 17, 31, 22, 32, sym=True, ton=1)
    t.pts("cuir", "doubl", [(22, 31), (22, 32)], sym=True, ton=3)
    # épaulières à pointes
    t.piece("pointe", base=0.6, ol="k")
    t.poly("pointe", "acier", [(11, 18), (7.5, 9.5), (14, 16)], sym=True)
    t.poly("pointe", "acier", [(14, 17), (12.5, 11), (16.5, 16)], sym=True)
    t.piece("epaul", base=0.55, ol="k", rim=0.42)
    t.ell("epaul", "acier", 13.5, 20, 5.5, 4.2, sym=True)
    t.peint_ligne("or_", 9, 22, 17, 23, 1, sym=True)
    t.peint_ligne("acier", 9, 20, 17, 20, 0, sym=True)
    # bras jusqu'au pommeau
    t.piece("bras", base=0.48, ol="k")
    t.poly("bras", "acier", [(10, 23), (14.5, 23), (19, 30), (20, 34), (16, 34), (11, 28)], sym=True)
    t.peint_ligne("acier", 12, 26, 15, 31, 3, sym=True)
    # épée plantée
    t.piece("lame", base=0.6, ol="k", rim=0.45)
    t.poly("lame", "acier", [(21, 36), (25, 36), (25, 51), (23, 54), (21, 51)])
    t.peint_ligne("acier", 21, 37, 21, 50, 3)
    t.peint_ligne("acier", 22, 37, 22, 51, 2)
    t.peint_ligne("doubl", 23, 38, 23, 49, 2)
    t.peint_ligne("acier", 24, 37, 24, 50, 1)
    t.piece("garde", base=0.6, ol="k")
    t.poly("garde", "or_", [(17, 33.5), (19, 35), (23, 35), (23, 37), (18.5, 37), (16.5, 35)], sym=True)
    t.piece("gant", base=0.55, ol="k")
    t.poly("gant", "acier", [(18.5, 29), (23, 29), (23, 35), (18.5, 34)], sym=True)
    t.peint_ligne("acier", 19, 31, 22, 31, 0, sym=True)
    t.peint_ligne("acier", 19, 33, 22, 33, 0, sym=True)
    t.piece("pommeau", base=0.6, ol="k")
    t.ell("pommeau", "or_", 23, 27.6, 1.8, 1.6)
    t.pts("pommeau", "doubl", [(22, 27)], ton=3)
    # tête : visage pâle sous un heaume-couronne aux ailerons
    t.piece("heaume", base=0.5, ol="k", rim=0.42)
    t.poly("heaume", "acier", [(23, 4.5), (19, 5.5), (17.2, 9), (17, 16), (19.4, 18), (19.6, 11), (23, 10)], sym=True)
    t.poly("heaume", "acier", [(17.5, 9), (13, 4), (14.5, 8.5), (13.5, 10), (17.3, 12.5)], sym=True)
    t.piece("tete", base=0.58, ol=None, rim=0.28)
    t.poly("tete", "peau", [(23, 9.4), (19.2, 10.2), (19, 14), (21, 17.5), (23, 18)], sym=True)
    t.piece("couronne", base=0.6, ol="k")
    t.poly("couronne", "or_", [(23, 0.5), (24, 3.5), (25.5, 3.5), (27, 1), (28, 5), (28.5, 7.5), (23, 7.5)], sym=True)
    t.peint_ligne("or_", 18, 7, 27, 7, 0)
    t.pts("couronne", "doubl", [(22, 5), (23, 5)], ton=3)
    t.pts("couronne", "doubl", [(19, 6), (26, 6)], ton=2)
    t.peint("peau", [(20, 11), (21, 11)], 0, sym=True)
    t.peint("peau", [(20, 14), (20, 15), (21, 16)], 0, sym=True)
    t.peint("peau", [(22, 16), (21, 16)], 0, sym=True)
    t.force("peau", [(21, 17)], -1, sym=True)
    yeux(t, 20, 12)
    return t


# =====================================================================================
# 4. Le drapé vivant : il flotte, sa cape vivante pleine d'yeux, capuche d'ombre, mains d'os
# =====================================================================================
def drape(ailes=False):
    t = Toile(46, 54, dict(noir=NOIR, doubl=DOUBL, peau=PEAU, or_=OR, yeux=YEUX), ox=PAD if ailes else 0)
    c = 23
    if ailes:
        ailes_chauve(t, c, 21, 44, 42, mem="noir", os_="doubl", ton_os=2, dechire=True, creux=0.38, leve=0.1)
        # la membrane noire garde des yeux
    t.piece("cape", base=0.45, grad=0.35, ol=None, rim=0.3)
    t.poly("cape", "noir", [(23, 8), (17, 9.5), (12, 13), (8.5, 20), (7, 29), (7.5, 37), (9, 43), (11, 47), (12.5, 44),
                            (14.5, 49), (16.5, 45), (18.5, 50), (20.5, 46), (23, 47)], sym=True)
    # pointes de col en ailerons
    t.piece("pointes", base=0.55, ol="k")
    t.poly("pointes", "noir", [(15, 13), (8, 2), (11, 4), (12.5, 1.5), (14.5, 6), (17.5, 11)], sym=True)
    t.poly("pointes", "doubl", [(15.4, 12), (10.5, 4.5), (12.2, 5.4), (16.4, 11)], sym=True, ton=1)
    # plis vivants
    for (a, b, cc, d) in ((12, 18, 10, 42), (16, 22, 15, 45), (19, 26, 19, 46)):
        t.peint_ligne("noir", a, b, cc, d, 0, sym=True)
        t.peint_ligne("noir", a - 1, b + 1, cc - 1, d - 1, 3, sym=True)
    # ouverture rouge au centre
    t.piece("fente", base=0.5, grad=0.4, ol="k")
    t.poly("fente", "doubl", [(23, 22), (21, 26), (20.5, 36), (21.5, 46), (23, 47)], sym=True)
    t.peint_ligne("doubl", 22, 30, 22, 44, 0, sym=True)
    # yeux dans la cape (asymétriques)
    for (x, y) in ((11, 27), (14, 36), (30, 24), (33, 33), (17, 41), (28, 43)):
        t.force("doubl", [(x - 1, y), (x + 1, y)], 0)
        t.force("yeux", [(x, y)], 0)
    # mains d'os qui tiennent la cape fermée sur une broche
    t.piece("mains", base=0.6, ol="k", prof=1)
    t.poly("mains", "peau", [(17.5, 21), (20.5, 21), (21, 24), (18, 24)], sym=True)
    for (a, b, cc, d) in ((18, 21, 17, 18), (19, 21, 19, 17), (20, 21, 21, 18)):
        t.ligne("mains", "peau", a, b, cc, d, sym=True)
    t.peint("peau", [(17, 18), (19, 17), (21, 18)], 0, sym=True)
    t.peint("peau", [(18, 23), (19, 23)], 0, sym=True)
    t.piece("broche", base=0.6, ol="k")
    t.ell("broche", "or_", 23, 22.5, 2, 2)
    t.pts("broche", "doubl", [(22, 22), (23, 22), (22, 23), (23, 23)], ton=2)
    t.pts("broche", "doubl", [(22, 22)], ton=3)
    # capuche : visage dans l'ombre, seule la mâchoire pâle dépasse
    t.piece("capuche", base=0.5, ol="k", rim=0.4)
    t.poly("capuche", "noir", [(23, 2.5), (19, 3.5), (16.5, 7), (16, 12), (17.5, 16), (20, 18), (23, 19)], sym=True)
    t.piece("ombre", base=0.0, ol=None)
    t.poly("ombre", "noir", [(23, 6.5), (19.6, 7.5), (18.6, 11), (19.4, 15.5), (23, 17)], sym=True, ton=0)
    t.piece("machoire", base=0.6, ol=None, prof=1)
    t.poly("machoire", "peau", [(23, 13.5), (20.6, 13.8), (21, 16), (23, 17.2)], sym=True)
    t.peint("peau", [(21, 14), (22, 15)], 0, sym=True)
    t.force("peau", [(21, 16)], -1, sym=True)
    t.force("doubl", [(19, 11), (20, 10), (21, 10)], 0, sym=True)
    yeux(t, 20, 11)
    t.flotte = 4
    return t


# =====================================================================================
# 5. La bête mi-transformée : tête de chauve-souris, ailes repliées en cape, griffes, jabot déchiré
# =====================================================================================
FOUR = ["#1a1018", "#36222e", "#5a3a48", "#86606a"]
MEMB = ["#2a0812", "#561020", "#8c1a2c", "#c83040"]


def bete(ailes=False):
    t = Toile(46, 54, dict(four=FOUR, memb=MEMB, peau=PEAU, or_=OR, yeux=YEUX), ox=PAD if ailes else 0)
    c = 23
    if ailes:
        ailes_chauve(t, c, 21, 44, 42, mem="memb", os_="four", ton_os=3, creux=0.32, leve=0.25)
    else:
        # ailes repliées qui enveloppent le corps
        t.piece("aileR", base=0.5, grad=0.4, ol=None, rim=0.28)
        t.poly("aileR", "memb", [(16, 13), (12, 5), (11, 9), (7, 13), (4.5, 22), (3.5, 33), (5, 44), (7.5, 40), (9, 47),
                                 (11.5, 42), (13.5, 48), (16, 43), (18.5, 47), (19, 22)], sym=True)
        for (a, b, cc, d) in ((12, 6, 5, 44), (12, 6, 9, 47), (12, 6, 13, 48), (12, 6, 18, 47)):
            t.peint_ligne("four", a, b + 3, cc, d - 1, 2, sym=True)
        t.peint_ligne("four", 12, 5, 12, 9, 3, sym=True)
        t.pts("aileR", "four", [(12, 4), (11, 3)], sym=True, ton=3)
    # pattes griffues fléchies
    t.piece("pattes", base=0.5, ol="k")
    t.poly("pattes", "four", [(18, 38), (16, 44), (17, 48), (16, 51), (21, 51), (20, 46), (22, 40)], sym=True)
    t.piece("serres", base=0.6, ol="k", prof=1)
    t.pts("serres", "peau", [(15, 52), (16, 52), (17, 52), (19, 52), (20, 52), (14, 53), (18, 53), (21, 53)], sym=True, ton=1)
    t.pts("serres", "peau", [(14, 53), (18, 53), (21, 53)], sym=True, ton=0)
    # torse velu, gilet rouge, jabot déchiré
    t.piece("torse", base=0.5, ol="k", grad=0.2)
    t.poly("torse", "four", [(23, 15), (18, 16), (16, 20), (16.5, 30), (18, 39), (23, 40)], sym=True)
    t.piece("gilet", base=0.5, ol="k")
    t.poly("gilet", "memb", [(23, 22), (19.5, 21), (19, 32), (20, 37), (23, 38)], sym=True)
    t.peint("or_", [(21, 25), (21, 29), (21, 33)], 2, sym=True)
    t.piece("jabot", base=0.6, ol="k", prof=1)
    t.poly("jabot", "peau", [(23, 18.5), (21, 19), (21, 21.5), (22, 23.5), (23, 23)], sym=True, ton=1)
    t.peint("peau", [(21, 21), (22, 22)], 0, sym=True)
    # touffes de fourrure au col
    t.piece("fourrure", base=0.55, ol="k")
    t.poly("fourrure", "four", [(20, 15), (14, 15), (12, 18), (14, 17.5), (13.5, 20.5), (16, 18.5), (16.5, 21.5), (19, 18)], sym=True)
    # bras griffus en garde
    t.piece("bras", base=0.5, ol="k")
    t.poly("bras", "four", [(16, 18), (12, 23), (11, 29), (13.5, 30), (14.5, 25), (17, 22)], sym=True)
    t.piece("griffes", base=0.6, ol="k", prof=1)
    t.poly("griffes", "four", [(10.5, 29), (14.5, 29), (14, 32), (11, 32)], sym=True)
    for (a, b, cc, d) in ((11, 32, 9, 36), (12, 32, 11, 37), (13, 32, 13, 37), (14, 31, 16, 34)):
        t.ligne("griffes", "peau", a, b, cc, d, sym=True, ton=1)
        t.peint("peau", [(cc, d)], 2, sym=True)
    # tête de chauve-souris : grandes oreilles, museau, gueule ouverte
    t.piece("oreilles", base=0.55, ol="k")
    t.poly("oreilles", "four", [(20, 9), (15.5, 0.5), (14.5, 3), (15, 8), (17.5, 12)], sym=True)
    t.poly("oreilles", "memb", [(19, 9), (16, 3), (16, 8), (17.8, 10.5)], sym=True, ton=2)
    t.piece("tete", base=0.55, ol="k", rim=0.35)
    t.ell("tete", "four", 23, 10.5, 5.2, 4.6)
    t.piece("museau", base=0.6, ol="dark", rim=0.3)
    t.poly("museau", "four", [(23, 11), (20.5, 12), (20, 15), (21.5, 17), (23, 17.5)], sym=True)
    t.peint("four", [(22, 12), (22, 13)], 0, sym=True)
    t.force("memb", [(21, 15), (22, 15), (21, 16), (22, 16)], 0, sym=True)
    t.force("peau", [(21, 15), (21, 16)], -1, sym=True)
    t.force("memb", [(22, 16)], 3, sym=True)
    t.peint("four", [(19, 8), (20, 9)], 0, sym=True)
    yeux(t, 19, 10)
    t.force("four", [(18, 10)], 3, sym=True)
    # chaîne d'or
    t.peint_ligne("or_", 18, 20, 21, 23, 1, sym=True)
    return t


# =====================================================================================
# 6. Le prélat sanglant : haute mitre, chasuble rouge brodée d'or, crosse à tête de chauve-souris
# =====================================================================================
def prelat(ailes=False):
    t = Toile(46, 60, dict(noir=NOIR, doubl=DOUBL, peau=PEAU, or_=OR, yeux=YEUX), ox=PAD if ailes else 0)
    c = 23
    if ailes:
        ailes_chauve(t, c, 24, 42, 42, mem="doubl", os_="or_", ton_os=2, leve=0.2, creux=0.22, nerv=False)
    # aube noire et dentelle en bas
    t.piece("aube", base=0.45, grad=0.25, ol=None)
    t.poly("aube", "noir", [(23, 36), (15, 37), (13, 48), (11, 54), (23, 54)], sym=True)
    t.piece("dentelle", base=0.65, ol="k", prof=1)
    t.rect("dentelle", "peau", 12, 52, 22, 54, sym=True)
    for x in range(12, 23, 2):
        t.peint("peau", [(x, 54)], 0, sym=True)
        t.peint("peau", [(x + 1, 52)], 1, sym=True)
    t.peint_ligne("noir", 17, 40, 16, 52, 0, sym=True)
    t.peint_ligne("noir", 16, 40, 15, 52, 2, sym=True)
    # chasuble : grande cloche rouge, orfroi d'or en Y
    t.piece("chas", base=0.45, grad=0.5, ol="k", rim=0.35, gx=0.15)
    t.poly("chas", "doubl", [(23, 17), (18, 18), (14.5, 21), (13.5, 28), (14, 38), (15.5, 44), (18.5, 47.5), (23, 48.5)], sym=True)
    t.peint_ligne("doubl", 16, 27, 17, 46, 0, sym=True)
    t.peint_ligne("doubl", 15, 27, 16, 45, 3, sym=True)
    t.peint_ligne("or_", 16, 19, 21, 27, 1, sym=True)
    t.peint_ligne("or_", 17, 19, 22, 27, 2, sym=True)
    t.rect("chas", "or_", 21, 27, 22, 46, sym=True, ton=1)
    t.peint_ligne("or_", 22, 27, 22, 46, 2)
    for y in (31, 37, 43):
        t.peint("doubl", [(22, y)], 3, sym=True)
        t.peint("or_", [(21, y), (22, y - 1), (22, y + 1)], 2, sym=True)
    # col / camail noir
    t.piece("camail", base=0.5, ol="k")
    t.poly("camail", "noir", [(23, 15.5), (18, 16), (14.5, 19), (16.5, 22), (23, 21)], sym=True)
    t.peint_ligne("or_", 15, 20, 22, 21, 1, sym=True)
    # main droite (côté spectateur droit) levée, griffes
    t.piece("brasD", base=0.5, ol="k")
    t.poly("brasD", "noir", [(32, 19), (36, 17), (38, 13), (40.5, 14), (39, 19), (34, 23)])
    t.rect("brasD", "or_", 37, 13, 40, 14, ton=1)
    t.piece("mainD", base=0.6, ol="k", prof=1)
    t.poly("mainD", "peau", [(37, 9.5), (40.5, 9.5), (41, 13), (37.5, 13)])
    for pts in (((37, 10), (35, 6), (34, 7)), ((38, 9), (37, 5), (36, 5), (35, 6)), ((39, 9), (40, 4), (41, 4), (42, 5)), ((40, 10), (42, 7), (43, 8))):
        doigt(t, "mainD", "peau", list(pts))
    doigt(t, "mainD", "peau", [(37, 12), (35, 13), (34, 14)])
    # crosse à gauche
    t.piece("crosse", base=0.6, ol="k", rim=0.4)
    t.rect("crosse", "or_", 6, 9, 7, 54)
    t.peint_ligne("or_", 6, 9, 6, 54, 2)
    t.peint_ligne("or_", 7, 9, 7, 54, 0)
    t.poly("crosse", "or_", [(5.5, 10), (4, 6), (5, 2.5), (8, 1), (11, 2.5), (12, 5.5), (10.5, 8), (9, 6), (9.5, 4.5), (8, 3.5), (6.5, 4.5), (7.5, 9.5)])
    t.peint("or_", [(5, 4), (6, 3), (7, 2)], 2)
    t.rect("crosse", "or_", 4, 9, 9, 10, ton=1)
    t.piece("gemme", base=0.6, ol="k")
    t.ell("gemme", "doubl", 10, 7.5, 1.6, 1.6)
    t.pts("gemme", "doubl", [(9, 7)], ton=3)
    t.ligne("crosse", "doubl", 10, 9, 10, 11, ton=2)
    t.pts("crosse", "doubl", [(10, 12)], ton=1)
    # main gauche sur la crosse
    t.piece("brasG", base=0.5, ol="k")
    t.poly("brasG", "noir", [(14, 20), (10, 22), (8, 27), (10.5, 29), (12, 26), (15, 24)])
    t.rect("brasG", "or_", 8, 26, 11, 27, ton=1)
    t.piece("mainG", base=0.6, ol="k", prof=1)
    t.poly("mainG", "peau", [(5, 27), (9.5, 27), (9.5, 31), (5, 31)])
    t.peint_ligne("peau", 5, 29, 9, 29, 0)
    t.ligne("mainG", "peau", 9, 30, 10, 32)
    t.peint("peau", [(10, 32)], 0)
    # tête et mitre
    t.piece("tete", base=0.55, ol="k", rim=0.3)
    t.poly("tete", "peau", [(23, 8), (19.6, 9), (19, 12.5), (20, 15.5), (22, 17.8), (23, 18)], sym=True)
    t.piece("fanons", base=0.5, ol="k")
    t.poly("fanons", "noir", [(20, 9), (17.6, 9.5), (17.4, 21), (19.6, 20)], sym=True)
    t.peint_ligne("or_", 18, 18, 19, 18, 1, sym=True)
    t.peint_ligne("or_", 18, 20, 19, 20, 2, sym=True)
    t.piece("mitre", base=0.55, ol="k", rim=0.35)
    t.poly("mitre", "doubl", [(23, -0.5), (19, 3.5), (18.6, 9.8), (23, 9.2)], sym=True)
    t.peint_ligne("or_", 19, 9, 26, 9, 1)
    t.peint_ligne("or_", 19, 8, 26, 8, 2)
    t.rect("mitre", "or_", 22, 1, 23, 8, ton=1)
    t.pts("mitre", "or_", [(22, 1), (22, 2)], ton=2)
    t.pts("mitre", "doubl", [(22, 5), (23, 5)], ton=3)
    t.peint_ligne("or_", 19, 4, 22, 1, 1, sym=True)
    t.peint("peau", [(20, 13), (20, 14), (21, 15)], 0, sym=True)
    t.peint("peau", [(21, 16), (22, 16)], 0, sym=True)
    t.force("peau", [(21, 17)], -1, sym=True)
    t.peint("peau", [(20, 10), (21, 11)], 0, sym=True)
    yeux(t, 20, 12)
    return t


# =====================================================================================
# 7. Le duelliste : en garde, rapière tendue, demi-cape sur l'épaule, catogan au ruban rouge
# =====================================================================================
def duelliste(ailes=False):
    t = Toile(48, 56, dict(noir=NOIR, doubl=DOUBL, peau=PEAU, or_=OR, yeux=YEUX), ox=PAD if ailes else 0)
    if ailes:
        ailes_chauve(t, 26, 19, 40, 38, mem="doubl", os_="noir", ton_os=3, leve=-0.1)
    # demi-cape sur l'épaule droite (côté spectateur droit), qui vole derrière
    t.piece("cape", base=0.45, grad=0.3, ol=None)
    if not ailes:
        t.poly("cape", "doubl", [(30, 16), (36, 17), (41, 24), (45, 34), (46, 42), (43, 40), (41, 44), (38, 40), (35, 42), (33, 30)])
        t.poly("cape", "noir", [(29, 16), (35, 17), (39, 23), (41, 30), (38, 34), (35, 38), (33, 35), (31, 38), (30, 28)])
        t.peint_ligne("noir", 34, 21, 35, 36, 3)
        t.peint_ligne("doubl", 42, 30, 43, 39, 3)
    # catogan + ruban
    t.piece("catogan", base=0.5, ol="k")
    t.poly("catogan", "noir", [(31, 8), (35, 10), (38, 15), (37, 20), (34.5, 15), (31, 12)])
    t.poly("catogan", "doubl", [(33, 9), (36, 8), (36.5, 10.5), (34, 11)], ton=2)
    t.pts("catogan", "doubl", [(35, 8)], ton=3)
    # jambe arrière tendue, jambe avant fléchie (fente)
    t.piece("jambeA", base=0.45, ol="k")
    t.poly("jambeA", "noir", [(27, 36), (31, 36), (36, 47), (39, 53), (35, 54), (32, 48)])
    t.piece("botteA", base=0.5, ol="k")
    t.poly("botteA", "noir", [(33, 47), (36.5, 46), (40, 53), (41, 55), (35, 55)])
    t.peint_ligne("or_", 33, 47, 36, 46, 1)
    t.piece("jambeV", base=0.5, ol="k")
    t.poly("jambeV", "noir", [(21, 35), (27, 36), (24, 43), (21, 47), (18, 46), (20, 41)])
    t.piece("botteV", base=0.55, ol="k")
    t.poly("botteV", "noir", [(17.5, 44), (22, 45), (21, 52), (22, 55), (14, 55), (17, 52)])
    t.peint_ligne("or_", 18, 45, 21, 45, 1)
    t.peint_ligne("noir", 18, 47, 18, 53, 3)
    # pourpoint ajusté, basques
    t.piece("pourpoint", base=0.5, ol="k", grad=0.2)
    t.poly("pourpoint", "noir", [(23, 15.5), (30, 15.5), (32, 19), (31, 28), (32, 36), (28, 38), (24, 37), (20, 38), (21, 30), (22, 20)])
    t.peint_ligne("or_", 26, 17, 27, 33, 1)
    for y in (19, 23, 27, 31):
        t.peint("or_", [(25, y)], 2)
    t.peint_ligne("doubl", 21, 33, 31, 33, 1)
    t.peint_ligne("noir", 29, 18, 30, 34, 3)
    t.piece("jabot", base=0.6, ol="k", prof=1)
    t.poly("jabot", "peau", [(25, 15), (28.5, 15), (28, 19), (26, 21), (25, 18)])
    t.peint("peau", [(26, 18), (27, 20)], 0)
    # bras arrière levé, main en l'air (crochet)
    t.piece("brasA", base=0.45, ol="k")
    t.poly("brasA", "noir", [(29, 16), (33, 16), (37, 14), (39.5, 9), (41, 10.5), (38.5, 17), (33.5, 20), (30, 20)])
    t.rect("brasA", "doubl", 39, 9, 41, 10, ton=2)
    t.piece("mainA", base=0.6, ol="k", prof=1)
    t.poly("mainA", "peau", [(39.5, 5.5), (42.5, 6), (42, 9), (39.5, 9)])
    for pts in (((40, 6), (39, 3), (38, 3)), ((41, 6), (41, 2), (40, 1)), ((42, 6), (43, 3), (44, 3))):
        doigt(t, "mainA", "peau", list(pts))
    # bras d'arme tendu vers l'avant gauche
    t.piece("brasV", base=0.5, ol="k")
    t.poly("brasV", "noir", [(23, 16), (20, 18), (15, 22), (12, 24.5), (13, 27), (17, 25), (22, 22), (24, 20)])
    t.rect("brasV", "doubl", 12, 23, 13, 26, ton=2)
    # rapière : garde à coquille, lame fine qui file en diagonale
    t.piece("lame", base=0.8, ol=None)
    t.ligne("lame", "peau", 9, 27, 1, 41, ton=2)
    t.ligne("lame", "peau", 8, 27, 1, 40, ton=1)
    t.pts("lame", "peau", [(1, 42)], ton=2)
    t.piece("garde", base=0.6, ol="k")
    t.ell("garde", "or_", 10.5, 25.5, 2.4, 2.4)
    t.ligne("garde", "or_", 7, 23, 13, 29, ton=1)
    t.pts("garde", "or_", [(9, 24), (10, 24)], ton=2)
    t.piece("mainV", base=0.6, ol="k", prof=1)
    t.poly("mainV", "peau", [(10, 23), (13, 23), (13, 26), (10.5, 26)])
    # tête de trois quarts, regard vers l'avant gauche
    t.piece("tete", base=0.55, ol="k", rim=0.3)
    t.poly("tete", "peau", [(27, 4.5), (24, 5), (22.5, 8), (22.2, 11), (23, 13.5), (25, 15.5), (27, 16), (29, 14), (30.5, 10.5), (30, 6)])
    t.poly("tete", "peau", [(29.5, 8), (32.5, 6), (30.5, 11)])
    t.piece("cheveux", base=0.5, ol="k")
    t.poly("cheveux", "noir", [(27, 3.4), (23.8, 4), (22.2, 6.5), (22.4, 9.5), (23.5, 7.4), (25.5, 6.6), (26.5, 8.4), (28, 6.6), (30, 8.4), (31.4, 7.6), (31.4, 5), (29.8, 3.6)])
    t.peint_ligne("noir", 24, 5, 27, 4, 3)
    t.peint("noir", [(23, 8), (24, 8), (27, 9), (28, 9)], 0)
    t.peint("peau", [(23, 12), (24, 13), (25, 14), (28, 13), (29, 12)], 0)
    t.peint("peau", [(24, 12), (25, 12), (26, 12)], 0)
    t.force("peau", [(24, 13), (26, 13)], -1)
    t.force("yeux", [(24, 10), (28, 10)], 0)
    t.force("peau", [(25, 10), (27, 10)], -1)
    t.peint("peau", [(26, 9), (26, 10), (26, 11)], 1)
    return t


# =====================================================================================
# 8. Le spectre de sang : le comte fait de sang liquide qui monte d'une flaque, couronne d'or flottante
# =====================================================================================
SANG = ["#2a0410", "#5e0a1c", "#9a1428", "#d8283a", "#ff8a80"]


def spectre(ailes=False):
    t = Toile(46, 52, dict(sang=SANG, noir=NOIR, or_=OR, yeux=["#fff2c0"]), ox=PAD if ailes else 0)
    c = 23
    if ailes:
        ailes_chauve(t, c, 18, 44, 40, mem="sang", os_="sang", ton_os=3, dechire=True, creux=0.36, gouttes=True, leve=0.15)
    # flaque
    t.piece("flaque", base=0.4, ol=None, rim=0.3, ombre=0.2)
    t.ell("flaque", "sang", 23, 47.5, 20, 3.6)
    t.peint_ligne("sang", 9, 46, 15, 45, 3)
    t.peint_ligne("sang", 28, 50, 34, 49, 0)
    t.pts("flaque", "sang", [(4, 44), (41, 45), (44, 47)], ton=1)
    # corps liquide
    t.piece("corps", base=0.36, grad=0.4, ol=None, rim=0.5, ombre=0.3)
    t.poly("corps", "sang", [(23, 13), (19, 14.5), (16.5, 18.5), (16.5, 26), (18, 33), (18.5, 40), (16, 44.5), (12, 47.5), (23, 47.5)], sym=True)
    # cage thoracique sombre
    for y in (21, 24, 27):
        t.peint_ligne("sang", 18, y, 21, y + 1, 1, sym=True)
    t.peint_ligne("sang", 23, 19, 23, 31, 1)
    t.peint("sang", [(22, 20)], 4, sym=True)
    # coeur noir battant
    t.force("noir", [(21, 22), (22, 22), (21, 23)], 0)
    t.force("sang", [(21, 22)], 4)
    # bras longs, griffes dégoulinantes
    t.piece("bras", base=0.4, ol="dark", rim=0.5)
    t.poly("bras", "sang", [(18, 15.5), (13, 19), (10, 27), (7, 36), (10, 37), (12.5, 29), (17, 22)], sym=True)
    for (a, b, cc, d) in ((7, 36, 5, 41), (8, 37, 7, 42), (9, 37, 9, 42), (10, 36, 11, 40)):
        t.ligne("bras", "sang", a, b, cc, d, sym=True)
        t.peint("sang", [(cc, d)], 4, sym=True)
    # coulures sombres et reflets brillants
    for x in (19, 21):
        t.peint_ligne("sang", x, 30, x, 45, 1, sym=True)
    t.peint_ligne("sang", 18, 18, 17, 27, 4)
    t.peint_ligne("sang", 18, 33, 19, 39, 4)
    t.peint("sang", [(11, 23), (12, 21), (8, 32)], 4)
    # gouttes qui tombent
    t.piece("gouttes", base=0.6, ol=None)
    for (x, y) in ((6, 44), (11, 42), (38, 45), (36, 41), (20, 40)):
        t.pts("gouttes", "sang", [(x, y)], ton=3)
    t.pts("gouttes", "sang", [(6, 45), (38, 46)], ton=2)
    # tête : crâne lisse, mâchoire fondue
    t.piece("tete", base=0.45, ol="dark", rim=0.55, ombre=0.35)
    t.poly("tete", "sang", [(23, 3.5), (19.5, 4.2), (18, 7), (18, 11), (19.5, 14), (21, 16.5), (22, 18), (23, 20)], sym=True)
    t.poly("tete", "sang", [(18.5, 8), (16.5, 6.5), (18.5, 10.5)], sym=True)
    t.peint("sang", [(19, 9), (20, 9), (21, 9), (19, 10), (21, 10), (19, 11), (20, 11), (21, 11)], 0, sym=True)
    t.peint("sang", [(20, 14), (21, 14), (22, 14), (21, 15), (22, 15), (21, 16), (22, 16), (22, 17)], 0, sym=True)
    t.peint("sang", [(19, 12), (19, 13)], 1, sym=True)
    t.peint_ligne("sang", 20, 5, 21, 4, 4)
    t.force("yeux", [(20, 10)], 0, sym=True)
    t.force("sang", [(21, 10)], 4, sym=True)
    t.force("sang", [(21, 16)], 4, sym=True)
    # couronne d'or qui flotte au-dessus
    t.piece("couronne", base=0.6, ol="k")
    t.poly("couronne", "or_", [(23, -0.5), (24.3, 2), (26, 0), (27, 2.5), (29, 0.5), (28.5, 4), (23, 4)], sym=True)
    t.pts("couronne", "sang", [(22, 2), (23, 2)], ton=4)
    t.peint_ligne("or_", 18, 3, 27, 3, 0)
    return t


# =====================================================================================
# 9. Le patriarche : vieux seigneur à longue crinière d'argent et barbe en pointe, manteau d'hermine, canne
# =====================================================================================
VELOURS = ["#3a0816", "#701226", "#a81e34", "#da3a48"]
HERM = ["#7c7494", "#c4bcd6", "#f2eefa"]
CHAIR = ["#8c7486", "#d2b8c4"]


def patriarche(ailes=False):
    t = Toile(48, 56, dict(vel=VELOURS, noir=NOIR[:3], herm=HERM, chair=CHAIR, or_=OR[:2] + ["#f6d672"], yeux=YEUX), ox=PAD if ailes else 0)
    c = 24
    if ailes:
        ailes_chauve(t, c, 22, 46, 46, mem="vel", os_="noir", ton_os=2, leve=-0.3, creux=0.28)
    # grand manteau de velours en trapèze
    t.piece("manteau", base=0.5, grad=0.35, ol=None, rim=0.32)
    if ailes:
        t.poly("manteau", "vel", [(24, 17), (16, 18), (13, 30), (12, 46), (11, 54), (24, 54)], sym=True)
    else:
        t.poly("manteau", "vel", [(24, 17), (14, 18), (9, 24), (6, 38), (3, 52), (4, 55), (24, 55)], sym=True)
        t.peint_ligne("vel", 9, 30, 6, 54, 0, sym=True)
        t.peint_ligne("vel", 8, 31, 5, 53, 3, sym=True)
    # bordure d'hermine sur le devant et en bas
    t.piece("bord", base=0.62, ol="k", rim=0.25, ombre=0.25)
    t.poly("bord", "herm", [(19, 22), (17, 22), (16, 40), (15, 53), (17.5, 53), (19, 40)], sym=True)
    t.rect("bord", "herm", 4 if not ailes else 11, 54, 17, 55, sym=True)
    for (x, y) in ((17, 27), (16, 33), (17, 39), (15, 46), (16, 51), (8, 54), (12, 54)):
        t.peint("noir", [(x, y), (x, y + 1)], 0, sym=True)
    # robe noire
    t.piece("robe", base=0.45, ol="k")
    t.poly("robe", "noir", [(24, 22), (19, 22), (19, 53), (24, 53)], sym=True)
    t.peint_ligne("or_", 23, 24, 23, 52, 1)
    t.peint_ligne("or_", 24, 24, 24, 52, 1)
    # grand col d'hermine
    t.piece("col", base=0.62, ol="k", rim=0.25, ombre=0.28)
    t.poly("col", "herm", [(24, 16), (17, 16), (12, 18.5), (10.5, 21.5), (13, 23.5), (18, 23), (24, 22)], sym=True)
    for (x, y) in ((13, 20), (16, 21), (20, 21), (14, 22)):
        t.peint("noir", [(x, y), (x, y + 1)], 0, sym=True)
    # chaîne et médaillon chauve-souris
    t.peint_ligne("or_", 18, 23, 22, 27, 2, sym=True)
    t.piece("med", base=0.6, ol="k")
    t.poly("med", "or_", [(24, 27), (21, 26.5), (20, 28), (22, 28.5), (23, 30.5), (24, 30)], sym=True)
    t.pts("med", "vel", [(23, 28), (24, 28)], ton=3)
    # bras gauche : main sur la canne
    t.piece("canne", base=0.6, ol="k")
    t.rect("canne", "noir", 9, 34, 9, 54, ton=2)
    t.rect("canne", "noir", 10, 34, 10, 54, ton=0)
    t.ell("canne", "or_", 9.5, 31, 2.2, 2.2)
    t.pts("canne", "or_", [(7, 29), (12, 29), (6, 28), (13, 28)], ton=1)
    t.pts("canne", "vel", [(9, 31), (10, 31)], ton=3)
    t.piece("brasG", base=0.48, ol="k")
    t.poly("brasG", "vel", [(14, 20), (11, 24), (9.5, 31), (13, 32), (14, 26)])
    t.piece("mainG", base=0.6, ol="k", prof=1)
    t.poly("mainG", "chair", [(7.5, 31.5), (12, 31.5), (12, 34), (8, 34)])
    t.pts("mainG", "chair", [(7, 34), (7, 35)], ton=0)
    # bras droit : main griffue tendue vers le joueur
    t.piece("brasD", base=0.48, ol="k")
    t.poly("brasD", "vel", [(34, 20), (37, 24), (38, 30), (35, 32), (34, 26)])
    t.piece("mainD", base=0.6, ol="k", prof=1)
    t.poly("mainD", "chair", [(34.5, 31), (38.5, 31), (38.5, 34), (35, 34)])
    for (a, b, cc, d) in ((35, 34, 34, 38), (36, 34, 36, 39), (37, 34, 38, 39), (38, 33, 40, 36)):
        t.ligne("mainD", "chair", a, b, cc, d)
        t.peint("noir", [(cc, d)], 0)
    # crinière d'argent derrière
    t.piece("criniere", base=0.6, ol="k", rim=0.3, ombre=0.3)
    t.poly("criniere", "herm", [(24, 2.8), (20.5, 3.2), (18.2, 6), (17.6, 12), (16, 19), (18, 18.5), (19.5, 20), (20.4, 12), (21, 7)], sym=True)
    t.peint_ligne("herm", 18, 9, 17, 18, 0, sym=True)
    # visage
    t.piece("tete", base=0.6, ol="k", rim=0.25, ombre=0.4)
    t.poly("tete", "chair", [(24, 4.6), (21.4, 5), (20.2, 7.5), (20.2, 12.5), (21.5, 15), (24, 15.5)], sym=True)
    t.piece("barbe", base=0.6, ol="k", prof=1)
    t.poly("barbe", "herm", [(24, 14), (22.2, 14), (22.6, 17), (23.4, 20), (24, 21)], sym=True)
    t.poly("barbe", "herm", [(24, 12.6), (21, 12.6), (19.4, 14.6), (21.4, 13.6), (23, 13.8)], sym=True)
    t.peint("herm", [(23, 16), (22, 15)], 0, sym=True)
    t.peint("chair", [(21, 8), (22, 9)], 0, sym=True)
    t.peint("noir", [(21, 8), (22, 9)], 1, sym=True)
    t.peint("chair", [(21, 11), (21, 12)], 0, sym=True)
    t.peint("chair", [(23, 11)], 0)
    t.force("herm", [(22, 14)], -1, sym=True)
    t.force("noir", [(23, 14)], 0, sym=True)
    yeux(t, 21, 10, clair="herm")
    # front dégarni haut
    t.peint("chair", [(22, 6), (23, 6)], 1, sym=True)
    return t


# =====================================================================================
# 10. Le masqué : bal macabre, masque de porcelaine doré, grand chapeau à plume, coupe de sang
# =====================================================================================
PORC = ["#6e6a86", "#c0bcd4", "#f2f0fa"]
BORD = ["#2a0a1a", "#4e1430", "#7a2046", "#a8325e"]


def masque(ailes=False):
    t = Toile(48, 56, dict(bord=BORD, noir=NOIR[:3], porc=PORC, or_=OR, doubl=DOUBL[1:], yeux=["#f0414e"]), ox=PAD if ailes else 0)
    c = 24
    if ailes:
        ailes_chauve(t, c, 23, 44, 40, mem="bord", os_="or_", ton_os=2, leve=0.34, creux=0.2, nerv=False)
    # cheveux longs noirs derrière
    t.piece("cheveux", base=0.4, ol=None)
    t.poly("cheveux", "noir", [(24, 6), (18.5, 8), (17, 14), (16.5, 22), (19, 21), (20, 14)], sym=True)
    # justaucorps bordeaux, basques évasées
    t.piece("habit", base=0.5, grad=0.3, ol="k", rim=0.32)
    t.poly("habit", "bord", [(24, 16), (18, 17), (15.5, 21), (16, 32), (13, 44), (12, 50), (18, 52), (20, 46), (24, 44)], sym=True)
    t.peint_ligne("or_", 20, 18, 20, 44, 1, sym=True)
    t.peint_ligne("or_", 13, 49, 18, 51, 2, sym=True)
    t.peint_ligne("bord", 16, 36, 15, 49, 0, sym=True)
    t.peint_ligne("bord", 17, 36, 17, 48, 3, sym=True)
    for y in (22, 26, 30, 34):
        t.peint("or_", [(19, y)], 2, sym=True)
    t.piece("gilet", base=0.55, ol="k")
    t.poly("gilet", "noir", [(24, 20), (21, 20), (21, 40), (24, 42)], sym=True)
    t.peint_ligne("or_", 22, 24, 23, 26, 1, sym=True)
    t.peint_ligne("or_", 22, 30, 23, 32, 1, sym=True)
    # jambes, bas et souliers à boucle
    t.piece("jambes", base=0.5, ol="k")
    t.poly("jambes", "noir", [(20, 44), (20, 53), (23.4, 53), (23.4, 44)], sym=True)
    t.piece("souliers", base=0.5, ol="k")
    t.poly("souliers", "noir", [(19, 52), (18.5, 55), (23.4, 55), (23.4, 52)], sym=True)
    t.pts("souliers", "or_", [(21, 52)], sym=True, ton=2)
    # petite cape d'épaules
    t.piece("pelerine", base=0.5, ol="k", rim=0.35)
    t.poly("pelerine", "noir", [(24, 15), (17, 15.5), (12.5, 19), (11, 25), (14, 23.5), (16, 25.5), (18, 22), (24, 19)], sym=True)
    t.peint_ligne("doubl", 11, 25, 14, 24, 1, sym=True)
    # jabot de dentelle
    t.piece("jabot", base=0.62, ol="k", prof=1)
    t.poly("jabot", "porc", [(24, 16), (21.5, 16.5), (21, 19), (22, 22), (21.5, 24), (24, 26)], sym=True)
    t.peint("porc", [(22, 19), (23, 21), (22, 23)], 0, sym=True)
    # main gauche : coupe de sang
    t.piece("brasG", base=0.5, ol="k")
    t.poly("brasG", "bord", [(17, 19), (13.5, 24), (13, 29), (17, 30), (18, 25)])
    t.rect("brasG", "porc", 13, 29, 16, 30, ton=1)
    t.piece("coupe", base=0.6, ol="k")
    t.poly("coupe", "or_", [(15, 24.5), (21, 24.5), (20, 28), (18.5, 29)])
    t.rect("coupe", "or_", 17, 29, 18, 31, ton=1)
    t.rect("coupe", "or_", 16, 32, 19, 32, ton=1)
    t.rect("coupe", "doubl", 16, 24, 20, 25)
    t.pts("coupe", "doubl", [(16, 24), (17, 24)], ton=2)
    t.pts("coupe", "doubl", [(20, 26)], ton=1)
    t.piece("mainG", base=0.6, ol="k", prof=1)
    t.poly("mainG", "porc", [(14.5, 30), (17.5, 30), (17.5, 33), (15, 33)])
    t.pts("mainG", "porc", [(19, 30), (19, 31)], ton=1)
    # main droite griffue, bras ballant
    t.piece("brasD", base=0.5, ol="k")
    t.poly("brasD", "bord", [(30, 18), (33.5, 23), (34.5, 33), (31.5, 33), (30.5, 25)])
    t.rect("brasD", "porc", 31, 32, 34, 33, ton=1)
    t.piece("mainD", base=0.6, ol="k", prof=1)
    t.poly("mainD", "porc", [(31, 34), (34.5, 34), (34.5, 36.5), (31.5, 36.5)])
    for (a, b, cc, d) in ((31, 36, 30, 41), (32, 36, 32, 42), (33, 36, 34, 42), (34, 36, 36, 40)):
        t.ligne("mainD", "porc", a, b, cc, d, ton=1)
        t.peint("porc", [(cc, d)], 0)
    # masque de porcelaine
    t.piece("masque", base=0.62, ol="k", rim=0.25, ombre=0.4)
    t.poly("masque", "porc", [(24, 7), (20, 8), (19.5, 12), (20.4, 15), (22, 17.5), (24, 18.5)], sym=True)
    t.peint("porc", [(21, 11), (22, 11), (21, 12), (22, 12)], 0, sym=True)
    t.peint_ligne("or_", 20, 10, 23, 9, 1, sym=True)
    t.peint("or_", [(20, 13), (21, 14)], 1, sym=True)
    t.peint("porc", [(23, 13), (23, 14)], 1, sym=True)
    t.peint_ligne("porc", 22, 16, 23, 16, 0, sym=True)
    t.force("noir", [(21, 11), (22, 11)], 0, sym=True)
    yeux(t, 21, 12, clair="porc")
    t.force("doubl", [(23, 17)], 2, sym=True)
    # tricorne à larges bords et plume rouge
    t.piece("plume", base=0.55, ol="k", rim=0.35)
    t.poly("plume", "doubl", [(28, 4), (33, 1), (38, 0.5), (41, 2), (38, 2.5), (40, 4), (36, 4), (37, 6), (32, 5.5)])
    t.peint_ligne("doubl", 30, 4, 39, 1, 0)
    t.piece("chapeau", base=0.5, ol="k", rim=0.4)
    t.poly("chapeau", "noir", [(24, 1.5), (20, 2.2), (19, 6), (24, 6)], sym=True)
    t.poly("chapeau", "noir", [(24, 5.5), (16, 5.6), (11, 7.4), (13, 9), (19, 8.6), (24, 8.2)], sym=True)
    t.peint_ligne("or_", 13, 8, 23, 8, 1, sym=True)
    t.peint_ligne("doubl", 20, 5, 23, 5, 1, sym=True)
    return t


CONCEPTS = [
    ("Le noble élancé", noble),
    ("L'ancien", ancien),
    ("Le seigneur en armure", seigneur),
    ("Le drapé vivant", drape),
    ("La bête mi-transformée", bete),
    ("Le prélat sanglant", prelat),
    ("Le duelliste", duelliste),
    ("Le spectre de sang", spectre),
    ("Le patriarche", patriarche),
    ("Le masqué", masque),
]
