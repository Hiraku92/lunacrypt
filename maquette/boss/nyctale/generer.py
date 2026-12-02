# Génère sprites.py (10 propositions pour le boss « La Nyctale ») à partir de dessins décrits en formes.
# Usage : python generer.py   (puis python planche.py)
import os, sys, math, random
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from moteur import Toile, aile  # noqa: E402

W, H = 56, 48
OEIL = ['#ff3b4f', '#ffd6dc']


# --------------------------------------------------------------------------------------------
def reine():
    """1. Reine couronnée : grande chauve-souris, collerette argentée, couronne de lune."""
    T = Toile(W, H)
    T.matiere('fur', ['#24142e', '#3e2350', '#5e3a74', '#8a64a0'])
    T.matiere('memb', ['#2a1438', '#45245c', '#683a80'])
    T.matiere('os', ['#5a4a78', '#8f80ad', '#c4b8dc'])
    T.matiere('cour', ['#3a4a7a', '#7fb4ff', '#e4f0ff'])
    T.matiere('oeil', OEIL)
    aile(T, (22, 20), (8, 7), [(1, 15), (0, 26), (5, 35), (13, 40)], 'memb', 'os', creux=0.32, os_ton=1)
    T.points([(8, 6), (7, 5), (7, 4)], 'os', 2, sym=True)  # griffe du pouce
    # traîne de fourrure (manteau)
    T.poly([(21, 26), (35, 26), (37, 38), (34, 44), (31, 41), (28, 46), (25, 41), (22, 44), (19, 38)], 'fur',
           biais=-0.2)
    T.poly([(20, 22), (36, 22), (35, 32), (31, 38), (28, 40), (25, 38), (21, 32)], 'fur', trait=True, biais=0.1)
    T.ligne(27, 27, 27, 37, 'fur', 1)
    T.points([(24, 29), (23, 33), (25, 35)], 'fur', 1)
    # collerette
    T.poly([(18, 17), (38, 17), (37, 22), (35, 21), (34, 25), (31.5, 22.5), (28, 27), (24.5, 22.5), (22, 25),
            (21, 21), (19, 22)], 'os', trait=True)
    # tête et oreilles
    T.poly([(23, 13), (18.5, 1), (26.5, 9)], 'fur', trait=True, sym=True)
    T.poly([(22.6, 10.5), (20, 4), (24.6, 9.5)], 'memb', plat=2, sym=True)
    T.ellipse(28, 14, 7, 5.5, 'fur', trait=True)
    # couronne
    T.poly([(22.5, 8), (33.5, 8), (33.5, 10.5), (22.5, 10.5)], 'cour', trait='fort')
    T.poly([(22.5, 9), (22.5, 4), (25.5, 8)], 'cour', sym=True)
    T.poly([(25.5, 8.5), (28, 1.5), (30.5, 8.5)], 'cour')
    T.points([(27, 9), (28, 9)], 'oeil', 0)
    T.points([(27, 6), (28, 6)], 'cour', 2)
    # visage
    T.points([(22, 12), (23, 12), (24, 13), (25, 13)], 'k', sym=True)  # sourcils
    T.points([(23, 13), (24, 14), (25, 14), (26, 14)], 'oeil', 0, sym=True)
    T.points([(24, 14), (25, 14)], 'oeil', 1, sym=True)
    T.points([(24, 15), (25, 15)], 'fur', 3, sym=True)
    T.points([(27, 16)], 'fur', 0, sym=True)
    T.ligne(26, 17, 29, 17, 'k', 0)
    T.points([(26, 18)], 'os', 2, sym=True)
    # pattes
    T.ligne(25, 37, 24, 40, 'os', 1, sym=True)
    T.ligne(26, 38, 26, 40, 'os', 1, sym=True)
    T.finir()
    return 'Reine couronnée', T


