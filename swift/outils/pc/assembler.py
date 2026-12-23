"""Copie à côté d'un .exe les DLL dont il a besoin et qui ne font pas partie de Windows.

    python assembler.py <programme.exe> <dossier de DLL> [autres dossiers...]

Suit la table d'importation de chaque fichier. Une DLL introuvable, ou absente de Windows, arrête tout.
"""
import os
import shutil
import struct
import sys


def importations(chemin):
    d = open(chemin, 'rb').read()
    pe = struct.unpack_from('<I', d, 0x3C)[0]
    assert d[pe:pe + 4] == b'PE\0\0', chemin
    sections, taille_opt = struct.unpack_from('<H', d, pe + 6)[0], struct.unpack_from('<H', d, pe + 20)[0]
    opt = pe + 24
    assert struct.unpack_from('<H', d, opt)[0] == 0x20B, 'programme 64 bits attendu'
    repertoires = opt + 112
    plages = [struct.unpack_from('<IIII', d, opt + taille_opt + 40 * k + 8) for k in range(sections)]

    def position(rva):
        for taille, debut, brut, ou in plages:
            if debut <= rva < debut + max(taille, brut):
                return rva - debut + ou
        raise ValueError(hex(rva))

    def nom(rva):
        p = position(rva)
        return d[p:d.index(b'\0', p)].decode('ascii')

    # (numéro du répertoire, taille d'une entrée, place du nom) : importations ordinaires, puis différées
    for numero, pas, place in ((1, 20, 12), (13, 32, 4)):
        rva = struct.unpack_from('<I', d, repertoires + 8 * numero)[0]
        if not rva:
            continue
        p = position(rva)
        while (n := struct.unpack_from('<I', d, p + place)[0]):
            yield nom(n)
            p += pas


def main():
    exe, sources = sys.argv[1], sys.argv[2:]
    dossier = os.path.dirname(os.path.abspath(exe))
    systeme = os.path.join(os.environ['SystemRoot'], 'System32')
    connues = {}
    for s in reversed(sources):
        for f in os.listdir(s):
            if f.lower().endswith('.dll'):
                connues[f.lower()] = os.path.join(s, f)
    vues, a_voir = set(), [exe]
    while a_voir:
        fichier = a_voir.pop()
        for dll in importations(fichier):
            cle = dll.lower()
            if cle in vues:
                continue
            vues.add(cle)
            if cle in connues:
                cible = os.path.join(dossier, os.path.basename(connues[cle]))
                shutil.copyfile(connues[cle], cible)
                print(f'{os.path.getsize(cible) / 1048576:7.2f} Mo  {os.path.basename(cible)}')
                a_voir.append(cible)
            elif not cle.startswith(('api-ms-', 'ext-ms-')) and not os.path.exists(os.path.join(systeme, dll)):
                sys.exit(f'{dll} : introuvable (demandée par {os.path.basename(fichier)})')


main()
