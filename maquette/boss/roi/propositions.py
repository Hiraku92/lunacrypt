# Les 10 propositions du Roi des Ossements. Lancer : python propositions.py -> écrit sprites.py
from atelier import *

FLAMME = [
    "..v..",
    ".vg..",
    ".vgv.",
    "vgGgv",
    "vgGgv",
    ".vgv.",
]


def p1_manteau():
    """Roi squelette au manteau royal en lambeaux, col d'hermine, sceptre à crâne."""
    t = Toile(47, 56)
    # manteau (derrière)
    t.poly([(24, 15), (12, 17), (7, 28), (4, 40), (2, 50), (4, 54), (6, 50), (8, 55), (11, 51),
            (13, 54), (16, 50), (24, 50)], "rouge", miroir=True)
    t.poly([(18, 29), (24, 29), (24, 51), (14, 51)], "rouge", 3, miroir=True)
    # jambes
    p = t.part()
    t.trait(20, 34, 19, 41, "os", ep=2, miroir=True, p=p)
    t.trait(19, 43, 18, 49, "os", ep=2, miroir=True, p=t.part())
    t.ellipse(20, 42.5, 1.6, 1.5, "os", miroir=True)
    t.tampon(14, 49, ["..wbbc.", "wbbbbcd", "ccdcddd"], miroir=True)
    # bassin
    t.ellipse(23.5, 33, 5, 2.6, "os")
    t.tampon(21, 33, ["k.kk.k"[0:0] + "kk.kk"])
    # cage thoracique
    t.ellipse(23.5, 25.5, 6.2, 5.6, "os")
    for y in (22, 24, 26, 28):
        for x in range(18 + (y - 22) // 4, 23):
            t.put(x, y, "noir", 0, t.z, miroir=True)
    t.trait(23, 20, 23, 33, "os", sep=False)
    t.tampon(19, 24, ["...vg...v", "..vgG.Gg."], sep=False)
    t.tampon(20, 26, ["..vg.gv"], sep=False)
    # bras gauche (sceptre) et droit (flamme)
    t.trait(14, 20, 12, 25, "os", ep=2)
    t.trait(12, 26, 11, 30, "os", ep=2)
    t.trait(33, 20, 35, 25, "os", ep=2)
    t.trait(35, 26, 37, 30, "os", ep=2)
    t.tampon(36, 31, ["wbc", "bcd", "d.d"])
    t.tampon(35, 22, FLAMME + [".vgv."], sep=False)
    # col d'hermine
    t.ellipse(23.5, 18, 12.5, 3.6, "os")
    for x, y in ((14, 17), (19, 19), (24, 18), (29, 19), (33, 17), (17, 16), (30, 16)):
        t.put(x, y, "noir", 0, t.z)
    # crâne + couronne
    t.tampon(18, 5, CRANE_ROI, auto="")
    t.tampon(17, 0, [
        "y.....y.....y",
        "yo...yGo...on",
        "yoo.yoGon.oon",
        "yooyooooonoon",
        "yyyyyyyyyyyyn",
        "oGonoGGonoGon",
        "nnnnnnnnnnnnN",
    ])
    # sceptre
    t.trait(10, 12, 10, 52, "or", sep=False)
    t.tampon(8, 11, PETIT_CRANE)
    t.tampon(8, 4, FLAMME + [], sep=False)
    t.tampon(9, 29, ["wb", "cd"])
    return t.rendu()


def p2_trone():
    """Trône d'ossements qui marche sur quatre pattes d'os, le roi assis dessus."""
    t = Toile(52, 54)
    M = dict(miroir=True)
    # pattes (derrière)
    t.trait(13, 37, 6, 40, "os", ep=2, **M); t.trait(6, 41, 3, 51, "os", ep=2, **M)
    t.ellipse(6.5, 40.5, 1.8, 1.8, "os", **M)
    t.trait(18, 39, 13, 45, "os", ep=2, **M); t.trait(13, 46, 14, 51, "os", ep=2, **M)
    t.ellipse(13.5, 45.5, 1.7, 1.7, "os", **M)
    t.tampon(1, 51, ["wbbc", "cdd."], **M); t.tampon(12, 51, ["wbbc", "cdd."], **M)
    # ventre : cage thoracique sous l'assise, coeur vert
    t.poly([(12, 34), (26, 34), (26, 44), (19, 43), (14, 39)], "os", **M)
    for y in (37, 39, 41):
        t.trait(16 + (y - 37), y, 24, y, "noir", 0, sep=False, **M)
    t.tampon(21, 38, ["..vv", ".vgG", "..vg", "...v"], sep=False, **M)
    # dossier en os verticaux
    for i, x in enumerate((12, 15, 18, 21, 24)):
        top = (14, 9, 5, 3, 1)[i]
        t.trait(x, top + 2, x, 31, "os", ep=2, **M)
        t.ellipse(x + 1, top + 1.5, 1.7, 1.6, "os", **M)
    # crânes encastrés
    t.poly([(26, 2), (20, 4), (17, 8), (17, 29), (26, 29)], "rouge", **M)
    for y in (10, 16, 22):
        t.put(19, y, "or", 0, t.part(False), miroir=True)
    t.tampon(11, 14, PETIT_CRANE, cerne=True, **M)
    # piliers + cierges verts
    t.rect(7, 12, 3, 24, "os", **M)
    t.rect(6, 11, 5, 2, "or", **M)
    t.tampon(7, 6, ["wbc", "wbd", "bcd", "bcd", "bcd"], **M)
    t.tampon(6, 0, FLAMME, **M)
    # assise : coussin rouge, planche d'or
    t.rect(9, 29, 34, 3, "rouge")
    t.rect(8, 32, 36, 3, "or")
    for x in (12, 18, 25, 26, 33, 39):
        t.put(x, 33, "vert", 1, t.z)
    # le roi assis
    t.poly([(17, 17), (26, 15), (26, 30), (16, 30)], "rouge", **M)  # cape sur les épaules
    t.ellipse(26, 24, 5, 4.5, "os")
    for y in (22, 24, 26):
        t.trait(22, y, 24, y, "noir", 0, sep=False, **M)
    t.trait(25, 20, 26, 29, "os", sep=False)
    # jambes repliées
    t.ellipse(22, 31, 2.6, 2, "os", **M)
    t.trait(22, 33, 22, 40, "os", ep=2, **M)
    t.tampon(20, 41, ["wbbc"], **M)
    # bras sur les accoudoirs
    t.trait(19, 19, 15, 25, "os", ep=2, **M)
    t.rect(8, 24, 8, 3, "or", **M)
    t.tampon(6, 21, PETIT_CRANE, cerne=True, **M)
    t.tampon(13, 25, ["wbc", "cbd"], **M)
    t.ellipse(26, 18, 7, 2.4, "os")  # col
    t.tampon(21, 5, CRANE_ROI)
    t.tampon(20, 0, [
        ".y...y...y.",
        ".yo.yoGoyo.",
        "yyoyooooyon",
        "oGoooGooGon",
        "nnnnnnnnnnN",
    ])
    return t.rendu()


def p3_liche():
    """Liche flottante en robe, couronne de cornes, enveloppée de flammes vertes."""
    t = Toile(50, 56)
    M = dict(miroir=True)
    # aura de flammes
    t.poly([(25, 0), (21, 7), (18, 1), (15, 12), (10, 6), (9, 18), (6, 20), (7, 28), (10, 34), (25, 34)], "vert", 2, **M)
    t.poly([(25, 5), (21, 11), (18, 8), (16, 17), (12, 15), (12, 26), (25, 30)], "vert", 1, **M)
    t.poly([(25, 9), (22, 13), (20, 11), (18, 19), (16, 18), (16, 24), (25, 26)], "vert", 0, **M)
    # robe
    t.poly([(25, 16), (17, 18), (13, 30), (10, 44), (12, 47), (13, 53), (15, 47), (17, 52), (19, 46),
            (21, 54), (23, 46), (25, 50)], "robe", **M)
    t.poly([(21, 30), (25, 30), (25, 46), (19, 46)], "robe", 3, **M)
    # manches évasées
    t.poly([(17, 19), (11, 24), (4, 32), (7, 35), (12, 33), (16, 27)], "robe", **M)
    # mains + orbes de feu
    t.tampon(2, 30, ["w.b.b.", "bbbbc.", ".cbbd.", "..cd.."], **M)
    t.tampon(1, 21, ["...v..", "..vg..", ".vgGv.", "vgGGgv", "vgGGgv", ".vgGv.", "..vv.."], **M)
    for x in (17, 21):
        t.trait(x, 33, x - 1, 46, "robe", 2, sep=False, **M)
    t.rect(13, 45, 24, 1, "or", 2, sep=False)
    # chaîne et pendentif
    t.trait(19, 20, 25, 25, "or", sep=False, **M)
    t.tampon(23, 25, ["ooo", "oGn", "nnN"])
    # capuche et crâne
    t.ellipse(25, 14, 8.5, 9, "robe")
    t.ellipse(25, 15.5, 6, 6.5, "robe", 3)
    crane(t, 25, 9, 11)
    # couronne de cornes d'os
    t.trait(19, 7, 16, 1, "os", ep=2, **M)
    t.trait(21, 6, 20, 0, "os", ep=1, **M)
    t.rect(18, 6, 14, 2, "or")
    t.put(25, 6, "vert", 0, t.part(False)); t.put(21, 6, "vert", 1, t.z, miroir=True)
    # traînées de flammes sous la robe
    t.tampon(15, 50, ["v.", "g.", "v."], **M)
    return t.rendu()


def p4_amas():
    """Roi formé d'un amas de crânes, longs bras d'os, grand crâne couronné au sommet."""
    t = Toile(54, 50)
    M = dict(miroir=True)
    t.poly([(27, 16), (19, 19), (15, 30), (11, 47), (27, 48)], "os", 3, **M)
    t.tampon(13, 22, CRANE_MOYEN, cerne=True, **M)
    t.tampon(15, 27, CRANE_ROI, cerne=True, **M)
    t.tampon(24, 33, PETIT_CRANE, cerne=True)
    t.tampon(11, 37, CRANE_ROI, cerne=True, **M)
    t.tampon(21, 38, CRANE_ROI_12, cerne=True)
    # bras
    t.tampon(14, 17, CRANE_MOYEN, cerne=True, **M)
    t.trait(14, 22, 6, 25, "os", ep=3, **M)
    t.ellipse(5.5, 25.5, 2.6, 2.6, "os", **M)
    t.trait(4, 27, 3, 40, "os", ep=2, **M)
    t.trait(6, 27, 6, 40, "os", ep=2, **M)
    t.tampon(0, 41, ["..wbbbc.", ".wbbbbcd", "bbkbkbcd", "c.c.c.d."], **M)
    t.tampon(9, 18, PETIT_CRANE, cerne=True, **M)
    # grand crâne couronné
    crane(t, 27, 9, 15)
    t.tampon(19, 3, [
        "y...y..y..y...y",
        "yo..yo.yG.yo.oy",
        "yoooyooyoooyoon",
        "yyyyyyyyyyyyyyn",
        "oGooovoGoovoGon",
        "nnnnnnnnnnnnnnN",
    ])
    return t.rendu()


def p5_chevalier():
    """Chevalier-roi en armure rouillée, couronne soudée au heaume, épée plantée."""
    t = Toile(48, 56)
    M = dict(miroir=True)
    # cape en lambeaux
    t.poly([(24, 16), (11, 18), (6, 34), (5, 50), (8, 47), (10, 52), (13, 48), (16, 53), (24, 50)], "rouge", 1, **M)
    t.poly([(24, 20), (12, 22), (9, 48), (24, 48)], "rouge", 3, **M)
    # jambes
    t.poly([(16, 36), (23, 36), (22, 48), (17, 48)], "fer", **M)
    t.ellipse(19.5, 42, 3, 2, "fer", **M)
    t.poly([(14, 48), (22, 48), (22, 52), (13, 52)], "fer", **M)
    # tassettes
    t.poly([(14, 31), (24, 31), (24, 37), (13, 38)], "fer", **M)
    t.trait(14, 34, 23, 34, "fer", 3, sep=False, **M)
    # torse
    t.poly([(15, 18), (24, 17), (24, 32), (16, 32), (14, 24)], "fer", **M)
    t.tampon(16, 19, ["k...", "vk..", ".gk.", ".Ggk", "..vG", "...v"], sep=False)
    t.rect(15, 30, 18, 2, "rouille", sep=False)
    # épaulières
    t.ellipse(13, 19.5, 5.2, 4.2, "fer", **M)
    for x, y in ((11, 18), (14, 22), (9, 20)):
        t.put(x, y, "rouille", 0, t.z, miroir=True)
    t.trait(9, 21, 17, 21, "fer", 3, sep=False, **M)
    # bras vers la garde
    t.trait(11, 23, 18, 27, "fer", ep=3, **M)
    # épée plantée
    t.tampon(22, 31, ["iiIj"] * 19 + [".iI.", ".iI.", "..I."], sep=True)
    t.tampon(23, 33, ["v"] + ["."] * 3 + ["g"] + ["."] * 4 + ["v"], sep=False)
    t.tampon(17, 29, [".yyyyyyyyyyyy.", "noooooooooooon"], sep=True)
    # gantelets serrés sur la poignée, pommeau
    t.tampon(20, 25, [".iiI", "iiIj", "iIjJ", ".jJJ"], cerne=True, **M)
    t.tampon(22, 22, [".oo.", "oGGn", ".nn."], cerne=True)
    # heaume + couronne
    t.poly([(24, 4), (19, 5), (18, 10), (19, 16), (24, 17)], "fer", **M)
    t.rect(19, 10, 10, 1, "noir", 0, sep=False)
    t.tampon(20, 10, ["vGg"], sep=False)
    t.tampon(25, 10, ["gGv"], sep=False)
    t.trait(24, 11, 24, 15, "noir", 0, sep=False)
    for y in (12, 14):
        t.put(22, y, "noir", 0, t.z); t.put(26, y, "noir", 0, t.z)
    t.tampon(17, 0, [
        "y.....yy.....y",
        "yo...yoGn...on",
        "yoo.yooonn.oon",
        "yyyyyyyyyyyyyn",
        "nGnnnnGGnnnnGN",
    ])
    t.put(18, 7, "rouille", 0, t.part(False)); t.put(28, 8, "rouille", 1, t.z)
    return t.rendu()


def p6_necromancien():
    """Nécromancien couronné : robe à galons d'or, orbe vert brandi, runes flottantes."""
    t = Toile(46, 56)
    M = dict(miroir=True)
    # robe
    t.poly([(23, 15), (17, 16), (14, 26), (11, 44), (9, 53), (23, 53)], "robe", **M)
    t.poly([(20, 24), (23, 24), (23, 53), (17, 53)], "robe", 1, **M)
    t.trait(20, 24, 16, 53, "or", 1, sep=False, **M)
    t.rect(10, 51, 26, 2, "or", 2, sep=False)
    # ceinture de petits crânes
    t.rect(15, 30, 16, 2, "robe", 3, sep=False)
    for x in (15, 20, 25):
        t.tampon(x, 29, ["wbc", "kbk", ".d."])
    # col haut
    t.poly([(23, 13), (13, 12), (14, 19), (23, 20)], "robe", 2, **M)
    t.poly([(16, 13), (11, 2), (14, 4), (18, 11)], "robe", 1, **M)
    # bras droit (spectateur) : grimoire
    t.poly([(29, 17), (35, 24), (33, 30), (28, 25)], "robe")
    t.tampon(31, 26, [
        "oqqqqqo",
        "qpppGpq",
        "qppGGpq",
        "qpGppPq",
        "oqqqqqo",
        "wwbbbcc",
    ])
    t.tampon(30, 28, ["wb", "cd"])
    # bras gauche levé : orbe
    t.poly([(17, 17), (11, 15), (8, 10), (11, 9), (14, 13), (18, 14)], "robe")
    t.tampon(8, 7, ["wbbc", "bc.d"])
    t.ellipse(9.5, 3.5, 3.6, 3.6, "vert")
    t.tampon(6, 1, ["..G", ".GG"], sep=False)
    # tête
    crane(t, 23, 4, 10)
    t.tampon(17, 1, [
        "y..y..y..y..",
        "yo.yo.yo.yon",
        "yoGyooGooyon",
        "nnnnnnnnnnnN",
    ])
    # runes flottantes
    for x, y, g in ((2, 22, ["v.v", ".g.", "v.v"]), (40, 14, [".g.", "gvg", ".g."]),
                    (40, 40, ["gg", "v.", "gg"]), (3, 40, ["g.g", "vgv"])):
        t.tampon(x, y, g, sep=False)
    return t.rendu()


def p7_colosse():
    """Colosse d'ossuaire à quatre bras, coeur vert dans une cage énorme, petite tête couronnée."""
    t = Toile(56, 54)
    M = dict(miroir=True)
    # jambes trapues
    t.trait(21, 38, 18, 47, "os", ep=4, **M)
    t.tampon(13, 49, ["wwbbbbc.", "bbbcccdd"], **M)
    t.rect(14, 51, 9, 1, "os", 3, **M)
    # bras inférieurs (derrière)
    t.trait(13, 30, 8, 38, "os", ep=3, **M)
    t.trait(8, 39, 7, 45, "os", ep=3, **M)
    t.tampon(4, 45, ["wbbbc", "bkbkd", "c.c.d"], **M)
    # bras supérieurs levés
    t.trait(14, 18, 6, 13, "os", ep=3, **M)
    t.trait(6, 12, 5, 3, "os", ep=3, **M)
    t.ellipse(7, 12.5, 2.4, 2.4, "os", **M)
    t.tampon(2, 0, ["c.c.c", "bbbbc", "wbbbd", ".cdd."], **M)
    # bassin
    t.ellipse(28, 37, 9, 4, "os")
    # cage énorme
    t.ellipse(28, 26, 14, 11, "os")
    for i, y in enumerate((19, 22, 25, 28, 31)):
        t.trait(17 + i // 2, y + 2, 21, y, "noir", 0, sep=False, **M)
        t.trait(21, y, 26, y, "noir", 0, sep=False, **M)
    t.rect(27, 18, 2, 18, "os", 1, sep=False)
    t.tampon(22, 22, [
        "....vv......",
        "...vggv.....",
        "..vgGGgv....",
    ], sep=False, **M)
    t.tampon(20, 25, ["....vgGG", "....vgGG"], sep=False, **M)
    t.tampon(22, 28, ["...vgg", "....vv"], sep=False, **M)
    # cerclages de fer
    t.rect(14, 36, 28, 2, "fer", sep=False)
    for x in (16, 22, 33, 39):
        t.put(x, 36, "fer", 0, t.z)
    # épaulières de crânes
    t.ellipse(14, 17.5, 5, 4, "os", **M)
    t.tampon(11, 14, CRANE_MOYEN, cerne=True, **M)
    # petite tête couronnée enfoncée
    t.ellipse(28, 16, 7, 3, "os", 2)
    crane(t, 28, 5, 12)
    t.tampon(22, 2, [
        "y..y.yy.y..y",
        "yooyoGGoyoon",
        "nnnnnnnnnnnN",
    ])
    # chaînes aux poignets
    for y in range(40, 47, 2):
        t.put(2, y, "fer", 1, t.part(False), miroir=True)
        t.put(2, y + 1, "fer", 3, t.z, miroir=True)
    return t.rendu()


def p8_decapite():
    """Roi décapité : flamme verte au cou, tient sa tête couronnée, épée basse."""
    t = Toile(54, 56)
    t.dx = 3
    M = dict(miroir=True)
    # cape
    t.poly([(25, 14), (14, 15), (9, 30), (8, 48), (11, 45), (13, 51), (16, 46), (19, 50), (25, 47)], "rouge", **M)
    # jambes
    t.trait(21, 36, 20, 48, "os", ep=2, **M)
    t.ellipse(21, 42, 1.8, 1.6, "os", **M)
    t.tampon(17, 49, ["wbbbc", "cdddd"], **M)
    # tunique royale
    t.poly([(25, 15), (17, 16), (16, 28), (15, 39), (25, 40)], "rouge", **M)
    t.rect(24, 16, 2, 24, "or", sep=False)
    t.trait(17, 17, 24, 25, "or", 1, sep=False, **M)
    t.rect(16, 29, 18, 2, "or", sep=False)
    t.tampon(23, 29, [".yy.", "yGGn", ".nn."])
    for x in (18, 30):
        t.put(x, 36, "or", 0, t.part(False)); t.put(x, 37, "or", 2, t.z)
    # épaulettes d'or
    t.ellipse(16.5, 16.5, 3.6, 2.6, "or", **M)
    t.trait(14, 15, 19, 15, "or", 0, sep=False, **M)
    # flamme au cou
    t.poly([(25, 1), (22, 5), (20, 3), (19, 9), (21, 13), (25, 15)], "vert", 2, **M)
    t.poly([(25, 4), (23, 8), (22, 11), (25, 14)], "vert", 1, **M)
    t.rect(24, 8, 2, 6, "vert", 0)
    t.ellipse(25, 14.5, 3.5, 1.5, "os")
    t.rect(24, 13, 2, 2, "vert", 0, sep=False)
    # bras droit (spectateur) : épée basse
    t.trait(32, 17, 35, 24, "os", ep=2)
    t.trait(35, 25, 36, 30, "os", ep=2)
    t.rect(34, 31, 5, 1, "or")
    t.rect(36, 32, 1, 18, "os", 0)
    t.rect(37, 32, 1, 18, "os", 2, p=t.z)
    t.put(36, 50, "os", 1, t.z); t.put(37, 50, "os", 3, t.z)
    t.tampon(35, 29, ["wbc", "bcd"])
    t.put(36, 34, "vert", 1, t.part(False)); t.put(36, 39, "vert", 2, t.z); t.put(37, 44, "vert", 2, t.z)
    # bras gauche tendu : tient sa tête
    t.trait(17, 18, 11, 22, "os", ep=2)
    t.trait(10, 23, 7, 27, "os", ep=2)
    crane(t, 6.5, 20, 11)
    t.tampon(1, 16, [
        "y..y..y..y.",
        "yoyyooyoyon",
        "oGooGoGooGn",
        "nnnnnnnnnnN",
    ])
    t.tampon(3, 30, ["c.bc", "dbbd"])
    return t.rendu()


def p9_wyrm():
    """Serpent d'os couronné : corps de vertèbres enroulé, capuchon de côtes, crâne royal."""
    import math as m
    t = Toile(56, 54)

    def anneau(cy, rx, ry, ep, devant):
        p = t.part()
        for y in range(t.h):
            for x in range(t.w):
                u, v = (x + .5 - 28) / rx, (y + .5 - cy) / ry
                u2, v2 = (x + .5 - 28) / (rx - ep), (y + .5 - cy) / (ry - ep * .62)
                if u * u + v * v <= 1 and u2 * u2 + v2 * v2 > 1 and ((y + .5 >= cy) == devant):
                    t.put(x, y, "os", None, p)
        # encoches entre vertèbres + épines
        q = t.part(False)
        n = int(rx * .9)
        for i in range(n):
            a = m.pi * (i + .5) / n if devant else m.pi + m.pi * (i + .5) / n
            for r in ((0.0, .2) if devant else (.75, .95)):
                xx = 28 + m.cos(a) * (rx - ep * r - .5)
                yy = cy + m.sin(a) * (ry - ep * .62 * r - .3)
                if t.m[int(yy)][int(xx)] and t.m[int(yy)][int(xx)][2] == p:
                    t.put(int(xx), int(yy), "noir", 0, q)

    # anneau du bas (arrière puis avant), anneau du haut
    anneau(44, 24, 8.5, 7, False)
    t.ellipse(28, 44, 17, 3.2, "robe", 3)
    anneau(44, 24, 8.5, 7, True)
    for j, y in enumerate(range(44, 35, -2)):
        t.ellipse(28, y, 3.6, 1.9, "os")
    # queue
    t.trait(50, 48, 54, 44, "os", ep=2); t.trait(54, 43, 55, 39, "os")
    # capuchon : membrane festonnée entre les côtes
    pts = []
    for k in range(9):
        a = m.pi * (1.0 + k / 8)
        pts.append((28 + m.cos(a) * 21, 25 + m.sin(a) * 17))
        if k < 8:
            a2 = m.pi * (1.0 + (k + .5) / 8)
            pts.append((28 + m.cos(a2) * 17, 25 + m.sin(a2) * 13))
    pts += [(46, 30), (28, 33), (10, 30)]
    t.poly(pts, "robe", 3)
    t.poly([(28 + (x - 28) * .82, 25 + (y - 25) * .82) for x, y in pts], "robe", 2)
    for k in range(9):
        a = m.pi * (1.0 + k / 8)
        x1, y1 = 28 + m.cos(a) * 22, 25 + m.sin(a) * 18
        x0, y0 = 28 + m.cos(a) * 6, 29 + m.sin(a) * 4
        t.trait(round(x0), round(y0), round(x1), round(y1), "os", ep=2)
    for k in range(8):
        a = m.pi * (1.0 + (k + .5) / 8)
        q = t.part(False)
        for r, ton in ((9, 2), (11, 1), (13, 0), (15, 1)):
            t.put(round(28 + m.cos(a) * r), round(26 + m.sin(a) * r * .78), "vert", ton, q)
    # cou de vertèbres
    for j, y in enumerate(range(36, 27, -2)):
        t.ellipse(28, y, 3.2, 1.8, "os")
    anneau(44, 24, 8.5, 7, True)
    # crâne couronné à mâchoire ouverte
    crane(t, 28, 13, 14, ouverte=True)
    t.tampon(21, 9, [
        "y...y.yy.y...y",
        "yo.yo.yGyo.yon",
        "yyyyyyyyyyyyyn",
        "oGoooGoGoooGoN",
    ])
    return t.rendu()


def p10_tete():
    """Tête de roi géante flottante, mains d'os séparées, traîne de feu vert."""
    t = Toile(56, 52)
    M = dict(miroir=True)
    # traîne de feu sous la tête
    t.poly([(28, 31), (20, 35), (21, 41), (23, 38), (22, 46), (25, 43), (26, 51), (28, 46)], "vert", 2, **M)
    t.poly([(28, 33), (23, 36), (24, 40), (25, 38), (26, 44), (28, 41)], "vert", 1, **M)
    t.rect(27, 35, 2, 5, "vert", 0, sep=False)
    # tête
    crane(t, 28, 9, 22, ouverte=True)
    t.tampon(18, 4, [
        "y......y..y......y.."[0:20],
        "yo....yoyGGoy....on.",
        "yoo..yoooyoooy..oon.",
        "yooyooooooooooyoon..",
        "yyyyyyyyyyyyyyyyyyn.",
        "oGooooGoooGoooGooon.",
        "nnnnnnnnnnnnnnnnnnN.",
    ])
    t.tampon(32, 11, ["k..", ".k.", ".k.", "..k", "..k"], sep=False)
    # mains flottantes (gauche dessinée, droite en miroir)
    for mi in (False, True):
        p = t.part()
        t.ellipse(7.5, 35, 4.2, 3.6, "os", miroir=mi, p=p)
        q = t.part()
        for x0, y0, x1, y1 in ((4, 33, 2, 26), (6, 32, 5, 24), (9, 32, 9, 24), (11, 33, 13, 27)):
            t.trait(x0, y0, x1, y1, "os", ep=2, miroir=mi, sep=True)
        t.trait(11, 36, 14, 34, "os", ep=2, miroir=mi)
        for x, y in ((2, 25), (5, 23), (9, 23), (13, 26)):
            t.put(x, y, "noir", 0, t.part(False), miroir=mi)
        t.trait(7, 38, 7, 44, "os", ep=2, miroir=mi)
        t.tampon(5, 41, ["vgGgv", ".v.v."], sep=False, miroir=mi)
    return t.rendu()


SPRITES_DEF = [
    ("Roi au manteau", p1_manteau),
    ("Trône ambulant", p2_trone),
    ("Liche aux flammes", p3_liche),
    ("Amas de crânes", p4_amas),
    ("Chevalier rouillé", p5_chevalier),
    ("Nécromancien à l'orbe", p6_necromancien),
    ("Colosse à quatre bras", p7_colosse),
    ("Roi décapité", p8_decapite),
    ("Serpent d'os couronné", p9_wyrm),
    ("Tête et mains du roi", p10_tete),
]


def construire():
    out = []
    for nom, f in SPRITES_DEF:
        l = f()
        assert len({len(x) for x in l}) == 1, nom
        pal = palette(l)
        assert len(pal) <= 16, (nom, len(pal))
        out.append((nom, l, pal))
    return out


if __name__ == "__main__":
    sp = construire()
    with open(os.path.join(ICI, "sprites.py"), "w", encoding="utf-8") as f:
        f.write("# Propositions du boss « Le Roi des Ossements » (monde 3, Catacombes).\n")
        f.write("# Format du jeu : une lettre = une couleur de la palette, '.' = transparent.\n")
        f.write("SPRITES = [\n")
        for nom, l, pal in sp:
            f.write(f"    ({nom!r}, [\n")
            for x in l:
                f.write(f"        {x!r},\n")
            f.write(f"    ], {pal!r}),\n")
        f.write("]\n")
    for nom, l, pal in sp:
        print(nom, len(l[0]), "x", len(l), len(pal), "couleurs")
