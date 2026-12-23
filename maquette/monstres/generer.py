"""Contrôle tous les dessins, écrit MonstresSprites.swift et les deux planches. Lancer : python generer.py"""
import os
import re

from PIL import Image, ImageDraw, ImageFont

import icones
import monstres
from apercu import HEROS, PAL_HEROS, SOL
from outils import controler, peindre, rgb, swift

ICI = os.path.dirname(os.path.abspath(__file__))
SWIFT = os.path.join(ICI, '..', '..', 'swift', 'Sources', 'LunacryptMoteur', 'MonstresSprites.swift')

# ce que le contrat (CONCEPTION.md et la commande) attend, « /2 » = deux images
ATTENDUS = """loup/2 feufollet/2 araignee/2 ronceuse/2 corbeau/2 epouvantail/2 spore/2 masque/2 danseuse/2 choriste/2 noye/2 noyeEau/2
oeil/2 comete/2 acolyte/2 golem/2 colporteur/2 autelMaudit coffre coffreOuvert
petale note plume croissantTir toile eclat carreau arcFaux orbeLune grandCroissant""".split()
ICONES_ATTENDUES = """sillage elan reflet boomerang aimant mareeHaute souffle bourreau geants premierSang avarice miroir froid tourbillon
brasier tempete peste couronne meute danse vampire forteresse jugement armeDagues armeArbalete armeFaux armeOrbe
pvCroissant pvEclipse pvMaree pvRousse chance lune sangfroid livre serment fiole ame3 nuit hate gauche droite""".split()


def aplatir(dessins):
    return [(n, im, p) for d in dessins for n, im, p in zip(d.noms, d.images, d.pals)]


def verifier(liste, attendus, titre):
    voulus = []
    for a in attendus:
        n, _, deux = a.partition('/')
        voulus += [n, n + '2'] if deux else [n]
    noms = [n for n, _, _ in liste]
    assert len(noms) == len(set(noms)), 'nom en double'
    assert set(noms) == set(voulus), (titre, 'manque', set(voulus) - set(noms), 'en trop', set(noms) - set(voulus))
    for n, im, p in liste:
        controler(n, im, p)
    tailles = {n: (len(im[0]), len(im)) for n, im, _ in liste}
    for n in noms:
        if n + '2' in tailles:
            assert tailles[n] == tailles[n + '2'], (n, 'les deux images n\'ont pas la même taille')