# --------------------------------------------------------------------------------------------
def chouette():
    """2. Nyctale véritable : chouette à disque facial, ailes mi-plumes mi-membrane."""
    T = Toile(W, H)
    T.matiere('plume', ['#2a2440', '#463d64', '#6c6390', '#a39bc4'])
    T.matiere('disque', ['#3a3558', '#605a84', '#b8b2d4'])
    T.matiere('memb', ['#241c3c', '#3a305c', '#564a80'])
    T.matiere('bec', ['#a87a30', '#e3b44c'])
    T.matiere('oeil', ['#c06a10', '#ffb03b', '#ffeaa8'])
    # ailes : membrane au bout, plumes à la base
    aile(T, (20, 22), (8, 10), [(0, 17), (1, 28), (6, 36)], 'memb', 'plume', creux=0.3, os_ton=1)
    T.points([(8, 9), (7, 8)], 'disque', 2, sym=True)
    for i, (x, y) in enumerate([(19, 18), (16, 19), (13, 21), (11, 24), (10, 27)]):
        T.poly([(x + 3, y - 2), (x - 1, y + 1), (x + 1, y + 10 - i), (x + 4, y + 9 - i)], 'plume', trait=True,
               sym=True, biais=0.1 - i * 0.08)
    # corps
    T.ellipse(28, 29, 10, 12, 'plume', trait=True)
    T.ellipse(28, 32, 6.5, 8, 'plume', biais=0.35)
    for y in (27, 31, 35):  # chevrons du poitrail
        for x in (24, 28, 32):
            if (x, y) != (28, 27):
                T.points([(x - 1, y), (x, y + 1), (x + 1, y)], 'plume', 0)
    # aigrettes
    T.poly([(19, 15), (14, 3), (24, 11)], 'plume', trait=True, sym=True)
    T.poly([(18.5, 13), (16, 7), (21, 11)], 'plume', plat=3, sym=True)
    # tête et disque facial
    T.ellipse(28, 18, 11, 8.5, 'plume', trait=True)
    T.ellipse(23.5, 18.5, 5.2, 5.2, 'disque', trait='fort', sym=True)
    T.ellipse(23.5, 18.5, 5.2, 5.2, 'disque', plat=2, sym=True)
    T.ellipse(23.5, 18.5, 4.3, 4.3, 'disque', plat=0, sym=True)
    T.ellipse(23.5, 19, 3.1, 3.1, 'oeil', biais=0.3, sym=True)
    T.points([(23, 18), (23, 19), (23, 20)], 'k', sym=True)  # pupilles fendues
    T.points([(22, 18)], 'oeil', 2, sym=True)
    T.ligne(19, 15, 26, 17, 'k', 0, sym=True)  # sourcils froncés
    T.ligne(19, 14, 25, 15, 'plume', 3, sym=True)
    T.points([(26, 25), (29, 25)], 'disque', 2)  # crocs
    T.points([(26, 26), (29, 26)], 'disque', 2)
    T.poly([(26.5, 20), (29.5, 20), (28, 25)], 'bec', trait='fort')
    # serres
    for dx in (-4, -2):
        T.ligne(28 + dx, 40, 27 + dx, 43, 'bec', 1, sym=True)
        T.points([(26 + dx, 44)], 'bec', 0, sym=True)
    T.finir()
    return 'Nyctale-chouette', T


