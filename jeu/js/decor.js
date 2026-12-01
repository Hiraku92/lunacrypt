'use strict';
// Chapitres, plans des salles et dessin des décors (pré-rendus dans un canvas à chaque salle).
const TUILE = 10, AW = 15, ARW = AW * TUILE, HUDH = 30, MURH = 28;
let AH = 24, ARH = AH * TUILE; // la hauteur de salle s'adapte à l'écran (24 à 32 tuiles)

const CHAPITRES = [
  {
    nom: 'CLAIR DE LUNE', nomEn: 'MOONLIGHT', suff: 'A', orbe: 'Rouge', obscur: false,
    sol: { base: '#2a2d48', joint: '#1b1d33', clair: '#363b5e', sombre: '#222540' },
    mur: { base: '#1f1b33', joint: '#110e20', clair: '#2e2848', sombre: '#18152a' },
    bloc: { dessus: '#4a4670', clair: '#6b6798', face: '#2e2a4a', joint: '#3a3660' },
    cadre: '#4a4670', plafond: '#0a0812', grille: '#3b3a52', fond: '#07060d',
    ennemis: ['squelette', 'chauve'], vagues: [[1, ['squelette', 'chauve']], [7, ['archer']]], champions: ['squelette', 'chauve', 'archer', 'squelette'], boss: 'nyctale', nomBoss: 'LA NYCTALE', nomBossEn: 'THE NYCTALE',
    accent: '#7fb4ff',
  },
  {
    nom: 'CATHÉDRALE ÉCARLATE', nomEn: 'SCARLET CATHEDRAL', suff: 'B', orbe: 'Or', obscur: false,
    sol: { base: '#2f1920', joint: '#1a0c11', clair: '#47262f', sombre: '#24121a' }, damier: '#3d2028',
    mur: { base: '#2a1a1f', joint: '#160c10', clair: '#3d262d', sombre: '#20131a' },
    bloc: { dessus: '#5a341f', clair: '#7a4a2c', face: '#2a170e', joint: '#3a2014' },
    cadre: '#5a3a40', plafond: '#0c0608', grille: '#4a2a30', fond: '#0a0406',
    ennemis: ['fantome', 'chevalier', 'chauve'], vagues: [[1, ['fantome', 'chauve']], [7, ['chevalier']], [16, ['gargouille']], [28, ['archer']]], champions: ['chevalier', 'fantome', 'gargouille', 'chevalier'], boss: 'gardien', nomBoss: 'LE GARDIEN DE LA NEF', nomBossEn: 'THE NAVE WARDEN',
    accent: '#e3b44c',
  },
  {
    nom: 'CATACOMBES', nomEn: 'CATACOMBS', suff: 'C', orbe: 'Vert', obscur: true,
    sol: { base: '#2b2a1f', joint: '#1c1b13', clair: '#3a3828', sombre: '#23221a' },
    mur: { base: '#3b3628', joint: '#211e15', clair: '#4d4734', sombre: '#2d291e' },
    bloc: { dessus: '#5a5440', clair: '#7a7258', face: '#2d291e', joint: '#46402f' },
    cadre: '#4d4734', plafond: '#070806', grille: '#040403', fond: '#040403',
    ennemis: ['squelette', 'fantome', 'chauve'], vagues: [[1, ['squelette', 'crane']], [8, ['fantome']], [16, ['archer']], [26, ['chauve', 'gargouille']]], champions: ['crane', 'squelette', 'archer', 'fantome'], boss: 'roi', nomBoss: 'LE ROI DES OSSEMENTS', nomBossEn: 'THE BONE KING',
    accent: '#7fffb0',
  },
];

