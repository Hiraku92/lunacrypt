# Boss des mondes 4 à 6 : contrôle le format, dessine les planches (dame, diva, lune) et écrit
# swift/Sources/LunacryptMoteur/BossSprites2.swift. Lancer : python generer_plus.py
import importlib.util
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from atelier_plus import cadre, controle, en_lettres, planche, rogne

SORTIE = os.path.join(ICI, "..", "..", "swift", "Sources", "LunacryptMoteur", "BossSprites2.swift")
TAILLES = {"bossLune": (80, 80), "portrait": (32, 30)}


def charge(nom):
    sp = importlib.util.spec_from_file_location(nom, os.path.join(ICI, nom, nom + ".py"))
    m = importlib.util.module_from_spec(sp)
    sp.loader.exec_module(m)
    return m


def images(nom):
    m = charge(nom)
    g = {n: (f() if k is None else f(k)) for n, (f, k) in m.IMAGES}
    if nom != "lune":
        for n in list(g):
            if n + "2" in g:                      # même cadre pour les deux images d'une animation
                (g[n], g[n + "2"]), dx, dy = cadre([g[n], g[n + "2"]], centre=True)
                for q in (n, n + "2"):
                    m.REPERES[q] = [(x - dx, y - dy) for x, y in m.REPERES[q]]
            elif n.startswith("portrait"):
                g[n] = rogne(g[n])[0]
    out = []
    for n, gr in g.items():
        l, p = en_lettres(gr, m.CONTOUR)
        controle(n, l, p)
        if n.startswith("bossLune"):
            assert (len(l[0]), len(l)) == (80, 80), n
        if n.startswith("portrait"):
            assert len(l[0]) <= 32 and len(l) <= 30, (n, len(l[0]), len(l))
        out.append((n, l, p))
        rep = m.REPERES.get(n)
        print("%-15s %2d x %2d  %2d couleurs" % (n, len(l[0]), len(l), len(p)), "  visage %s, bouche %s" % tuple(rep) if rep else "")
    return out, m


def main():
    src = ("import Foundation\n\n// Sprites des boss des mondes 4 à 6 : la Dame aux ronces, la Diva noyée, la Lune.\n"
           "// Générés par maquette/boss/generer_plus.py (dessins : dame/, diva/, lune/). Ne pas modifier à la main.\n\n"
           "let BOSS_PLUS: [DessinBrut] = [\n")
    for nom in ("dame", "diva", "lune"):
        it, m = images(nom)
        planche(it, os.path.join(ICI, nom, "planche.png"), m.SOL, m.ACCENT, 5 if nom != "lune" else 4, 5 if nom == "lune" else 2, ombre=nom != "lune")
        for n, l, p in it:
            r = m.REPERES.get(n)
            src += "  // %s : %d x %d%s\n" % (n, len(l[0]), len(l), ", centre du visage %s, bouche %s" % tuple(r) if r else "")
            src += '  DessinBrut(nom: "%s", pal: "%s", lignes: """\n%s\n"""),\n' % (n, " ".join(k + ":" + v for k, v in p.items()), "\n".join(l))
    src += "]\n"
    with open(SORTIE, "w", encoding="utf-8", newline="\n") as f:
        f.write(src)
    print(os.path.normpath(SORTIE), len(src), "caractères")


if __name__ == "__main__":
    main()
