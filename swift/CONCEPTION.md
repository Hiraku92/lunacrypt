# Lunacrypt : la grande mise à jour (bêta 0.20)

La version Swift devient la seule référence (le JS de `jeu/` ne reçoit plus de contenu).
Tout se compile et se teste sur GitHub Actions ; rien de lourd sur le PC de Benjamin.

## L'idée qui rend le jeu différent d'Archero : la lune

1. **La lune du ciel** : la phase réelle de la lune, ce soir, change la partie (un petit bonus par phase, pleine lune = âmes ×1,5
   mais ennemis plus vifs). La lune de l'accueil a la forme de celle du ciel.
2. **Le pouvoir de lune** : une jauge (une lune qui se remplit) chargée en combattant ; un bouton visible la déclenche.
3. **La Crypte de la Lune** : le jeu s'appelle Lunacrypt parce que la Lune y est enterrée. Dernier boss = la Lune elle-même,
   qui change de phase en perdant sa vie.

## Six mondes de 50 salles

| n° | monde | nouveaux ennemis | sol | boss |
|---|---|---|---|---|
| 1 | Clair de lune | loup, feufollet | | la Nyctale |
| 2 | Cathédrale écarlate | acolyte (plus loin) | | le Comte Utarefson |
| 3 | Catacombes | araignee | noir | le Roi des ossements |
| 4 | Jardin des ronces | ronceuse, corbeau, epouvantail, spore | ronces (blessent) | la Dame aux ronces |
| 5 | Opéra englouti | masque, danseuse, choriste, noye | eau (ralentit) | la Diva noyée |
| 6 | Crypte de la Lune | oeil, comete, acolyte, golem | dalles de lune | la Lune |

## Contrat des sprites (fichier `MonstresSprites.swift`, généré par `maquette/monstres/`)

```swift
struct DessinBrut { let nom: String; let pal: String; let lignes: String }
let DESSINS_PLUS: [DessinBrut] = [ DessinBrut(nom: "loup", pal: "k:#0d0a12 g:#5b5f7a", lignes: """
..kk..
"""), … ]
let ICONES_PLUS: [DessinBrut] = [ … ]
```
`.` = transparent, une lettre (ASCII, jamais guillemet ni barre inverse) = une couleur. Nom suivi de `2` = 2e image d'animation.
Chaînes multi-lignes et palettes en une chaîne : le compilateur Swift est très lent sur les gros dictionnaires littéraux.

## Univers

Original : aucun nom, personnage, musique ou décor repris de Castlevania, d'Archero ou d'un autre jeu.
Oscar le crâne a toujours le dernier mot. Pas de pub, pas d'énergie, pas de tirage payant.
