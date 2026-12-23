#include "interne.h"
#include <windowsx.h>
#include <dwmapi.h>
#include <mmsystem.h>
#include <stdlib.h>
#include <string.h>

// Fenêtre du jeu : messages, agrandissement en pixels nets dans une image mémoire, cadence.

#define FOND 0x0007050Cu                  // #07050c en 0x00RRVVBB
#define CLASSE L"LunacryptFenetre"
#define FILE_MAX 256

static struct {
    HWND hwnd;
    HDC dc;                                // image mémoire de la taille de la fenêtre
    HBITMAP bitmap;
    HGDIOBJ ancien;
    uint32_t *pixels;
    int cw, ch;                            // taille de la zone cliente
    int lw, lh;                            // taille de l'image du jeu
    int s, ox, oy;                         // agrandissement et position de l'image
    uint32_t *image;                       // dernière image du jeu (0x00RRVVBB)
    int pleinEcran;
    WINDOWPLACEMENT place;
    int active, doigt, essai;
    POINT souris;
    double sourisT;
    int sourisCachee;
    CFEvenement file[FILE_MAX];
    int tete, nb;
} F;

HWND cf_fenetre(void) { return F.hwnd; }
int cf_echelle(void) { return F.s; }
void cf_essai(void) { F.essai = 1; }

double cf_temps(void) {
    static double periode;
    LARGE_INTEGER v;
    if (periode == 0) { QueryPerformanceFrequency(&v); periode = 1.0 / (double)v.QuadPart; }
    QueryPerformanceCounter(&v);
    return (double)v.QuadPart * periode;
}

// ------------------------------------------------------------------ file d'événements
static void ajouter(int32_t type, double x, double y, const char *code) {
    if (F.nb > 0 && (type == CF_DOIGT_BOUGE || type == CF_SOURIS_BOUGE)) {   // un déplacement remplace le précédent
        CFEvenement *d = &F.file[(F.tete + F.nb - 1) % FILE_MAX];
        if (d->type == type) { d->x = x; d->y = y; return; }
    }
    if (F.nb == FILE_MAX) return;
    CFEvenement *e = &F.file[(F.tete + F.nb) % FILE_MAX];
    e->type = type; e->x = x; e->y = y; e->code = code;
    F.nb++;
}

static void ajouterDoigt(int32_t type, LPARAM lp) {
    double x = GET_X_LPARAM(lp) + 0.5 - F.ox, y = GET_Y_LPARAM(lp) + 0.5 - F.oy;
    ajouter(type, x / (F.lw * F.s), y / (F.lh * F.s), NULL);
}

// ------------------------------------------------------------------ image
static void composer(void) {
    if (!F.pixels || !F.image) return;
    GdiFlush();   // GDI a fini de lire l'image mémoire
    int s = F.s, x0 = F.ox > 0 ? F.ox : 0, y0 = F.oy > 0 ? F.oy : 0;
    int nx = F.lw * s, ny = F.lh * s;
    if (nx > F.cw - x0) nx = F.cw - x0;
    if (ny > F.ch - y0) ny = F.ch - y0;
    if (nx <= 0 || ny <= 0) return;
    for (int y = 0; y < ny; y += s) {
        const uint32_t *src = F.image + (size_t)(y / s) * F.lw;
        uint32_t *ligne = F.pixels + (size_t)(y0 + y) * F.cw + x0;
        for (int x = 0; x < nx; ) {
            uint32_t c = *src++;
            for (int k = 0; k < s && x < nx; k++) ligne[x++] = c;
        }
        for (int k = 1; k < s && y + k < ny; k++) memcpy(ligne + (size_t)k * F.cw, ligne, (size_t)nx * 4);
    }
}

