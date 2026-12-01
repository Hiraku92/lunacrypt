'use strict';
// Le Comte Utarefson (« Nosferatu » à l'envers), boss de la Cathédrale écarlate.
// Phase 1 : il plane, tire en éventail, se dissout en nuée de chauves-souris, fait jaillir des lances de sang du sol,
// fonce en laissant des traînées et des perles de sang. Sous la moitié de sa vie : il déploie sa cape (phase 2), la salle rougit,
// tout va plus vite et il ajoute une pluie de sang.

// moitié gauche du comte (colonne 11 = axe) : le dessin est symétrique
const COMTE_DEMI = [
  '.........kk',
  '.......kkhh',
  '......khhhh',
  '.Rk..khhhhh',
  '.Rrk.khsssh',
  '.Rrrkkhhsss',
  '.RrrkkSehhs',
  '.RrrkkSssss',
  '.RrrkkSsSSs',
  '.RrrRkkSwkk',
  '.RrRk.kkSSS',
  'kRRkkkkkwww',
  'kccccckwvwg',
  'kcccccvvvwg',
  'kccccccvvvw',
  'kccRcccvvvv',
  'kccRccckvvv',
  'kccRrccckvv',
  '.kcRrccccvv',
  '.kcRrcccccv',
  '..kRrcccccc',
  '..kRrcccccc',
  '..kRrrccccc',
  '.kRrrcccccc',
  'kRrrccccccc',
  'kkRkkckkckk',
];
const COMTE_LIGNES = COMTE_DEMI.map(r => r + r.slice(0, -1).split('').reverse().join(''));
const COMTE_PAL = { k: '#08040c', h: '#1c1428', s: '#e4dcee', S: '#a898c4', e: '#ff2a3a', w: '#ece6f4', g: '#e3b44c', v: '#4a1630', c: '#1e0c1c', R: '#8a1028', r: '#d0263e', b: '#0c0810' };
const COMTE_ECH = 2;

// cape qui ondule : le bas de la cape se décale d'un pixel
function comteOndule(l) {
  return l.map((r, j) => (j >= 19 ? '.' + r.slice(0, -1) : r));
}
// cape déployée en ailes de chauve-souris (bords festonnés, nervures)
function comteAiles(l) {
  const W = 10;
  return l.map((r, y) => {
    let gauche = '';
    for (let dx = W; dx >= 1; dx--) {
      const haut = 11 - Math.round(dx * 0.75), bas = 24 - Math.round(dx * 0.55) - (dx % 3 === 0 ? 2 : 0);
      let c = '.';
      if (y >= haut && y <= bas) {
        if (y === haut || y === bas || dx === W) c = 'k';
        else if (dx % 3 === 0 && y < bas - 1) c = 'R';
        else if (dx <= 2) c = 'r';
        else c = y - haut < 2 ? 'R' : 'c';
      }
      gauche += c;
    }
    return gauche + r + gauche.split('').reverse().join('');
  });
}

function spritesComte() {
  if (SP.comte) return;
  const rouge = {};
  for (const k in COMTE_PAL) rouge[k] = '#ff2a3a';
  const ailes = comteAiles(COMTE_LIGNES);
  SP.comte = creerSprite(COMTE_LIGNES, COMTE_PAL);
  SP.comte2 = creerSprite(comteOndule(COMTE_LIGNES), COMTE_PAL);
  SP.comteAiles = creerSprite(ailes, COMTE_PAL);
  SP.comteAiles2 = creerSprite(comteOndule(ailes), COMTE_PAL);
  SP.comteRouge = creerSprite(COMTE_LIGNES, rouge);
  SP.comteAilesRouge = creerSprite(ailes, rouge);
  SP.portraitComte = creerSprite(COMTE_LIGNES.slice(0, 12), COMTE_PAL, 2);
}

function creerComte() {
  spritesComte();
  const pv = Math.round(620 * multPv());
  G.pieges = []; G.fxBats = []; G.teinte = 0; G.flashR = 0;
  return { type: 'comte', boss: true, x: ARW / 2, y: 70, r: 10, pv, pvMax: pv, contact: 16, xp: 45, vol: true, t: 0, mode: 'intro', cycle: -1, phase: 1,
    apparition: 0, flash: 0, face: 1, alpha: 0, anim: 0, orbCd: 0, traces: [], intangible: true, ailes: true, n: 0, hx: G.heros.x, hy: G.heros.y, hvx: 0, hvy: 0 };
}

