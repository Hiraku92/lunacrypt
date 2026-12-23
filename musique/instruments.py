"""Pupitres de Lunacrypt : pour chaque instrument, le son de la banque, la tessiture réelle, la place sur scène,
la part de salle, l'avance qui compense une attaque lente (mesurée) et l'égalisation. Les niveaux se donnent par morceau."""
from commun import FAUX_PIZZ, FAUX_TIMB

P = {
    # nom : (banque, programme), tessiture, options
    "basson":        ((0, 70), ("Bb1", "E5"), dict(groupe="bois", pan=0.12, salle=0.30, avance=10, eq=[("hp", 70, 1), ("cloche", 1200, 1.5, 1.5), ("eta", 1700, 7)])),
    "clarinette":    ((0, 71), ("D3", "Bb6"), dict(groupe="bois", pan=-0.12, salle=0.34, avance=10, eq=[("eta", 2500, 3)])),
    "hautbois":      ((0, 68), ("Bb3", "G6"), dict(groupe="bois", pan=-0.18, salle=0.36, avance=20, eq=[("cloche", 1400, -2, 1.2), ("eta", 6000, -3)])),
    "cor anglais":   ((0, 69), ("E3", "A5"), dict(groupe="bois", pan=0.15, salle=0.40, avance=12, eq=[("eta", 5000, -2)])),
    "flute":         ((0, 73), ("C4", "D7"), dict(groupe="bois", pan=-0.05, salle=0.38, avance=15)),
    "violon solo":   ((0, 40), ("G3", "E7"), dict(groupe="cordes", pan=-0.22, salle=0.38, avance=40, legato=45, eq=[("hp", 180, 1), ("cloche", 2800, -2.5, 1.2), ("eta", 6500, -3)])),
    "violons":       ((20, 49), ("G3", "E7"), dict(groupe="cordes", pan=-0.38, salle=0.36, avance=65, legato=50, eq=[("cloche", 2600, -2, 1.2)])),
    "violons vifs":  ((20, 48), ("G3", "E7"), dict(groupe="cordes", pan=-0.36, salle=0.30, avance=35, legato=20, eq=[("cloche", 2600, -2, 1.2)])),
    "violons2":      ((25, 48), ("G3", "C7"), dict(groupe="cordes", pan=0.10, salle=0.32, avance=35, legato=20, eq=[("cloche", 2600, -2, 1.2)])),
    "violons2 lents": ((25, 49), ("G3", "C7"), dict(groupe="cordes", pan=0.08, salle=0.38, avance=65, legato=50, eq=[("cloche", 2600, -2, 1.2)])),
    "altos":         ((30, 49), ("C3", "A5"), dict(groupe="cordes", pan=0.22, salle=0.34, avance=60, legato=50, eq=[("eta", 2500, 2)])),
    "altos vifs":    ((30, 48), ("C3", "A5"), dict(groupe="cordes", pan=0.24, salle=0.30, avance=35, legato=15)),
    "violoncelles":  ((40, 49), ("C2", "A4"), dict(groupe="cordes", pan=0.34, salle=0.32, avance=55, legato=45, eq=[("eta", 1500, 3)])),
    "celles vifs":   ((40, 48), ("C2", "A4"), dict(groupe="cordes", pan=0.34, salle=0.26, avance=35, legato=15, eq=[("eta", 1500, 4)])),
    "violoncelle solo": ((0, 42), ("C2", "E5"), dict(groupe="cordes", pan=0.2, salle=0.34, avance=35, legato=40)),
    "contrebasses":  ((50, 49), ("C1", "G3"), dict(groupe="cordes", pan=0.30, salle=0.22, avance=45, legato=30, eq=[("eta", 500, 5)])),
    "contrebasses vives": ((50, 48), ("C1", "G3"), dict(groupe="cordes", pan=0.30, salle=0.18, avance=35, legato=10, eq=[("eta", 500, 6)])),
    "pizz basses":   ((50, 45), ("C1", "G3"), dict(groupe="cordes", pan=0.18, salle=0.20, avance=22, tenue=False, legato=0, faux=FAUX_PIZZ, eq=[("cloche", 180, 2.5, 1.6), ("cloche", 900, 3, 1.6), ("eta", 700, 8)])),
    "pizz celles":   ((40, 45), ("C2", "G4"), dict(groupe="cordes", pan=0.25, salle=0.26, avance=18, tenue=False, legato=0, faux=FAUX_PIZZ, eq=[("eta", 900, 6)])),
    "pizz":          ((20, 45), ("G3", "C7"), dict(groupe="cordes", pan=-0.25, salle=0.30, avance=12, tenue=False, legato=0, eq=[("eta", 2500, 4)])),
    "tremolo":       ((0, 44), ("C3", "E7"), dict(groupe="cordes", pan=-0.15, salle=0.42, avance=30, legato=40)),
    "tremolo graves": ((40, 44), ("C2", "A4"), dict(groupe="cordes", pan=0.25, salle=0.34, avance=30, legato=40)),
    "harpe":         ((0, 46), ("C1", "G7"), dict(groupe="cordes pincées", pan=-0.42, salle=0.36, tenue=False, legato=0, eq=[("eta", 1500, 9)])),
    "celesta":       ((0, 8), ("C4", "C8"), dict(groupe="claviers", pan=0.36, salle=0.40, tenue=False, legato=0, eq=[("cloche", 2000, 1.5, 2), ("eta", 4000, 3)])),
    "glockenspiel":  ((0, 9), ("G5", "C8"), dict(groupe="claviers", pan=0.40, salle=0.44, tenue=False, legato=0)),
    "clavecin":      ((0, 6), ("F1", "F6"), dict(groupe="claviers", pan=-0.10, salle=0.26, tenue=False, legato=10, jeu=5)),
    "orgue":         ((0, 19), ("C2", "C7"), dict(groupe="orgue", pan=0.0, salle=0.46, avance=25, legato=20, eq=[("cloche", 260, -2, 1.5)])),
    "marimba":       ((0, 12), ("C2", "C7"), dict(groupe="claviers", pan=-0.30, salle=0.26, tenue=False, legato=0, jeu=5, eq=[("eta", 1500, 7)])),
    "xylophone":     ((0, 13), ("F4", "C8"), dict(groupe="claviers", pan=0.30, salle=0.32, tenue=False, legato=0, jeu=5, eq=[("cloche", 3500, -3, 1.5)])),
    "cloches":       ((0, 14), ("C3", "F5"), dict(groupe="claviers", pan=0.45, salle=0.62, tenue=False, legato=0)),
    "choeur":        ((0, 52), ("E2", "A5"), dict(groupe="choeur", pan=0.0, salle=0.52, avance=95, legato=70, largeur=1.2, eq=[("cloche", 300, -2, 1.5), ("eta", 2200, 5)])),
    "voix":          ((0, 52), ("G3", "C6"), dict(groupe="choeur", pan=0.05, salle=0.72, avance=95, legato=80, largeur=1.2, eq=[("eta", 2200, 3)])),
    "cors":          ((0, 60), ("F2", "F5"), dict(groupe="cuivres", pan=-0.28, salle=0.42, avance=30, legato=30, eq=[("eta", 1200, 5)])),
    "trombones":     ((0, 57), ("E2", "Bb4"), dict(groupe="cuivres", pan=0.30, salle=0.36, avance=20, legato=20, eq=[("eta", 1500, 4)])),
    "trompettes":    ((0, 56), ("E3", "Bb5"), dict(groupe="cuivres", pan=0.14, salle=0.38, avance=10, legato=15, eq=[("eta", 5000, -2.5)])),
    "tuba":          ((0, 58), ("D1", "F4"), dict(groupe="cuivres", pan=0.22, salle=0.28, avance=20, legato=15, eq=[("eta", 600, 4)])),
    "timbales":      ((0, 47), ("C2", "C4"), dict(groupe="percussions", pan=0.10, salle=0.30, tenue=False, legato=0, faux=FAUX_TIMB, jeu=4, eq=[("etg", 90, -2), ("eta", 400, 6)])),
    "percussions":   ((128, 48), None, dict(groupe="percussions", pan=0.0, salle=0.34, tenue=False, legato=0, percu=True, jeu=4)),
    "blocs":         ((1, 115), ("Bb3", "D4"), dict(groupe="percussions", pan=-0.20, salle=0.36, tenue=False, legato=0, jeu=4)),
}
# numéros du kit d'orchestre de la banque (attention : 41 à 53 y sont des timbales, la cymbale est en 57 et 59)
GC, CLAIRE, CYMBALE, CYMBALE2, TRIANGLE, BLOC_A, BLOC_G, CLAVES = 36, 38, 57, 59, 81, 76, 77, 75
CASTAGNETTE, TAMBOURIN, GRELOTS, OEUF, TAIKO_COURT, TAIKO_LONG = 39, 54, 83, 82, 86, 87


def pupitre(m, nom, niveau, titre=None, **k):
    prog, tess, opt = P[nom]
    o = dict(opt)
    o.update(k)
    return m.instrument(titre or nom, prog, tess, niveau, o.pop("groupe"), **o)
