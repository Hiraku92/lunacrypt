#include "interne.h"
#include <psapi.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

wchar_t *cf_large(const char *utf8) {
    int n = MultiByteToWideChar(CP_UTF8, 0, utf8 ? utf8 : "", -1, NULL, 0);
    wchar_t *l = calloc((size_t)n + 1, sizeof *l);
    if (l) MultiByteToWideChar(CP_UTF8, 0, utf8 ? utf8 : "", -1, l, n);
    return l;
}

void cf_utf8(const wchar_t *large, char *tampon, int taille) {
    if (taille <= 0) return;
    tampon[0] = 0;
    if (!WideCharToMultiByte(CP_UTF8, 0, large, -1, tampon, taille, NULL, NULL)) tampon[0] = 0;
}

void cf_langue(char *tampon, int taille) {
    wchar_t nom[LOCALE_NAME_MAX_LENGTH] = L"fr-FR";
    LCIDToLocaleName(GetUserDefaultUILanguage(), nom, LOCALE_NAME_MAX_LENGTH, 0);
    cf_utf8(nom, tampon, taille);
}

void cf_dossier_programme(char *tampon, int taille) {
    static wchar_t chemin[32768];
    GetModuleFileNameW(NULL, chemin, 32767);
    wchar_t *barre = wcsrchr(chemin, L'\\');
    if (barre) *barre = 0;
    cf_utf8(chemin, tampon, taille);
}

int cf_presse_papiers(const char *texte) {
    wchar_t *l = cf_large(texte);
    int fait = 0;
    if (!l) return 0;
    size_t n = (wcslen(l) + 1) * sizeof *l;
    HGLOBAL bloc = GlobalAlloc(GMEM_MOVEABLE, n);
    void *p = bloc ? GlobalLock(bloc) : NULL;
    if (p) {
        memcpy(p, l, n);
        GlobalUnlock(bloc);
        if (OpenClipboard(cf_fenetre())) {
            EmptyClipboard();
            fait = SetClipboardData(CF_UNICODETEXT, bloc) != NULL;   // Windows devient propriétaire du bloc
            CloseClipboard();
        }
    }
    if (bloc && !fait) GlobalFree(bloc);
    free(l);
    return fait;
}

int cf_ecrire_fichier(const char *chemin, const void *octets, size_t taille) {
    wchar_t *cible = cf_large(chemin), *voisin = NULL;
    int fait = 0;
    if (!cible) return 0;
    size_t n = wcslen(cible) + 8;
    voisin = calloc(n, sizeof *voisin);
    if (voisin) {
        swprintf_s(voisin, n, L"%ls.tmp", cible);
        HANDLE f = CreateFileW(voisin, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
        if (f != INVALID_HANDLE_VALUE) {
            DWORD ecrits = 0;
            int ok = WriteFile(f, octets, (DWORD)taille, &ecrits, NULL) && ecrits == taille && FlushFileBuffers(f);
            CloseHandle(f);
            fait = ok && MoveFileExW(voisin, cible, MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH);
            if (!fait) DeleteFileW(voisin);
        }
    }
    free(voisin);
    free(cible);
    return fait;
}

void cf_message(const char *titre, const char *texte) {
    wchar_t *a = cf_large(titre), *b = cf_large(texte);
    if (a && b) MessageBoxW(cf_fenetre(), b, a, MB_OK | MB_ICONERROR);
    free(a);
    free(b);
}

int cf_instance_unique(void) {
    SetLastError(0);
    CreateMutexW(NULL, FALSE, L"LunacryptPC");   // gardé jusqu'à la fin du programme
    if (GetLastError() != ERROR_ALREADY_EXISTS) return 1;
    HWND h = FindWindowW(L"LunacryptFenetre", NULL);
    if (h) {
        if (IsIconic(h)) ShowWindow(h, SW_RESTORE);
        SetForegroundWindow(h);
    }
    return 0;
}

// ------------------------------------------------------------------ plantage : une ligne utile plutôt qu'une disparition muette
static wchar_t *journalPlantage;

static LONG WINAPI surPlantage(EXCEPTION_POINTERS *e) {
    HMODULE m = NULL;
    wchar_t nom[MAX_PATH] = L"?";
    void *adresse = e->ExceptionRecord->ExceptionAddress;
    if (GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCWSTR)adresse, &m))
        GetModuleFileNameW(m, nom, MAX_PATH);
    const wchar_t *court = wcsrchr(nom, L'\\');
    char ligne[600];
    int n = snprintf(ligne, sizeof ligne, "Lunacrypt : arret inattendu, code %08lX dans %ls + 0x%llX\r\n",
                     e->ExceptionRecord->ExceptionCode, court ? court + 1 : nom,
                     (unsigned long long)((char *)adresse - (char *)m));
    HANDLE f = CreateFileW(journalPlantage, FILE_APPEND_DATA, FILE_SHARE_READ, NULL, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
    if (f != INVALID_HANDLE_VALUE && n > 0) {
        DWORD ecrits;
        WriteFile(f, ligne, (DWORD)(n < (int)sizeof ligne ? n : (int)sizeof ligne - 1), &ecrits, NULL);
        CloseHandle(f);
    }
    return EXCEPTION_CONTINUE_SEARCH;
}

void cf_journal_plantage(const char *chemin) {
    free(journalPlantage);
    journalPlantage = cf_large(chemin);
    if (journalPlantage) SetUnhandledExceptionFilter(surPlantage);
}

// ------------------------------------------------------------------ essais automatiques
double cf_memoire(void) {
    PROCESS_MEMORY_COUNTERS c = { .cb = sizeof c };
    return K32GetProcessMemoryInfo(GetCurrentProcess(), &c, sizeof c) ? (double)c.WorkingSetSize / 1048576 : 0;
}

void cf_modules(void (*ligne)(const char *chemin)) {
    static HMODULE modules[1024];
    DWORD octets = 0;
    wchar_t windows[MAX_PATH], chemin[1024];
    char utf8[4096];
    UINT n = GetWindowsDirectoryW(windows, MAX_PATH);
    if (!K32EnumProcessModules(GetCurrentProcess(), modules, sizeof modules, &octets)) return;
    for (DWORD i = 0; i < octets / sizeof(HMODULE) && i < 1024; i++) {
        if (!GetModuleFileNameW(modules[i], chemin, 1024) || _wcsnicmp(chemin, windows, n) == 0) continue;
        cf_utf8(chemin, utf8, sizeof utf8);
        ligne(utf8);
    }
}