const COMTE_CYCLE1 = ['plane', 'eventail', 'nuee', 'plane', 'lances', 'vise', 'croix'];
const COMTE_CYCLE2 = ['plane', 'nuee', 'lances', 'croix', 'vise', 'pluie', 'lances', 'eventail'];

function chauveDeco(x, y, vx, vy, t) { G.fxBats.push({ x, y, vx, vy, t, a: Math.random() * 6 }); }

function iaComte(e, dt, dx, dy) {
  const h = G.heros, p2 = e.phase === 2, k = p2 ? 1.25 : 1, dg = degE(12), cy = e.y - 30;
  e.t += dt * (k - 1);
  // vitesse du héros (pour viser là où il va)
  e.hvx = e.hvx * 0.85 + (h.x - e.hx) / Math.max(dt, 1e-3) * 0.15; e.hvy = e.hvy * 0.85 + (h.y - e.hy) / Math.max(dt, 1e-3) * 0.15;
  e.hx = h.x; e.hy = h.y;
  const viser = () => Math.atan2(h.y - 5 - cy, h.x - e.x);
  const cycle = p2 ? COMTE_CYCLE2 : COMTE_CYCLE1;
  const suivant = () => { e.cycle++; e.mode = cycle[e.cycle % cycle.length]; e.t = 0; e.n = 0; e.tirT = 0; e.cible = pointComte(); };
  e.ailes = false;
  for (const tr of e.traces) tr.t -= dt;
  e.traces = e.traces.filter(tr => tr.t > 0);
  // aura de sang qui monte
  if (e.alpha > 0.5 && Math.random() < dt * (p2 ? 34 : 14)) G.parts.push({ x: e.x + (Math.random() - 0.5) * 22, y: e.y - 8 - Math.random() * 36, vx: (Math.random() - 0.5) * 6, vy: -12 - Math.random() * 14, t: 0.7, col: Math.random() < 0.55 ? '#ff2a3a' : '#8a1028', g: 0 });

  if (e.mode === 'intro') {
    e.intangible = true; e.ailes = e.t > 1.3;
    if (e.t < 1.2 && Math.random() < dt * 26) { const a = Math.random() * 6.28, R = 70; chauveDeco(e.x + Math.cos(a) * R, cy + Math.sin(a) * R, -Math.cos(a) * R / 0.55, -Math.sin(a) * R / 0.55, 0.55); }
    e.alpha = Math.max(0, Math.min(1, (e.t - 0.6) / 0.8));
    if (e.t > 1.3 && !e.rit) { e.rit = true; SFX.jouer('rire'); G.secousse = 0.35; G.flashR = 0.5; }
    if (e.t > 2.4) { e.intangible = false; e.alpha = 1; suivant(); }
    return;
  }
  // passage en phase 2
  if (!p2 && e.pv < e.pvMax * 0.5 && e.mode !== 'nuee') { e.mode = 'transfo'; e.t = 0; e.n = 0; e.phase = 2; e.alpha = 1; G.tirsE = G.tirsE.filter(b => b.sorte === 'nuee'); G.pieges = []; }

  switch (e.mode) {
    case 'transfo': {
      e.intangible = true; e.ailes = true;
      e.x += (ARW / 2 - e.x) * Math.min(1, dt * 3); e.y += (64 - e.y) * Math.min(1, dt * 3);
      G.teinte = Math.min(1, G.teinte + dt * 0.7);
      G.secousse = Math.max(G.secousse, 0.1);
      if (e.n === 0) { e.n = 1; SFX.jouer('transfo'); G.flashR = 0.8; for (let i = 0; i < 24; i++) { const a = i / 24 * 6.28; chauveDeco(e.x, cy, Math.cos(a) * 90, Math.sin(a) * 90, 0.7); } }
      if (e.t > 0.9 && e.n === 1) { e.n = 2; anneauE(e.x, cy, 16, 0, 44, 'sang', dg); SFX.jouer('rire'); }
      if (e.t > 1.6 && e.n === 2) { e.n = 3; anneauE(e.x, cy, 16, Math.PI / 16, 44, 'sang', dg); }
      if (e.t > 2.6) { e.intangible = false; e.cycle = -1; suivant(); }
      break;
    }
    case 'plane': {
      const tx = e.cible.x - e.x, ty = e.cible.y - e.y, td = Math.hypot(tx, ty);
      if (td > 2) deplacer(e, tx / td * 42 * k * dt, ty / td * 42 * k * dt, true); else e.cible = pointComte();
      e.tirT += dt * k;
      if (e.tirT > 0.85) { e.tirT = 0; eventailE(e.x, cy, viser(), p2 ? 5 : 3, 0.2, 62, 'sang', dg); SFX.jouer('tirE'); }
      if (e.t > 1.7) suivant();
      break;
    }
    case 'eventail': {
      e.ailes = e.t < 0.35;
      const vagues = p2 ? 4 : 3;
      for (let i = 0; i < vagues; i++) if (e.t > 0.35 + i * 0.4 && e.n === i) {
        e.n++;
        eventailE(e.x, cy, viser() + (i % 2 ? 0.1 : 0), p2 ? 7 : 5, 0.21, 60, 'sang', dg);
        SFX.jouer('tirE');
      }
      if (e.t > 0.6 + vagues * 0.4) suivant();
      break;
    }
    case 'nuee': {
      if (e.t < 0.6) {
        e.ailes = true;
        if (Math.random() < dt * 30) G.parts.push({ x: e.x + (Math.random() - 0.5) * 34, y: cy + (Math.random() - 0.5) * 20, vx: 0, vy: -20, t: 0.4, col: '#1e0c1c', g: 0 });
      } else if (e.n === 0) {
        e.n = 1; e.intangible = true; e.alpha = 0; SFX.jouer('nuee');
        for (let i = 0; i < 18; i++) { const a = Math.random() * 6.28, v = 40 + Math.random() * 60; chauveDeco(e.x, cy, Math.cos(a) * v, Math.sin(a) * v, 0.6 + Math.random() * 0.3); }
        const nb = p2 ? 12 : 8, a0 = viser();
        for (let i = 0; i < nb; i++) {
          const a = a0 + (i / (nb - 1) - 0.5) * 2.6;
          tirE(e.x, cy, a, 48 + Math.random() * 10, 'nuee', dg);
          const b = G.tirsE[G.tirsE.length - 1]; b.guide = 0.9 + Math.random() * 0.4; b.r = 3; b.vie = 4;
        }
        // il réapparaît de l'autre côté du héros
        e.dest = { x: Math.max(24, Math.min(ARW - 24, ARW - h.x + (Math.random() - 0.5) * 30)), y: 40 + Math.random() * 40 };
      } else if (e.n === 1 && e.t > 1.9) {
        e.n = 2; e.x = e.dest.x; e.y = e.dest.y;
        for (let i = 0; i < 16; i++) { const a = i / 16 * 6.28; chauveDeco(e.x + Math.cos(a) * 40, e.y - 30 + Math.sin(a) * 40, -Math.cos(a) * 80, -Math.sin(a) * 80, 0.45); }
      } else if (e.n === 2 && e.t > 2.35) {
        e.n = 3; e.alpha = 1; e.intangible = false; G.secousse = 0.2;
        anneauE(e.x, e.y - 30, p2 ? 16 : 12, Math.random(), 50, 'sang', dg); SFX.jouer('rire');
      }
      if (e.n === 2) e.alpha = Math.min(1, (e.t - 1.9) / 0.45) * 0.45;
      if (e.t > 2.7) suivant();
      break;
    }
    case 'lances': {
      e.ailes = e.t < 0.6;
      const poser = (n) => {
        const px = h.x + e.hvx * 0.5, py = h.y + e.hvy * 0.5;
        piege(px, py);
        for (let i = 0; i < n; i++) { const a = i / n * 6.28 + Math.random(), R = 22; piege(px + Math.cos(a) * R, py + Math.sin(a) * R); }
        SFX.jouer('apparition');
      };
      if (e.t > 0.4 && e.n === 0) { e.n = 1; poser(p2 ? 3 : 2); }
      if (p2 && e.t > 1.3 && e.n === 1) { e.n = 2; poser(1); }
      if (e.t > (p2 ? 2.4 : 1.8)) suivant();
      break;
    }
    case 'vise': {
      e.ang = Math.atan2(h.y - e.y, h.x - e.x);
      if (e.t > 0.75 / k) { e.mode = 'ruee'; e.t = 0; e.n = 0; e.vx = Math.cos(e.ang) * 175; e.vy = Math.sin(e.ang) * 175; e.gouttes = 0; e.tr = 0; SFX.jouer('charge'); }
      break;
    }
    case 'ruee': {
      deplacer(e, e.vx * dt, e.vy * dt, true);
      e.tr += dt; e.gouttes += dt;
      if (e.tr > 0.05) { e.tr = 0; e.traces.push({ x: e.x, y: e.y, t: 0.35 }); }
      if (e.gouttes > 0.09) {
        e.gouttes = 0;
        const perp = Math.atan2(e.vy, e.vx) + Math.PI / 2;
        for (const s of [0, Math.PI]) { tirE(e.x, e.y - 14, 0, 0, 'sang', dg); const b = G.tirsE[G.tirsE.length - 1]; b.retard = 0.55; b.va = perp + s; b.vv = 46; }
      }
      if (e.t > 0.42) {
        e.dash = (e.dash || 0) + 1;
        if (p2 && e.dash % 2 === 1) { e.mode = 'vise'; e.t = 0.3; } else suivant();
      }
      break;
    }
    case 'croix': {
      e.ailes = true;
      e.emT = (e.emT || 0) + dt * k; e.spA = e.spA || 0;
      const bras = p2 ? 3 : 2;
      while (e.emT > 0.11) {
        e.emT -= 0.11; e.spA += p2 && e.cycle % 2 ? -0.27 : 0.27;
        for (let i = 0; i < bras; i++) tirE(e.x, cy, e.spA + i * Math.PI * 2 / bras, 55, 'sang', dg);
        SFX.jouer('tirE');
      }
      if (e.t > 2.2) suivant();
      break;
    }
    case 'pluie': {
      e.ailes = true;
      e.emT = (e.emT || 0) + dt;
      while (e.emT > 0.15) {
        e.emT -= 0.15;
        tirE(6 + Math.random() * (ARW - 12), 3, Math.PI / 2 + (Math.random() - 0.5) * 0.3, 70 + Math.random() * 15, 'sang', dg);
      }
      if (e.t > 2.3) suivant();
      break;
    }
  }
}

