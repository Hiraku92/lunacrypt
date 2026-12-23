"""Contrôle des musiques, sans oreilles : la partition d'abord, puis le fichier AAC décodé, comme l'app le lira.
    python controle.py                 (tout)
    python controle.py monde3 -v       (une piste, détail des frottements et des notes étrangères)
Références : monde1.mp4 et monde2.mp4 (Suno, déjà dans le jeu)."""
import re, subprocess, sys
from pathlib import Path
import numpy as np
from commun import *
from preparer import JEU, PARTITIONS, charger

BAVARD = "-v" in sys.argv


# ------------------------------------------------------------------ partition
def accord_a(m, t):
    for mes, g in m.accords:
        a = mes * m.u
        if a <= t < a + g[-1][1] + g[-1][2]:
            return g[_i(g, t - a)][0]
    return None


def _i(g, t):
    return next(i for i, (_, a, d) in enumerate(g) if a - 1e-9 <= t < a + d - 1e-9)


def lieu(m, t):
    return f"mes. {int(t // m.u)} temps {t % m.u / m.temps + 1:.2f}"


def partition_ok(m):
    m._carte()
    pb = 0
    # tessitures
    for v in m.voix:
        hors = [(t, k) for t, d, k, *_ in v.notes if not v.tess[0] <= k <= v.tess[1]]
        if hors and not v.percu:
            pb += len(hors)
            print(f"  HORS TESSITURE {v.nom} : " + ", ".join(f"{nom(k)} {lieu(m, t)}" for t, k in hors[:8]))
        dep = [t for t, d, *_ in v.notes if t < 0 or t + d > m.n + 1e-6]
        if dep:
            print(f"  DÉBORDE {v.nom} : {[lieu(m, t) for t in dep[:5]]}")
    # frottements : seconde mineure, septième majeure ou neuvième mineure tenues entre deux voix
    # une note qui tient peu (marimba, pizz) est comptée 0,35 s au plus
    L = []
    for v in m.voix:
        if v.percu or v.nom in ("cloches", "blocs"):
            continue
        for t, d, k, vel, art in v.notes:
            a, b = m.sec(t), m.sec(t + d)
            if v.nom.startswith(("pizz", "marimba", "xylophone", "celesta", "harpe", "clavecin", "glocken")):
                b = min(b, a + 0.35)
            if "." in art:
                b = min(b, a + 0.16)
            L.append((a, b, k, v.nom, t))
    L.sort()
    frot, actifs = [], []
    for x in L:
        actifs = [y for y in actifs if y[1] > x[0] + 0.02]
        for y in actifs:
            iv = abs(x[2] - y[2])
            if iv % 12 in (1, 11):
                dur = min(x[1], y[1]) - x[0]
                if dur >= 0.34:
                    acc = accord_a(m, x[4])
                    dans = acc is not None and x[2] % 12 in acc.pcs and y[2] % 12 in acc.pcs
                    raison = next((r for a, b, r in m.voulu if a <= x[4] < b), None)
                    frot.append((x[4], dur, x, y, iv, acc, dans, raison))
        actifs.append(x)
    # une note étrangère qui se résout par degré conjoint est une note de passage ou une appoggiature : normal
    voix = {v.nom: sorted((t, d, k) for t, d, k, *_ in v.notes) for v in m.voix}

    def resolue(x):
        fin = next(t + d for t, d, k in voix[x[3]] if t == x[4] and k == x[2])
        suite = [k for t, d, k in voix[x[3]] if abs(t - fin) < 0.02 or abs(t + m.n - fin) < 0.02]
        return any(1 <= abs(k - x[2]) <= 2 for k in suite)

    def melodique(f):
        t, dur, x, y, iv, acc = f[:6]
        etr = [z for z in (x, y) if acc and z[2] % 12 not in acc.pcs and z[2] % 12 != acc.basse]
        if iv == 1 and dur > 0.6:                                  # deux voix collées à un demi-ton : toujours à regarder
            return False
        return bool(etr) and all(resolue(z) for z in etr)

    mel = [f for f in frot if not f[6] and not f[7] and melodique(f)]
    durs = [f for f in frot if not f[6] and not f[7] and not melodique(f)]
    print(f"  frottements tenus (≥ 0,34 s) : {len(frot)}, dont {sum(1 for f in frot if f[6])} dans l'accord écrit, {len(mel)} notes de passage "
          f"ou appoggiatures résolues, {sum(1 for f in frot if f[7] and not f[6])} voulus, {len(durs)} à regarder")
    for t, dur, x, y, iv, acc, *_ in (durs if BAVARD else durs[:6]):
        print(f"    {lieu(m, t):22} {dur:4.2f} s  {y[3]} {nom(y[2])} / {x[3]} {nom(x[2])}  ({iv} demi-tons) sur {acc.texte if acc else '?'}")
    # notes longues étrangères à l'accord
    etr = []
    for v in m.voix:
        if v.percu or v.nom in ("cloches", "blocs"):
            continue
        for t, d, k, vel, art in v.notes:
            s = m.sec(t + d) - m.sec(t)
            if s >= 0.45:
                acc = [accord_a(m, t + q * d) for q in (0.02, 0.5, 0.98)]
                n = sum(1 for a in acc if a and k % 12 not in a.pcs and k % 12 != a.basse)
                if n >= 2:
                    etr.append((t, v.nom, k, s, acc[1].texte))
    print(f"  notes longues étrangères à l'accord : {len(etr)}")
    if BAVARD:
        for t, v, k, s, a in etr:
            print(f"    {lieu(m, t):22} {v} {nom(k)} {s:.2f} s sur {a}")
    # trous et recopies
    x = sorted((a, b) for a, b, *_ in L)
    fin, trous = x[0][0], []
    for a, b in x:
        if a - fin > 0.4:
            trous.append((round(fin, 2), round(a - fin, 2)))
        fin = max(fin, b)
    print(f"  trous de plus de 0,4 s dans la partition : {trous or 'aucun'}")
    mes = {}
    for v in m.voix:
        for t, d, k, vel, art in v.notes:
            mes.setdefault(int(t // m.u), []).append((v.nom, round(t % m.u, 3), k))
    dif = len({tuple(sorted(x)) for x in mes.values()})
    print(f"  mesures différentes : {dif} sur {m.mesures} ; {sum(len(v.notes) for v in m.voix)} notes, {len(m.voix)} voix")
    # quintes et octaves parallèles entre le chant et la basse, aux temps
    par = []
    for a, b, titre, chants in getattr(m, "chants", []):
        if chants[0].startswith(("celles", "contreb")) or titre in ("tempête",):      # le chant est à la basse
            continue
        prec = None
        for t in np.arange(a * m.u, b * m.u, m.temps):
            son = lambda noms: [k for v in m.voix if not v.percu and (noms is None or v.nom in noms) for x, d, k, *_ in v.notes if x - 1e-6 <= t < x + d - 1e-6]
            haut, bas = son(chants[:1]), son(None)
            if haut and bas:
                c = (max(haut), min(bas))
                if prec and c[0] != prec[0] and c[1] != prec[1] and c[0] - c[1] > 7:
                    i, j = (prec[0] - prec[1]) % 12, (c[0] - c[1]) % 12
                    if i == j and i in (0, 7) and (c[0] - prec[0]) * (c[1] - prec[1]) > 0:
                        par.append(f"{lieu(m, t)} {'octaves' if i == 0 else 'quintes'}")
                prec = c
            else:
                prec = None
    print(f"  quintes ou octaves parallèles chant / basse, d'un temps à l'autre : {len(par)} {par if par else ''}")
    return pb


# ------------------------------------------------------------------ équilibre des voix
def equilibre(m):
    f = RENDUS / f"{m.nom}-voix.npz"
    if not f.exists():
        return
    z = np.load(f)
    E = {k: z[k].astype(np.float64) for k in z.files}
    pk = pond_k(FB) ** 2
    tot = sum(E.values())
    groupes = {}
    for v in m.voix:
        if v.nom in E:
            groupes.setdefault(v.groupe, []).append(E[v.nom])
    ref = (tot @ pk).mean()
    print("  part de chaque groupe (dB sous le total) : " + ", ".join(
        f"{g} {10 * np.log10((sum(L) @ pk).mean() / ref):.1f}" for g, L in sorted(groupes.items(), key=lambda x: -(sum(x[1]) @ pk).mean())))
    # le chant s'entend-il ? pour chaque section : écart de niveau, et bandes (300 Hz - 6 kHz) où il passe devant le reste
    for a, b, titre, chants in getattr(m, "chants", []):
        i, j = int(m.sec(a * m.u) * 10), int(m.sec(b * m.u - 1e-6) * 10)
        ch = sum(E[c][i:j] for c in chants)
        re_ = tot[i:j] - ch
        act = (ch @ pk) > 0.05 * (ch @ pk).max()
        w = (FB > 280) & (FB < 6500)
        d = 10 * np.log10((ch[act] + 1e-9) / (re_[act] + 1e-9))
        devant = np.median((d[:, w] > 0).sum(1))
        niv = 10 * np.log10((ch[act] @ pk).mean() / (re_[act] @ pk).mean())
        s = 10 * np.log10((tot[i:j] @ pk).mean() / ref)
        alerte = "  << couvert" if niv < -5.5 or devant < 3 else ""
        print(f"    {titre:26} section {s:+5.1f} dB ; chant ({'+'.join(chants)}) {niv:+5.1f} dB contre le reste, devant dans {devant:.0f} bandes sur {w.sum()}{alerte}")


# ------------------------------------------------------------------ fichier livré
def ebu(chemin):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", str(chemin), "-af", "ebur128=peak=true:framelog=quiet", "-f", "null", "-"],
                       capture_output=True, text=True, encoding="utf-8", errors="replace").stderr
    g = lambda c: float(re.findall(c, r)[-1])
    return g(r"I:\s+(-?[\d.]+) LUFS"), g(r"LRA:\s+(-?[\d.]+) LU"), g(r"Peak:\s+(-?[\d.]+) dBFS")


def fichier(n, m=None):
    mp4 = JEU / f"{n}.mp4"
    x = lire(mp4)
    I, lra, tp = ebu(mp4)
    pistes = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_name,sample_rate,channels,initial_padding,duration_ts",
                             "-of", "csv=p=0", str(mp4)], capture_output=True, text=True).stdout.strip()
    print(f"  {mp4.stat().st_size / 1e6:.2f} Mo, {len(x) / SR:.2f} s ({pistes}) ; {I:.1f} LUFS, crête vraie {tp:.1f} dBTP, plage {lra:.1f} LU")
    S = np.abs(np.fft.rfft(x.mean(1))) ** 2
    f = np.fft.rfftfreq(len(x), 1 / SR)
    b = lambda a, c: 10 * np.log10(S[(f >= a) & (f < c)].sum() / S.sum())
    hp = filtrer(x, courbe_eq([("hp", 350, 2)]))
    print(f"  bandes : grave <200 {b(20, 200):.1f}, bas-médium 200-600 {b(200, 600):.1f}, médium 600-2500 {b(600, 2500):.1f}, "
          f"présence 2,5-6k {b(2500, 6000):.1f}, aigu >6k {b(6000, 20000):.1f} dB ; perte sur haut-parleur d'iPhone {lufs(hp) - lufs(x):.1f} LU")
    g, L = lufs(x, detail=True)
    creux = [(round(i / 10, 1), round(float(v), 1)) for i, v in enumerate(L) if v < I - 14]
    print(f"  niveau sur 0,4 s : de {np.percentile(L, 1):.1f} à {L.max():.1f} LUFS ; trous (14 LU sous la moyenne) : {creux[:4] or 'aucun'}")
    # raccord : on met la boucle bout à bout et on compare l'endroit du raccord au reste du morceau
    N = len(x)
    y = np.concatenate([x[-SR:], x[:SR]])
    niv = lambda a: 10 * np.log10((a ** 2).mean() + 1e-12)
    d2 = np.abs(np.diff(x, 2, axis=0)).max(1)
    saut = np.abs(np.diff(np.concatenate([x[-3:], x[:3]]), 2, axis=0)).max()
    rang = (d2 < saut).mean() * 100
    # silence d'amorce ou de fin : niveau des 1024 premiers et derniers échantillons
    print(f"  raccord : fin {niv(x[-SR // 5:]):.1f} dB, début {niv(x[:SR // 5]):.1f} dB (0,2 s) ; 23 ms avant/après {niv(x[-1024:]):.1f} / {niv(x[:1024]):.1f} dB ; "
          f"saut au raccord {saut:.4f} (centile {rang:.0f} du morceau)", end="")
    # clic : énergie au-dessus de 9 kHz sur 6 ms au raccord, comparée à tout le morceau
    hf = filtrer(np.concatenate([x[-3 * SR:], x[:3 * SR]]), courbe_eq([("hp", 9000, 4)]))
    e = (hf[: len(hf) // 256 * 256].reshape(-1, 256, 2) ** 2).mean((1, 2))
    c = e[(3 * SR) // 256 - 1:(3 * SR) // 256 + 2].max()
    print(f" ; aigu bref au raccord : centile {100 * (e < c).mean():.0f} des 6 s autour")
    if m is not None:                                              # un raccord tombe sur un premier temps : on le compare aux autres
        tout = filtrer(x, courbe_eq([("hp", 9000, 4)]))
        val = []
        for k in range(m.mesures):
            i = (np.arange(-1400, 1100) + int(m.sec(k * m.u) * SR)) % N
            val.append((tout[i] ** 2)[: 2500 // 250 * 250].reshape(-1, 250, 2).mean((1, 2)).max())
        val = 10 * np.log10(np.array(val) + 1e-12)
        print(f"  premiers temps : aigu bref au raccord {val[0]:.1f} dB, autres premiers temps de {np.percentile(val, 10):.1f} à {val.max():.1f} dB (médiane {np.median(val):.1f})")
        harmonie(x, m)
    mono = np.repeat(x.mean(1, keepdims=True), 2, 1)
    print(f"  écoute en mono : {lufs(mono) - lufs(x):+.1f} LU")
    wav = RENDUS / f"{n}.wav"
    if wav.exists():
        w = lire(wav)
        if len(w) != N:
            print(f"  LONGUEUR DIFFÉRENTE : décodé {N}, partition {len(w)}")
        k = min(N, len(w))
        # décalage éventuel : corrélation autour de zéro
        a, bb = x[SR:SR * 9].mean(1), w[SR:SR * 9].mean(1)
        cc = np.fft.irfft(np.fft.rfft(a) * np.conj(np.fft.rfft(bb)))
        dec = int(cc.argmax())
        dec = dec - len(a) if dec > len(a) // 2 else dec
        er = x[:k] - w[:k]
        bl = (er[: k // 1024 * 1024].reshape(-1, 1024, 2) ** 2).mean((1, 2))
        ref = 10 * np.log10(np.median(bl))
        print(f"  AAC décodé contre l'original : décalage {dec} échantillon(s), bruit de codage {ref:.1f} dB en général, "
              f"{10 * np.log10(bl[0] + 1e-12):.1f} dB sur la 1re trame, {10 * np.log10(bl[-1] + 1e-12):.1f} dB sur la dernière")
    return x


def harmonie(x, m):
    """le son obtenu correspond-il aux accords écrits ? part de l'énergie (55 Hz à 2 kHz) sur les notes de chaque accord"""
    F = 16384
    f = np.fft.rfftfreq(F, 1 / SR)
    ok = (f > 55) & (f < 2000)
    pc = np.round(12 * np.log2(f[ok] / 440) + 69).astype(int) % 12
    L = []
    for mes, g in m.accords:
        for acc, t, d in g:
            a, b = m.sec(mes * m.u + t), m.sec(min(m.n, mes * m.u + t + d) - 1e-6)
            seg = x[int((a + 0.08) * SR): int(b * SR)].mean(1)
            e = np.zeros(12)
            for i in range(0, max(1, len(seg) - F // 2), F // 2):
                y = seg[i:i + F]
                np.add.at(e, pc, np.abs(np.fft.rfft(y * np.hanning(len(y)), F))[ok] ** 2)
            part = e[sorted(set(acc.pcs) | {acc.basse})].sum() / e.sum()
            L.append((part, lieu(m, mes * m.u + t), acc.texte, nom(60 + int(np.argmax([0 if k in acc.pcs or k == acc.basse else e[k] for k in range(12)])))[:-1]))
    L.sort()
    print(f"  harmonie entendue : {100 * np.median([l[0] for l in L]):.0f} % de l'énergie sur les notes de l'accord (médiane) ; les plus troubles : "
          + ", ".join(f"{l[1]} {l[2]} {100 * l[0]:.0f} % ({l[3]})" for l in L[:5]))


def spectrogramme(n, sections=()):
    """image : temps en abscisse, fréquence logarithmique de 40 Hz à 14 kHz ; lignes à 100, 200, 500, 1k, 2k, 5k, 10k ;
    traits verticaux au début de chaque section"""
    x = lire(JEU / f"{n}.mp4").mean(1)
    L, H, F = 1500, 620, 8192
    f = np.exp(np.linspace(np.log(14000), np.log(40), H))
    im = np.zeros((H, L))
    w = np.hanning(F)
    y = np.concatenate([x[-F // 2:], x, x[:F]])
    for i in range(L):
        d = int(i * len(x) / L)
        s = np.abs(np.fft.rfft(y[d:d + F] * w)) / F * 4
        im[:, i] = 20 * np.log10(np.interp(f * F / SR, np.arange(len(s)), s) + 1e-7)
    v = np.clip((im + 95) / 75, 0, 1)
    pal = np.array([[0, 0, 4], [40, 17, 90], [114, 31, 129], [183, 55, 121], [241, 96, 93], [254, 176, 120], [252, 253, 191]], float)
    rgb = np.stack([np.interp(v, np.linspace(0, 1, 7), pal[:, c]) for c in range(3)], 2)
    for k in (100, 200, 500, 1000, 2000, 5000, 10000):
        rgb[np.abs(f - k).argmin()] = rgb[np.abs(f - k).argmin()] * 0.6 + 60
    for t in sections:
        c = min(L - 1, int(t / (len(x) / SR) * L))
        rgb[:, c] = [120, 220, 255]
    out = RENDUS / f"spectre-{n}.png"
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{L}x{H}", "-i", "-", str(out)],
                   input=rgb.clip(0, 255).astype(np.uint8).tobytes(), check=True)
    return out


if __name__ == "__main__":
    voulues = [a for a in sys.argv[1:] if not a.startswith("-")] or ["monde1", "monde2", "accueil"] + PARTITIONS
    for n in voulues:
        print(f"=== {n}")
        sections = ()
        if n in PARTITIONS:
            m = charger(n)
            print(f"  « {m.titre} », {m.duree:.2f} s, {m.mesures} mesures")
            partition_ok(m)
            equilibre(m)
            sections = [m.sec(c[0] * m.u) for c in getattr(m, "chants", [])]
        if (JEU / f"{n}.mp4").exists():
            fichier(n, m if n in PARTITIONS else None)
            if "-s" in sys.argv or len(voulues) > 1:
                print("  spectrogramme :", spectrogramme(n, sections))