# --------------------------------------------------------------------------------------------
def carcasse():
    """3. Carcasse : ailes en lambeaux, cage thoracique ouverte, cœur rouge qui bat."""
    T = Toile(W, H)
    T.matiere('memb', ['#231a2e', '#3a2e4a', '#58466a'])
    T.matiere('os', ['#5c5468', '#9c94a8', '#d8d2e0', '#f4f0fa'])
    T.matiere('chair', ['#3a0c18', '#6a1828'])
    T.matiere('coeur', ['#b3263a', '#ff3b4f', '#ffb0b8'])
    aile(T, (21, 18), (7, 6), [(0, 12), (0, 24), (4, 34), (12, 41)], 'memb', 'os', creux=0.45,
         trous=[(6, 22, 2.2, 3), (11, 31, 2, 2.5), (3, 30, 1.5, 1.5), (15, 23, 1.6, 2)], os_ton=2)
    T.effacer_poly([(0, 18), (3, 20), (0, 22)], sym=True)
    T.effacer_poly([(6, 38), (9, 36), (8, 40)], sym=True)
    T.points([(7, 5), (6, 4)], 'os', 3, sym=True)
    # colonne + bassin
    T.poly([(25, 33), (31, 33), (32, 37), (28, 39), (24, 37)], 'os', trait=True)
    for y in range(33, 45, 2):
        T.points([(27, y), (28, y)], 'os', 1 if y > 38 else 2)
    T.ligne(28, 39, 28, 46, 'os', 1)
    T.ligne(27, 39, 27, 45, 'os', 2)
    # cage thoracique
    T.ellipse(28, 26, 8, 8.5, 'chair', plat=0)
    T.ellipse(28, 26, 3, 3, 'coeur', biais=0.1)
    for i, y in enumerate((20, 23, 26, 29)):
        r = 7 - (i == 3) * 1.5
        T.ligne(27, y, 28 - r - 1, y + 2, 'os', 2, sym=True)
        T.ligne(28 - r - 1, y + 2, 28 - r, y + 4, 'os', 1, sym=True)
    T.ligne(27, 18, 27, 32, 'os', 3)
    T.ligne(28, 18, 28, 32, 'os', 2)
    T.points([(25, 24), (25, 25), (30, 27)], 'coeur', 0)  # veines
    # crâne
    T.poly([(23, 12), (19, 2), (26, 8)], 'os', trait=True, sym=True)
    T.ellipse(28, 12, 6, 5.5, 'os', trait=True)
    T.poly([(24, 15), (32, 15), (31, 19), (25, 19)], 'os', biais=-0.2)
    T.ellipse(25.5, 12, 1.8, 1.6, 'chair', plat=0, sym=True)
    T.points([(25, 12)], 'coeur', 1, sym=True)
    T.points([(25, 11)], 'coeur', 2, sym=True)
    T.points([(27, 15), (28, 15)], 'k')
    T.ligne(25, 17, 30, 17, 'k', 0)
    T.points([(25, 18), (27, 18), (29, 18), (26, 16)], 'os', 3)
    T.points([(29, 16)], 'os', 3)
    T.finir()
    return 'Carcasse ailée', T


# --------------------------------------------------------------------------------------------
def spectre():
    """4. Spectre lunaire : forme fantôme drapée de voiles, croissant de lune en auréole."""
    T = Toile(W, H, contour='#141a38')
    T.matiere('lune', ['#8a9cc8', '#c8d8f4', '#f4f8ff'])
    T.matiere('voile', ['#2a3470', '#3e58a8', '#7fb4ff', '#c4dcff'])
    T.matiere('corps', ['#5a6ab0', '#9cb4e8', '#dce8ff'])
    T.matiere('vide', ['#0a0c20'])
    T.matiere('oeil', ['#7fb4ff', '#ffffff'])
    # croissant derrière
    T.ellipse(28, 13, 12, 12, 'lune', biais=0.2)
    T.effacer_ellipse(31.5, 10.5, 10, 10)
    # voiles-ailes ondulées
    for sgn in (1,):
        T.poly([(23, 16), (13, 8), (3, 10), (0, 18), (4, 17), (2, 26), (7, 24), (6, 33), (11, 29), (12, 38),
                (16, 32), (19, 40), (22, 30)], 'voile', trait=True, sym=True)
        T.poly([(22, 18), (14, 12), (8, 13), (9, 17), (13, 16), (10, 23), (15, 22), (14, 29), (18, 26), (20, 32)],
               'voile', biais=0.35, sym=True)
    # traîne en volutes
    T.poly([(21, 22), (35, 22), (34, 34), (31, 40), (33, 46), (28, 42), (25, 47), (24, 40), (21, 35)], 'corps',
           trait=True, biais=-0.2)
    T.poly([(26, 38), (28, 44), (27, 47), (25, 43)], 'voile', plat=1)
    # buste
    T.ellipse(28, 23, 7, 7, 'corps', trait=True)
    # tête : masque à oreilles
    T.poly([(23, 13), (20, 3), (26, 10)], 'corps', trait=True, sym=True)
    T.ellipse(28, 14, 5.5, 5.5, 'corps', trait=True)
    T.ellipse(28, 15.5, 4.2, 3.8, 'vide', plat=0)
    T.points([(24, 14), (25, 15), (26, 15), (25, 16)], 'oeil', 0, sym=True)
    T.points([(25, 15), (26, 15)], 'oeil', 1, sym=True)
    T.points([(27, 17), (29, 17), (28, 18)], 'voile', 1)
    # filaments lumineux sur le buste
    T.points([(28, 22), (28, 23), (27, 24), (29, 24), (28, 25)], 'voile', 2)
    T.points([(28, 24)], 'oeil', 1)
    # particules
    T.points([(3, 4), (52, 6), (9, 43), (46, 42), (2, 36), (53, 30)], 'voile', 3)
    T.finir()
    return 'Spectre de lune', T


