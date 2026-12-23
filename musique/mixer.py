"""Rend un MIDI de Lunacrypt piste par piste avec FluidSynth, traite chaque groupe
(ampli et baffle pour les guitares, compression et égalisation pour la basse et la batterie), puis mixe.
Usage : python mixer.py boss.mid boss-mix.wav"""
import subprocess, sys, tempfile
from pathlib import Path
import mido, numpy as np, soundfile as sf
from pedalboard import (Pedalboard, Gain, HighpassFilter, LowpassFilter, PeakFilter, LowShelfFilter,
                        HighShelfFilter, Distortion, Compressor, Limiter, Reverb, Delay, NoiseGate, Chorus)

HOME = Path.home()
FS = next((HOME / "outils-musique" / "fluidsynth").rglob("fluidsynth.exe"))
SF2 = HOME / "outils-musique" / "soundfonts" / "MuseScore_General.sf2"
SR = 48000

def ampli(drive, voix_lead=False):
    """Guitare propre -> saturation -> baffle 4x12 simulé par égalisation."""
    return Pedalboard([
        HighpassFilter(110), PeakFilter(800, 4, 0.7),          # « tube screamer » : serre le grave, pousse les médiums
        Gain(8), Distortion(drive), Distortion(drive * 0.5),   # deux étages de gain
        NoiseGate(-55, ratio=8, release_ms=60),
        HighpassFilter(80), PeakFilter(120, 3, 1.0),           # baffle : grave serré
        PeakFilter(450, -5, 1.2),                              # creuse le carton
        PeakFilter(2400, 4 if not voix_lead else 6, 1.0),      # mordant
        LowpassFilter(6500 if not voix_lead else 7500),        # haut-parleur : coupe le grésillement
        Compressor(-16, 3, 5, 80), Gain(-18),
    ])

TRAIT = {
    "guitare_g": ampli(34), "guitare_d": ampli(34),
    "guitare_solo": Pedalboard([ampli(30, True), Delay(0.375, 0.25, 0.22), Reverb(0.5, wet_level=0.18, dry_level=0.9)]),
    "basse": Pedalboard([HighpassFilter(35), Compressor(-22, 5, 3, 80), LowShelfFilter(90, 3),
                         PeakFilter(700, 3, 1.0), Distortion(6), LowpassFilter(5000), Gain(-6)]),
    "batterie": Pedalboard([Compressor(-20, 4, 8, 100), LowShelfFilter(70, 5), PeakFilter(350, -4, 1.0),
                            PeakFilter(4500, 5, 0.8), HighShelfFilter(9000, 3), Reverb(0.25, wet_level=0.1, dry_level=1.0)]),
    "orchestre": Pedalboard([HighpassFilter(140), PeakFilter(300, -3, 0.8), Reverb(0.8, wet_level=0.25, dry_level=0.85)]),
}
# canal MIDI -> (groupe, programme forcé pour le rendu « propre », panoramique forcé)
GROUPES = {0: ("guitare_g", 27, 0), 1: ("guitare_d", 27, 127), 7: ("guitare_solo", 27, 64),
           2: ("basse", 34, 64), 9: ("batterie", None, 64)}
# niveau moyen visé (dB RMS, mesuré sur les passages joués) : guitares devant, comme en metal
CIBLE = {"guitare_g": -19, "guitare_d": -19, "guitare_solo": -18, "basse": -19, "batterie": -17, "orchestre": -21}

def piste_canal(tr):
    for m in tr:
        if hasattr(m, "channel"):
            return m.channel
    return None

def rendre(mid_src, canaux, prog, pan, wav):
    src = mido.MidiFile(mid_src)
    out = mido.MidiFile(ticks_per_beat=src.ticks_per_beat)
    out.tracks.append(src.tracks[0])
    for tr in src.tracks[1:]:
        c = piste_canal(tr)
        if c not in canaux:
            continue
        neuf = mido.MidiTrack()
        for m in tr:
            if m.type == "program_change" and prog is not None:
                m = m.copy(program=prog)
            if m.type == "control_change" and m.control == 10 and pan is not None:
                m = m.copy(value=pan)
            if m.type == "control_change" and m.control == 91:
                m = m.copy(value=0)          # réverbération ajoutée après, pas dans FluidSynth
            neuf.append(m)
        out.tracks.append(neuf)
    tmp = Path(tempfile.mkdtemp()) / "piste.mid"
    out.save(tmp)
    subprocess.run([str(FS), "-ni", "-q", "-g", "0.7", "-r", str(SR), "-o", "synth.reverb.active=0",
                    "-o", "synth.chorus.active=0", "-o", "synth.polyphony=512", "-F", str(wav), str(SF2), str(tmp)],
                   check=True, capture_output=True)
    a, _ = sf.read(wav, dtype="float32")
    return a

def main(mid, sortie):
    tous = {piste_canal(t) for t in mido.MidiFile(mid).tracks[1:]} - {None}
    orchestre = [c for c in tous if c not in GROUPES]
    pistes = {}
    with tempfile.TemporaryDirectory() as d:
        for c, (g, prog, pan) in GROUPES.items():
            if c in tous:
                pistes[g] = rendre(mid, {c}, prog, pan, Path(d) / f"{g}.wav")
        if orchestre:
            pistes["orchestre"] = rendre(mid, set(orchestre), None, None, Path(d) / "orch.wav")
    n = max(len(a) for a in pistes.values()) + SR * 2
    mix = np.zeros((n, 2), dtype="float32")
    for g, a in pistes.items():
        a = np.pad(a, ((0, n - len(a)), (0, 0)))
        traite = TRAIT[g](a.T.copy(), SR).T
        env = np.sqrt(np.mean(traite ** 2, axis=1))
        actif = traite[env > 1e-3]
        rms = np.sqrt(np.mean(actif ** 2)) if len(actif) else 1e-9
        gain = 10 ** ((CIBLE[g] - 20 * np.log10(rms)) / 20)
        print(f"{g:13s} RMS {20*np.log10(rms):6.1f} dB -> gain {20*np.log10(gain):+5.1f} dB")
        import os
        seuls = os.environ.get("SEULS")
        if seuls and g not in seuls.split(","):
            continue
        mix += traite * gain
    maitre = Pedalboard([HighpassFilter(30), Compressor(-14, 2.5, 15, 150), Limiter(-1.0, 120)])
    mix = maitre(mix.T.copy(), SR).T
    # coupe le silence final
    fin = np.nonzero(np.max(np.abs(mix), axis=1) > 1e-3)[0]
    mix = mix[: fin[-1] + SR // 2] if len(fin) else mix
    sf.write(sortie, mix, SR, subtype="PCM_24")
    print("écrit", sortie, f"{len(mix)/SR:.1f} s")

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