// Plans des salles : obstacles en tuiles [x, y, largeur, hauteur, type] ; '#' bloc, 'o' fosse.
const PLANS = [
  [[2, 5, 2, 2, '#'], [11, 5, 2, 2, '#'], [2, 15, 2, 2, '#'], [11, 15, 2, 2, '#']],
  [[5, 8, 5, 1, '#'], [1, 13, 3, 1, '#'], [11, 13, 3, 1, '#']],
  [[3, 6, 3, 3, 'o'], [9, 11, 3, 3, 'o'], [6, 16, 3, 1, '#']],
  [[0, 9, 5, 1, '#'], [10, 9, 5, 1, '#'], [7, 14, 1, 1, '#']],
  [[7, 6, 1, 5, '#'], [5, 8, 5, 1, '#'], [2, 15, 1, 1, '#'], [12, 15, 1, 1, '#']],
  [[2, 10, 4, 2, 'o'], [9, 10, 4, 2, 'o'], [7, 5, 1, 1, '#']],
  [[1, 7, 4, 1, '#'], [10, 7, 4, 1, '#'], [1, 12, 4, 1, '#'], [10, 12, 4, 1, '#']],
  [[4, 4, 1, 1, '#'], [10, 4, 1, 1, '#'], [7, 9, 1, 1, '#'], [4, 14, 1, 1, '#'], [10, 14, 1, 1, '#'], [6, 18, 3, 1, 'o']],
];
const PLAN_BOSS = [[2, 4, 1, 1, '#'], [12, 4, 1, 1, '#'], [2, 15, 1, 1, '#'], [12, 15, 1, 1, '#']];

function aleaSeme(seed) {
  return function () {
    seed |= 0; seed = seed + 0x6D2B79F5 | 0;
    let t = Math.imul(seed ^ seed >>> 15, 1 | seed);
    t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
    return ((t ^ t >>> 14) >>> 0) / 4294967296;
  };
}

function creerGrille(plan) {
  const g = Array.from({ length: AH }, () => Array(AW).fill('.'));
  for (const [x, y, w, h, t] of plan) for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) if (g[j] && g[j][i] !== undefined) g[j][i] = t;
  return g;
}

function dalles(x, x0, y0, x1, y1, c, rnd, tw = 10, th = 10, decale = true, damier = null, points = 2) {
  x.fillStyle = c.base; x.fillRect(x0, y0, x1 - x0, y1 - y0);
  let ligne = 0;
  for (let y = y0; y < y1; y += th, ligne++) {
    const hh = Math.min(th, y1 - y);
    const off = (decale && ligne % 2) ? Math.floor(tw / 2) : 0;
    let col = 0;
    for (let xx = x0 - off; xx < x1; xx += tw, col++) {
      const a = Math.max(xx, x0), b = Math.min(xx + tw, x1);
      if (b <= a) continue;
      if (damier && (ligne + col) % 2) { x.fillStyle = damier; x.fillRect(a, y, b - a, hh); }
      if (rnd() < 0.55) { x.fillStyle = c.clair; x.fillRect(a, y, b - a - 1, 1); }
      if (rnd() < 0.35 && hh > 3) { x.fillStyle = c.sombre; x.fillRect(a, y + hh - 2, b - a - 1, 1); }
      for (let k = 0; k < points; k++) {
        x.fillStyle = rnd() < 0.5 ? c.clair : c.sombre;
        x.fillRect(a + Math.floor(rnd() * Math.max(1, b - a - 1)), y + 1 + Math.floor(rnd() * Math.max(1, hh - 2)), 1, 1);
      }
      if (rnd() < 0.07 && hh >= 8 && b - a >= 6) {
        let cx = a + 2, cy = y + 2;
        x.fillStyle = c.joint;
        for (let k = 0; k < 4; k++) { x.fillRect(cx, cy, 1, 1); cx += rnd() < 0.5 ? 1 : 0; cy++; }
      }
      x.fillStyle = c.joint; x.fillRect(b - 1, y, 1, hh);
    }
    x.fillStyle = c.joint; x.fillRect(x0, y + hh - 1, x1 - x0, 1);
  }
}

function disquePix(x, cx, cy, r, couleur, alpha = 1, r0 = -1) {
  x.fillStyle = couleur; x.globalAlpha = alpha;
  for (let j = Math.floor(cy - r) - 1; j <= cy + r + 1; j++) for (let i = Math.floor(cx - r) - 1; i <= cx + r + 1; i++) {
    const d = Math.hypot(i + .5 - cx, j + .5 - cy);
    if (d <= r && d > r0) x.fillRect(i, j, 1, 1);
  }
  x.globalAlpha = 1;
}