# --------------------------------------------------------------------------------------------
def matriarche():
    """5. Matriarche : mère massive aux ailes en cape, sa nichée accrochée dedans et tout autour."""
    T = Toile(W, H)
    T.matiere('fur', ['#2a1a26', '#4a2e40', '#6e4a5e', '#9a7486'])
    T.matiere('memb', ['#2a1024', '#4a1c3c', '#6e2c56'])
    T.matiere('os', ['#7a5a70', '#b894a8'])
    T.matiere('petit', ['#2a1a3a', '#4a3068', '#6a4a90'])
    T.matiere('oeil', ['#ffb03b', '#fff0c0'])
    T.matiere('rouge', ['#ff3b4f'])
    # ailes en cape, pointes vers le bas
    T.poly([(24, 17), (13, 9), (8, 13), (6, 26), (7, 38), (11, 45), (13, 39), (16, 45), (19, 38), (22, 43),
            (25, 34)], 'memb', trait=True, sym=True)
    T.poly([(23, 20), (14, 13), (11, 17), (11, 33), (14, 36), (17, 32), (21, 33)], 'memb', plat=0, sym=True)
    T.ligne(23, 17, 13, 9, 'os', 1, sym=True)
    T.ligne(13, 10, 8, 14, 'os', 0, sym=True)
    T.ligne(12, 11, 9, 38, 'os', 0, sym=True)
    T.ligne(13, 11, 13, 39, 'os', 0, sym=True)
    T.ligne(13, 11, 19, 37, 'os', 0, sym=True)
    T.points([(13, 8), (12, 7), (12, 6)], 'os', 1, sym=True)
    # corps massif, fourrure hérissée
    T.ellipse(28, 28, 8.5, 11.5, 'fur', trait=True)
    for (x, y) in [(19.5, 24), (19, 29), (20, 34)]:
        T.poly([(x + 2, y - 2), (x - 1.5, y), (x + 2, y + 2)], 'fur', sym=True, biais=-0.2)
    T.ellipse(28, 31, 5, 7, 'fur', biais=0.35)
    T.points([(26, 28), (29, 30), (27, 33), (30, 35), (26, 36)], 'fur', 1)
    # crinière
    T.poly([(19, 16), (37, 16), (36, 21), (33, 19), (31, 24), (28, 21), (25, 24), (23, 19), (20, 21)], 'fur',
           biais=0.3, trait=True)
    # tête, grandes oreilles dressées
    T.poly([(22, 13), (17, 1), (26, 9)], 'fur', trait=True, sym=True)
    T.poly([(21.5, 10.5), (18.5, 4), (24, 9.5)], 'memb', plat=2, sym=True)
    T.ellipse(28, 13, 7, 5.5, 'fur', trait=True)
    T.points([(22, 11), (23, 11), (24, 12), (25, 12)], 'k', sym=True)
    T.points([(23, 12), (24, 13), (25, 13)], 'oeil', 0, sym=True)
    T.points([(24, 13)], 'oeil', 1, sym=True)
    T.points([(27, 14), (28, 14)], 'fur', 0)
    T.ligne(25, 16, 30, 16, 'k', 0)
    T.points([(26, 17), (29, 17)], 'os', 1)
    # la nichée
    petit = ['p.......p', 'pp.ppp.pp', '.ppPpPpp.', '..p...p..']
    for (ox, oy) in [(0, 0), (47, 2), (0, 40), (46, 43), (23, 41), (12, 20), (35, 26), (14, 30)]:
        for j, l in enumerate(petit):
            for i, c in enumerate(l):
                if c in 'pP':
                    T.pt(ox + i, oy + j, 'petit', 2 if j == 1 else (1 if j < 3 else 0))
        T.pt(ox + 3, oy + 2, 'rouge', 0)
        T.pt(ox + 5, oy + 2, 'rouge', 0)
    T.finir()
    return 'Matriarche', T


