"""Refait les musiques du jeu : partitions -> FluidSynth voix par voix -> mixage circulaire -> AAC.
    python preparer.py                (toutes)
    python preparer.py monde4 boss    (celles-là)
    python preparer.py boss --cache   (garde rendus/cache, environ 500 Mo par piste : seules les voix modifiées sont rejouées ensuite)
Les .mp4 ont exactement la structure de monde1.mp4 : AAC 160k, 44,1 kHz, une trame d'amorce (1024 échantillons) déclarée dans
la liste d'édition et retirée par AVAudioFile et decodeAudioData. Deux précautions en plus :
- la longueur est un multiple de 1024, donc aucune trame finale à moitié vide ;
- on encode la boucle précédée de sa propre fin et suivie de son début, puis on ne garde que les trames de la boucle : au
  raccord, le codeur « connaît » la musique d'avant et d'après, sans bruit de codage ni silence dans la trame d'amorce."""
import importlib, shutil, subprocess, sys
from pathlib import Path
import numpy as np
from commun import *

JEU = ICI.parent / "jeu" / "musique"
SOURCE = ICI.parent / "maquette" / "musique-source"
PARTITIONS = ["monde3", "monde4", "monde5", "monde6", "boss"]
MODULES = {"boss": "boss_commun"}                    # boss.py et boss_orchestre.py sont les anciens essais du 30/11
DEBIT = "160k"


def charger(n):
    return importlib.import_module(MODULES.get(n, n)).partition()


def aac(x, mp4):
    """x : boucle (N, 2), N multiple de 1024"""
    T, AVANT, APRES = 1024, 16, 6
    N = len(x)
    assert N % T == 0
    long = RENDUS / "aac-long.wav"
    ecrire_wav(np.concatenate([x[-AVANT * T:], x, x[:APRES * T]]), long)
    adts = subprocess.run(["ffmpeg", "-v", "error", "-i", str(long), "-c:a", "aac", "-b:a", DEBIT, "-f", "adts", "-"], check=True, capture_output=True).stdout
    long.unlink()
    trames, i = [], 0
    while i + 7 <= len(adts):
        n = ((adts[i + 3] & 3) << 11) | (adts[i + 4] << 3) | (adts[i + 5] >> 5)
        trames.append(adts[i:i + n])
        i += n
    # la trame j se décode sur les échantillons (j-1)*T à j*T : l'amorce est la trame AVANT, la boucle suit
    # (le lecteur ADTS de ffmpeg compte en 1/28 224 000 s : 640 unités par échantillon)
    brut = RENDUS / "aac-boucle.aac"
    brut.write_bytes(b"".join(trames[AVANT: AVANT + 1 + N // T]))
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "aac", "-i", str(brut), "-c:a", "copy", "-bsf:a", f"aac_adtstoasc,setts=pts=PTS-{T * 640}:dts=DTS-{T * 640}",
                    "-map_metadata", "-1", "-movflags", "+faststart", str(mp4)], check=True)
    brut.unlink()


def preparer(m, bavard=True):
    RENDUS.mkdir(exist_ok=True)
    mix, infos, voix = mixer(m, bavard, garder_voix=True)
    np.savez_compressed(RENDUS / f"{m.nom}-voix.npz", **voix)          # énergie par bande de chaque voix, pour controle.py
    ecrire_wav(mix, RENDUS / f"{m.nom}.wav")
    JEU.mkdir(parents=True, exist_ok=True)
    aac(mix, JEU / f"{m.nom}.mp4")
    return mix, infos


def accueil():
    """la valse validée le 30/11, telle quelle : 4 mesures d'orgue puis 16 mesures, 60 mesures-noires à 72 (50 s) ;
    seule la résonance après la dernière mesure est repliée sur le début, et le niveau passe à -18 LUFS (gain fixe)"""
    src = SOURCE / "accueil-valide.flac"
    if not src.exists():
        subprocess.run(["ffmpeg", "-v", "error", "-i", str(ICI / "accueil-fluid.wav"), "-c:a", "flac", str(src)], check=True)
    a = lire(src)
    N = round(60 * 60 / 72 * SR)                       # 20 mesures de 3 noires
    x = np.zeros((N, 2))
    for i in range(0, len(a), N):
        x[: len(a[i:i + N])] += a[i:i + N]
    # longueur ramenée au multiple de 1024 le plus proche (0,02 %, un quart de centième de ton : inaudible)
    M = round(N / 1024) * 1024
    X = np.fft.rfft(x, axis=0)
    x = np.fft.irfft(X[: M // 2 + 1], n=M, axis=0) * M / N
    N = M
    x *= 10 ** ((-18 - lufs(x)) / 20)
    RENDUS.mkdir(exist_ok=True)
    ecrire_wav(x, RENDUS / "accueil.wav")
    aac(x, JEU / "accueil.mp4")
    print(f"accueil : {N / SR:.2f} s, crête {20 * np.log10(np.abs(x).max()):.1f} dBFS")


if __name__ == "__main__":
    voulues = [a for a in sys.argv[1:] if a != "--cache"] or ["accueil"] + PARTITIONS
    for n in voulues:
        accueil() if n == "accueil" else preparer(charger(n))
    if "--cache" not in sys.argv:
        shutil.rmtree(RENDUS / "cache", ignore_errors=True)