/// la zone cliente a changé de taille : nouvelle image mémoire, nouvel agrandissement
static void mettreEnPage(void) {
    RECT r;
    if (!F.hwnd || !GetClientRect(F.hwnd, &r) || r.right <= 0 || r.bottom <= 0) return;   // réduite
    if (r.right != F.cw || r.bottom != F.ch || !F.pixels) {
        BITMAPINFO bi = {0};
        bi.bmiHeader.biSize = sizeof bi.bmiHeader;
        bi.bmiHeader.biWidth = r.right;
        bi.bmiHeader.biHeight = -r.bottom;   // première ligne en haut
        bi.bmiHeader.biPlanes = 1;
        bi.bmiHeader.biBitCount = 32;
        bi.bmiHeader.biCompression = BI_RGB;
        void *pixels = NULL;
        HBITMAP b = CreateDIBSection(F.dc, &bi, DIB_RGB_COLORS, &pixels, NULL, 0);
        if (!b) return;
        HGDIOBJ avant = SelectObject(F.dc, b);
        if (F.bitmap) DeleteObject(F.bitmap); else F.ancien = avant;
        F.bitmap = b; F.pixels = pixels; F.cw = r.right; F.ch = r.bottom;
    }
    int sx = F.cw / F.lw, sy = F.ch / F.lh;
    F.s = sx < sy ? sx : sy;
    if (F.s < 1) F.s = 1;
    F.ox = (F.cw - F.lw * F.s) / 2;
    F.oy = (F.ch - F.lh * F.s) / 2;
    GdiFlush();
    for (size_t i = 0, n = (size_t)F.cw * F.ch; i < n; i++) F.pixels[i] = FOND;
    composer();
    InvalidateRect(F.hwnd, NULL, FALSE);
}

void cf_afficher(const uint8_t *rgba, int largeur, int hauteur) {
    if (!F.hwnd || !rgba || largeur <= 0 || hauteur <= 0) return;
    if (largeur != F.lw || hauteur != F.lh || !F.image) {
        uint32_t *image = realloc(F.image, (size_t)largeur * hauteur * 4);
        if (!image) return;
        F.image = image; F.lw = largeur; F.lh = hauteur;
        mettreEnPage();
    }
    for (size_t i = 0, n = (size_t)largeur * hauteur; i < n; i++, rgba += 4)
        F.image[i] = (uint32_t)rgba[0] << 16 | (uint32_t)rgba[1] << 8 | rgba[2];
    composer();
    HDC ecran = GetDC(F.hwnd);
    BitBlt(ecran, F.ox, F.oy, F.lw * F.s, F.lh * F.s, F.dc, F.ox, F.oy, SRCCOPY);
    ReleaseDC(F.hwnd, ecran);
    // la souris s'efface après 2,5 s sans bouger
    if (!F.sourisCachee && !F.doigt && F.active && cf_temps() - F.sourisT > 2.5) {
        POINT p;
        F.sourisCachee = 1;
        if (GetCursorPos(&p) && WindowFromPoint(p) == F.hwnd && ScreenToClient(F.hwnd, &p) && p.y >= 0) SetCursor(NULL);
    }
}

// ------------------------------------------------------------------ clavier : position physique, comme KeyboardEvent.code
// (Z Q S D d'un clavier français et W A S D d'un clavier américain sont donc les mêmes touches)
static const char *codeTouche(WPARAM vk, LPARAM lp) {
    static const char *const lettres[] = {
        [0x10] = "KeyQ", "KeyW", "KeyE", "KeyR", "KeyT", "KeyY", "KeyU", "KeyI", "KeyO", "KeyP",
        [0x1E] = "KeyA", "KeyS", "KeyD", "KeyF", "KeyG", "KeyH", "KeyJ", "KeyK", "KeyL",
        [0x2C] = "KeyZ", "KeyX", "KeyC", "KeyV", "KeyB", "KeyN", "KeyM" };
    static const char *const chiffres[] = {
        "Digit1", "Digit2", "Digit3", "Digit4", "Digit5", "Digit6", "Digit7", "Digit8", "Digit9", "Digit0" };
    switch (vk) {
    case VK_LEFT: return "ArrowLeft";
    case VK_RIGHT: return "ArrowRight";
    case VK_UP: return "ArrowUp";
    case VK_DOWN: return "ArrowDown";
    case VK_ESCAPE: return "Escape";
    case VK_SPACE: return "Space";
    case VK_RETURN: return "Enter";
    case VK_TAB: return "Tab";
    case VK_BACK: return "Backspace";
    }
    if (vk >= VK_NUMPAD1 && vk <= VK_NUMPAD9) return chiffres[vk - VK_NUMPAD1];
    if (vk == VK_NUMPAD0) return chiffres[9];
    UINT position = (UINT)(lp >> 16) & 0xFF;
    if (position == 0) position = MapVirtualKeyW((UINT)vk, MAPVK_VK_TO_VSC);   // touche envoyée par un logiciel
    if (position >= 0x02 && position <= 0x0B) return chiffres[position - 0x02];
    if (position < sizeof lettres / sizeof *lettres) return lettres[position];
    return NULL;
}