function arche(x, cx, haut, w, h, fn) {
  const x0 = cx - Math.floor(w / 2), r = w / 2;
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
    const dedans = (rr) => j >= r ? Math.abs(i + .5 - r) <= rr : Math.hypot(i + .5 - r, j + .5 - r) <= rr;
    const c = fn(i, j, dedans);
    if (c) { x.fillStyle = c; x.fillRect(x0 + i, haut + j, 1, 1); }
  }
}

function fenetre(x, cx, haut, w, h, cadre, ciel, lune, rnd) {
  arche(x, cx, haut, w, h, (i, j, d) => d(w / 2 - 2) ? ciel : (d(w / 2) ? cadre : null));
  const x0 = cx - Math.floor(w / 2);
  for (let k = 0; k < 6; k++) {
    x.globalAlpha = 0.5 + rnd() * 0.5; x.fillStyle = '#c9d3ff';
    x.fillRect(x0 + 3 + Math.floor(rnd() * (w - 6)), haut + 4 + Math.floor(rnd() * (h - 7)), 1, 1);
  }
  x.globalAlpha = 1;
  if (lune) { disquePix(x, cx, haut + 9, 4.4, '#f2ecd0'); disquePix(x, cx + 1.6, haut + 8, 4, ciel); }
  x.fillStyle = cadre; x.fillRect(cx, haut + 2, 1, h - 2); x.fillRect(x0 + 2, haut + Math.floor(h / 2) + 2, w - 4, 1);
}

function rosace(x, cx, cy, r) {
  const cols = ['#c0392b', '#2e86c1', '#f1c40f', '#27ae60', '#8e44ad', '#2e86c1', '#e67e22', '#c0392b'];
  disquePix(x, cx, cy, r + 4, '#ff6a4a', 0.08);
  for (let j = Math.floor(cy - r) - 1; j <= cy + r + 1; j++) for (let i = Math.floor(cx - r) - 1; i <= cx + r + 1; i++) {
    const px = i + .5 - cx, py = j + .5 - cy, d = Math.hypot(px, py);
    if (d > r) continue;
    let c;
    if (d > r - 1.5) c = '#8a7a5a';
    else if (d < 1.8) c = '#f1c40f';
    else if (d < 2.8) c = '#0d0a0c';
    else {
      const a = (Math.atan2(py, px) + Math.PI) / (2 * Math.PI) * 8;
      if (Math.abs(a - Math.round(a)) < 0.1 || Math.abs(d - r * 0.6) < 0.6) c = '#0d0a0c';
      else c = cols[(Math.floor(a) % 8 + (d < r * 0.6 ? 1 : 0)) % 8];
    }
    x.fillStyle = c; x.fillRect(i, j, 1, 1);
  }
}