# --------------------------------------------------------------------------------------------
def argus():
    """6. Mille-Yeux : ailes ocellées, visage à six yeux, gueule verticale."""
    T = Toile(W, H)
    T.matiere('fur', ['#160e24', '#2c1c44', '#48306a', '#6c4e94'])
    T.matiere('memb', ['#22102e', '#3a1a4a', '#58286a'])
    T.matiere('os', ['#4a3868', '#7a64a0'])
    T.matiere('iris', ['#b88a20', '#ffd27a', '#fff4d0'])
    T.matiere('rouge', ['#7a1020', '#ff3b4f'])
    aile(T, (21, 19), (7, 8), [(0, 16), (1, 27), (6, 37), (15, 41)], 'memb', 'os', creux=0.3, os_ton=1)
    T.points([(7, 7), (6, 6)], 'os', 1, sym=True)
    # ocelles sur les ailes
    for (x, y, r) in [(7.5, 20.5, 2.6), (11.5, 31.5, 2.6), (16, 25, 1.9)]:
        T.ellipse(x, y, r + 1, r + 1, 'k', plat=0, sym=True)
        T.ellipse(x, y, r, r, 'iris', biais=0.3, sym=True)
        xi, yi = int(x), int(y)
        T.points([(xi, yi - 1), (xi, yi), (xi, yi + 1)] if r > 2 else [(xi, yi)], 'k', sym=True)
        T.points([(xi - 1, yi - 1)], 'iris', 2, sym=True)
    # corps
    T.ellipse(28, 28, 8, 11, 'fur', trait=True)
    # gueule verticale
    T.ellipse(28, 30, 2.5, 6.5, 'rouge', plat=0)
    T.ligne(28, 25, 28, 35, 'k', 0)
    for y in (25, 27, 29, 31, 33):
        T.points([(26, y), (29, y + 1)], 'iris', 2)
    # tête à six yeux
    T.poly([(23, 12), (21, 2), (26, 9)], 'fur', trait=True, sym=True)
    T.ellipse(28, 14, 7.5, 6.5, 'fur', trait=True)
    for (x, y) in [(23, 12), (25, 15), (24, 18)]:
        T.points([(x, y), (x + 1, y)], 'rouge', 1, sym=True)
        T.points([(x, y)], 'iris', 2, sym=True)
    T.points([(27, 10), (28, 10)], 'rouge', 1)
    T.points([(27, 9), (28, 9)], 'iris', 2)
    T.finir()
    return 'Mille-Yeux', T


