"""Copie les sprites de boss choisis dans le moteur Swift (swift/Sources/LunacryptMoteur/BossSprites.swift)."""
import importlib.util
import os

ICI = os.path.dirname(os.path.abspath(__file__))
CHOIX = {'NYCTALE': ('nyctale', 7), 'ROI': ('roi', 2), 'COMTE': ('comte', 9)}   # index dans SPRITES (0 = n° 1)


def charge(dossier):
    spec = importlib.util.spec_from_file_location(dossier, os.path.join(ICI, dossier, 'sprites.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def chaine(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


def vers_swift(nom, titre, lignes, pal):
    assert len(set(len(l) for l in lignes)) == 1, nom
    for l in lignes:
        for ch in l:
            assert ch == '.' or ch in pal, (nom, ch)
    print(nom, titre, len(lignes[0]), 'x', len(lignes), len(pal), 'couleurs')
    out = '// %s (%d x %d)\nlet %s_LIGNES: [String] = [\n' % (titre, len(lignes[0]), len(lignes), nom)
    out += ''.join('    %s,\n' % chaine(l) for l in lignes) + ']\n'
    out += 'let %s_PAL: [Character: String] = [%s]\n\n' % (nom, ', '.join('%s: "%s"' % (chaine(k), v) for k, v in pal.items()))
    return out


src = ('import Foundation\n\n'
       '// Sprites des boss choisis par Benjamin le 02/12 : Archonte nocturne, Liche aux flammes, le Masqué.\n'
       '// Échelle 1 (plus fins que les autres sprites). Générés par maquette/boss/vers_swift.py.\n\n')
for nom, (dossier, i) in CHOIX.items():
    m = charge(dossier)
    titre, lignes, pal = m.SPRITES[i]
    src += vers_swift('BOSS_' + nom, titre, lignes, pal)
    if nom == 'COMTE':
        a = m.AILES[i]
        if isinstance(a, (tuple, list)) and len(a) == 3 and isinstance(a[1], list):
            a = (a[1], a[2])
        elif isinstance(a, (tuple, list)) and len(a) == 2 and isinstance(a[0], list):
            pass
        else:
            a = (a, pal)
        src += vers_swift('BOSS_COMTE_AILES', titre + ' (ailes)', a[0], a[1])
open(os.path.join(ICI, '..', '..', 'swift', 'Sources', 'LunacryptMoteur', 'BossSprites.swift'), 'w', encoding='utf-8', newline='\n').write(src)
