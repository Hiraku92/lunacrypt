"""Boss orchestral + guitares électriques passées dans un vrai modèle d'ampli (Neural Amp Modeler).
Lancer avec ~/outils-musique/nam-env/Scripts/python.exe
Usage : python mixer_nam.py boss_orchestre_guitares.mid sortie_prefixe"""
import json, subprocess, sys, tempfile
from pathlib import Path
import mido, numpy as np, soundfile as sf, torch
from nam.models.wavenet import WaveNet
from pedalboard import (Pedalboard, HighpassFilter, LowpassFilter, PeakFilter, Compressor, Limiter, Reverb,
                        NoiseGate, Gain, Distortion)

HOME = Path.home()
FS = next((HOME / "outils-musique" / "fluidsynth").rglob("fluidsynth.exe"))
SF2 = HOME / "outils-musique" / "soundfonts" / "MuseScore_General.sf2"
AMPLI = HOME / "outils-musique" / "nam" / "plugin-model.nam"     # Omega Ampworks Obsidian, hi gain
SR = 48000
GUIT = {11: "g", 12: "d"}

def canal(tr):
    return next((m.channel for m in tr if hasattr(m, "channel")), None)

def rendre(mid, garder, reverb, wav):
    src = mido.MidiFile(mid)
    out = mido.MidiFile(ticks_per_beat=src.ticks_per_beat)
    out.tracks.append(src.tracks[0])
    for tr in src.tracks[1:]:
        if canal(tr) in garder:
            out.tracks.append(tr)
    tmp = Path(tempfile.mkdtemp()) / "p.mid"
    out.save(tmp)
    opts = ["-o", "synth.reverb.room-size=0.85", "-o", "synth.reverb.damp=0.3", "-o", "synth.reverb.level=0.65"] if reverb \
        else ["-o", "synth.reverb.active=0", "-o", "synth.chorus.active=0"]
    subprocess.run([str(FS), "-ni", "-q", "-g", "0.5", "-r", str(SR), "-o", "synth.polyphony=512", *opts,
                    "-F", str(wav), str(SF2), str(tmp)], check=True, capture_output=True)
    a, _ = sf.read(wav, dtype="float32")
    return a

_d = json.loads(AMPLI.read_text())
_c = _d["config"]
modele = WaveNet(layers_configs=_c["layers"], head_config=_c["head"], head_scale=_c["head_scale"], sample_rate=_d.get("sample_rate"))
modele.import_weights(_d["weights"])
modele.eval()

def ampli_nam(di):
    """di : mono. Niveau d'une vraie guitare branchée (crêtes vers -8 dBFS), puis l'ampli."""
    di = Pedalboard([HighpassFilter(90), PeakFilter(900, 3, 0.8)])(di[None, :], SR)[0]   # petit boost type overdrive devant l'ampli
    di = di / (np.max(np.abs(di)) + 1e-9) * 10 ** (-8 / 20)
    with torch.no_grad():
        y = modele(torch.from_numpy(di.astype(np.float32))).numpy()
    baffle = Pedalboard([NoiseGate(-50, ratio=10, release_ms=50), HighpassFilter(80), PeakFilter(110, 3, 1.0),
                         PeakFilter(500, -4, 1.0), PeakFilter(2800, 3, 1.2), LowpassFilter(5800), Compressor(-18, 3, 5, 80)])
    return baffle(y[None, :].astype(np.float32), SR)[0]

def rms_actif(a):
    env = np.sqrt(np.mean(a ** 2, axis=1)) if a.ndim == 2 else np.abs(a)
    act = a[env > 1e-3]
    return np.sqrt(np.mean(act ** 2)) if len(act) else 1e-9

def main(mid, prefixe):
    tous = {canal(t) for t in mido.MidiFile(mid).tracks[1:]} - {None}
    with tempfile.TemporaryDirectory() as d:
        orch = rendre(mid, tous - set(GUIT), True, Path(d) / "o.wav")
        guit = {}
        for c, cote in GUIT.items():
            a = rendre(mid, {c}, False, Path(d) / f"{cote}.wav")
            guit[cote] = ampli_nam(a.mean(axis=1))
            print("guitare", cote, "ok", flush=True)
    n = max(len(orch), *(len(g) for g in guit.values())) + SR
    orch = np.pad(orch, ((0, n - len(orch)), (0, 0)))
    st = np.zeros((n, 2), dtype=np.float32)
    st[: len(guit["g"]), 0] += guit["g"]
    st[: len(guit["d"]), 1] += guit["d"]
    st = Pedalboard([Reverb(0.3, wet_level=0.08, dry_level=1.0, width=0.6)])(st.T.copy(), SR).T
    o_rms, g_rms = rms_actif(orch), rms_actif(st)
    for nom, ecart in (("soutien", -5.0), ("equilibre", -2.0)):
        g = 10 ** ((20 * np.log10(o_rms) + ecart - 20 * np.log10(g_rms)) / 20)
        mix = orch + st * g
        mix = Pedalboard([HighpassFilter(30), Compressor(-16, 2.5, 15, 150), Limiter(-1.0, 120)])(mix.T.copy(), SR).T
        fin = np.nonzero(np.max(np.abs(mix), axis=1) > 1e-3)[0]
        mix = mix[: fin[-1] + SR // 2]
        sortie = f"{prefixe}-{nom}.wav"
        sf.write(sortie, mix, SR, subtype="PCM_24")
        print("écrit", sortie, f"{len(mix)/SR:.1f} s", flush=True)
    seul = st[: 20 * SR] / (np.max(np.abs(st[: 20 * SR])) + 1e-9) * 0.8
    sf.write(f"{prefixe}-guitares-seules.wav", seul, SR, subtype="PCM_24")

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