# --------------------------------------------------------------------------------------------
def gargouille():
    """7. Gardienne de pierre : statue-chauve-souris fissurée, la lune brille dans les failles."""
    T = Toile(W, H, contour='#0e0d1a')
    T.matiere('pierre', ['#24263e', '#3c3f60', '#5a5e86', '#8488b0'])
    T.matiere('aile', ['#22253c', '#363a58', '#52577c'])
    T.matiere('lum', ['#3a6ad0', '#7fb4ff', '#e4f0ff'])
    T.matiere('mousse', ['#2e4a3a', '#4a6e4e'])
    # ailes en dalles
    aile(T, (21, 18), (8, 5), [(0, 11), (0, 23), (4, 33), (12, 39)], 'aile', 'pierre', creux=0.25, os_ton=2)
    for (a, b) in [((4, 15), (9, 18)), ((3, 26), (8, 25)), ((9, 31), (12, 27))]:
        T.ligne(a[0], a[1], b[0], b[1], 'lum', 1, sym=True)
    T.points([(8, 4), (7, 3), (9, 3)], 'pierre', 3, sym=True)
    # éclat manquant sur l'aile droite
    T.effacer_poly([(52, 30), (56, 26), (56, 34)])
    # cornes
    T.poly([(25, 9), (20, 5), (17, 0.5), (16.5, 4), (19, 8), (23, 12)], 'pierre', trait=True, sym=True)
    # corps
    T.ellipse(28, 27, 8.5, 10.5, 'pierre', trait=True)
    T.poly([(22, 22), (34, 22), (33, 30), (28, 33), (23, 30)], 'pierre', biais=0.25, trait=True)
    T.ligne(28, 22, 28, 33, 'pierre', 0)
    T.ligne(23, 26, 33, 26, 'pierre', 0)
    # fissures lumineuses
    T.ligne(30, 18, 32, 23, 'lum', 1)
    T.ligne(32, 23, 30, 28, 'lum', 2)
    T.ligne(30, 28, 33, 33, 'lum', 1)
    T.ligne(24, 31, 22, 35, 'lum', 1)
    # tête
    T.ellipse(28, 13, 7, 6, 'pierre', trait=True)
    T.poly([(23, 9), (33, 9), (32, 12), (24, 12)], 'pierre', biais=0.3)  # front
    T.ligne(24, 12, 32, 12, 'pierre', 0)
    T.points([(23, 12), (24, 12), (25, 13), (26, 13)], 'k', sym=True)
    T.points([(22, 11), (23, 11), (24, 11)], 'pierre', 3, sym=True)
    T.points([(24, 13), (25, 14)], 'lum', 2, sym=True)
    T.points([(24, 14)], 'lum', 1, sym=True)
    T.poly([(24.5, 16), (31.5, 16), (30, 19), (26, 19)], 'k', plat=0)
    T.points([(25, 16), (27, 16), (29, 18), (30, 16)], 'pierre', 3)
    T.points([(27, 17), (28, 17)], 'lum', 0)
    # socle de chaînes / mousse
    T.points([(21, 35), (22, 36), (34, 35), (33, 36), (20, 34)], 'mousse', 1)
    T.ligne(24, 37, 23, 41, 'pierre', 2, sym=True)
    T.ligne(26, 38, 26, 41, 'pierre', 2, sym=True)
    T.finir()
    return 'Gardienne de pierre', T


# --------------------------------------------------------------------------------------------
def archonte():
    """8. Archonte nocturne : seigneur debout, ailes-cape, sceptre à lune rouge."""
    T = Toile(W, H)
    T.matiere('cape', ['#1a0c1e', '#2e1434', '#4a2050', '#6a3470'])
    T.matiere('arm', ['#2a2c48', '#5a6290', '#b0bce0'])
    T.matiere('fur', ['#3a2a44', '#5e4a6a', '#8a7496'])
    T.matiere('or', ['#8a6420', '#e3b44c', '#fff0b0'])
    T.matiere('oeil', OEIL)
    # ailes-cape
    aile(T, (22, 14), (9, 4), [(1, 10), (0, 22), (3, 33), (8, 42), (16, 46)], 'cape', 'cape', creux=0.22,
         os_ton=3)
    T.points([(9, 3), (8, 2)], 'or', 1, sym=True)
    # robe
    T.poly([(22, 26), (34, 26), (37, 46), (19, 46)], 'cape', trait=True, biais=-0.1)
    T.ligne(28, 30, 28, 46, 'cape', 0)
    T.ligne(25, 32, 23, 46, 'cape', 0)
    T.ligne(31, 32, 33, 46, 'cape', 3)
    # buste en armure
    T.poly([(21, 15), (35, 15), (33, 27), (28, 30), (23, 27)], 'arm', trait=True)
    T.ellipse(21, 16, 3.5, 3, 'arm', trait='fort', sym=True)  # épaulières
    T.ligne(28, 16, 28, 28, 'arm', 0)
    T.points([(27, 21), (28, 21), (27, 22), (28, 22)], 'oeil', 0)
    T.points([(27, 21)], 'oeil', 1)
    T.ligne(23, 26, 33, 26, 'or', 1)
    # col de fourrure
    T.poly([(22, 12), (34, 12), (33, 16), (30, 14), (28, 16), (26, 14), (23, 16)], 'fur', trait=True)
    # tête de chauve-souris à longues oreilles
    T.poly([(25, 8), (21, -1), (27, 5)], 'fur', trait=True, sym=True)
    T.ellipse(28, 8, 4.5, 4.5, 'fur', trait=True)
    T.points([(26, 8)], 'oeil', 1, sym=True)
    T.points([(25, 8)], 'oeil', 0, sym=True)
    T.points([(27, 11), (28, 11)], 'k')
    T.points([(26, 11)], 'arm', 2, sym=True)
    # diadème
    T.ligne(25, 5, 30, 5, 'or', 1)
    T.points([(27, 4), (28, 4)], 'or', 2)
    # sceptre (main droite du perso, à gauche de l'image)
    T.ligne(16, 8, 16, 42, 'or', 0)
    T.ligne(17, 9, 17, 42, 'or', 1)
    T.ellipse(16.5, 5, 4, 4, 'or', biais=0.2)
    T.effacer_ellipse(18.2, 3.6, 3.3, 3.3)
    T.points([(16, 6), (17, 6)], 'oeil', 0)
    T.points([(16, 6)], 'oeil', 1)
    T.ellipse(18, 21, 2.2, 2, 'arm', trait='fort')  # main
    T.finir()
    return 'Archonte nocturne', T