function pointComte() { return { x: 26 + Math.random() * (ARW - 52), y: 38 + Math.random() * 60 }; }

// lance de sang : un cercle prévient, puis des pointes jaillissent du sol
function piege(x, y) {
  x = Math.max(6, Math.min(ARW - 6, x)); y = Math.max(10, Math.min(ARH - 6, y));
  G.pieges.push({ x, y, t: 0.9, r: 9 });
}

// effets du comte à chaque image : lances, perles qui attendent, chauves-souris guidées, décor
function majComteFx(dt) {
  const h = G.heros;
  if (G.flashR > 0) G.flashR = Math.max(0, G.flashR - dt * 1.6);
  if (!G.pieges) return;
  for (const p of G.pieges) {
    p.t -= dt;
    if (p.t <= 0 && !p.fait) {
      p.fait = true;
      SFX.jouer('sang'); G.secousse = Math.max(G.secousse, 0.12);
      for (let i = 0; i < 10; i++) G.parts.push({ x: p.x + (Math.random() - 0.5) * 12, y: p.y, vx: (Math.random() - 0.5) * 40, vy: -40 - Math.random() * 50, t: 0.5, col: Math.random() < 0.5 ? '#ff2a3a' : '#ff8a9a', g: 160 });
      if (Math.hypot(h.x - p.x, h.y - p.y) < p.r + 2) blesserHeros(degE(13));
    }
  }
  G.pieges = G.pieges.filter(p => p.t > -0.4);
  for (const b of G.tirsE) {
    if (b.retard > 0) { b.retard -= dt; if (b.retard <= 0) { b.vx = Math.cos(b.va) * b.vv; b.vy = Math.sin(b.va) * b.vv; } }
    if (b.guide > 0) {
      b.guide -= dt;
      const a = Math.atan2(h.y - 5 - b.y, h.x - b.x), v = Math.hypot(b.vx, b.vy), cur = Math.atan2(b.vy, b.vx);
      let da = a - cur; while (da > Math.PI) da -= 6.283; while (da < -Math.PI) da += 6.283;
      const n = cur + Math.max(-2.2 * dt, Math.min(2.2 * dt, da));
      b.vx = Math.cos(n) * v; b.vy = Math.sin(n) * v;
    }
  }
  for (const c of G.fxBats) { c.t -= dt; c.x += c.vx * dt; c.y += c.vy * dt; c.a += dt; }
  G.fxBats = G.fxBats.filter(c => c.t > 0);
  if (!G.ennemis.some(e => e.type === 'comte')) G.teinte = Math.max(0, G.teinte - dt * 0.5);
}

