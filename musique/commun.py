"""Outils communs aux partitions de Lunacrypt (monde3 à monde6, boss).

Une partition est un `Morceau` : des voix (un instrument de la banque MuseScore_General chacune), écrites mesure par
mesure en texte (« G3:2 A3:1 r:3 | … »), avec vélocités, nuances (CC11) et légers décalages. Le rendu se fait voix par
voix avec FluidSynth (sans effet), puis tout est mixé ici : niveau voulu de chaque voix, panoramique, égalisation,
salle commune. Tout le mixage est circulaire (la queue des dernières notes et de la réverbération retombe sur le début) :
la boucle est donc exacte par construction.

Unité de temps : l'« unité » du morceau (croche en 12/8, noire en 3/4 ou 4/4). Toutes les positions sont en unités."""
import hashlib, itertools, random, re, subprocess, sys
from pathlib import Path
import mido
import numpy as np

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
ICI = Path(__file__).resolve().parent
RENDUS = ICI / "rendus"
OUTILS = Path.home() / "outils-musique"
SF2 = OUTILS / "soundfonts" / "MuseScore_General.sf2"
SR = 44100
PRE = 0.5            # silence avant le temps 0 (notes jouées un peu en avance)
QUEUE = 7.0          # secondes gardées après la fin (résonances repliées sur le début)
TPS = 1920           # tics MIDI par seconde (120 à la noire, 960 par noire)

# ------------------------------------------------------------------ hauteurs et accords
PC = {"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "Fb": 4, "E#": 5, "F": 5, "F#": 6, "Gb": 6, "G": 7,
      "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11, "Cb": 11, "B#": 0}
NOMS = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]


def h(n):
    """hauteur MIDI d'un nom (C4 = 60) ; Cb et B# gardent l'octave écrite"""
    if not isinstance(n, str):
        return int(n)
    m = re.fullmatch(r"([A-G][b#]?)(-?\d)", n)
    if not m:
        raise ValueError(f"note illisible : {n}")
    base = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[m[1][0]]
    return 12 * (int(m[2]) + 1) + base + {"#": 1, "b": -1}.get(m[1][1:], 0)


def nom(k):
    return f"{NOMS[k % 12]}{k // 12 - 1}"


QUAL = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10), "maj7": (0, 4, 7, 11), "m6": (0, 3, 7, 9),
        "6": (0, 4, 7, 9), "o": (0, 3, 6), "o7": (0, 3, 6, 9), "ø": (0, 3, 6, 10), "+": (0, 4, 8), "sus4": (0, 5, 7),
        "7sus4": (0, 5, 7, 10), "7b9": (0, 4, 7, 10, 13), "m9": (0, 3, 7, 10, 14), "add9": (0, 4, 7, 14),
        "madd9": (0, 3, 7, 14), "5": (0, 7), "+7": (0, 4, 8, 10), "mM7": (0, 3, 7, 11), "sus2": (0, 2, 7)}


class Accord:
    """« Gm/D » : fondamentale, notes (classes de hauteur), basse, tierce, sensible éventuelle"""
    def __init__(self, texte):
        self.texte = texte
        haut, _, basse = texte.partition("/")
        m = re.fullmatch(r"([A-G][b#]?)(.*)", haut)
        if not m or m[2] not in QUAL:
            raise ValueError(f"accord inconnu : {texte}")
        self.fond = PC[m[1]]
        self.q = QUAL[m[2]]
        self.pcs = [(self.fond + i) % 12 for i in self.q]
        self.basse = PC[basse] if basse else self.fond
        self.tierce = self.pcs[1] if len(self.pcs) > 2 else None
        self.dominante = m[2] in ("7", "7b9", "+", "+7", "o7", "o")
        self.septieme = self.pcs[3] if len(self.pcs) > 3 else None

    def note(self, degre, autour):
        """note de l'accord de rang `degre` (0 = fondamentale, 1 = tierce…), la plus proche de `autour`"""
        pc = self.pcs[degre % len(self.pcs)]
        a = h(autour)
        return min((k for k in range(a - 11, a + 13) if k % 12 == pc), key=lambda k: abs(k - a + 0.1))

    def b(self, autour):
        a = h(autour)
        return min((k for k in range(a - 6, a + 7) if k % 12 == self.basse), key=lambda k: abs(k - a + 0.1))

    def echelle(self, grave, aigu):
        """toutes les notes de l'accord entre deux hauteurs"""
        return [k for k in range(h(grave), h(aigu) + 1) if k % 12 in self.pcs]