# --------------------------------------------------------------------------------------------
def chrysalide():
    """9. Chrysalide : suspendue, ailes refermées en cocon, fente qui s'ouvre sur un œil géant."""
    T = Toile(W, H)
    T.matiere('memb', ['#1c0e26', '#321a44', '#4e2a66', '#744a8c'])
    T.matiere('os', ['#5e4a78', '#9a88b8', '#d2c8e4'])
    T.matiere('chair', ['#4a0c1c', '#7a1a2c'])
    T.matiere('oeil', ['#d0303f', '#ff6a5a', '#ffd27a'])
    T.matiere('chaine', ['#3a4a7a', '#7fb4ff'])
    # chaîne et pieds agrippés
    for y in range(0, 6):
        T.pt(27 + (y % 2), y, 'chaine', 1 if y % 2 == 0 else 0)
    T.ligne(22, 6, 34, 6, 'chaine', 0)
    T.ligne(25, 6, 24, 9, 'os', 2, sym=True)
    T.ligne(27, 6, 27, 9, 'os', 2, sym=True)
    # cocon : deux ailes refermées (bombées)
    T.poly([(28, 8), (21, 10), (15, 17), (13, 26), (15, 35), (20, 42), (28, 47)], 'memb', trait=True, sym=True)
    T.ellipse(22, 27, 7, 15, 'memb', biais=0.2, sym=True, garder=None)
    # nervures (doigts repliés)
    for (a, b) in [((26, 9), (16, 22)), ((22, 13), (15, 30)), ((19, 22), (19, 41)), ((24, 30), (26, 45))]:
        T.ligne(a[0], a[1], b[0], b[1], 'os', 1, sym=True)
    T.points([(16, 22), (15, 30)], 'os', 2, sym=True)
    # griffes au bord
    T.points([(14, 23), (13, 31), (13, 32), (14, 22)], 'os', 2, sym=True)
    # fente centrale
    T.poly([(28, 14), (31, 22), (31.5, 30), (29.5, 40), (28, 43), (26.5, 40), (24.5, 30), (25, 22)], 'chair',
           plat=0)
    T.ellipse(28, 27, 3.5, 5, 'oeil', biais=0.1)
    T.ellipse(28, 27, 0.9, 3.4, 'k', plat=0)
    T.points([(26, 24)], 'oeil', 2)
    # crocs le long de la fente
    for y in (17, 21, 33, 37):
        T.points([(26 if y < 30 else 26, y)], 'os', 2)
        T.points([(29, y + 1)], 'os', 2)
    T.ligne(28, 14, 25, 22, 'k', 0)
    T.ligne(28, 14, 31, 22, 'k', 0)
    T.ligne(25, 32, 28, 43, 'k', 0)
    T.ligne(31, 32, 28, 43, 'k', 0)
    T.finir()
    return 'Chrysalide', T


