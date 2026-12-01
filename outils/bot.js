// Joueur automatique pour tester Lunacrypt en accéléré (à coller dans la console de la page).
window.bot = function (secondes, choixDon, esquive) {
  const h = G.heros, log = []; let last = '', i = 0;
  const chemin = () => {
    const sx = Math.max(0, Math.min(AW - 1, Math.floor(h.x / TUILE))), sy = Math.max(0, Math.min(AH - 1, Math.floor(h.y / TUILE)));
    const vu = {}, file = [[sx, sy]], prec = {};
    vu[sx + ',' + sy] = 1;
    while (file.length) {
      const [x, y] = file.shift();
      if (x === 7 && y === 0) {
        let k = '7,0'; const p = [];
        while (k !== sx + ',' + sy) { p.unshift(k); k = prec[k]; }
        return p[0] || '7,0';
      }
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const nx = x + dx, ny = y + dy, kk = nx + ',' + ny;
        if (nx < 0 || ny < 0 || nx >= AW || ny >= AH || vu[kk] || G.grille[ny][nx] !== '.') continue;
        vu[kk] = 1; prec[kk] = x + ',' + y; file.push([nx, ny]);
      }
    }
    return '7,0';
  };
  let pas = 0;
  for (; i < 60 * secondes && G.scene !== 'fin' && G.partie; i++) {
    if (G.scene === 'don') { const d = choixDon ? choixDon(G.offres) : G.offres[Math.floor(Math.random() * G.offres.length)]; choisirDon(d); log.push('don:' + d.id); continue; }
    if (G.scene === 'sanctuaire') { choisirSanctuaire(OFFRES_SANCTUAIRE[1]); log.push('sanctuaire'); continue; }
    if (G.scene === 'dialogue') { finDialogue(); log.push('dialogue'); continue; }
    if (G.scene === 'pause') G.scene = 'jeu';
    const k = G.partie.ch + '-' + G.partie.salle;
    if (k !== last) { last = k; log.push(k + '@' + (i / 60).toFixed(0) + 's pv' + Math.round(h.pv)); }
    if (G.nettoyee && G.ames.length === 0) {
      const [tx, ty] = chemin().split(',').map(Number);
      let cx = tx * TUILE + 5, cy = ty * TUILE + 5;
      if (h.y < TUILE && Math.abs(h.x - 75) < 3) { cx = 75; cy = -20; }
      inp.actif = true; inp.ox = 0; inp.oy = 0; inp.x = cx - h.x; inp.y = cy - h.y;
    } else if (esquive || (G.tSalle = (k === G.kSalle ? G.tSalle : 0) + 1 / 60, G.kSalle = k, G.tSalle > 40)) {
      // bouge 0,6 s toutes les 2 s, de côté, comme un joueur
      pas = (pas + 1) % 120;
      if (pas < 36) { inp.actif = true; inp.ox = 0; inp.oy = 0; inp.x = Math.sin(i / 97) > 0 ? 10 : -10; inp.y = (h.y < ARH - 40 ? 4 : -4); }
      else inp.actif = false;
    } else inp.actif = false;
    if (window.immortel) h.pv = h.pvMax;
    try { maj(1 / 60); } catch (e) { log.push('ERREUR ' + e.message + ' ' + e.stack.split('\n')[1]); break; }
  }
  inp.actif = false;
  return { s: (i / 60).toFixed(0), scene: G.scene, pv: Math.round(h.pv) + '/' + h.pvMax, niveau: G.partie.niveau, fin: G.fin, log: log.join(' | ') };
};
