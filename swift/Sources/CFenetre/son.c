#include "interne.h"
#include <mmsystem.h>
#include <math.h>

// Son : un fil dédié remplit 4 petits tampons et les donne à waveOut (≈ 40 ms en tout).
// Sans carte son, ou si elle est débranchée, le son est calculé puis jeté, et l'ouverture est retentée toutes les 3 s.

#define NB 4
#define IMAGES 448

static struct {
    HANDLE fil, arret, libre;              // libre : signalé par waveOut quand un tampon est joué
    HWAVEOUT sortie;
    WAVEHDR entetes[NB];
    int16_t tampons[NB][IMAGES * 2];
    float mel[IMAGES * 2];
    CFRemplir remplir;
    int frequence;
    float gain;                            // 0 en pause, 1 en jeu, avec un fondu d'un tampon
    volatile LONG pause, ouvert, erreur;
    volatile LONG64 blocs, manques;
    volatile float crete;
} S;

/// calcule un tampon dans S.mel
static void produire(void) {
    float cible = S.pause ? 0.0f : 1.0f;
    if (cible == 0 && S.gain == 0) { ZeroMemory(S.mel, sizeof S.mel); return; }   // en pause, le moteur est figé
    S.remplir(S.mel, IMAGES);
    float g = S.gain, pas = (cible - g) / IMAGES, crete = S.crete;
    for (int i = 0; i < IMAGES; i++) {
        g += pas;
        for (int c = 0; c < 2; c++) {
            float v = S.mel[2 * i + c] * g, a = fabsf(v);
            S.mel[2 * i + c] = v;
            if (a > crete) crete = a;
        }
    }
    S.gain = cible;
    S.crete = crete;
    S.blocs++;
}

static int ouvrir(void) {
    WAVEFORMATEX f = {0};
    f.wFormatTag = WAVE_FORMAT_PCM;
    f.nChannels = 2;
    f.nSamplesPerSec = (DWORD)S.frequence;
    f.wBitsPerSample = 16;
    f.nBlockAlign = 4;
    f.nAvgBytesPerSec = f.nSamplesPerSec * 4;
    MMRESULT r = waveOutOpen(&S.sortie, WAVE_MAPPER, &f, (DWORD_PTR)S.libre, 0, CALLBACK_EVENT);
    S.erreur = (LONG)r;
    if (r != MMSYSERR_NOERROR) { S.sortie = NULL; return 0; }
    for (int i = 0; i < NB; i++) {
        ZeroMemory(&S.entetes[i], sizeof(WAVEHDR));
        S.entetes[i].lpData = (LPSTR)S.tampons[i];
        S.entetes[i].dwBufferLength = sizeof S.tampons[i];
        r = waveOutPrepareHeader(S.sortie, &S.entetes[i], sizeof(WAVEHDR));
        if (r != MMSYSERR_NOERROR) { S.erreur = (LONG)r; return 0; }
    }
    return 1;
}

static void fermer(void) {
    S.ouvert = 0;
    if (!S.sortie) return;
    waveOutReset(S.sortie);
    for (int i = 0; i < NB; i++) if (S.entetes[i].dwFlags & WHDR_PREPARED) waveOutUnprepareHeader(S.sortie, &S.entetes[i], sizeof(WAVEHDR));
    waveOutClose(S.sortie);
    S.sortie = NULL;
}

/// joue jusqu'à l'arrêt demandé ou jusqu'à ce que la carte son disparaisse
static void jouer(void) {
    HANDLE attente[2] = { S.arret, S.libre };
    int premier = 1;
    S.ouvert = 1;
    for (;;) {
        int remplis = 0;
        for (int i = 0; i < NB; i++) {
            WAVEHDR *e = &S.entetes[i];
            if (e->dwFlags & WHDR_INQUEUE) continue;
            produire();
            for (int k = 0; k < IMAGES * 2; k++) {
                float v = S.mel[k];
                S.tampons[i][k] = (int16_t)((v > 1 ? 1 : v < -1 ? -1 : v) * 32767.0f);
            }
            MMRESULT r = waveOutWrite(S.sortie, e, sizeof(WAVEHDR));
            if (r != MMSYSERR_NOERROR) { S.erreur = (LONG)r; return; }
            remplis++;
        }
        if (remplis == NB && !premier) S.manques++;
        premier = 0;
        DWORD w = WaitForMultipleObjects(2, attente, FALSE, 1000);
        if (w != WAIT_OBJECT_0 + 1) return;   // arrêt, ou plus aucun tampon joué depuis une seconde
    }
}

/// pas de carte son : le temps du moteur avance quand même, pendant 3 s
static void jouerMuet(void) {
    double t0 = cf_temps(), duree = (double)IMAGES / S.frequence;
    for (int faits = 0; faits * duree < 3; ) {
        while (faits * duree < cf_temps() - t0) { produire(); faits++; }
        if (WaitForSingleObject(S.arret, 10) == WAIT_OBJECT_0) return;
    }
}

static DWORD WINAPI filSon(LPVOID rien) {
    (void)rien;
    SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_TIME_CRITICAL);
    while (WaitForSingleObject(S.arret, 0) != WAIT_OBJECT_0) {
        int ok = ouvrir();
        if (ok) jouer();
        fermer();
        if (WaitForSingleObject(S.arret, 0) != WAIT_OBJECT_0) jouerMuet();
    }
    return 0;
}

void cf_son_demarrer(CFRemplir remplir, int frequence) {
    if (S.fil || !remplir || frequence <= 0) return;
    S.remplir = remplir;
    S.frequence = frequence;
    S.arret = CreateEventW(NULL, TRUE, FALSE, NULL);
    S.libre = CreateEventW(NULL, FALSE, FALSE, NULL);
    if (S.arret && S.libre) S.fil = CreateThread(NULL, 0, filSon, NULL, 0, NULL);
}

void cf_son_pause(int pause) { S.pause = pause != 0; }

void cf_son_arreter(void) {
    if (!S.fil) return;
    SetEvent(S.arret);
    WaitForSingleObject(S.fil, 3000);
    CloseHandle(S.fil);
    S.fil = NULL;
}

void cf_son_etat(CFEtatSon *e) {
    e->ouvert = (int32_t)S.ouvert;
    e->erreur = (int32_t)S.erreur;
    e->blocs = S.blocs;
    e->manques = S.manques;
    e->crete = S.crete;
    e->latenceMs = S.frequence ? 1000.0 * NB * IMAGES / S.frequence : 0;
}