# --------------------------------------------------------------------------------------------
def tricephale():
    """10. Tricéphale : trois têtes sur cous serpentins, une seule envergure immense."""
    T = Toile(W, H)
    T.matiere('fur', ['#1e1430', '#36244e', '#54386e', '#7a5a96'])
    T.matiere('memb', ['#1a1026', '#2c1a3e', '#432858'])
    T.matiere('os', ['#5a4a74', '#9888b4'])
    T.matiere('ventre', ['#6a4a6a', '#a07a98'])
    T.matiere('oeil', OEIL)
    T.matiere('lune', ['#7fb4ff', '#e4f0ff'])
    aile(T, (21, 24), (6, 13), [(0, 22), (1, 32), (7, 40), (15, 44)], 'memb', 'os', creux=0.33, os_ton=1)
    T.points([(6, 12), (5, 11)], 'os', 1, sym=True)
    # corps
    T.ellipse(28, 32, 8, 9, 'fur', trait=True)
    T.ellipse(28, 34, 4.5, 5.5, 'ventre', biais=0.2)

    # cous
    T.poly([(23, 27), (17, 18), (14, 15), (17, 13), (21, 17), (27, 25)], 'fur', trait=True, sym=True)
    T.poly([(25, 26), (26, 16), (30, 16), (31, 26)], 'fur', trait=True)
    # têtes latérales
    for s in (1,):
        T.poly([(14, 11), (10, 4), (16, 9)], 'fur', trait=True, sym=True)
        T.poly([(17, 10), (20, 3), (19, 10)], 'fur', trait=True, sym=True)
        T.ellipse(15.5, 13, 4, 3.5, 'fur', trait=True, sym=True)
        T.points([(13, 13), (15, 13)], 'oeil', 0, sym=True)
        T.points([(14, 13)], 'oeil', 1, sym=True)
        T.ligne(13, 15, 17, 15, 'k', 0, sym=True)
        T.points([(14, 16)], 'os', 1, sym=True)
    # tête centrale
    T.poly([(25, 9), (21, 0), (27, 6)], 'fur', trait=True, sym=True)
    T.ellipse(28, 11, 5.5, 5, 'fur', trait=True)
    T.points([(25, 10), (26, 11)], 'oeil', 0, sym=True)
    T.points([(26, 10)], 'oeil', 1, sym=True)
    T.ligne(26, 14, 29, 14, 'k', 0)
    T.points([(26, 15), (29, 15)], 'os', 1)
    T.points([(27, 7), (28, 7)], 'lune', 1)  # marque de lune au front
    T.points([(27, 8)], 'lune', 0)
    T.finir()
    return 'Tricéphale', T


DESSINS = [reine, chouette, carcasse, spectre, matriarche, argus, gargouille, archonte, chrysalide, tricephale]


def main():
    sortie = ["# Propositions de sprites pour le boss « La Nyctale » (monde 1, Clair de lune).",
              "# Format du jeu : une lettre = une couleur de la palette, '.' = transparent.",
              "# Généré par generer.py (moteur.py) ; planche : planche.py.", "", "SPRITES = ["]
    for f in DESSINS:
        nom, T = f()
        lignes, pal = T.exporter()
        assert len(set(map(len, lignes))) == 1
        assert 32 <= len(lignes[0]) <= 56 and 24 <= len(lignes) <= 48, (nom, len(lignes[0]), len(lignes))
        print(f"{nom:22s} {len(lignes[0])}x{len(lignes)}  {len(pal)} couleurs")
        sortie.append(f"    ({nom!r}, [")
        for l in lignes:
            sortie.append(f"        {l!r},")
        sortie.append("    ], {" + ", ".join(f"{k!r}: {v!r}" for k, v in pal.items()) + "}),")
    sortie.append("]")
    with open(os.path.join(ICI, 'sprites.py'), 'w', encoding='utf-8') as f:
        f.write("\n".join(sortie) + "\n")


if __name__ == '__main__':
    main()