def grille(texte, u):
    """« Gm | Eb Cm | D7 » -> [(accord, début, durée)] ; accords d'une mesure répartis également, ou « Gm:9 D7:3 »"""
    out, t = [], 0
    for mes in texte.replace("\n", " ").split("|"):
        toks = mes.split()
        if not toks:
            continue
        durs = [float(x.split(":")[1]) if ":" in x else None for x in toks]
        if any(d is None for d in durs):
            durs = [u / len(toks)] * len(toks)
        assert abs(sum(durs) - u) < 1e-6, f"mesure fausse dans la grille : {mes}"
        for x, d in zip(toks, durs):
            out.append((Accord(x.split(":")[0]), t, d))
            t += d
    return out


def conduire(accords, grave, aigu, voix=3, depart=None, dessus=None, boucle=False):
    """Écrit une vraie conduite de voix : pour chaque accord, la disposition qui bouge le moins depuis la précédente,
    sans quintes ni octaves parallèles si possible, tierce présente, sensible et septième jamais doublées.
    `dessus` : plafond éventuel (hauteur) par accord. Renvoie une liste de tuples de hauteurs, du grave à l'aigu."""
    cand = []
    for i, a in enumerate(accords):
        haut = h(aigu) if dessus is None or dessus[i] is None else min(h(aigu), h(dessus[i]))
        L = []
        notes = a.echelle(grave, haut)
        for c in itertools.combinations(notes, voix):
            pcs = [k % 12 for k in c]
            if any(c[j + 1] - c[j] > 12 for j in range(voix - 1)):
                continue
            cout = 0.0
            if a.tierce is not None and a.tierce not in pcs:
                cout += 9
            if a.dominante and a.tierce is not None and pcs.count(a.tierce) > 1:
                cout += 10
            if a.septieme is not None:
                n7 = pcs.count(a.septieme)
                cout += 6 if n7 == 0 else 8 * (n7 - 1)
            if voix >= 3 and a.fond not in pcs and a.septieme is None:
                cout += 3
            cout += 0.6 * sum(1 for j in range(voix - 1) if c[j + 1] - c[j] < 3)       # secondes serrées
            if c[1] - c[0] < 5 and c[0] < 50:
                cout += 4                                                               # boue dans le grave
            L.append((cout, c))
        if not L:
            raise ValueError(f"pas de disposition pour {a.texte}")
        L.sort(key=lambda x: x[0])
        L = L[:260]
        cand.append((np.array([x[0] for x in L]), np.array([x[1] for x in L])))
    if depart is not None:
        d = np.array([h(n) for n in depart])
        cand[0] = (cand[0][0] + 1.5 * np.abs(cand[0][1] - d).sum(1), cand[0][1])

    def trans(A, B):
        d = np.abs(A[:, None, :] - B[None, :, :])
        c = d.sum(2).astype(float) + 0.5 * np.maximum(0, d.max(2) - 4) ** 1.5
        for i in range(voix):
            for j in range(i + 1, voix):
                ia, ib = (A[:, j] - A[:, i])[:, None] % 12, (B[:, j] - B[:, i])[None, :] % 12
                bouge = B[None, :, i] != A[:, None, i]
                c += 7.0 * ((ia == ib) & ((ia == 7) | (ia == 0)) & bouge)
        return c

    def viterbi(c0):
        cout, retour = c0, []
        for k in range(1, len(cand)):
            tot = cout[:, None] + trans(cand[k - 1][1], cand[k][1])
            retour.append(tot.argmin(0))
            cout = tot.min(0) + cand[k][0]
        return cout, retour

    cout, retour = viterbi(cand[0][0])
    if boucle:                                    # la fin doit aussi s'enchaîner sur le début : deux passes
        prem = cand[0][1][_remonter(cout, retour)[0]]
        cout = cout + trans(cand[-1][1], prem[None, :])[:, 0]
    idx = _remonter(cout, retour)
    return [tuple(int(x) for x in cand[k][1][i]) for k, i in enumerate(idx)]