function mortComte(e) {
  for (let i = 0; i < 40; i++) { const a = Math.random() * 6.28, v = 50 + Math.random() * 90; chauveDeco(e.x, e.y - 30, Math.cos(a) * v, Math.sin(a) * v - 20, 0.8 + Math.random() * 0.6); }
  G.pieges = []; G.flashR = 1; G.secousse = 0.8;
}

// ------------------------------------------------------------------ dessin
function dessinerComte(e) {
  const p2 = e.phase === 2, vole = Math.round(Math.sin(e.anim * 2.4) * 2) + 7;
  const ond = Math.floor(e.anim * 5) % 2;
  const sp = e.ailes ? (ond ? SP.comteAiles2 : SP.comteAiles) : (ond ? SP.comte2 : SP.comte);
  const w = sp.w * COMTE_ECH, hgt = sp.h * COMTE_ECH, sx = OX + e.x - w / 2, sy = OY + e.y - vole - hgt + 4;
  // traînées de la ruée
  for (const tr of e.traces) {
    const s = SP.comteRouge;
    dessinerSprite(s, OX + tr.x - s.w, OY + tr.y - vole - s.h * 2 + 4, 1, false, tr.t / 0.35 * 0.45, COMTE_ECH);
  }
  if (e.alpha <= 0.02) return;
  ombre(OX + e.x, OY + e.y + 4, Math.round(22 * Math.min(1, e.alpha + 0.3)));
  // halo rouge derrière lui
  const pul = 0.5 + 0.5 * Math.sin(G.t * 5);
  disquePix(ctx, OX + e.x, OY + e.y - 32, (p2 ? 30 : 22) + pul * 2, '#ff2a3a', (p2 ? 0.16 : 0.08) * e.alpha);
  if (e.ailes) dessinerSprite(SP.comteAilesRouge, sx - 1, sy, 1, false, 0.35 * e.alpha * pul, COMTE_ECH);
  dessinerSprite(sp, sx, sy, 1, false, e.alpha, COMTE_ECH);
  if (e.flash > 0) dessinerSprite(sp, sx, sy, 1, true, 0.8 * e.alpha, COMTE_ECH);
  else if (e.intangible && e.mode === 'transfo') dessinerSprite(sp, sx, sy, 1, true, 0.25 + 0.25 * Math.sin(G.t * 30), COMTE_ECH);
  // yeux qui brillent (et filent quand il vise ou fonce)
  const off = e.ailes ? 10 * COMTE_ECH : 0, ey = sy + 6 * COMTE_ECH;
  const vif = e.mode === 'vise' || e.mode === 'ruee' || p2;
  ctx.globalAlpha = e.alpha * (vif ? 1 : 0.7);
  ctx.fillStyle = '#ffd0d6';
  for (const ex of [7, 13]) {
    const x = Math.round(sx + off + ex * COMTE_ECH);
    ctx.fillRect(x, Math.round(ey), 2, 1);
    if (vif) { ctx.globalAlpha = 0.5 * e.alpha; ctx.fillStyle = '#ff2a3a'; ctx.fillRect(x - 3, Math.round(ey), 3, 1); ctx.fillRect(x + 2, Math.round(ey), 3, 1); ctx.globalAlpha = e.alpha; ctx.fillStyle = '#ffd0d6'; }
  }
  ctx.globalAlpha = 1;
}

