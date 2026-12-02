# Génère sprites.py (SPRITES, AILES) et les planches planche.png / planche-ailes.png.
# Usage : python gen.py   (depuis n'importe où)
import os, sys
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from concepts import CONCEPTS
from rendu import planche

COURTS = ["Le noble", "L'ancien", "Le seigneur", "Le drapé vivant", "La bête", "Le prélat",
          "Le duelliste", "Le spectre de sang", "Le patriarche", "Le masqué"]


def ecrire_sprites(sprites, ailes):
    def bloc(nom, lignes, pal):
        out = [f"    ({nom!r}, ["]
        out += [f"        {l!r}," for l in lignes]
        out.append(f"    ], {pal!r}),")
        return out
    L = ["# Propositions de sprites pour le Comte Utarefson (boss du monde 2), générées par gen.py.",
         "# Format du jeu : une lettre = une couleur de la palette, '.' = transparent ; échelle 1 (pas d'agrandissement).",
         "# SPRITES : (nom, lignes, palette) ; AILES : variante phase 2 (cape déployée en ailes), même ordre, ou None.",
         "", "SPRITES = ["]
    for s in sprites:
        L += bloc(*s)
    L += ["]", "", "AILES = ["]
    for s in ailes:
        L += bloc(*s) if s else ["    None,"]
    L += ["]", ""]
    open(os.path.join(ICI, "sprites.py"), "w", encoding="utf-8").write("\n".join(L))


def main():
    sprites, ailes = [], []
    for nom, f in CONCEPTS:
        l, p = f().exporter()
        assert len(set(map(len, l))) == 1
        sprites.append((nom, l, p))
        la, pa = f(True).exporter()
        assert len(set(map(len, la))) == 1
        ailes.append((nom + " (ailes)", la, pa))
    ecrire_sprites(sprites, ailes)
    # relecture du fichier écrit, pour être sûr que les planches montrent exactement son contenu
    ns = {}
    exec(open(os.path.join(ICI, "sprites.py"), encoding="utf-8").read(), ns)
    S, A = ns["SPRITES"], ns["AILES"]
    w, h = planche([(i + 1, COURTS[i], s[1], s[2]) for i, s in enumerate(S)], os.path.join(ICI, "planche.png"), e=4,
                   titre="Comte Utarefson - 10 propositions (x4, héros du jeu à la même échelle)")
    print("planche.png", w, "x", h)
    w, h = planche([(i + 1, COURTS[i], a[1], a[2]) if a else (i + 1, COURTS[i], None, None) for i, a in enumerate(A)],
                   os.path.join(ICI, "planche-ailes.png"), e=4,
                   titre="Comte Utarefson - phase 2 : la cape se déploie en ailes (x4)")
    print("planche-ailes.png", w, "x", h)
    for (n, l, p), (_, la, pa) in zip(S, A):
        print(f"{n:28s} {len(l[0])}x{len(l)} {len(p)} coul.  | ailes {len(la[0])}x{len(la)} {len(pa)} coul.")


if __name__ == "__main__":
    main()