// ------------------------------------------------------------------ plein écran (sans bord, sur l'écran où est la fenêtre)
static void basculerPleinEcran(void) {
    LONG_PTR style = GetWindowLongPtrW(F.hwnd, GWL_STYLE);
    if (!F.pleinEcran) {
        MONITORINFO m = { .cbSize = sizeof m };
        F.place.length = sizeof F.place;
        if (!GetWindowPlacement(F.hwnd, &F.place) || !GetMonitorInfoW(MonitorFromWindow(F.hwnd, MONITOR_DEFAULTTONEAREST), &m)) return;
        F.pleinEcran = 1;
        SetWindowLongPtrW(F.hwnd, GWL_STYLE, style & ~(LONG_PTR)WS_OVERLAPPEDWINDOW);
        SetWindowPos(F.hwnd, HWND_TOP, m.rcMonitor.left, m.rcMonitor.top, m.rcMonitor.right - m.rcMonitor.left,
                     m.rcMonitor.bottom - m.rcMonitor.top, SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
    } else {
        F.pleinEcran = 0;
        SetWindowLongPtrW(F.hwnd, GWL_STYLE, style | WS_OVERLAPPEDWINDOW);
        SetWindowPlacement(F.hwnd, &F.place);
        SetWindowPos(F.hwnd, NULL, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
    }
}

// ------------------------------------------------------------------ messages
static void changerFocus(int active) {
    if (F.essai || active == F.active) return;
    F.active = active;
    F.sourisT = cf_temps();
    // pas de veille de l'écran pendant le jeu (la manette ne compte pas comme une activité pour Windows)
    SetThreadExecutionState(active ? ES_CONTINUOUS | ES_DISPLAY_REQUIRED | ES_SYSTEM_REQUIRED : ES_CONTINUOUS);
    ajouter(active ? CF_FOCUS_RENDU : CF_FOCUS_PERDU, 0, 0, NULL);
}

static LRESULT CALLBACK procedure(HWND h, UINT msg, WPARAM wp, LPARAM lp) {
    switch (msg) {
    case WM_CLOSE:
        ajouter(CF_FERMER, 0, 0, NULL);
        return 0;
    case WM_ERASEBKGND:
        return 1;
    case WM_PAINT: {
        PAINTSTRUCT p;
        HDC dc = BeginPaint(h, &p);
        if (F.pixels) BitBlt(dc, 0, 0, F.cw, F.ch, F.dc, 0, 0, SRCCOPY);
        EndPaint(h, &p);
        return 0;
    }
    case WM_SIZE:
        if (wp != SIZE_MINIMIZED) { mettreEnPage(); UpdateWindow(h); }
        return 0;
    case WM_GETMINMAXINFO:
        if (F.lw && F.lh && !F.pleinEcran) {
            RECT r = { 0, 0, F.lw, F.lh };
            AdjustWindowRectExForDpi(&r, WS_OVERLAPPEDWINDOW, FALSE, 0, GetDpiForWindow(h));
            ((MINMAXINFO *)lp)->ptMinTrackSize = (POINT){ r.right - r.left, r.bottom - r.top };
        }
        return 0;
    case WM_DPICHANGED: {
        const RECT *r = (const RECT *)lp;
        SetWindowPos(h, NULL, r->left, r->top, r->right - r->left, r->bottom - r->top, SWP_NOZORDER | SWP_NOACTIVATE);
        return 0;
    }
    case WM_ACTIVATE:
        changerFocus(LOWORD(wp) != WA_INACTIVE && !HIWORD(wp));
        break;   // Windows donne alors le clavier à la fenêtre
    case WM_MOUSEACTIVATE:   // le clic qui rend le focus ne touche pas le jeu
        return LOWORD(lp) == HTCLIENT && !F.essai ? MA_ACTIVATEANDEAT : MA_ACTIVATE;

    case WM_KEYDOWN:
    case WM_SYSKEYDOWN: {
        int alt = msg == WM_SYSKEYDOWN && (lp & 1 << 29), repetee = (lp & 1 << 30) != 0;
        if (wp == VK_F11 || (wp == VK_RETURN && alt)) { if (!repetee) basculerPleinEcran(); return 0; }
        if (alt) break;   // Alt+F4 et les autres raccourcis de Windows
        const char *code = codeTouche(wp, lp);
        if (code && !repetee) ajouter(CF_TOUCHE_BAS, 0, 0, code);
        return 0;
    }
    case WM_KEYUP:
    case WM_SYSKEYUP: {
        const char *code = codeTouche(wp, lp);
        if (code) ajouter(CF_TOUCHE_HAUT, 0, 0, code);
        if (msg == WM_SYSKEYUP) break;
        return 0;
    }
    case WM_SYSCHAR:   // pas de bip sur Alt+Entrée
        return 0;
    case WM_SYSCOMMAND:
        if ((wp & 0xFFF0) == SC_KEYMENU) return 0;   // Alt seul ne fige pas le jeu dans le menu de la fenêtre
        break;

    case WM_LBUTTONDOWN:
        F.doigt = 1;
        SetCapture(h);
        ajouterDoigt(CF_DOIGT_BAS, lp);
        return 0;
    case WM_MOUSEMOVE: {
        POINT p = { GET_X_LPARAM(lp), GET_Y_LPARAM(lp) };
        if (p.x == F.souris.x && p.y == F.souris.y) return 0;   // Windows en envoie aussi sans mouvement
        F.souris = p; F.sourisT = cf_temps(); F.sourisCachee = 0;
        ajouterDoigt(F.doigt ? CF_DOIGT_BOUGE : CF_SOURIS_BOUGE, lp);
        return 0;
    }
    case WM_LBUTTONUP:
        if (F.doigt) { F.doigt = 0; ReleaseCapture(); ajouterDoigt(CF_DOIGT_HAUT, lp); }
        return 0;
    case WM_CAPTURECHANGED:
        if (F.doigt) { F.doigt = 0; ajouter(CF_DOIGT_HAUT, 0, 0, NULL); }
        return 0;
    case WM_SETCURSOR:
        if (LOWORD(lp) == HTCLIENT && F.sourisCachee) { SetCursor(NULL); return TRUE; }
        break;
    }
    return DefWindowProcW(h, msg, wp, lp);
}

int cf_evenement(CFEvenement *e) {
    MSG m;
    while (F.nb == 0 && PeekMessageW(&m, NULL, 0, 0, PM_REMOVE)) {
        if (m.message == WM_QUIT) { ajouter(CF_FERMER, 0, 0, NULL); break; }
        TranslateMessage(&m);
        DispatchMessageW(&m);
    }
    if (F.nb == 0) return 0;
    *e = F.file[F.tete];
    F.tete = (F.tete + 1) % FILE_MAX;
    F.nb--;
    return 1;
}

// ------------------------------------------------------------------ ouverture et fermeture
int cf_ouvrir(const char *titre, int largeur, int hauteurMin, int hauteurMax, int pleinEcran) {
    SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    HINSTANCE module = GetModuleHandleW(NULL);
    WNDCLASSEXW c = { .cbSize = sizeof c };
    c.lpfnWndProc = procedure;
    c.hInstance = module;
    c.lpszClassName = CLASSE;
    c.hCursor = LoadCursorW(NULL, IDC_ARROW);
    c.hbrBackground = CreateSolidBrush(RGB(7, 5, 12));
    c.hIcon = LoadImageW(module, MAKEINTRESOURCEW(1), IMAGE_ICON, GetSystemMetrics(SM_CXICON), GetSystemMetrics(SM_CYICON), 0);
    c.hIconSm = LoadImageW(module, MAKEINTRESOURCEW(1), IMAGE_ICON, GetSystemMetrics(SM_CXSMICON), GetSystemMetrics(SM_CYSMICON), 0);
    if (!RegisterClassExW(&c)) return 0;

    HDC ecran = GetDC(NULL);
    F.dc = CreateCompatibleDC(ecran);
    ReleaseDC(NULL, ecran);
    wchar_t *t = cf_large(titre);
    MONITORINFO m = { .cbSize = sizeof m };
    GetMonitorInfoW(MonitorFromPoint((POINT){ 0, 0 }, MONITOR_DEFAULTTOPRIMARY), &m);
    HWND h = CreateWindowExW(0, CLASSE, t ? t : L"", WS_OVERLAPPEDWINDOW, m.rcWork.left, m.rcWork.top, 200, 200, NULL, NULL, module, NULL);
    free(t);
    if (!h || !F.dc) return 0;

    // la plus grande taille entière qui tient dans l'écran, barre de titre et barre des tâches déduites
    RECT bord = { 0 };
    AdjustWindowRectExForDpi(&bord, WS_OVERLAPPEDWINDOW, FALSE, 0, GetDpiForWindow(h));
    int bw = bord.right - bord.left, bh = bord.bottom - bord.top;
    int dw = m.rcWork.right - m.rcWork.left, dh = m.rcWork.bottom - m.rcWork.top;
    int s = (dw - bw) / largeur, sh = (dh - bh) / hauteurMin;
    if (sh < s) s = sh;
    if (s < 1) s = 1;
    int hauteur = (dh - bh) / s;
    if (hauteur > hauteurMax) hauteur = hauteurMax;
    if (hauteur < hauteurMin) hauteur = hauteurMin;
    F.lw = largeur; F.lh = hauteur;
    F.image = calloc((size_t)largeur * hauteur, 4);
    if (!F.image) return 0;
    for (int i = 0; i < largeur * hauteur; i++) F.image[i] = FOND;
    F.active = 1;
    F.sourisT = cf_temps();
    F.hwnd = h;
    int fw = largeur * s + bw, fh = hauteur * s + bh;
    SetWindowPos(h, NULL, m.rcWork.left + (dw - fw) / 2, m.rcWork.top + (dh > fh ? (dh - fh) / 2 : 0), fw, fh, SWP_NOZORDER | SWP_NOACTIVATE);
    mettreEnPage();

    // barre de titre sombre (Windows 10 récent) et de la couleur du jeu (Windows 11) ; sans effet ailleurs
    BOOL sombre = TRUE;
    COLORREF couleur = RGB(7, 5, 12);
    DwmSetWindowAttribute(h, 20 /* DWMWA_USE_IMMERSIVE_DARK_MODE */, &sombre, sizeof sombre);
    DwmSetWindowAttribute(h, 35 /* DWMWA_CAPTION_COLOR */, &couleur, sizeof couleur);

    if (pleinEcran) basculerPleinEcran();
    ShowWindow(h, SW_SHOWNORMAL);
    SetForegroundWindow(h);
    SetThreadExecutionState(ES_CONTINUOUS | ES_DISPLAY_REQUIRED | ES_SYSTEM_REQUIRED);
    return hauteur;
}

void cf_fermer(void) {
    SetThreadExecutionState(ES_CONTINUOUS);
    if (F.hwnd) DestroyWindow(F.hwnd);
    F.hwnd = NULL;
    if (F.bitmap) { SelectObject(F.dc, F.ancien); DeleteObject(F.bitmap); }
    if (F.dc) DeleteDC(F.dc);
    F.bitmap = NULL; F.dc = NULL; F.pixels = NULL;
    free(F.image);
    F.image = NULL;
}

// ------------------------------------------------------------------ cadence : 60 images par seconde
static double echeance, precedente;   // heure prévue de l'image en cours et de la dernière

/// Quand l'écran affiche 60, 120, 180 ou 240 images par seconde, le jeu se cale sur lui (une image du jeu pour 1, 2, 3
/// ou 4 de l'écran, juste après son rafraîchissement) : défilement parfaitement régulier. Sinon, minuterie seule.
static double caler(double periode) {
    DWM_TIMING_INFO ti = { .cbSize = sizeof ti };
    LARGE_INTEGER f;
    if (FAILED(DwmGetCompositionTimingInfo(NULL, &ti)) || ti.qpcRefreshPeriod == 0 || !QueryPerformanceFrequency(&f)) return periode;
    double ecran = (double)ti.qpcRefreshPeriod / (double)f.QuadPart;
    double n = (double)(int)(periode / ecran + 0.5);
    if (n < 1 || n * ecran < periode * 0.99 || n * ecran > periode * 1.01) return periode;
    double ecart = (echeance - ((double)ti.qpcVBlank / (double)f.QuadPart + 0.001)) / ecran;
    ecart -= (double)(long long)ecart;
    if (ecart > 0.5) ecart -= 1; else if (ecart < -0.5) ecart += 1;
    echeance -= ecart * ecran * 0.2;   // en douceur
    return n * ecran;
}

double cf_attendre_image(void) {
    static HANDLE minuterie;
    static double periode = 1.0 / 60;
    static int compte;
    if (!minuterie) {
        // minuterie haute résolution (Windows 10 1803 et suivants), sinon minuterie simple avec l'horloge à 1 ms
        minuterie = CreateWaitableTimerExW(NULL, NULL, 0x00000002 /* HIGH_RESOLUTION */, TIMER_ALL_ACCESS);
        if (!minuterie) { timeBeginPeriod(1); minuterie = CreateWaitableTimerExW(NULL, NULL, 0, TIMER_ALL_ACCESS); }
    }
    double t = cf_temps();
    if (echeance == 0) { echeance = t; precedente = t - periode; }   // première image, ou retour de pause
    else {
        echeance += periode;
        if (++compte >= 30) { compte = 0; periode = caler(1.0 / 60); }
        if (t > echeance + 2 * periode) echeance = t;                // trop de retard : on ne court pas après
    }
    if (echeance > t) {
        LARGE_INTEGER d;
        d.QuadPart = -(LONGLONG)((echeance - t) * 1e7);
        if (minuterie && d.QuadPart < 0 && SetWaitableTimer(minuterie, &d, 0, NULL, NULL, FALSE)) WaitForSingleObject(minuterie, 100);
        else Sleep(1);
    }
    double dt = echeance - precedente;
    precedente = echeance;
    return dt < 0 ? 0 : dt > 0.1 ? 0.1 : dt;
}

void cf_attendre_message(int ms) {
    echeance = 0;
    if (F.nb == 0) MsgWaitForMultipleObjectsEx(0, NULL, (DWORD)ms, QS_ALLINPUT, MWMO_INPUTAVAILABLE);
}

// ------------------------------------------------------------------ essais automatiques
void cf_simuler_touche(int vk, int appuyee) {
    LPARAM lp = 1 | (LPARAM)MapVirtualKeyW((UINT)vk, MAPVK_VK_TO_VSC) << 16;
    PostMessageW(F.hwnd, appuyee ? WM_KEYDOWN : WM_KEYUP, (WPARAM)vk, appuyee ? lp : lp | (LPARAM)3 << 30);
}

void cf_simuler_doigt(int32_t type, double x, double y) {
    LPARAM lp = MAKELPARAM((int)(F.ox + x * F.lw * F.s), (int)(F.oy + y * F.lh * F.s));
    PostMessageW(F.hwnd, type == CF_DOIGT_BAS ? WM_LBUTTONDOWN : type == CF_DOIGT_HAUT ? WM_LBUTTONUP : WM_MOUSEMOVE,
                 type == CF_DOIGT_HAUT ? 0 : MK_LBUTTON, lp);
}

int cf_capturer(const char *chemin, int ecran) {
    RECT r;
    if (ecran) SetRect(&r, 0, 0, GetSystemMetrics(SM_CXSCREEN), GetSystemMetrics(SM_CYSCREEN));
    else if (!GetWindowRect(F.hwnd, &r)) return -1;
    int w = r.right - r.left, h = r.bottom - r.top, couleurs = -1;
    if (w <= 0 || h <= 0) return -1;
    BITMAPFILEHEADER bf = {0};
    BITMAPINFO bi = {0};
    bi.bmiHeader.biSize = sizeof bi.bmiHeader;
    bi.bmiHeader.biWidth = w;
    bi.bmiHeader.biHeight = h;
    bi.bmiHeader.biPlanes = 1;
    bi.bmiHeader.biBitCount = 32;
    size_t octets = (size_t)w * h * 4, entete = sizeof bf + sizeof bi.bmiHeader;
    bf.bfType = 0x4D42;
    bf.bfOffBits = (DWORD)entete;
    bf.bfSize = (DWORD)(entete + octets);

    uint32_t *pixels = NULL;
    HDC source = GetDC(NULL), dc = CreateCompatibleDC(source);
    HBITMAP b = CreateDIBSection(dc, &bi, DIB_RGB_COLORS, (void **)&pixels, NULL, 0);
    uint8_t *fichier = malloc(entete + octets);
    if (b && fichier) {
        HGDIOBJ avant = SelectObject(dc, b);
        BOOL ok = ecran ? BitBlt(dc, 0, 0, w, h, source, 0, 0, SRCCOPY) : PrintWindow(F.hwnd, dc, 2 /* PW_RENDERFULLCONTENT */);
        GdiFlush();
        if (ok) {
            uint32_t vues[256];
            couleurs = 0;
            for (size_t i = 0; i < (size_t)w * h && couleurs < 256; i++) {
                int k = 0;
                while (k < couleurs && vues[k] != (pixels[i] & 0xFFFFFF)) k++;
                if (k == couleurs) vues[couleurs++] = pixels[i] & 0xFFFFFF;
            }
            memcpy(fichier, &bf, sizeof bf);
            memcpy(fichier + sizeof bf, &bi.bmiHeader, sizeof bi.bmiHeader);
            memcpy(fichier + entete, pixels, octets);
            if (!cf_ecrire_fichier(chemin, fichier, entete + octets)) couleurs = -1;
        }
        SelectObject(dc, avant);
    }
    free(fichier);
    if (b) DeleteObject(b);
    DeleteDC(dc);
    ReleaseDC(NULL, source);
    return couleurs;
}