// cercles des lances (au sol, avant les personnages) et pointes de sang (après)
function dessinerPieges(dessus) {
  if (!G.pieges) return;
  for (const p of G.pieges) {
    const x = Math.round(OX + p.x), y = Math.round(OY + p.y);
    if (!dessus && p.t > 0) {
      const k = 1 - p.t / 0.9;
      disquePix(ctx, x, y, p.r, '#ff2a3a', 0.12 + 0.25 * k);
      disquePix(ctx, x, y, p.r + (1 - k) * 8, '#ff2a3a', 0.7, p.r + (1 - k) * 8 - 1);
      if (Math.floor(G.t * 16) % 2) disquePix(ctx, x, y, p.r, '#ffb0b8', 0.5, p.r - 1);
    } else if (dessus && p.t <= 0) {
      const k = Math.min(1, -p.t / 0.08), fin = Math.max(0, 1 + p.t / 0.4);
      ctx.globalAlpha = fin;
      for (let i = -4; i <= 4; i++) {
        const hh = Math.round((14 - Math.abs(i) * 2.6 + ((i * 7) % 3)) * k);
        if (hh <= 0) continue;
        ctx.fillStyle = '#8a1028'; ctx.fillRect(x + i * 2, y - hh, 2, hh);
        ctx.fillStyle = '#ff2a3a'; ctx.fillRect(x + i * 2, y - hh, 1, hh);
        ctx.fillStyle = '#ffd0d6'; ctx.fillRect(x + i * 2, y - hh, 1, 1);
      }
      ctx.globalAlpha = 1;
    }
  }
  if (dessus) for (const c of G.fxBats || []) {
    const s = Math.floor(c.a * 12) % 2 ? SP.chauveNuit2 : SP.chauveNuit;
    ctx.globalAlpha = Math.min(1, c.t * 3);
    ctx.drawImage(s.n, Math.round(OX + c.x - s.w / 2), Math.round(OY + c.y - s.h / 2));
  }
  ctx.globalAlpha = 1;
}