def ecrire_swift(sprites, ics):
    s = ('// Sprites et icônes de la grande mise à jour. GÉNÉRÉ par maquette/monstres/generer.py : ne pas modifier à la main.\n'
         '// Une lettre = une couleur de pal, \'.\' = transparent ; nom suivi de 2 = 2e image d\'animation (même taille).\n\n'
         'struct DessinBrut { let nom: String; let pal: String; let lignes: String }\n\n')
    s += 'let DESSINS_PLUS: [DessinBrut] = [\n' + ''.join(swift(*x) for x in sprites) + ']\n\n'
    s += 'let ICONES_PLUS: [DessinBrut] = [\n' + ''.join(swift(*x) for x in ics) + ']\n'
    with open(SWIFT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(s)


def relire_swift():
    """Relit le fichier écrit comme le fera le moteur : {nom: (lignes, palette)}."""
    s = open(SWIFT, encoding='utf-8').read()
    out = {}
    for nom, pal, lignes in re.findall(r'DessinBrut\(nom: "(\w+)", pal: "([^"\\]*)", lignes: """\n([^"\\]*)\n"""\),', s):
        out[nom] = (lignes.split('\n'), {b[0]: b[2:] for b in pal.split(' ')})
        controler(nom, *out[nom])
    return out


def police(t, gras=False):
    for f in (('consolab.ttf',) if gras else ()) + ('consola.ttf', 'DejaVuSansMono.ttf'):
        try:
            return ImageFont.truetype(f, t)
        except OSError:
            pass
    return ImageFont.load_default()


def planche(groupes, sortie, e, large, heros):
    """groupes : [(titre, [dessins])]. Chaque dessin sur le sol de son monde, héros à gauche pour l'échelle."""
    pt, pn = police(20, True), police(14)
    blocs, y = [], 10
    for titre, ds in groupes:
        blocs.append(('t', titre, 12, y))
        y += 30
        x, haut = 12, 0
        for d in ds:
            tw = [len(im[0]) for im in d.images]
            w = (sum(tw) + 3 * (len(tw) - 1) + 4 + (17 if heros else 0)) * e
            h = (max([len(im) for im in d.images] + ([18] if heros else [])) + 4) * e
            nom = ' / '.join(d.noms)
            wl = max(w, int(pn.getlength(nom)) + 12)
            if x + wl > large - 12:
                x, y, haut = 12, y + haut + 34, 0
            blocs.append(('d', d, x, y, wl, h, w, nom))
            x += wl + 10
            haut = max(haut, h)
        y += haut + 40
    img = Image.new('RGB', (large, y), '#0a0812')
    dr = ImageDraw.Draw(img)
    for b in blocs:
        if b[0] == 't':
            dr.text((b[2], b[3]), b[1], fill='#e3b44c', font=pt)
            continue
        _, d, x, y, w, h, wn, nom = b
        dr.rectangle((x, y, x + w - 1, y + h - 1), fill=rgb(SOL[d.monde]))
        bas, X = y + h - 2 * e, x + 2 * e + (w - wn) // 2
        if heros:
            peindre(img, HEROS, PAL_HEROS, X, bas - 18 * e, e)
            X += 17 * e
        for im, p in zip(d.images, d.pals):
            peindre(img, im, p, X, bas - len(im) * e, e)
            X += (len(im[0]) + 3) * e
        dr.text((x, y + h + 2), nom, fill='#f2eefc', font=pn)
        dr.text((x, y + h + 16), '  '.join(sorted({'%dx%d' % (len(im[0]), len(im)) for im in d.images})), fill='#8a84a8', font=pn)
    img.save(sortie, optimize=True)
    return img.size


def main():
    sprites, ics = aplatir(monstres.D), aplatir(icones.D)
    verifier(sprites, ATTENDUS, 'sprites')
    verifier(ics, ICONES_ATTENDUES, 'icônes')
    for n, im, _ in ics:
        assert 9 <= len(im) <= 13 and 9 <= len(im[0]) <= 13, (n, 'taille d\'icône', len(im[0]), len(im))
    ecrire_swift(sprites, ics)
    relu = relire_swift()
    assert relu == {n: (im, p) for n, im, p in sprites + ics}, 'le fichier Swift relu diffère des dessins'
    par_nom = {d.nom: d for d in monstres.D}
    g = lambda s: [par_nom[n] for n in s.split()]
    e = 7
    print(planche([
        ('Monde 1 : Clair de lune', g('loup feufollet')),
        ('Monde 3 : Catacombes', g('araignee')),
        ('Monde 4 : Jardin des ronces', g('ronceuse corbeau epouvantail spore')),
        ('Monde 5 : Opéra englouti', g('masque danseuse choriste noye noyeEau')),
        ('Monde 6 : Crypte de la Lune', g('oeil comete acolyte golem')),
        ('Personnages et objets', g('colporteur autelMaudit coffre')),
        ('Projectiles', g('petale note plume croissantTir toile eclat carreau arcFaux orbeLune grandCroissant')),
    ], os.path.join(ICI, 'planche.png'), e, 1780, True))
    ic = {d.nom: d for d in icones.D}
    i = lambda a, b: [ic[n] for n in ICONES_ATTENDUES[a:b]]
    print(planche([('Dons', i(0, 14)), ('Fusions', i(14, 23)), ('Armes', i(23, 27)), ('Pouvoirs de lune', i(27, 31)),
                   ('Talents', i(31, 34)), ('Divers', i(34, 42))], os.path.join(ICI, 'planche-icones.png'), 8, 1420, False))
    print(len(sprites), 'sprites,', len(ics), 'icônes ->', os.path.normpath(SWIFT), os.path.getsize(SWIFT), 'octets')
    for n, im, p in sprites + ics:
        print('%s %dx%d %dc' % (n, len(im[0]), len(im), len(p)), end=' | ')
    print()


if __name__ == '__main__':
    main()
