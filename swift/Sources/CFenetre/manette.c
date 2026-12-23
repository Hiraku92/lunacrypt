#include "interne.h"
#include <xinput.h>
#include <math.h>

// Manettes Xbox et compatibles (XInput). La DLL est chargée à la main : le jeu marche aussi sans elle.

typedef DWORD (WINAPI *LireEtat)(DWORD, XINPUT_STATE *);

static LireEtat charger(void) {
    static const wchar_t *const noms[] = { L"xinput1_4.dll", L"xinput1_3.dll", L"xinput9_1_0.dll" };
    for (int i = 0; i < 3; i++) {
        HMODULE m = LoadLibraryExW(noms[i], NULL, LOAD_LIBRARY_SEARCH_SYSTEM32);
        LireEtat f = m ? (LireEtat)(void *)GetProcAddress(m, "XInputGetState") : NULL;
        if (f) return f;
    }
    return NULL;
}

void cf_manette(CFManette *m) {
    static LireEtat lire;
    static int essaye;
    static double prochain[4];             // une prise vide est lente à lire : une fois toutes les 2 s seulement
    ZeroMemory(m, sizeof *m);
    if (!essaye) { essaye = 1; lire = charger(); }
    if (!lire) return;
    double t = cf_temps(), meilleur = 0;
    for (DWORD i = 0; i < 4; i++) {
        XINPUT_STATE e;
        if (t < prochain[i]) continue;
        ZeroMemory(&e, sizeof e);
        if (lire(i, &e) != ERROR_SUCCESS) { prochain[i] = t + 2 + 0.1 * i; continue; }
        m->branchees++;
        // toutes les manettes pilotent le héros : le stick le plus poussé l'emporte
        double x = e.Gamepad.sThumbLX / 32767.0, y = -e.Gamepad.sThumbLY / 32767.0, l = sqrt(x * x + y * y);
        const double morte = 0.25;
        if (l > morte) {
            double k = (l > 1 ? 1 : (l - morte) / (1 - morte));
            if (k > meilleur) { meilleur = k; m->x = x / l * k; m->y = y / l * k; }
        }
        WORD b = e.Gamepad.wButtons;
        if (b & XINPUT_GAMEPAD_DPAD_UP) m->boutons |= CF_HAUT;
        if (b & XINPUT_GAMEPAD_DPAD_DOWN) m->boutons |= CF_BAS;
        if (b & XINPUT_GAMEPAD_DPAD_LEFT) m->boutons |= CF_GAUCHE;
        if (b & XINPUT_GAMEPAD_DPAD_RIGHT) m->boutons |= CF_DROITE;
        if (b & XINPUT_GAMEPAD_A) m->boutons |= CF_A;
        if (b & XINPUT_GAMEPAD_B) m->boutons |= CF_B;
        if (b & XINPUT_GAMEPAD_X) m->boutons |= CF_X;
        if (b & XINPUT_GAMEPAD_Y) m->boutons |= CF_Y;
        if (b & XINPUT_GAMEPAD_START) m->boutons |= CF_START;
        if (e.Gamepad.bRightTrigger > 80) m->boutons |= CF_RT;
    }
}