def _remonter(cout, retour):
    i = int(cout.argmin())
    idx = [i]
    for r in reversed(retour):
        i = int(r[i])
        idx.append(i)
    return idx[::-1]


# ------------------------------------------------------------------ figures d'accompagnement
def _index(gr, t):
    for i, (_, a, d) in enumerate(gr):
        if a - 1e-9 <= t < a + d - 1e-9:
            return i
    raise IndexError(t)


def figure(v, mesure, gr, disp, motif, vel=70, mesures=None, periode=None):
    """motif : [(position, durée, indices, écart de vélocité[, articulation])] répété à chaque période (une mesure) ;
    les indices prennent les notes de la disposition du moment (au-delà : octave supérieure ; -1 : octave grave de la 1re)"""
    u = v.m.u
    p = periode or u
    total = gr[-1][1] + gr[-1][2]
    for k in range(int(round(total / p))):
        if mesures is not None and int(k * p // u) not in mesures:
            continue
        for pos, d, ind, dv, *art in motif:
            t = k * p + pos
            notes = disp[_index(gr, t)]
            for i in (ind if isinstance(ind, (tuple, list)) else (ind,)):
                o, r = divmod(i, len(notes))
                v.note(mesure * u + t, notes[r] + 12 * o, d, vel + dv, art[0] if art else "")


def nappe(v, mesure, gr, disp, vel=60, lier=True, art=""):
    """accords tenus, chaque voix séparément ; une note commune à deux accords est gardée (pas rejouée)"""
    u = v.m.u
    for i in range(len(disp[0])):
        k = 0
        while k < len(gr):
            t, d = gr[k][1], gr[k][2]
            j = k + 1
            while lier and j < len(gr) and disp[j][i] == disp[k][i] and d < 2.01 * u:
                d += gr[j][2]
                j += 1
            v.note(mesure * u + t, disp[k][i], d, vel, art)
            k = j


# justesse de la banque, mesurée : (de, à, correction en centièmes)
FAUX_PIZZ = [("C1", "Ab1", 8), ("A1", "B1", 19), ("C2", "F#2", 28), ("G2", "F#3", -24), ("G3", "B3", 7)]
FAUX_TIMB = [("C1", "F1", -37), ("F#1", "Ab1", -30), ("A1", "B1", -22), ("C2", "C#2", -17), ("D2", "F2", -4)]


# ------------------------------------------------------------------ voix et morceau
class Voix:
    def __init__(self, m, nom, prog, tess, niveau, groupe, pan=0.0, salle=0.25, largeur=1.0, jeu=6, avance=0, eq=(), faux=(),
                 tenue=True, percu=False, legato=25):
        self.m, self.nom, self.prog, self.niveau, self.groupe = m, nom, prog, niveau, groupe
        self.tess = (h(tess[0]), h(tess[1])) if tess else (0, 127)
        self.pan, self.salle, self.largeur, self.jeu, self.avance = pan, salle, largeur, jeu, avance
        self.eq, self.tenue, self.percu, self.legato = eq, tenue, percu, legato
        self.faux = [(h(a), h(b), c) for a, b, c in faux]
        self.notes = []          # (début, durée, hauteur, vélocité, articulation) en unités
        self.cc = []             # (position, valeur) nuances

    def note(self, t, n, d, v=80, art=""):
        self.notes.append((float(t), float(d), h(n), float(v), art))

    def ecrire(self, mesure, texte, v=80, octave=0, art=""):
        """texte : « G3:2 A3:1. Bb3+D4:3> r:6 | … ». Suffixes : . piqué, > accent, - tenu séparé, , respiration après, ! fort."""
        t0 = t = mesure * self.m.u
        for mes in texte.replace("\n", " ").split("|"):
            deb = t
            for tok in mes.split():
                x = re.fullmatch(r"([^:]+):(\d*\.?\d+(?:/\d+)?)([.>\-,!]*)", tok)
                if not x:
                    raise ValueError(f"{self.m.nom}/{self.nom} : « {tok} » illisible")
                num, _, den = x[2].partition("/")
                d = float(num) / float(den or 1)
                if x[1] != "r":
                    for n in x[1].split("+"):
                        vv = v + (12 if ">" in x[3] else 0) + (20 if "!" in x[3] else 0)
                        self.note(t, h(n) + 12 * octave, d, vv, art + x[3])
                t += d
            if mes.strip():
                r = (t - deb) / self.m.u
                assert abs(r - round(r)) < 1e-6, f"{self.m.nom}/{self.nom} : mesure fausse ({t - deb} unités) « {mes.strip()} »"
        return t / self.m.u

    def nuance(self, texte):
        """« 0:70 4:95 8:60 » : mesure:valeur (0-127), interpolées ; un « = » devant la valeur = saut net"""
        for tok in texte.split():
            a, b = tok.split(":")
            saut = b.startswith("=")
            t = float(a) * self.m.u
            if saut and self.cc:
                self.cc.append((t - 0.02, self._cc(t - 0.02)))
            self.cc.append((t, float(b.lstrip("="))))

    def _cc(self, t):
        if not self.cc:
            return 100.0
        pts = sorted(self.cc, key=lambda p: p[0])
        return float(np.interp(t, [p[0] for p in pts], [p[1] for p in pts]))


class Morceau:
    def __init__(self, nom, titre, u, bpm, mesures, temps, graine=1, noire=1.0, rt=2.2, salle_db=-9.0):
        """u : unités par mesure ; bpm : unités par minute ; temps : unités par temps fort (accents)"""
        self.nom, self.titre, self.u, self.bpm, self.mesures, self.temps = nom, titre, u, bpm, mesures, temps
        self.n = u * mesures
        self.alea = random.Random(graine)
        self.voix, self.tempi = [], []
        self.accords = []
        self.voulu = []            # (début, fin en mesures, raison) : frottements écrits exprès
        self.rt, self.salle_db = rt, salle_db
        self._temps = None

    def instrument(self, *a, **k):
        v = Voix(self, *a, **k)
        self.voix.append(v)
        return v

    def tempo(self, mesure, facteur):
        """souplesse : facteur de vitesse (1 = tempo écrit) atteint à cette mesure, interpolé"""
        self.tempi.append((mesure * self.u, facteur))

    def frottement(self, a, b, raison):
        self.voulu.append((a * self.u, b * self.u, raison))

    # ---- temps réel
    def _carte(self):
        if self._temps is None:
            pas = 0.25
            x = np.arange(0, self.n + pas / 2, pas)
            f = np.ones(len(x))
            if self.tempi:
                p = sorted(self.tempi)
                f = np.interp(x, [a for a, _ in p], [b for _, b in p])
            d = 60.0 / (self.bpm * (f[:-1] + f[1:]) / 2) * pas
            s = np.concatenate([[0], np.cumsum(d)])
            trames = round(s[-1] * SR / 1024)                     # longueur multiple d'une trame AAC
            self.N = trames * 1024
            s *= self.N / SR / s[-1]
            self._temps = (x, s)
        return self._temps

    def sec(self, t):
        x, s = self._carte()
        n, r = divmod(t, self.n)
        return n * s[-1] + float(np.interp(r, x, s))

    @property
    def duree(self):
        self._carte()
        return self.N / SR

    # ---- MIDI d'une voix
    def midi(self, v):
        self._carte()
        rnd = random.Random(hash_stable(self.nom + v.nom))
        ev = []
        notes = sorted(v.notes)
        # légato : la note suivante de la même voix mélodique
        debuts = sorted({n[0] for n in notes})
        suiv = {a: b for a, b in zip(debuts, debuts[1:])}
        derive = 0.0
        dec_t = {}
        for t, d, k, vel, art in notes:
            if t not in dec_t:                                     # un accord est joué presque ensemble
                derive = 0.7 * derive + rnd.gauss(0, v.jeu * 0.7)
                dec_t[t] = derive
            pos = t % self.u
            acc = 5 if pos == 0 else (2 if pos % self.temps == 0 else (-3 if pos % 1 == 0 else -5))
            vv = max(8, min(127, round(vel + acc * (0.5 if v.tenue else 1.0) + rnd.gauss(0, 2.5))))
            deb = self.sec(t) + (dec_t[t] + rnd.gauss(0, v.jeu * 0.35) - v.avance) / 1000
            fin = self.sec(t + d)
            if "." in art:
                fin = self.sec(t) + min(0.45 * (fin - self.sec(t)), 0.16 if v.tenue else 9)
            elif "-" in art:
                fin -= 0.05 + 0.08 * (fin - self.sec(t))
            elif "," in art:
                fin -= 0.12
            elif v.legato and abs(suiv.get(t, -9) - (t + d)) < 1e-6:
                fin += v.legato / 1000                              # liaison
            else:
                fin -= 0.02
            ev.append((deb, 1, k, vv))
            ev.append((max(deb + 0.03, fin), 0, k, 0))
        # une note rejouée pendant qu'elle sonne encore : on relâche juste avant
        par = {}
        for e in sorted(ev, key=lambda e: (e[2], e[0], e[1])):
            par.setdefault(e[2], []).append(e)
        propre = []
        for k, L in par.items():
            on = [e for e in L if e[1]]
            off = [e for e in L if not e[1]]
            for i, e in enumerate(on):
                f = off[i][0]
                if i + 1 < len(on):
                    f = min(f, on[i + 1][0] - 0.012)
                propre += [e, (max(f, e[0] + 0.02), 0, k, 0)]
        ev = propre
        # nuances : courbe écrite, plus une respiration sur les notes longues
        cc = []
        if v.cc or v.tenue:
            pas = 0.06
            T = np.arange(-PRE + 0.05, self.duree + QUEUE - 0.5, pas)
            x, s = self._temps
            U = np.interp(np.clip(T, 0, self.duree), s, x)
            base = np.array([v._cc(u) for u in U])
            if v.tenue:
                for t, d, *_ in {(n[0], n[1]) for n in notes}:
                    a, b = self.sec(t), self.sec(t + d)
                    if b - a > 0.9:
                        w = (T >= a) & (T < b)
                        ph = (T[w] - a) / (b - a)
                        base[w] = np.maximum(1, base[w] + 5.0 * (np.sin(np.pi * ph) - 0.55) / (1 + 0))
            der = None
            for tt, val in zip(T, base):
                q = int(max(1, min(127, round(val))))
                if q != der:
                    cc.append((tt, q))
                    der = q
        mid = mido.MidiFile(ticks_per_beat=960)
        tr = mido.MidiTrack()
        mid.tracks.append(tr)
        tr.append(mido.MetaMessage("set_tempo", tempo=500000, time=0))
        banque, prog = v.prog
        # un canal par correction de justesse
        corr = lambda k: next((c for a, b, c in v.faux if a <= k <= b), 0)
        cents = sorted({corr(e[2]) for e in ev}) if not v.percu else [0]
        canaux = {c: (9 if v.percu else i if i < 9 else i + 1) for i, c in enumerate(cents)}
        for c, can in canaux.items():
            if not v.percu:
                tr.append(mido.Message("control_change", channel=can, control=0, value=banque, time=0))
            tr.append(mido.Message("program_change", channel=can, program=prog, time=0))
            tr.append(mido.Message("control_change", channel=can, control=7, value=100, time=0))
            tr.append(mido.Message("control_change", channel=can, control=10, value=64, time=0))
            if c:
                tr.append(mido.Message("pitchwheel", channel=can, pitch=round(8192 * c / 200), time=0))
        tout = [(max(0, round((t + PRE) * TPS)), 1 + on, "n", k, vv) for t, on, k, vv in ev]
        tout += [(max(0, round((t + PRE) * TPS)), 0, "c", 11, q) for t, q in cc]
        tout.append((round((PRE + self.duree + QUEUE) * TPS), 9, "c", 119, 0))
        der = 0
        for tt, o, ty, a, b in sorted(tout):
            if ty == "c":
                for can in canaux.values():
                    tr.append(mido.Message("control_change", channel=can, control=a, value=b, time=tt - der))
                    der = tt
            else:
                can = canaux[corr(a) if not v.percu else 0]
                tr.append(mido.Message("note_on" if o == 2 else "note_off", channel=can, note=a, velocity=b if o == 2 else 0, time=tt - der))
                der = tt
        return mid


def hash_stable(s):
    return int(hashlib.md5(s.encode()).hexdigest()[:8], 16)


# ------------------------------------------------------------------ rendu
def fluidsynth():
    return next((OUTILS / "fluidsynth").rglob("fluidsynth.exe"))


def rendre_midi(mid, cle):
    """MIDI -> tableau (n, 2) float32 sans effet ; gardé dans rendus/cache tant que la partition ne change pas"""
    cache = RENDUS / "cache"
    cache.mkdir(parents=True, exist_ok=True)
    f = cache / f"{cle}.mid"
    mid.save(f)
    emp = hashlib.md5(f.read_bytes()).hexdigest()[:12]
    npy = cache / f"{cle}-{emp}.npy"
    if not npy.exists():
        for vieux in cache.glob(f"{cle}-*.npy"):
            if re.fullmatch(re.escape(cle) + r"-[0-9a-f]{12}\.npy", vieux.name):
                vieux.unlink()
        raw = cache / f"{cle}.raw"
        subprocess.run([str(fluidsynth()), "-ni", "-q", "-g", "0.4", "-r", str(SR), "-o", "synth.polyphony=512",
                        "-o", "synth.reverb.active=0", "-o", "synth.chorus.active=0", "-T", "raw", "-O", "float",
                        "-F", str(raw), str(SF2), str(f)], check=True, capture_output=True)
        a = np.fromfile(raw, dtype="<f4").reshape(-1, 2)
        raw.unlink()
        np.save(npy, a.astype(np.float16))
    return np.load(npy).astype(np.float32)


def replier(a, N):
    """timeline avec PRE secondes d'avance -> boucle circulaire de N échantillons"""
    p = round(PRE * SR)
    out = np.zeros((N, 2))
    idx = (np.arange(len(a)) - p) % N
    for c in range(2):
        out[:, c] = np.bincount(idx, weights=a[:, c], minlength=N)
    return out


# ------------------------------------------------------------------ mesures et filtres (domaine fréquentiel, circulaires)
def _biquad(b, a, f):
    z = np.exp(-2j * np.pi * f / SR)
    return (b[0] + b[1] * z + b[2] * z * z) / (a[0] + a[1] * z + a[2] * z * z)


def pond_k(f):
    """pondération K (ITU-R BS.1770)"""
    G, Q, fc = 3.999843853973347, 0.7071752369554196, 1681.974450955533
    A, K = 10 ** (G / 20), np.tan(np.pi * fc / SR)
    Vb = A ** 0.4996667741545416
    d = 1 + K / Q + K * K
    b1 = [(A + Vb * K / Q + K * K) / d, 2 * (K * K - A) / d, (A - Vb * K / Q + K * K) / d]
    a1 = [1, 2 * (K * K - 1) / d, (1 - K / Q + K * K) / d]
    Q, fc = 0.5003270373238773, 38.13547087602444
    K = np.tan(np.pi * fc / SR)
    d = 1 + K / Q + K * K
    return np.abs(_biquad(b1, a1, f) * _biquad([1, -2, 1], [1, 2 * (K * K - 1) / d, (1 - K / Q + K * K) / d], f))


def filtrer(x, gain):
    """filtre à phase nulle, circulaire ; gain = fonction(fréquences) -> amplitude"""
    X = np.fft.rfft(x, axis=0)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    g = gain(f)
    return np.fft.irfft(X * (g[:, None] if X.ndim == 2 else g), n=len(x), axis=0)


def lufs(x, detail=False):
    y = filtrer(x, pond_k)
    bloc, pas = int(0.4 * SR), int(0.1 * SR)
    e = np.concatenate([np.zeros((1, 2)), np.cumsum(y ** 2, axis=0)])
    deb = np.arange(0, len(y) - bloc, pas)
    p = ((e[deb + bloc] - e[deb]) / bloc).sum(1)
    L = -0.691 + 10 * np.log10(p + 1e-12)
    ok = L > -70
    if not ok.any():
        return (-99.0, L) if detail else -99.0
    seuil = -0.691 + 10 * np.log10(p[ok].mean()) - 10
    ok &= L > seuil
    g = -0.691 + 10 * np.log10(p[ok].mean())
    return (float(g), L) if detail else float(g)


FB = 50 * 2 ** (np.arange(25) / 3)          # 25 bandes d'un tiers d'octave, 50 Hz à 12,8 kHz
PAS_B = 4410                               # une mesure tous les dixièmes de seconde


def bandes(a):
    """énergie par tiers d'octave et par dixième de seconde (temps, bandes) : sert aux contrôles d'équilibre"""
    F, w = 8192, np.hanning(8192)
    f = np.fft.rfftfreq(F, 1 / SR)
    k = np.round(3 * np.log2(np.maximum(f, 1) / 50)).astype(int)
    M = np.zeros((len(f), len(FB)))
    ok = (k >= 0) & (k < len(FB))
    M[np.nonzero(ok)[0], k[ok]] = 1
    mono = np.concatenate([a, a[:F]]).astype(np.float64)
    out = []
    for d in range(0, len(a) - 1, PAS_B):
        s = np.abs(np.fft.rfft(mono[d:d + F] * w[:, None], axis=0)) ** 2
        out.append(s.sum(1) @ M)
    return np.array(out, dtype=np.float32)


def courbe_eq(eq):
    """eq : liste de ('hp', fc, ordre) ('lp', fc, ordre) ('cloche', fc, dB, largeur en octaves) ('etg', fc, dB) grave, ('eta', fc, dB) aigu"""
    def g(f):
        f = np.maximum(f, 1.0)
        out = np.ones_like(f)
        for e in eq:
            if e[0] == "hp":
                out *= 1 / np.sqrt(1 + (e[1] / f) ** (2 * e[2]))
            elif e[0] == "lp":
                out *= 1 / np.sqrt(1 + (f / e[1]) ** (2 * e[2]))
            elif e[0] == "cloche":
                out *= 10 ** (e[2] / 20 * np.exp(-0.5 * (np.log2(f / e[1]) / (e[3] / 2)) ** 2))
            elif e[0] == "etg":
                out *= 10 ** (e[2] / 20 / (1 + (f / e[1]) ** 2))
            elif e[0] == "eta":
                out *= 10 ** (e[2] / 20 / (1 + (e[1] / f) ** 2))
        return out
    return g


def salle(rt=2.2, graine=5):
    """réponse d'une crypte : 25 ms avant la salle, quelques premières réflexions, queue dense qui s'assombrit"""
    r = np.random.default_rng(graine)
    n = int(SR * rt * 1.6)
    t = np.arange(n) / SR
    f = np.fft.rfftfreq(n, 1 / SR)
    ir = np.zeros((n, 2))
    centres = [90, 180, 360, 720, 1440, 2880, 5760, 11520]
    rts = np.array([1.05, 1.15, 1.1, 1.0, 0.9, 0.7, 0.45, 0.25]) * rt
    gains = np.array([0.55, 0.8, 1.0, 1.0, 0.85, 0.6, 0.33, 0.12])
    for c in range(2):
        for fc, tr, g in zip(centres, rts, gains):
            b = np.fft.irfft(np.fft.rfft(r.standard_normal(n)) * np.exp(-0.5 * (np.log2(np.maximum(f, 1) / fc) / 0.42) ** 2), n=n)
            b /= b.std() + 1e-12
            ir[:, c] += g * b * 10 ** (-3 * t / tr)
        ir[:, c] *= 1 - np.exp(-t / 0.018)                        # montée douce de la queue
    pre = int(0.025 * SR)
    ir = np.concatenate([np.zeros((pre, 2)), ir])
    for k, (ms, g) in enumerate([(13, .5), (19, .42), (27, .36), (34, .3), (43, .26), (57, .2)]):
        amp = g * 9
        ir[int(ms * SR / 1000), k % 2] += amp
        ir[int((ms + 3.7) * SR / 1000), 1 - k % 2] += amp * 0.6
    return ir / np.sqrt((ir ** 2).sum(0).mean())


def convoluer(x, ir):
    N = len(x)
    p = np.zeros((N, 2))
    idx = np.arange(len(ir)) % N
    for c in range(2):
        p[:, c] = np.bincount(idx, weights=ir[:, c], minlength=N)
    return np.fft.irfft(np.fft.rfft(x, axis=0) * np.fft.rfft(p, axis=0), n=N, axis=0)


def compresser(x, seuil_db, taux, att=0.02, rel=0.25, plafond=None):
    """compression douce circulaire (deux tours de boucle, on garde le second) ; blocs de 64 échantillons"""
    B = 64
    n = len(x) // B
    niv = np.sqrt((x[: n * B].reshape(n, B, 2) ** 2).mean((1, 2)) + 1e-14)
    if plafond is not None:
        niv = np.abs(x[: n * B]).reshape(n, B, 2).max((1, 2)) + 1e-9
    L = 20 * np.log10(niv)
    red = np.minimum(0, (seuil_db - L) * (1 - 1 / taux))
    ka, kr = np.exp(-B / SR / att), np.exp(-B / SR / rel)
    g, out = 0.0, np.zeros(n)
    for tour in range(2):
        for i in range(n):
            c = red[i]
            k = ka if c < g else kr
            g = k * g + (1 - k) * c
            out[i] = g
    if plafond is not None:                                       # limiteur : réduction anticipée
        r = np.minimum.reduce([np.roll(red, -j) for j in range(0, 5)])
        out = np.minimum(out, r)
        out = np.convolve(np.concatenate([out[-8:], out, out[:8]]), np.ones(5) / 5, "same")[8:-8]
    xs = np.arange(n) * B + B / 2
    g = np.interp(np.arange(len(x)), np.concatenate([[xs[-1] - n * B], xs, [xs[0] + n * B]]), np.concatenate([[out[-1]], out, [out[0]]]))
    return x * 10 ** (g / 20)[:, None], float(out.min())


# ------------------------------------------------------------------ mixage
def mixer(m, bavard=True, garder_voix=False):
    """rend toutes les voix, les place dans la salle ; renvoie la boucle (N, 2) à -18 LUFS et les mesures par voix"""
    m._carte()
    sec, env = np.zeros((m.N, 2)), np.zeros((m.N, 2))
    infos, voix = {}, {}
    for v in m.voix:
        if not v.notes:
            continue
        a = replier(rendre_midi(m.midi(v), f"{m.nom}-{v.nom}"), m.N)
        mi, co = a.mean(1), (a[:, 0] - a[:, 1]) / 2 * v.largeur
        a = np.stack([mi + co, mi - co], 1)
        if v.eq:
            a = filtrer(a, courbe_eq(v.eq))
        brut = lufs(a)
        g = 10 ** ((v.niveau - brut) / 20)
        th = (v.pan + 1) * np.pi / 4
        a = a * g * np.array([np.cos(th), np.sin(th)]) * np.sqrt(2)
        infos[v.nom] = dict(brut=brut, niveau=v.niveau, crete=float(20 * np.log10(np.abs(a).max() + 1e-9)))
        sec += a * (1 - 0.35 * v.salle)
        env += a * v.salle
        if garder_voix:
            voix[v.nom] = bandes(a)
    ir = salle(m.rt)
    # la salle ne reçoit ni le fond du grave ni l'extrême aigu
    env = filtrer(env, courbe_eq([("hp", 160, 2), ("lp", 7000, 1)]))
    mix = sec + convoluer(env, ir) * 10 ** ((m.salle_db + 9) / 20) * 0.9
    mix = filtrer(mix, courbe_eq([("hp", 38, 3)] + getattr(m, "eq_finale", [])))
    mix *= 10 ** ((-18 - lufs(mix)) / 20)
    mix, red = compresser(mix, -19, 2.0, 0.03, 0.35)
    mix *= 10 ** ((-18 - lufs(mix)) / 20)
    crete = 20 * np.log10(np.abs(mix).max())
    lim = 0.0
    if crete > -2.5:
        mix, lim = compresser(mix, -2.8, 100, 0.001, 0.08, plafond=True)
        mix *= 10 ** ((-18 - lufs(mix)) / 20)
    if bavard:
        print(f"{m.nom} : {m.duree:.2f} s, compression max {red:.1f} dB, limiteur {lim:.1f} dB, crête {20 * np.log10(np.abs(mix).max()):.1f} dBFS")
    return (mix, infos, voix) if garder_voix else (mix, infos)


# ------------------------------------------------------------------ fichiers
def ecrire_wav(x, chemin):
    import wave
    r = np.random.default_rng(0)
    d = np.clip(x * 32767 + (r.random(x.shape) - r.random(x.shape)) * 0.5, -32768, 32767).round().astype("<i2")
    with wave.open(str(chemin), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(d.tobytes())


def lire(chemin, sr=SR):
    """décode n'importe quel fichier audio par ffmpeg (float, stéréo)"""
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", str(chemin), "-f", "f32le", "-ac", "2", "-ar", str(sr), "-"], check=True, capture_output=True)
    return np.frombuffer(r.stdout, dtype="<f4").reshape(-1, 2).astype(np.float64)
