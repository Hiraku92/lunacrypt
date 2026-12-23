# Lunacrypt

Roguelite en salles, en pixel art gothique, pour iPhone et Windows. Sans pub, sans énergie, sans achat.

- `swift/` : le moteur du jeu (Swift pur, sans dépendance) : règles, dessin pixel par pixel, sons synthétisés, tests.
- `AppNatif/` : l'app iPhone (écran, toucher, son, vibrations) autour du moteur.
- `swift/Sources/lunacrypt-pc/` : la version Windows (fenêtre, clavier, souris, manette).
- `swift/Sources/lunacrypt-outil/` : captures de tous les écrans et joueur automatique qui mesure la difficulté.
- `jeu/musique/` : les musiques ; `maquette/` : sources des sprites.
- `jeu/` et `App/` : l'ancienne version web, gardée pour mémoire.

Tout est compilé et testé par GitHub Actions :

| Quoi | Où |
|---|---|
| iPhone : `LunacryptNatif.ipa`, à installer avec SideStore | version « natif » |
| Windows : `Lunacrypt-windows.zip`, à décompresser | version « windows » |

Mesurer la difficulté : changer les réglages de `swift/outils/parties.txt` et envoyer ; le bilan est dans l'exécution « Équilibrage ».
