# Lunacrypt

Roguelite en salles, en pixel art gothique, pour iPhone. Sans pub, sans énergie, sans achat.

- `jeu/` : le jeu (HTML5 canvas, JavaScript sans dépendance, sons synthétisés en Web Audio).
- `App/` : l'app iOS, une vue web plein écran qui charge `jeu/` sans connexion.
- `.github/workflows/compiler.yml` : compile l'app sur un Mac de GitHub Actions et publie `Lunacrypt.ipa` dans la version « derniere ».
- `outils/bot.js` : joueur automatique pour tester une partie en accéléré.
- `maquette/` : générateur des maquettes de direction artistique.

Installation : télécharger `Lunacrypt.ipa` depuis la version « derniere », puis l'installer avec SideStore.