// tir « nuée » : une chauve-souris rouge et noire qui bat des ailes
function dessinerChauveNuee(b, x, y) {
  const s = Math.floor(b.rot * 1.4) % 2 ? SP.chauveNuit2 : SP.chauveNuit;
  ctx.globalAlpha = 0.35; ctx.drawImage(SP.orbeRougeHalo, x - 5, y - 5); ctx.globalAlpha = 1;
  ctx.drawImage(s.n, Math.round(x - s.w / 2), Math.round(y - s.h / 2));
}

// tir « sang » : perle rouge sombre avec reflet
function dessinerSang(b, x, y) {
  ctx.drawImage(SP.orbeRougeHalo, x - 5, y - 5);
  ctx.drawImage(SP.orbeRouge, x - 3, y - 3);
  ctx.fillStyle = '#8a1028'; ctx.fillRect(x - 1, y + 1, 3, 1);
  ctx.fillStyle = '#ffd0d6'; ctx.fillRect(x - 1, y - 1, 1, 1);
  if (b.retard > 0 && Math.floor(G.t * 14) % 2) { ctx.fillStyle = '#ffffff'; ctx.fillRect(x, y - 2, 1, 1); }
}

// teinte rouge de la phase 2 et éclairs rouges
function dessinerTeinteComte() {
  if (G.teinte > 0) {
    ctx.globalAlpha = 0.13 * G.teinte * (0.85 + 0.15 * Math.sin(G.t * 3));
    ctx.fillStyle = '#ff0a2a'; ctx.fillRect(0, 0, LW, LH);
  }
  if (G.flashR > 0) { ctx.globalAlpha = Math.min(0.6, G.flashR * 0.6); ctx.fillStyle = '#ff2a3a'; ctx.fillRect(0, 0, LW, LH); }
  ctx.globalAlpha = 1;
}