// Dessine le décor complet d'une salle. Retourne les sources de lumière fixes (coordonnées de salle).
function construireDecor(cnv, chap, grille, graine, OX, OY, LW, LH) {
  const x = cnv.getContext('2d');
  const C = CHAPITRES[chap];
  const rnd = aleaSeme(graine);
  x.fillStyle = C.plafond; x.fillRect(0, 0, LW, LH);
  const hautMur = OY - MURH;
  // le mur continue jusqu'en haut de l'écran (derrière l'encoche et le bandeau), assombri vers le haut
  const debutMur = hautMur - Math.ceil(hautMur / 8) * 8;
  dalles(x, 0, debutMur, LW, LH, C.mur, rnd, 8, 4, true, null, 1);
  for (let yy = 0; yy < hautMur; yy += 2) {
    const k = 1 - yy / Math.max(1, hautMur);
    x.globalAlpha = 0.25 + 0.5 * k; x.fillStyle = '#07050c'; x.fillRect(0, yy, LW, 2);
  }
  x.globalAlpha = 1;
  // corniche au-dessus du mur de la salle
  x.fillStyle = '#07050c'; x.fillRect(0, hautMur - 2, LW, 2);
  x.fillStyle = C.mur.clair; x.fillRect(0, hautMur - 3, LW, 1);
  // assombrir les côtés
  x.fillStyle = '#000'; x.globalAlpha = 0.25;
  x.fillRect(0, OY, OX, LH - OY); x.fillRect(OX + ARW, OY, LW - OX - ARW, LH - OY);
  x.globalAlpha = 1;
  const lumieres = [];
  const mx = OX + ARW / 2;
  if (chap === 0) {
    fenetre(x, OX + 24, hautMur + 3, 15, 23, C.cadre, '#0d1030', true, rnd);
    fenetre(x, OX + ARW - 24, hautMur + 3, 15, 23, C.cadre, '#0d1030', false, rnd);
    lumieres.push({ x: 46, y: -12, r: 22, type: 'bougie' }, { x: ARW - 46, y: -12, r: 22, type: 'bougie' });
  } else if (chap === 1) {
    rosace(x, OX + 30, hautMur + 13, 10);
    rosace(x, OX + ARW - 30, hautMur + 13, 10);
    lumieres.push({ x: 52, y: -12, r: 22, type: 'bougie' }, { x: ARW - 52, y: -12, r: 22, type: 'bougie' });
  } else {
    x.fillStyle = '#2d291e'; x.fillRect(0, hautMur, LW, MURH);
    for (let ry = 0; ry < 3; ry++) {
      for (let cx = (ry % 2) * 5 - 10; cx < LW; cx += 10) {
        const ax = cx - OX;
        if (ax > ARW / 2 - 14 && ax < ARW / 2 + 12) continue;
        const yy = hautMur + 2 + ry * 9;
        x.fillStyle = '#14120c'; x.fillRect(cx, yy, 8, 7);
        x.fillStyle = '#4d4734'; x.fillRect(cx, yy + 7, 8, 1);
        x.drawImage(SP.crane.n, cx + 1, yy + 2);
      }
    }
    lumieres.push({ x: 22, y: -13, r: 30, type: 'torche' }, { x: ARW - 22, y: -13, r: 30, type: 'torche' });
  }
  // porte
  arche(x, mx, OY - 24, 22, 24, (i, j, d) => d(9) ? C.fond : (d(11) ? C.cadre : null));
  // sol
  if (chap === 1) {
    dalles(x, OX, OY, OX + ARW, OY + ARH, C.sol, rnd, 10, 10, false, C.damier, 1);
    x.fillStyle = '#8e1b2a'; x.fillRect(mx - 13, OY, 26, ARH);
    x.fillStyle = '#d9a441'; x.fillRect(mx - 13, OY, 1, ARH); x.fillRect(mx + 12, OY, 1, ARH);
    x.fillStyle = '#6e1220'; x.fillRect(mx - 11, OY, 1, ARH); x.fillRect(mx + 10, OY, 1, ARH);
    x.fillStyle = '#d9a441';
    for (let yy = OY + 8; yy < OY + ARH; yy += 14) { x.fillRect(mx - 1, yy, 2, 1); x.fillRect(mx - 2, yy + 1, 4, 1); x.fillRect(mx - 1, yy + 2, 2, 1); }
  } else if (chap === 2) {
    dalles(x, OX, OY, OX + ARW, OY + ARH, C.sol, rnd, 12, 8, true, null, 4);
    for (let k = 0; k < 9; k++) {
      const bx = OX + 6 + Math.floor(rnd() * (ARW - 14)), by = OY + 6 + Math.floor(rnd() * (ARH - 12));
      const tx = Math.floor((bx - OX) / TUILE), ty = Math.floor((by - OY) / TUILE);
      if (grille[ty] && grille[ty][tx] === '.') x.drawImage(creerSprite(DESSINS.os, { b: '#6f6850' }).n, bx, by);
    }
  } else {
    dalles(x, OX, OY, OX + ARW, OY + ARH, C.sol, rnd, 10, 10, true, null, 2);
    x.fillStyle = '#3a2050'; x.globalAlpha = 0.3; x.fillRect(mx - 11, OY, 22, ARH); x.globalAlpha = 1;
  }
  // ombres des murs
  x.fillStyle = '#000'; x.globalAlpha = 0.4; x.fillRect(OX, OY, ARW, 3);
  x.globalAlpha = 0.22; x.fillRect(OX, OY, 3, ARH); x.fillRect(OX + ARW - 3, OY, 3, ARH);
  x.globalAlpha = 1;
  x.fillStyle = C.cadre; x.fillRect(OX - 1, OY + ARH, ARW + 2, 1);
  // fosses
  for (let ty = 0; ty < AH; ty++) for (let tx = 0; tx < AW; tx++) {
    if (grille[ty][tx] !== 'o') continue;
    const px = OX + tx * TUILE, py = OY + ty * TUILE;
    const haut = !grille[ty - 1] || grille[ty - 1][tx] !== 'o';
    x.fillStyle = '#050504'; x.fillRect(px, py, TUILE, TUILE);
    if (haut) { x.fillStyle = '#14130c'; x.fillRect(px, py, TUILE, 3); x.fillStyle = C.sol.sombre; x.fillRect(px, py, TUILE, 1); }
    x.fillStyle = C.sol.clair;
    if (!grille[ty + 1] || grille[ty + 1][tx] !== 'o') x.fillRect(px, py + TUILE - 1, TUILE, 1);
    if (grille[ty][tx - 1] !== 'o') x.fillRect(px, py, 1, TUILE);
    if (grille[ty][tx + 1] !== 'o') x.fillRect(px + TUILE - 1, py, 1, TUILE);
  }
  // blocs (vue 3/4 : dessus clair, face sombre)
  for (let ty = 0; ty < AH; ty++) for (let tx = 0; tx < AW; tx++) {
    if (grille[ty][tx] !== '#') continue;
    const px = OX + tx * TUILE, py = OY + ty * TUILE;
    const dessous = grille[ty + 1] && grille[ty + 1][tx] === '#';
    if (!dessous) { x.fillStyle = '#000'; x.globalAlpha = 0.3; x.fillRect(px + 2, py + TUILE, TUILE, 3); x.globalAlpha = 1; }
    x.fillStyle = C.bloc.face; x.fillRect(px, py + 3, TUILE, TUILE - 3);
    x.fillStyle = C.bloc.joint; x.fillRect(px, py + 6, TUILE, 1);
    x.fillStyle = C.bloc.dessus; x.fillRect(px, py - 4, TUILE, 7);
    x.fillStyle = C.bloc.clair; x.fillRect(px, py - 4, TUILE, 1);
    if (grille[ty][tx - 1] !== '#') x.fillRect(px, py - 4, 1, 7);
    x.fillStyle = C.bloc.joint;
    if (grille[ty][tx + 1] !== '#') x.fillRect(px + TUILE - 1, py - 4, 1, TUILE + 4);
    if (chap === 1) { x.fillStyle = C.bloc.joint; x.fillRect(px, py - 1, TUILE, 1); }
    if (chap === 2 && (tx + ty) % 2 === 0) x.drawImage(SP.crane.n, px + 3, py - 3);
  }
  return lumieres;
}

