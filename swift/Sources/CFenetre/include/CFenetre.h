#ifndef CFENETRE_H
#define CFENETRE_H

// Couche Windows de Lunacrypt, en Win32 pur : fenêtre, clavier, souris, manette, son, fichiers.
// Toutes les chaînes sont en UTF-8. Sauf mention contraire, à appeler depuis le fil principal.

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// ------------------------------------------------------------------ événements
static const int32_t CF_FERMER = 1;        // croix, Alt+F4
static const int32_t CF_TOUCHE_BAS = 2;    // code : nom de touche du navigateur (« KeyW », « ArrowLeft »…)
static const int32_t CF_TOUCHE_HAUT = 3;
static const int32_t CF_DOIGT_BAS = 4;     // souris ou écran tactile ; x, y de 0 à 1 sur l'image du jeu
static const int32_t CF_DOIGT_BOUGE = 5;
static const int32_t CF_DOIGT_HAUT = 6;
static const int32_t CF_SOURIS_BOUGE = 7;  // déplacement sans bouton
static const int32_t CF_FOCUS_PERDU = 8;
static const int32_t CF_FOCUS_RENDU = 9;

typedef struct {
    int32_t type;
    double x, y;
    const char *code;   // chaîne constante, jamais à libérer
} CFEvenement;

// ------------------------------------------------------------------ fenêtre
/// Ouvre la fenêtre à la plus grande taille entière qui tient à l'écran. L'image du jeu fait
/// `largeur` pixels de large et une hauteur choisie entre `hauteurMin` et `hauteurMax`, renvoyée (0 = échec).
int cf_ouvrir(const char *titre, int largeur, int hauteurMin, int hauteurMax, int pleinEcran);
void cf_fermer(void);
/// Lit les messages de Windows ; 1 si un événement a été rendu, 0 s'il n'y en a plus.
int cf_evenement(CFEvenement *e);
/// Affiche une image RGBA (4 octets par pixel) agrandie en pixels nets et centrée.
void cf_afficher(const uint8_t *rgba, int largeur, int hauteur);
/// Attend l'heure de la prochaine image (60 par seconde) ; renvoie le temps écoulé depuis la précédente.
double cf_attendre_image(void);
/// En pause : dort jusqu'au prochain message de Windows (ou `ms` millisecondes).
void cf_attendre_message(int ms);
/// Facteur d'agrandissement actuel.
int cf_echelle(void);
/// Horloge précise, en secondes.
double cf_temps(void);

// ------------------------------------------------------------------ manette (XInput, chargé s'il existe)
static const uint32_t CF_HAUT = 1, CF_BAS = 2, CF_GAUCHE = 4, CF_DROITE = 8;   // croix directionnelle
static const uint32_t CF_A = 16, CF_B = 32, CF_X = 64, CF_Y = 128, CF_START = 256, CF_RT = 512;

typedef struct {
    int32_t branchees;    // nombre de manettes branchées
    double x, y;          // stick gauche, de -1 à 1, y vers le bas, zone morte retirée
    uint32_t boutons;
} CFManette;

void cf_manette(CFManette *m);

// ------------------------------------------------------------------ son (waveOut, 16 bits stéréo)
/// Remplit `images` images stéréo entrelacées ; appelée depuis le fil du son.
typedef void (*CFRemplir)(float *stereo, int images);

typedef struct {
    int32_t ouvert;       // 1 : une carte son joue ; 0 : aucune, le son est calculé puis jeté
    int32_t erreur;       // dernier code d'erreur de waveOut (0 = aucune)
    int64_t blocs;        // tampons calculés
    int64_t manques;      // fois où tous les tampons étaient vides (coupure audible)
    double crete;         // plus fort échantillon rencontré (0 à 1)
    double latenceMs;     // durée totale des tampons
} CFEtatSon;

void cf_son_demarrer(CFRemplir remplir, int frequence);
void cf_son_pause(int pause);
void cf_son_arreter(void);
void cf_son_etat(CFEtatSon *etat);

// ------------------------------------------------------------------ système
/// Langue de l'utilisateur (« fr-FR »).
void cf_langue(char *tampon, int taille);
/// Dossier de l'exécutable, sans barre finale.
void cf_dossier_programme(char *tampon, int taille);
int cf_presse_papiers(const char *texte);
/// Écriture atomique : fichier voisin, vidage sur le disque, puis remplacement. 1 = réussi. Tout fil.
int cf_ecrire_fichier(const char *chemin, const void *octets, size_t taille);
void cf_message(const char *titre, const char *texte);
/// 1 si le jeu ne tourne pas déjà ; sinon ramène sa fenêtre au premier plan et renvoie 0.
int cf_instance_unique(void);
/// En cas de plantage, écrit l'adresse fautive dans ce fichier.
void cf_journal_plantage(const char *chemin);

// ------------------------------------------------------------------ essais automatiques
/// Mode essai : la perte du focus est ignorée.
void cf_essai(void);
/// Capture en BMP ce que Windows affiche : la fenêtre (ecran = 0) ou tout l'écran (1).
/// Renvoie le nombre de couleurs différentes (plafonné à 256), ou -1.
int cf_capturer(const char *chemin, int ecran);
/// Envoie à la fenêtre un vrai message de clavier (code virtuel) ou de souris (x, y de 0 à 1 sur l'image).
void cf_simuler_touche(int codeVirtuel, int appuyee);
void cf_simuler_doigt(int32_t type, double x, double y);
/// Mémoire du processus, en Mo.
double cf_memoire(void);
/// Appelle `ligne` pour chaque DLL chargée hors du dossier de Windows.
void cf_modules(void (*ligne)(const char *chemin));

#ifdef __cplusplus
}
#endif
#endif
