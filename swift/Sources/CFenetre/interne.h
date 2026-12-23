#ifndef CFENETRE_INTERNE_H
#define CFENETRE_INTERNE_H

#ifndef UNICODE
#define UNICODE
#endif
#ifndef _WIN32_WINNT
#define _WIN32_WINNT 0x0A00
#endif
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>

#include "CFenetre.h"

/// UTF-8 vers UTF-16 ; chaîne à libérer par free() (jamais NULL sauf mémoire épuisée)
wchar_t *cf_large(const char *utf8);
/// UTF-16 vers UTF-8, toujours terminé par un zéro
void cf_utf8(const wchar_t *large, char *tampon, int taille);
/// la fenêtre du jeu (NULL si fermée)
HWND cf_fenetre(void);

#endif
