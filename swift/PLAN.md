# Lunacrypt en Swift : plan de portage

But : remplacer l'app iPhone actuelle (jeu HTML5 dans une vue web) par une app native en Swift, **sans Mac**,
en gardant tout testable : sous Windows d'abord, puis dans le simulateur d'iPhone des Mac de GitHub.

## Architecture

```
swift/
  Package.swift
  Sources/LunacryptMoteur/      Swift pur (Foundation seulement) : compile sous Windows, Linux et iOS
    Toile.swift                 image RGBA en mémoire + la petite partie de « canvas 2D » utilisée par le jeu
    Hasard.swift                hash32, aleaSeme (identiques au JS : mêmes salles pour une même graine)
    Police.swift                police pixel (police.js)
    Sprites.swift               dessins des sprites (sprites.js)
    Decor.swift                 chapitres, plans de salle, décor (decor.js)
    Jeu*.swift                  état, salles, ennemis, tirs, dons, IA, dessin, interface (jeu.js)
    Contenu.swift               dialogues, carte, Nuit du jour, sanctuaires (contenu.js)
    Comte.swift                 boss du monde 2 (comte.js)
    Son.swift                   bruitages synthétisés en PCM (son.js) : oscillateurs, bruit, filtres, réverbération
    Plateforme.swift            ce que l'hôte fournit : sauvegarde, partage, vibrations, Game Center, musique
  Sources/lunacrypt-outil/      programme de test (Windows) : rejoue des parties, écrit des PNG et des WAV
  Tests/LunacryptMoteurTests/   tests : hasard identique au JS, salles connexes, parties complètes sans erreur
App/ (iOS)                      fine couche UIKit : affiche la Toile (CALayer, pixels nets), toucher, AVAudioEngine
```

Le moteur ne connaît ni UIKit ni le navigateur : l'hôte lui donne la taille de l'écran, les touchers, le temps,
et récupère une image (Toile) et des échantillons audio à chaque image.

## Fidélité

- Le JS actuel (dossier `jeu/`) est la référence. Chaque fichier est porté fonction par fonction, mêmes noms
  (en français), mêmes constantes.
- Le hasard « semé » (salles, Nuit du jour, offres de dons) doit donner exactement les mêmes nombres qu'en JS :
  test qui compare avec des valeurs relevées dans le navigateur.
- Le reste du hasard (Math.random) passe par un générateur du moteur, qu'on peut fixer pour les tests.

## Conventions de portage (à suivre dans tous les fichiers)

- Swift 5 (pas le mode strict de Swift 6) : variables et fonctions **globales** comme en JS (`var G`, `func maj(_ dt:)`),
  mêmes noms français que le JS, mêmes constantes, même ordre. Un fichier Swift par fichier JS (jeu.js peut être découpé).
- Nombres : `Double` partout où le JS calcule (positions, temps, vitesses) ; `Int` seulement pour les index et les grilles.
- `Math.random()`, `Math.floor()`, `Math.round()` (arrondi JS : .5 vers le haut), `Math.hypot`, `Math.PI`… : enum `Math`
  de Hasard.swift. `hash32(Double) -> Double`, `aleaSeme(Double) -> () -> Double` identiques au JS.
- Dessin : classe `Toile` (Toile.swift) qui imite le canvas : `fillStyle = "#rrggbb"`, `globalAlpha`, `fillRect(x,y,w,h)`,
  `drawImage(toile, x, y[, w, h])`, `save()`, `restore()`, `translate`, `rotate`, `scale`, `beginPath()/rect()/clip()`,
  `putImageData(octets, w, h)`, `redimensionner(w, h)` (= « canvas.width = … »), `width`, `height`.
  Un `document.createElement('canvas')` devient `Toile(w, h)`.
- Sprites : `struct Sprite { w, h: Int; n, f, bn, bf: Toile }` (normal, retourné, blanc, blanc retourné), comme creerSprite.
- Textes français/anglais : `L("FR", "EN")`. Couleurs : chaînes "#rrggbb" comme en JS.
- Objets JS à champs libres → classes Swift avec tous les champs déclarés (valeurs par défaut).
- Pas de dépendance à UIKit/AppKit dans `LunacryptMoteur` : ce qui vient de l'iPhone passe par `Plateforme`.

## Tests

1. Sous Windows : `swift test` ; `lunacrypt-outil images` (captures PNG de scènes clés), `lunacrypt-outil bot`
   (parties complètes, taux de victoire, équilibrage), `lunacrypt-outil sons` (WAV de chaque bruitage).
2. Sur GitHub (macOS) : compilation de l'app iOS + test d'interface dans le simulateur qui joue et prend des
   captures, téléchargées et relues avant chaque livraison.
3. Benjamin : sensations sur le vrai iPhone.

## Ordre

1. Toile, Hasard, Police, Sprites → capture PNG de l'accueil identique au navigateur.
2. Décor, salles, héros, ennemis, tirs, dons → partie jouable par le bot sous Windows.
3. Contenu (dialogues, carte, Nuit), Comte, sanctuaires, talents, réglages.
4. Sons synthétisés, puis musique (décodée par l'hôte).
5. App iOS native + captures du simulateur ; l'.ipa n'est remplacé que quand tout est au niveau.

## Avancement

- [x] 1. Base (02/12 : hasard identique au JS, testé ; salles identiques, empreinte md5 comparée)
- [x] 2. Jeu (joueur automatique : mêmes ordres de grandeur que le JS)
- [x] 3. Contenu et boss
- [x] 4. Son (réverbération algorithmique au lieu de la convolution) ; musique décodée par iOS
- [ ] 5. App iOS (AppNatif/, project-natif.yml, workflow natif.yml : captures du simulateur, .ipa « natif »)

Outils : `source swift/outils/env.sh` puis dans `swift/` : `swift build`, `swift test`,
`swift build -c release -Xswiftc -enable-testing` et `$(swift build -c release --show-bin-path)/lunacrypt-outil.exe images|bot|duel|sons|salles|hasard`.