// Ciel de l'accueil : lune de sang et château
function construireAccueil(cnv, LW, LH, aube = false) {
  const x = cnv.getContext('2d');
  const bandes = aube
    ? ['#2a2450', '#3c2c5e', '#5a3468', '#7e3f6a', '#a8506a', '#d0675e', '#ec8a5a', '#ffb565']
    : ['#07061a', '#0d0a24', '#140d2e', '#1d1036', '#2a1238', '#3a1436', '#4e1832', '#62202e'];
  const hb = Math.ceil(LH * 0.62 / bandes.length);
  bandes.forEach((c, i) => {
    x.fillStyle = c; x.fillRect(0, i * hb, LW, hb);
    if (i + 1 < bandes.length) {
      x.fillStyle = bandes[i + 1];
      for (let dx = 0; dx < LW; dx += 2) { x.fillRect(dx, i * hb + hb - 2, 1, 1); x.fillRect(dx + 1, i * hb + hb - 1, 1, 1); }
    }
  });
  const rnd = aleaSeme(42);
  for (let k = 0; k < 50; k++) { x.globalAlpha = (0.4 + rnd() * 0.6) * (aube ? 0.25 : 1); x.fillStyle = '#e8e4ff'; x.fillRect(Math.floor(rnd() * LW), Math.floor(rnd() * LH * 0.35), 1, 1); }
  x.globalAlpha = 1;
  if (aube) {
    // soleil levant, en partie caché par le château
    const sx = LW * 0.5, sy = LH * 0.5;
    disquePix(x, sx, sy, 46, '#ffe08a', 0.08); disquePix(x, sx, sy, 36, '#ffd27a', 0.12);
    disquePix(x, sx, sy, 26, '#ffd27a'); disquePix(x, sx - 2, sy - 2, 23, '#fff0b8');
    x.fillStyle = '#ffe9a8'; x.globalAlpha = 0.5;
    for (let k = 0; k < 7; k++) { const a = -Math.PI * (0.1 + k * 0.13); for (let r = 32; r < 70; r += 3) x.fillRect(Math.round(sx + Math.cos(a) * r), Math.round(sy + Math.sin(a) * r), 1, 1); }
    x.globalAlpha = 1;
  } else {
    const lx = LW * 0.68, ly = LH * 0.2;
    disquePix(x, lx, ly, 30, '#ff5a4a', 0.06); disquePix(x, lx, ly, 24, '#ff5a4a', 0.1);
    disquePix(x, lx, ly, 18, '#d8473f'); disquePix(x, lx - 2, ly - 2, 15.5, '#e8584a');
    for (const [dx, dy, r] of [[-6, -6, 3], [6, 6, 2.5], [3, -8, 1.6], [-8, 6, 1.8]]) disquePix(x, lx + dx, ly + dy, r, '#b83a36');
  }
  const sil = aube ? '#1c1226' : '#0a0712', sol = Math.floor(LH * 0.6);
  x.fillStyle = sil;
  for (let i = 0; i < LW; i++) { const h = Math.floor(10 * Math.sin((i + 10) / 26)); x.fillRect(i, sol - 20 + h, 1, LH); }
  const tours = [[0.06, 6, 0.36], [0.17, 9, 0.27], [0.26, 7, 0.33], [0.37, 12, 0.22], [0.48, 8, 0.3], [0.58, 14, 0.18], [0.71, 7, 0.28], [0.8, 10, 0.24], [0.91, 7, 0.34]];
  const r2 = aleaSeme(7);
  for (const [fx, w, fh] of tours) {
    const tx = Math.floor(fx * LW), top = Math.floor(LH * fh) + 30;
    x.fillStyle = sil; x.fillRect(tx, top, w, sol - top + 5);
    for (let k = tx; k < tx + w; k += 2) x.fillRect(k, top - 2, 1, 2);
    if (w >= 9) {
      for (let j = 0; j < Math.floor(w / 2) + 2; j++) { const ww = w + 2 - 2 * j; if (ww > 0) x.fillRect(tx + j - 1, top - 1 - j * 2, ww, 2); }
      x.fillRect(tx + Math.floor(w / 2), top - w - 4, 1, 4);
    }
    for (let k = 0; k < 2; k++) if (r2() < 0.8) {
      const wx = tx + 1 + Math.floor(r2() * Math.max(1, w - 3)), wy = top + 6 + Math.floor(r2() * 30);
      x.fillStyle = '#ffb347'; x.fillRect(wx, wy, 1, 2); x.fillStyle = '#ffe08a'; x.fillRect(wx, wy, 1, 1);
    }
  }
  x.fillStyle = aube ? '#ffc890' : '#8a6aa8';
  for (const [yy, a] of [[sol - 10, 0.1], [sol - 4, 0.14], [sol + 2, 0.08]]) { x.globalAlpha = a; x.fillRect(0, yy, LW, 3); }
  x.globalAlpha = 1;
  x.fillStyle = '#07050c'; x.fillRect(0, sol + 6, LW, LH);
}
