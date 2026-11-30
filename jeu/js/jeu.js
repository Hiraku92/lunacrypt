'use strict';
// Lunacrypt : roguelite en salles, vue de dessus. On bouge au pouce, on attaque seul quand on s'arrête.

const cv = document.getElementById('jeu');
const ecran = cv.getContext('2d');
const tampon = document.createElement('canvas');
const ctx = tampon.getContext('2d');
const decorCnv = document.createElement('canvas');
const accueilCnv = document.createElement('canvas');
const aubeCnv = document.createElement('canvas');
const noirCnv = document.createElement('canvas');
let noirCtx = null, noirImg = null, noirV = null;
let LW = 160, LH = 340, SC = 1, OX = 0, OY = 0, ST = 0, SB = 0;

const SALLES = 6; // 5 salles + le boss, par chapitre
const CLE = 'lunacrypt-v1';
let sauve = { meilleur: -1, ames: 0, parties: 0, son: true, langue: null, tuto: null, talents: {} };
// reprend la sauvegarde de l'ancien nom (Sanglune) si elle existe
try { const s = JSON.parse(localStorage.getItem(CLE) || localStorage.getItem('sanglune-v1')); if (s) sauve = Object.assign(sauve, s); } catch (e) { /* stockage indisponible */ }
function sauver() { try { localStorage.setItem(CLE, JSON.stringify(sauve)); } catch (e) { /* rien */ } }
SFX.actif = sauve.son;
// langue : celle du téléphone au premier lancement (français sinon anglais), puis le choix du joueur
let LANG = sauve.langue || ((navigator.language || 'fr').toLowerCase().startsWith('fr') ? 'fr' : 'en');
function L(fr, en) { return LANG === 'en' ? en : fr; }
function basculerLangue() {
  LANG = LANG === 'fr' ? 'en' : 'fr';
  sauve.langue = LANG; sauver();
  document.documentElement.lang = LANG;
}
document.documentElement.lang = LANG;
// le tutoriel est proposé une fois aux nouveaux joueurs (pas à ceux qui ont déjà joué)
if (sauve.tuto === null) sauve.tuto = sauve.parties > 0;

const G = {
  scene: 'accueil', scenePrec: null, sceneT: 0, aFaire: null, appui: null, offresT: 0, bump: 0, t: 0, ui: [], partie: null, heros: null, grille: null, lumieres: [],
  ennemis: [], tirs: [], tirsE: [], ames: [], parts: [], nombres: [],
  nettoyee: false, apparus: false, attente: 0, porteT: 0, voile: 1, versSuivante: false,
  secousse: 0, banniere: null, offres: [], orbA: 0, fin: null, boss: false,
};
const inp = { actif: false, id: null, ox: 0, oy: 0, x: 0, y: 0, touches: {} };

// ------------------------------------------------------------------ mise à l'échelle
function redimensionner() {
  const dpr = window.devicePixelRatio || 1;
  const z = getComputedStyle(document.getElementById('zone'));
  // encoche / Dynamic Island : la plus grande des deux mesures (CSS ou envoyée par l'app iPhone)
  const zs = window.zoneSure || {};
  const st = Math.max(parseFloat(z.paddingTop) || 0, zs.top || 0), sb = Math.max(parseFloat(z.paddingBottom) || 0, zs.bottom || 0);
  const cw = Math.round(window.innerWidth * dpr), ch = Math.round(window.innerHeight * dpr);
  if (cw < 50 || ch < 50) return;
  const besoin = HUDH + MURH + 240 + 12;
  let s = Math.max(1, Math.floor(cw / 154));
  while (s > 1 && (ch - (st + sb) * dpr) / s < besoin) s--;
  SC = s;
  LW = Math.floor(cw / s); LH = Math.floor(ch / s);
  ST = Math.ceil(st * dpr / s); SB = Math.ceil(sb * dpr / s);
  cv.width = LW * s; cv.height = LH * s;
  cv.style.width = (LW * s / dpr) + 'px'; cv.style.height = (LH * s / dpr) + 'px';
  tampon.width = LW; tampon.height = LH;
  decorCnv.width = LW; decorCnv.height = LH;
  accueilCnv.width = LW; accueilCnv.height = LH;
  aubeCnv.width = LW; aubeCnv.height = LH;
  OX = Math.floor((LW - ARW) / 2);
  if (G.scene === 'accueil' || !G.grille) {
    AH = Math.max(24, Math.min(32, Math.floor((LH - ST - SB - HUDH - MURH - 8) / TUILE)));
    ARH = AH * TUILE;
  }
  const reste = LH - ST - SB - (HUDH + MURH + ARH + 8);
  OY = ST + HUDH + MURH + Math.max(0, Math.floor(reste * 0.3));
  ecran.imageSmoothingEnabled = false; ctx.imageSmoothingEnabled = false;
  const gw = Math.ceil(LW / 2), gh = Math.ceil(LH / 2);
  noirCnv.width = gw; noirCnv.height = gh;
  noirCtx = noirCnv.getContext('2d');
  noirImg = noirCtx.createImageData(gw, gh);
  for (let i = 0; i < gw * gh; i++) { noirImg.data[i * 4] = 2; noirImg.data[i * 4 + 1] = 3; noirImg.data[i * 4 + 2] = 2; }
  noirV = new Float32Array(gw * gh);
  construireAccueil(accueilCnv, LW, LH);
  construireAccueil(aubeCnv, LW, LH, true);
  if (G.grille) G.lumieres = construireDecor(decorCnv, G.partie.ch, G.grille, G.graine, OX, OY, LW, LH);
}

// ------------------------------------------------------------------ talents (achetés avec les âmes, gardés pour toujours)
const TALENTS = [
  { id: 'vigueur', icone: 'vitalite', nom: 'VIGUEUR', nomEn: 'VIGOR', max: 5, base: 40, fr: n => '+' + n * 8 + ' % DE VIE MAXIMALE', en: n => '+' + n * 8 + ' % MAX LIFE' },
  { id: 'tranchant', icone: 'force', nom: 'TRANCHANT', nomEn: 'SHARPNESS', max: 5, base: 50, fr: n => '+' + n * 6 + ' % DE DÉGÂTS', en: n => '+' + n * 6 + ' % DAMAGE' },
  { id: 'agilite', icone: 'cadence', nom: 'AGILITÉ', nomEn: 'AGILITY', max: 5, base: 50, fr: n => '+' + n * 5 + ' % DE VITESSE D\'ATTAQUE', en: n => '+' + n * 5 + ' % ATTACK SPEED' },
  { id: 'armure', icone: 'armure', nom: 'ARMURE', nomEn: 'ARMOR', max: 5, base: 45, fr: n => '-' + n * 4 + ' % DE DÉGÂTS SUBIS', en: n => '-' + n * 4 + ' % DAMAGE TAKEN' },
  { id: 'recolte', icone: 'recolte', nom: 'RÉCOLTE', nomEn: 'HARVEST', max: 5, base: 60, fr: n => '+' + n * 10 + ' % D\'ÂMES GARDÉES', en: n => '+' + n * 10 + ' % SOULS KEPT' },
  { id: 'relance', icone: 'relance', nom: 'FORTUNE', nomEn: 'FORTUNE', max: 3, base: 120, fr: n => '+' + n + ' RELANCE' + (n > 1 ? 'S' : '') + ' DE DONS', en: n => '+' + n + ' SKILL REROLL' + (n > 1 ? 'S' : '') },
  { id: 'premier', icone: 'premier', nom: 'GRIMOIRE', nomEn: 'GRIMOIRE', max: 1, base: 250, fr: () => 'UN DON DÈS LE DÉPART', en: () => 'A SKILL RIGHT AT THE START' },
];
function nivTalent(id) { return (sauve.talents && sauve.talents[id]) || 0; }
function coutTalent(t) { return t.base * (nivTalent(t.id) + 1); }
function talentAchetable() { return TALENTS.some(t => nivTalent(t.id) < t.max && sauve.ames >= coutTalent(t)); }
function acheterTalent(t) {
  const n = nivTalent(t.id);
  if (n >= t.max) return;
  const c = coutTalent(t);
  if (sauve.ames < c) { G.refus = { id: t.id, t: G.t }; return; }
  sauve.ames -= c;
  sauve.talents[t.id] = n + 1; sauver();
  G.achat = { id: t.id, t: G.t };
  SFX.jouer(n + 1 >= t.max ? 'niveau' : 'choix');
}

// ------------------------------------------------------------------ dons
const RARETES = [{ nom: 'COMMUN', nomEn: 'COMMON', col: '#b9b2d6', poids: 6 }, { nom: 'RARE', nomEn: 'RARE', col: '#7fb4ff', poids: 3 }, { nom: 'ÉPIQUE', nomEn: 'EPIC', col: '#e06aff', poids: 1.4 }];
const DONS = [
  { id: 'double', nomEn: 'MULTISHOT', descEn: 'ONE MORE DAGGER WITH EACH ATTACK.', nom: 'DOUBLE LAME', desc: 'UNE DAGUE DE PLUS À CHAQUE ATTAQUE.', rare: 1, max: 3, f: h => h.s.multi++ },
  { id: 'eventail', nomEn: 'FAN', descEn: 'TWO EXTRA DAGGERS, DIAGONALLY.', nom: 'ÉVENTAIL', desc: 'DEUX DAGUES EN PLUS, EN DIAGONALE.', rare: 1, max: 2, f: h => h.s.eventail++ },
  { id: 'arriere', nomEn: 'REAR DAGGER', descEn: 'A DAGGER ALSO FLIES BEHIND YOU.', nom: 'DAGUE ARRIÈRE', desc: 'UNE DAGUE PART AUSSI DANS TON DOS.', rare: 0, max: 1, f: h => { h.s.arriere = 1; } },
  { id: 'ricochet', nomEn: 'RICOCHET', descEn: 'YOUR DAGGERS BOUNCE OFF WALLS TWICE.', nom: 'RICOCHET', desc: 'TES DAGUES REBONDISSENT DEUX FOIS SUR LES MURS.', rare: 1, max: 2, f: h => { h.s.rebond += 2; } },
  { id: 'percant', nomEn: 'PIERCING', descEn: 'YOUR DAGGERS GO THROUGH ENEMIES.', nom: 'PERÇANTE', desc: 'TES DAGUES TRAVERSENT LES ENNEMIS.', rare: 2, max: 1, f: h => { h.s.percant = true; } },
  { id: 'soif', nomEn: 'BLOODTHIRST', descEn: 'EACH ENEMY SLAIN HEALS 3 % OF YOUR LIFE.', nom: 'SOIF DE SANG', desc: 'CHAQUE ENNEMI VAINCU TE REND 3 % DE VIE.', rare: 1, max: 3, f: h => { h.s.vol += 0.03; } },
  { id: 'orbites', nomEn: 'ORBITING BLADES', descEn: 'TWO BLADES CIRCLE YOU AND BLOCK SHOTS.', nom: 'LAMES ORBITALES', desc: 'DEUX LAMES TOURNENT AUTOUR DE TOI ET BLOQUENT LES TIRS.', rare: 2, max: 2, f: h => { h.s.orbes += 2; } },
  { id: 'cadence', nomEn: 'ATTACK SPEED', descEn: 'YOU ATTACK 25 % FASTER.', nom: 'CADENCE', desc: 'TU ATTAQUES 25 % PLUS VITE.', rare: 0, max: 4, f: h => { h.s.cadence *= 1.25; } },
  { id: 'force', nomEn: 'STRENGTH', descEn: 'YOUR DAMAGE GOES UP BY 25 %.', nom: 'FORCE', desc: 'TES DÉGÂTS AUGMENTENT DE 25 %.', rare: 0, max: 5, f: h => { h.s.degats *= 1.25; } },
  { id: 'critique', nomEn: 'CRITICAL HIT', descEn: '+15 % CHANCE TO DEAL DOUBLE DAMAGE.', nom: 'COUP CRITIQUE', desc: '+15 % DE CHANCES DE FAIRE DOUBLE DÉGÂTS.', rare: 1, max: 3, f: h => { h.s.crit += 0.15; } },
  { id: 'vitalite', nomEn: 'VITALITY', descEn: 'MAX LIFE +20 %, AND YOU GET IT BACK.', nom: 'VITALITÉ', desc: 'VIE MAXIMALE +20 %, ET TU LA RÉCUPÈRES.', rare: 0, max: 4, f: h => { const g = Math.round(h.pvMax * 0.2); h.pvMax += g; h.pv += g; } },
  { id: 'soin', nomEn: 'HEAL', descEn: 'YOU RECOVER 40 % OF YOUR LIFE.', nom: 'SOIN', desc: 'TU RÉCUPÈRES 40 % DE TA VIE.', rare: 0, max: 99, f: h => { h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * 0.4)); }, cond: h => h.pv < h.pvMax * 0.8 },
];

function nomDon(d) { return L(d.nom, d.nomEn); }
function descDon(d) { return L(d.desc, d.descEn); }

function tirerOffres() {
  const p = G.partie, h = G.heros;
  const dispo = DONS.filter(d => (p.dons[d.id] || 0) < d.max && (!d.cond || d.cond(h)));
  const choix = [];
  while (choix.length < 3 && dispo.length) {
    const tot = dispo.reduce((s, d) => s + RARETES[d.rare].poids, 0);
    let r = Math.random() * tot, i = 0;
    for (; i < dispo.length; i++) { r -= RARETES[dispo[i].rare].poids; if (r <= 0) break; }
    choix.push(dispo.splice(Math.min(i, dispo.length - 1), 1)[0]);
  }
  G.offres = choix;
  G.offresT = G.t;
}

// ------------------------------------------------------------------ partie et salles
function nomChap(i) { return L(CHAPITRES[i].nom, CHAPITRES[i].nomEn); }
function nomBoss(i) { return L(CHAPITRES[i].nomBoss, CHAPITRES[i].nomBossEn); }

function nouvellePartie(tuto = false) {
  G.partie = { ch: 0, salle: 0, niveau: 1, xp: 0, ames: 0, tues: 0, relances: 1, dons: {}, enAttente: 0, tuto };
  G.tuto = tuto ? { etape: 0, t: 0, dist: 0 } : null;
  // talents achetés (pas pendant le tutoriel)
  const nt = id => (tuto ? 0 : nivTalent(id));
  const pv = Math.round(150 * (1 + 0.08 * nt('vigueur')));
  G.partie.relances += nt('relance');
  G.partie.recolte = 0.1 * nt('recolte');
  G.heros = {
    x: ARW / 2, y: ARH - 18, r: 4, pv, pvMax: pv, vit: 82, cd: 0.3, face: 1, inv: 0, marche: 0, bouge: false,
    s: { degats: 14 * (1 + 0.06 * nt('tranchant')), cadence: 1.6 * (1 + 0.05 * nt('agilite')), multi: 1, eventail: 0, arriere: 0, rebond: 0, percant: false, crit: 0.05, vol: 0, orbes: 0, armure: 1 - 0.04 * nt('armure') },
  };
  if (!tuto) { sauve.parties++; sauver(); }
  G.scene = 'jeu';
  G.voile = 1;
  G.donDepart = false;
  entrerSalle(true);
  if (nt('premier')) { G.partie.enAttente = 1; G.donDepart = true; G.voile = 0; ouvrirDon(); }
}

function entrerSalle(debutChap) {
  const p = G.partie;
  G.boss = p.salle === SALLES - 1;
  const plan = p.tuto ? [] : (G.boss ? PLAN_BOSS : PLANS[Math.floor(Math.random() * PLANS.length)]);
  G.grille = creerGrille(plan);
  G.graine = Math.floor(Math.random() * 1e9);
  G.lumieres = construireDecor(decorCnv, p.ch, G.grille, G.graine, OX, OY, LW, LH);
  G.ennemis = []; G.tirs = []; G.tirsE = []; G.ames = []; G.parts = []; G.nombres = []; G.coeurs = [];
  G.nettoyee = false; G.apparus = false; G.porteT = 0; G.versSuivante = false;
  G.attente = debutChap ? 1.8 : (G.boss ? 1.4 : 0.6);
  const h = G.heros;
  h.x = ARW / 2; h.y = ARH - 18; h.cd = 0.4; h.inv = 0;
  inp.actif = false;
  if (p.tuto) { G.attente = 1e9; return; } // le tutoriel fait apparaître ses ennemis lui-même
  if (debutChap) G.banniere = { t: 2.6, l1: () => L('CHAPITRE ', 'CHAPTER ') + (p.ch + 1), l2: () => nomChap(p.ch) };
  else if (G.boss) G.banniere = { t: 2.4, l1: () => L('SALLE DU BOSS', 'BOSS ROOM'), l2: () => nomBoss(p.ch) };
  const prog = p.ch * SALLES + p.salle;
  if (prog > sauve.meilleur) { sauve.meilleur = prog; sauver(); }
}

function salleSuivante() {
  const p = G.partie;
  if (p.tuto) { finTuto(); return; }
  if (G.boss) {
    if (p.ch >= CHAPITRES.length - 1) { terminer(true); return; }
    p.ch++; p.salle = 0;
    G.heros.pv = Math.min(G.heros.pvMax, G.heros.pv + Math.round(G.heros.pvMax * 0.3));
    entrerSalle(true);
  } else {
    p.salle++;
    entrerSalle(false);
  }
}

function terminer(victoire) {
  const p = G.partie;
  const bonus = Math.round(p.ames * (p.recolte || 0));
  sauve.ames += p.ames + bonus; sauver();
  G.fin = { victoire, ch: p.ch, salle: p.salle, niveau: p.niveau, tues: p.tues, ames: p.ames, bonus };
  G.scene = 'fin';
  G.voile = 0; G.versSuivante = false; // sinon l'écran restait noir après le dernier boss
  SFX.jouer(victoire ? 'victoire' : 'mortJoueur');
}

// ------------------------------------------------------------------ ennemis
const TYPES = {
  squelette: { pv: 30, r: 5, vit: 14, contact: 10, xp: 4, vol: false },
  chauve: { pv: 16, r: 5, vit: 30, contact: 8, xp: 3, vol: true },
  fantome: { pv: 26, r: 5, vit: 12, contact: 8, xp: 5, vol: true },
  chevalier: { pv: 70, r: 6, vit: 11, contact: 14, xp: 7, vol: false },
};
function multPv() { const p = G.partie; return (1 + 0.55 * p.ch) * (1 + 0.12 * p.salle); }
function degE(b) { return Math.round(b * (1 + 0.3 * G.partie.ch)); }

function creerEnnemi(type, x, y) {
  const T = TYPES[type], pv = Math.round(T.pv * multPv());
  return { type, x, y, r: T.r, pv, pvMax: pv, vit: T.vit, contact: T.contact, xp: T.xp, vol: T.vol, t: Math.random() * 0.8, mode: 'marche', apparition: 0.7, flash: 0, face: 1, alpha: 1, anim: Math.random() * 6, orbCd: 0 };
}
function creerBoss(type) {
  const base = { nyctale: 500, gardien: 800, roi: 950 }[type];
  const pv = Math.round(base * multPv());
  return { type, boss: true, x: ARW / 2, y: 62, r: { nyctale: 12, gardien: 10, roi: 12 }[type], pv, pvMax: pv, contact: 16, xp: 40, vol: type === 'nyctale', t: 0, mode: 'intro', cycle: 0, apparition: 1.2, flash: 0, face: 1, alpha: 1, anim: 0, orbCd: 0 };
}

function caseLibre(distMin = 60) {
  const h = G.heros;
  for (let essai = 0; essai < 200; essai++) {
    const tx = 1 + Math.floor(Math.random() * (AW - 2)), ty = 1 + Math.floor(Math.random() * 14);
    if (G.grille[ty][tx] !== '.') continue;
    const x = tx * TUILE + 5, y = ty * TUILE + 5;
    if (Math.hypot(x - h.x, y - h.y) < distMin) continue;
    if (G.ennemis.some(e => Math.hypot(e.x - x, e.y - y) < 12)) continue;
    return { x, y };
  }
  return { x: ARW / 2, y: 40 };
}

function apparaitre() {
  const p = G.partie, C = CHAPITRES[p.ch];
  if (G.boss) {
    G.ennemis.push(creerBoss(C.boss));
    SFX.jouer('boss');
    G.secousse = 0.4;
  } else {
    const n = Math.min(8, 3 + Math.floor(p.salle * 0.8) + p.ch);
    for (let i = 0; i < n; i++) {
      let type = C.ennemis[Math.floor(Math.random() * C.ennemis.length)];
      if (type === 'chevalier' && Math.random() < 0.4) type = 'fantome';
      const c = caseLibre();
      G.ennemis.push(creerEnnemi(type, c.x, c.y));
    }
    SFX.jouer('apparition');
  }
  G.apparus = true;
}

// ------------------------------------------------------------------ collisions
function bloque(x, y, r, vol, heros) {
  const porte = heros && G.nettoyee && Math.abs(x - ARW / 2) < 7;
  if (x - r < 0 || x + r > ARW || y + r > ARH) return true;
  if (y - r < 0 && !porte) return true;
  if (vol) return false;
  const rr = r - 0.01;
  for (const [cx, cy] of [[x - rr, y - rr], [x + rr, y - rr], [x - rr, y + rr], [x + rr, y + rr]]) {
    const ligne = G.grille[Math.floor(cy / TUILE)];
    const c = ligne && ligne[Math.floor(cx / TUILE)];
    if (c === '#' || c === 'o') return true;
  }
  return false;
}
function deplacer(e, mx, my, vol, heros) {
  let heurte = false;
  if (!bloque(e.x + mx, e.y, e.r, vol, heros)) e.x += mx; else heurte = true;
  if (!bloque(e.x, e.y + my, e.r, vol, heros)) e.y += my; else heurte = true;
  return heurte;
}
function solideTir(x, y) {
  if (x < 0 || x > ARW || y < -4 || y > ARH) return true;
  const ligne = G.grille[Math.floor(y / TUILE)];
  return !!(ligne && ligne[Math.floor(x / TUILE)] === '#');
}
function centreY(e) { return e.y - (e.boss ? e.r : 4) - (e.vol ? 5 : 0); }

// ------------------------------------------------------------------ tirs
function cibleProche() {
  const h = G.heros;
  let best = null, bd = 1e9;
  for (const e of G.ennemis) {
    if (e.apparition > 0 || e.alpha < 0.5) continue;
    const d = Math.hypot(e.x - h.x, e.y - h.y);
    if (d < bd) { bd = d; best = e; }
  }
  return best;
}
function lancer(x, y, a) {
  const h = G.heros, crit = Math.random() < h.s.crit;
  G.tirs.push({ x, y, vx: Math.cos(a) * 175, vy: Math.sin(a) * 175, a, deg: h.s.degats * (crit ? 2 : 1), crit, rebond: h.s.rebond, percant: h.s.percant, touches: new Set(), vie: 2.2 });
}
function attaquer() {
  const h = G.heros, c = cibleProche();
  if (!c) return false;
  const a = Math.atan2(centreY(c) - (h.y - 5), c.x - h.x);
  h.face = Math.cos(a) < 0 ? -1 : 1;
  const n = h.s.multi;
  for (let i = 0; i < n; i++) { const off = (i - (n - 1) / 2) * 4; lancer(h.x - Math.sin(a) * off, h.y - 5 + Math.cos(a) * off, a); }
  for (let k = 1; k <= h.s.eventail; k++) { lancer(h.x, h.y - 5, a + 0.38 * k); lancer(h.x, h.y - 5, a - 0.38 * k); }
  if (h.s.arriere) lancer(h.x, h.y - 5, a + Math.PI);
  SFX.jouer('lancer');
  return true;
}
function tirE(x, y, a, v, sorte, deg) {
  G.tirsE.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, r: sorte === 'os' ? 2 : 2.5, sorte, deg, rot: 0, vie: 6 });
}
function eventailE(x, y, a, n, ecart, v, sorte, deg) {
  for (let i = 0; i < n; i++) tirE(x, y, a + (i - (n - 1) / 2) * ecart, v, sorte, deg);
}
function anneauE(x, y, n, dec, v, sorte, deg) {
  for (let i = 0; i < n; i++) tirE(x, y, dec + i * Math.PI * 2 / n, v, sorte, deg);
}
function sorteTir() { return G.partie.ch === 2 ? 'orbeV' : (G.partie.ch === 1 ? 'orbeO' : 'orbe'); }

// ------------------------------------------------------------------ dégâts
function etincelles(x, y, col, n, vit = 40) {
  for (let i = 0; i < n; i++) {
    const a = Math.random() * Math.PI * 2, v = vit * (0.4 + Math.random());
    G.parts.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, t: 0.25 + Math.random() * 0.25, col, g: 0 });
  }
}
function blesser(e, deg, crit, son = 'touche') {
  e.pv -= deg; e.flash = 0.09;
  G.nombres.push({ x: e.x + (Math.random() - 0.5) * 6, y: centreY(e) - (e.boss ? 18 : 9), t: 0.7, txt: Math.round(deg) + (crit ? '!' : ''), col: crit ? '#ffd27a' : '#ffffff' });
  SFX.jouer(crit ? 'crit' : son);
  etincelles(e.x, centreY(e), '#ffffff', 2, 30);
  if (e.pv <= 0) tuer(e);
}
function tuer(e) {
  if (e.mort) return;
  e.mort = true;
  const p = G.partie, h = G.heros, C = CHAPITRES[p.ch];
  p.tues++;
  const cols = { squelette: '#e9e2c8', chauve: '#7a4a9a', fantome: C.suff === 'C' ? '#8affc1' : '#dfe8ff', chevalier: '#c5ccd8', nyctale: '#8a3a7a', gardien: '#c5ccd8', roi: '#e0d6aa' };
  for (let i = 0; i < (e.boss ? 40 : 12); i++) {
    const a = Math.random() * Math.PI * 2, v = 20 + Math.random() * (e.boss ? 80 : 45);
    G.parts.push({ x: e.x, y: centreY(e), vx: Math.cos(a) * v, vy: Math.sin(a) * v - 20, t: 0.4 + Math.random() * 0.5, col: cols[e.type] || '#ffffff', g: 90 });
  }
  for (let i = 0; i < e.xp; i++) {
    const a = Math.random() * Math.PI * 2, v = 15 + Math.random() * 35;
    G.ames.push({ x: e.x, y: e.y - 2, vx: Math.cos(a) * v, vy: Math.sin(a) * v, t: Math.random() * 6, v: 0 });
  }
  if (h.s.vol > 0) h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * h.s.vol));
  if (!e.boss && Math.random() < 0.08) G.coeurs.push({ x: e.x, y: e.y, t: 0 });
  const sons = { squelette: 'mortSquelette', chauve: 'mortChauve', fantome: 'mortFantome', chevalier: 'mortChevalier' };
  if (e.boss) {
    SFX.jouer('bossMort');
    G.secousse = 0.5;
    for (const z of G.ennemis) if (!z.boss && !z.mort) { z.mort = true; etincelles(z.x, centreY(z), '#ffffff', 8); }
    G.tirsE = [];
  } else SFX.jouer(sons[e.type]);
}
function blesserHeros(d) {
  const h = G.heros;
  if (h.inv > 0 || G.scene !== 'jeu') return;
  d = Math.max(1, Math.round(d * (h.s.armure || 1)));
  h.pv -= d; h.inv = 0.8; G.secousse = 0.22;
  SFX.jouer('blesse');
  G.nombres.push({ x: h.x, y: h.y - 24, t: 0.7, txt: '-' + d, col: '#ff5a5a' });
  etincelles(h.x, h.y - 6, '#ff3b4f', 6);
  if (h.pv <= 0) {
    if (G.partie.tuto) h.pv = 1; // personne ne meurt pendant le tutoriel
    else { h.pv = 0; terminer(false); }
  }
}

// ------------------------------------------------------------------ IA
// Carte des distances jusqu'au héros (recalculée souvent) : les marcheurs contournent les obstacles.
let champ = null, champT = 0;
function majChamp() {
  const h = G.heros;
  champ = new Int16Array(AW * AH).fill(-1);
  const sx = Math.max(0, Math.min(AW - 1, Math.floor(h.x / TUILE))), sy = Math.max(0, Math.min(AH - 1, Math.floor(h.y / TUILE)));
  const file = [sy * AW + sx];
  champ[file[0]] = 0;
  for (let q = 0; q < file.length; q++) {
    const i = file[q], x = i % AW, y = (i - x) / AW;
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= AW || ny >= AH) continue;
      const j = ny * AW + nx;
      if (champ[j] >= 0 || G.grille[ny][nx] !== '.') continue;
      champ[j] = champ[i] + 1; file.push(j);
    }
  }
}
function libre(tx, ty) { return tx >= 0 && ty >= 0 && tx < AW && ty < AH && G.grille[ty][tx] === '.'; }
function directionVers(e) {
  const h = G.heros, dx = h.x - e.x, dy = h.y - e.y, d = Math.hypot(dx, dy) || 1;
  if (!champ) return [dx / d, dy / d];
  const tx = Math.floor(e.x / TUILE), ty = Math.floor(e.y / TUILE);
  const ici = libre(tx, ty) ? champ[ty * AW + tx] : -1;
  if (ici >= 0 && ici <= 1) return [dx / d, dy / d];
  let best = null, bd = ici >= 0 ? ici : 9999;
  for (const [ox, oy] of [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]]) {
    const nx = tx + ox, ny = ty + oy;
    if (!libre(nx, ny)) continue;
    if (ox && oy && (!libre(tx + ox, ty) || !libre(tx, ty + oy))) continue;
    const v = champ[ny * AW + nx];
    if (v >= 0 && v < bd) { bd = v; best = [nx, ny]; }
  }
  if (!best) return [dx / d, dy / d];
  const cx = best[0] * TUILE + 5 - e.x, cy = best[1] * TUILE + 5 - e.y, cd = Math.hypot(cx, cy) || 1;
  return [cx / cd, cy / cd];
}
function pointHaut() { return { x: 25 + Math.random() * (ARW - 50), y: 30 + Math.random() * 80 }; }

function iaEnnemi(e, dt) {
  const h = G.heros, dx = h.x - e.x, dy = h.y - e.y, d = Math.hypot(dx, dy) || 1;
  const sorte = sorteTir();
  e.t += dt; e.anim += dt;
  switch (e.type) {
    case 'squelette':
      if (e.mode !== 'lance') {
        const [vx, vy] = directionVers(e);
        deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false);
        if (e.t > 1.7) { e.mode = 'lance'; e.t = 0; e.lance = false; }
      } else if (e.t > 0.45 && !e.lance) {
        e.lance = true;
        tirE(e.x, e.y - 8, Math.atan2(h.y - 5 - (e.y - 8), dx), 62, 'os', degE(12));
        SFX.jouer('os');
      } else if (e.t > 0.9) { e.mode = 'marche'; e.t = Math.random() * 0.5; }
      break;
    case 'chauve':
      if (e.mode === 'ruee') {
        deplacer(e, e.vx * dt, e.vy * dt, true);
        if (e.t > 0.45) { e.mode = 'erre'; e.t = 0; }
      } else {
        e.cap = (e.cap === undefined ? Math.random() * 6.28 : e.cap) + (Math.random() - 0.5) * 5 * dt;
        if (deplacer(e, Math.cos(e.cap) * 26 * dt + dx / d * 8 * dt, Math.sin(e.cap) * 26 * dt + dy / d * 8 * dt, true)) e.cap += Math.PI;
        if (e.t > 2.3) { e.mode = 'ruee'; e.t = 0; e.vx = dx / d * 95; e.vy = dy / d * 95; SFX.jouer('charge'); }
      }
      break;
    case 'fantome': {
      if (e.t > 4.4) { e.t -= 4.4; e.tirs = 0; e.tp = false; }
      const q = e.t;
      e.alpha = q < 2.8 ? 1 : (q < 3.6 ? 1 - (q - 2.8) / 0.8 * 0.85 : 0.15 + (q - 3.6) / 0.8 * 0.85);
      if (q < 2.8) deplacer(e, dx / d * e.vit * dt, dy / d * e.vit * dt, true);
      e.tirs = e.tirs || 0;
      if ((q > 1.0 && e.tirs === 0) || (q > 2.2 && e.tirs === 1)) {
        e.tirs++;
        eventailE(e.x, e.y - 8, Math.atan2(h.y - 5 - (e.y - 8), dx), 3, 0.28, 48, sorte, degE(10));
        SFX.jouer('tirE');
      }
      if (q >= 3.6 && !e.tp) { e.tp = true; const c = caseLibre(45); e.x = c.x; e.y = c.y; }
      break;
    }
    case 'chevalier':
      if (e.mode === 'vise') {
        if (e.t > 0.65) { e.mode = 'charge'; e.t = 0; e.vx = Math.cos(e.ang) * 110; e.vy = Math.sin(e.ang) * 110; SFX.jouer('charge'); }
      } else if (e.mode === 'charge') {
        if (deplacer(e, e.vx * dt, e.vy * dt, false) || e.t > 0.55) { e.mode = 'marche'; e.t = 0; }
      } else {
        const [vx, vy] = directionVers(e);
        deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false);
        if (e.t > 2.6) { e.mode = 'vise'; e.t = 0; e.ang = Math.atan2(dy, dx); }
      }
      break;
    default:
      iaBoss(e, dt, dx, dy, d);
  }
  if (Math.abs(dx) > 1) e.face = dx < 0 ? -1 : 1;
}

function iaBoss(e, dt, dx, dy, d) {
  const h = G.heros, rage = e.pv < e.pvMax / 2, k = rage ? 1.3 : 1;
  const sorte = sorteTir(), dg = degE(12);
  e.t += dt * (k - 1);
  const viser = () => Math.atan2(h.y - 5 - (e.y - e.r), dx);
  if (e.mode === 'intro') { if (e.t > 1) { e.mode = 'marche'; e.t = 0; e.cible = pointHaut(); } return; }
  if (e.type === 'nyctale') {
    if (e.mode === 'marche') {
      const cx = e.cible.x - e.x, cy = e.cible.y - e.y, cd = Math.hypot(cx, cy);
      if (cd > 2) deplacer(e, cx / cd * 42 * dt * k, cy / cd * 42 * dt * k, true); else e.cible = pointHaut();
      e.tirT = (e.tirT || 0) + dt * k;
      if (e.tirT > 1.1) { e.tirT = 0; eventailE(e.x, e.y - 8, viser(), rage ? 7 : 5, 0.22, 62, sorte, dg); SFX.jouer('tirE'); }
      if (e.t > 3.2) { e.t = 0; e.cycle++; e.mode = e.cycle % 3 === 0 ? 'invoque' : 'vise'; }
    } else if (e.mode === 'vise') {
      e.ang = Math.atan2(dy, dx);
      if (e.t > 0.7) { e.mode = 'ruee'; e.t = 0; e.vx = Math.cos(e.ang) * 130; e.vy = Math.sin(e.ang) * 130; SFX.jouer('charge'); }
    } else if (e.mode === 'ruee') {
      deplacer(e, e.vx * dt, e.vy * dt, true);
      if (e.t > 0.55) { e.mode = 'marche'; e.t = 0; e.cible = pointHaut(); if (rage) anneauE(e.x, e.y - 8, 10, 0, 55, sorte, dg); }
    } else if (e.mode === 'invoque') {
      if (e.t > 0.5) {
        const nb = G.ennemis.filter(z => z.type === 'chauve' && !z.mort).length;
        for (let i = 0; i < Math.min(2, 4 - nb); i++) G.ennemis.push(creerEnnemi('chauve', Math.max(8, Math.min(ARW - 8, e.x + (i ? 16 : -16))), e.y + 4));
        SFX.jouer('apparition');
        e.mode = 'marche'; e.t = 0;
      }
    }
  } else if (e.type === 'gardien') {
    const cycle = ['marche', 'anneau', 'marche', 'vise', 'marche', 'rafale'];
    const suivant = () => { e.cycle++; e.mode = cycle[e.cycle % cycle.length]; e.t = 0; e.n = 0; };
    if (e.mode === 'marche') {
      const [vx, vy] = directionVers(e);
      deplacer(e, vx * 14 * dt * k, vy * 14 * dt * k, false);
      if (e.t > 1.6) suivant();
    } else if (e.mode === 'anneau') {
      if (e.t > 0.3 && e.n === 0) { e.n = 1; anneauE(e.x, e.y - 12, 14, 0, 52, sorte, dg); SFX.jouer('tirE'); }
      if (e.t > 0.8 && e.n === 1) { e.n = 2; anneauE(e.x, e.y - 12, 14, Math.PI / 14, 52, sorte, dg); SFX.jouer('tirE'); }
      if (rage && e.t > 1.3 && e.n === 2) { e.n = 3; anneauE(e.x, e.y - 12, 14, 0, 66, sorte, dg); SFX.jouer('tirE'); }
      if (e.t > 1.6) suivant();
    } else if (e.mode === 'vise') {
      e.ang = Math.atan2(dy, dx);
      if (e.t > 0.8) { e.mode = 'charge'; e.t = 0; e.vx = Math.cos(e.ang) * 150; e.vy = Math.sin(e.ang) * 150; SFX.jouer('charge'); }
    } else if (e.mode === 'charge') {
      if (deplacer(e, e.vx * dt, e.vy * dt, false) || e.t > 0.7) {
        anneauE(e.x, e.y - 6, 8, 0.2, 48, sorte, dg); G.secousse = 0.2; SFX.jouer('mortChevalier');
        suivant();
      }
    } else if (e.mode === 'rafale') {
      for (let i = 0; i < 3; i++) if (e.t > 0.3 + i * 0.3 && e.n === i) { e.n++; eventailE(e.x, e.y - 12, viser(), 3, 0.12, 80, sorte, dg); SFX.jouer('tirE'); }
      if (e.t > 1.3) suivant();
    }
  } else if (e.type === 'roi') {
    const cycle = ['marche', 'spirale', 'invoque', 'eventail', 'marche', 'spirale', 'eventail'];
    const suivant = () => { e.cycle++; e.mode = cycle[e.cycle % cycle.length]; e.t = 0; e.n = 0; e.emT = 0; };
    if (e.mode === 'marche') {
      const [vx, vy] = directionVers(e);
      deplacer(e, vx * 12 * dt * k, vy * 12 * dt * k, false);
      if (e.t > 1.5) suivant();
    } else if (e.mode === 'spirale') {
      e.emT = (e.emT || 0) + dt * k;
      e.spA = e.spA || 0;
      while (e.emT > 0.12) {
        e.emT -= 0.12; e.spA += 0.35;
        tirE(e.x, e.y - 14, e.spA, 58, 'os', dg); tirE(e.x, e.y - 14, e.spA + Math.PI, 58, 'os', dg);
        if (rage) tirE(e.x, e.y - 14, e.spA + Math.PI / 2, 58, 'os', dg);
        SFX.jouer('os');
      }
      if (e.t > 2.8) suivant();
    } else if (e.mode === 'invoque') {
      if (e.t > 0.6 && e.n === 0) {
        e.n = 1;
        const nb = G.ennemis.filter(z => z.type === 'squelette' && !z.mort).length;
        for (let i = 0; i < Math.min(2, 4 - nb); i++) { const c = caseLibre(40); G.ennemis.push(creerEnnemi('squelette', c.x, c.y)); }
        SFX.jouer('apparition');
      }
      if (e.t > 1) suivant();
    } else if (e.mode === 'eventail') {
      for (let i = 0; i < 3; i++) if (e.t > 0.3 + i * 0.5 && e.n === i) { e.n++; eventailE(e.x, e.y - 14, viser(), 5, 0.25, 64, 'os', dg); SFX.jouer('os'); }
      if (e.t > 1.8) suivant();
    }
  }
}

// ------------------------------------------------------------------ mise à jour
function maj(dt) {
  const h = G.heros, p = G.partie;
  if (G.banniere) { G.banniere.t -= dt; if (G.banniere.t <= 0) G.banniere = null; }
  G.secousse = Math.max(0, G.secousse - dt);
  G.bump = Math.max(0, G.bump - dt);
  if (G.versSuivante) {
    G.voile += dt * 3.2;
    if (G.voile >= 1) { G.voile = 1; G.versSuivante = false; salleSuivante(); }
    return;
  }
  G.voile = Math.max(0, G.voile - dt * 2.6);
  if (!G.apparus) { G.attente -= dt; if (G.attente <= 0) apparaitre(); }

  // héros
  let mx = 0, my = 0;
  if (inp.actif) {
    const dx = inp.x - inp.ox, dy = inp.y - inp.oy, l = Math.hypot(dx, dy);
    if (l > 2.5) { mx = dx / l; my = dy / l; }
    if (l > 18) { inp.ox = inp.x - dx / l * 18; inp.oy = inp.y - dy / l * 18; }
  }
  const T = inp.touches;
  if (T.ArrowLeft || T.KeyA || T.KeyQ) mx -= 1;
  if (T.ArrowRight || T.KeyD) mx += 1;
  if (T.ArrowUp || T.KeyW || T.KeyZ) my -= 1;
  if (T.ArrowDown || T.KeyS) my += 1;
  const l = Math.hypot(mx, my);
  if (l > 1) { mx /= l; my /= l; }
  h.bouge = l > 0.1;
  if (h.bouge) {
    deplacer(h, mx * h.vit * dt, my * h.vit * dt, false, true);
    h.marche += dt;
    if (Math.abs(mx) > 0.2) h.face = mx < 0 ? -1 : 1;
    h.cd = Math.max(h.cd, 0.12);
  } else {
    h.cd -= dt;
    if (h.cd <= 0) h.cd = attaquer() ? 1 / h.s.cadence : 0.05;
  }
  h.inv = Math.max(0, h.inv - dt);
  if (G.nettoyee && h.y < -3 && !G.versSuivante) { G.versSuivante = true; SFX.jouer('salle'); }

  // ennemis
  champT -= dt;
  if (champT <= 0) { champT = 0.25; majChamp(); }
  for (const e of G.ennemis) {
    e.flash = Math.max(0, e.flash - dt); e.orbCd = Math.max(0, e.orbCd - dt);
    if (e.apparition > 0) { e.apparition -= dt; continue; }
    iaEnnemi(e, dt);
    if (e.alpha >= 0.5 && Math.hypot(e.x - h.x, e.y - h.y) < e.r + h.r) blesserHeros(degE(e.contact));
  }
  for (let i = 0; i < G.ennemis.length; i++) for (let j = i + 1; j < G.ennemis.length; j++) {
    const a = G.ennemis[i], b = G.ennemis[j];
    if (a.boss || b.boss || a.vol !== b.vol) continue;
    const dx = b.x - a.x, dy = b.y - a.y, d = Math.hypot(dx, dy), m = a.r + b.r;
    if (d > 0 && d < m) { const pz = (m - d) / 2; deplacer(a, -dx / d * pz, -dy / d * pz, a.vol); deplacer(b, dx / d * pz, dy / d * pz, b.vol); }
  }

  // tirs du héros
  for (const t of G.tirs) {
    t.vie -= dt;
    const nx = t.x + t.vx * dt, ny = t.y + t.vy * dt;
    if (solideTir(nx, ny)) {
      if (t.rebond > 0) {
        t.rebond--;
        const sx = solideTir(nx, t.y), sy = solideTir(t.x, ny);
        if (sx || !sy) t.vx = -t.vx;
        if (sy || !sx) t.vy = -t.vy;
        t.a = Math.atan2(t.vy, t.vx); t.touches.clear();
        etincelles(t.x, t.y, '#dfe6ff', 2);
      } else { etincelles(t.x, t.y, '#dfe6ff', 3); t.vie = 0; }
      continue;
    }
    t.x = nx; t.y = ny;
    for (const e of G.ennemis) {
      if (e.apparition > 0 || e.alpha < 0.5 || e.mort || t.touches.has(e)) continue;
      if (Math.hypot(e.x - t.x, centreY(e) - t.y) < e.r + 3) {
        blesser(e, t.deg, t.crit);
        t.touches.add(e);
        if (!t.percant) { t.vie = 0; break; }
      }
    }
  }
  G.tirs = G.tirs.filter(t => t.vie > 0);

  // lames orbitales
  if (h.s.orbes > 0) {
    G.orbA += 3.4 * dt;
    for (let i = 0; i < h.s.orbes; i++) {
      const a = G.orbA + i * Math.PI * 2 / h.s.orbes, ox = h.x + Math.cos(a) * 16, oy = h.y - 5 + Math.sin(a) * 16;
      for (const e of G.ennemis) {
        if (e.apparition > 0 || e.alpha < 0.5 || e.mort || e.orbCd > 0) continue;
        if (Math.hypot(e.x - ox, centreY(e) - oy) < e.r + 4) { blesser(e, h.s.degats * 0.7, false, 'orbite'); e.orbCd = 0.4; }
      }
      for (const b of G.tirsE) if (Math.hypot(b.x - ox, b.y - oy) < 4) { b.vie = 0; etincelles(b.x, b.y, '#7fffb0', 3); }
    }
  }

  // tirs ennemis
  for (const b of G.tirsE) {
    b.vie -= dt; b.x += b.vx * dt; b.y += b.vy * dt; b.rot += dt * 12;
    if (solideTir(b.x, b.y)) { b.vie = 0; etincelles(b.x, b.y, b.sorte === 'os' ? '#e9e2c8' : '#ff8a6a', 2); continue; }
    if (Math.hypot(b.x - h.x, b.y - (h.y - 5)) < b.r + 3) { b.vie = 0; blesserHeros(b.deg); }
  }
  G.tirsE = G.tirsE.filter(b => b.vie > 0);
  G.ennemis = G.ennemis.filter(e => !e.mort);

  // salle nettoyée
  if (G.apparus && !G.nettoyee && G.ennemis.length === 0) { G.nettoyee = true; G.porteT = 0; setTimeout(() => SFX.jouer('porte'), 250); }
  if (G.nettoyee) G.porteT = Math.min(1, G.porteT + dt * 1.2);

  // âmes
  for (const a of G.ames) {
    a.t += dt;
    if (G.nettoyee && a.t > 0.5) {
      const dx = h.x - a.x, dy = (h.y - 6) - a.y, d = Math.hypot(dx, dy) || 1;
      a.v = Math.min(260, a.v + 380 * dt);
      a.x += dx / d * a.v * dt; a.y += dy / d * a.v * dt;
      if (d < 5) {
        a.pris = true; p.xp++; p.ames++; G.bump = 0.22;
        SFX.jouer('ame');
        if (p.xp >= besoinXp(p.niveau)) { p.xp -= besoinXp(p.niveau); p.niveau++; p.enAttente++; }
      }
    } else {
      a.x += a.vx * dt; a.y += a.vy * dt; a.vx *= Math.pow(0.02, dt); a.vy *= Math.pow(0.02, dt);
      a.x = Math.max(2, Math.min(ARW - 2, a.x)); a.y = Math.max(2, Math.min(ARH - 2, a.y));
    }
  }
  G.ames = G.ames.filter(a => !a.pris);
  for (const c of G.coeurs) {
    c.t += dt;
    if (Math.hypot(c.x - h.x, c.y - h.y) < 8) {
      c.pris = true;
      const g = Math.round(h.pvMax * 0.12);
      h.pv = Math.min(h.pvMax, h.pv + g);
      G.nombres.push({ x: h.x, y: h.y - 24, t: 0.8, txt: '+' + g, col: '#7dff9a' });
      SFX.jouer('soin');
    }
  }
  G.coeurs = G.coeurs.filter(c => !c.pris && c.t < 12);
  const lireOscar = p.tuto && G.tuto.etape === 2 && G.tuto.t < 3; // laisse le temps de lire avant les dons
  if (G.nettoyee && G.ames.length === 0 && p.enAttente > 0 && !lireOscar) ouvrirDon();
  if (p.tuto) majTuto(dt);
  majEffets(dt);
}

function majEffets(dt) {
  for (const q of G.parts) { q.t -= dt; q.x += q.vx * dt; q.y += q.vy * dt; q.vy += q.g * dt; q.vx *= Math.pow(0.1, dt); }
  G.parts = G.parts.filter(q => q.t > 0);
  for (const n of G.nombres) { n.t -= dt; n.y -= 16 * dt; }
  G.nombres = G.nombres.filter(n => n.t > 0);
}

function besoinXp(niv) { return 6 + niv * 5; }

// ------------------------------------------------------------------ tutoriel
// Oscar, un crâne bavard, explique le jeu en trois gestes. On peut passer à tout moment.
const TUTO = [
  { fr: 'SALUT ! MOI C\'EST OSCAR, CRÂNE ET GUIDE. GLISSE TON POUCE N\'IMPORTE OÙ POUR BOUGER.', en: 'HI! I\'M OSCAR, A SKULL AND YOUR GUIDE. SLIDE YOUR THUMB ANYWHERE TO MOVE.' },
  { fr: 'UN SQUELETTE ! ARRÊTE DE BOUGER : À L\'ARRÊT, TU LANCES TES DAGUES TOUT SEUL.', en: 'A SKELETON! STOP MOVING: WHEN YOU STAND STILL, YOU THROW DAGGERS BY YOURSELF.' },
  { fr: 'BRAVO ! SES ÂMES FILENT VERS TOI. ASSEZ D\'ÂMES = UN NIVEAU = UN DON.', en: 'NICE! ITS SOULS FLY TO YOU. ENOUGH SOULS = A LEVEL = A SKILL.' },
  { fr: 'LA PORTE EST OUVERTE, FILE ! ET NE MEURS PAS TROP VITE, J\'AI HORREUR DES ADIEUX.', en: 'THE DOOR IS OPEN, GO! AND DON\'T DIE TOO FAST, I HATE GOODBYES.' },
];
function lancerTuto() { nouvellePartie(true); }
function finTuto() {
  sauve.tuto = true; sauver();
  nouvellePartie();
}
function etapeTuto(n) { G.tuto.etape = n; G.tuto.t = 0; SFX.jouer('ui'); }
function majTuto(dt) {
  const T = G.tuto, h = G.heros;
  T.t += dt;
  if (T.etape === 0) {
    if (h.bouge) T.dist += h.vit * dt;
    if (T.dist > 70 && T.t > 1.2) {
      etapeTuto(1);
      // le squelette arrive loin du héros, pour qu'il ait le temps de comprendre
      const e = creerEnnemi('squelette', ARW / 2, h.y > ARH / 2 ? 50 : ARH - 40);
      e.pv = e.pvMax = 40; e.vit = 7; e.contact = 3; e.xp = besoinXp(1);
      G.ennemis.push(e); G.apparus = true;
      SFX.jouer('apparition');
    }
  } else if (T.etape === 1) {
    if (G.nettoyee) etapeTuto(2);
  } else if (T.etape === 2) {
    if (G.partie.niveau > 1 && G.partie.enAttente === 0 && G.scene === 'jeu') etapeTuto(3);
  }
}
function dessinerTuto() {
  const T = G.tuto;
  if (!T || G.scene !== 'jeu') return;
  const msg = L(TUTO[T.etape].fr, TUTO[T.etape].en);
  const w = Math.min(LW - 8, 156), x = Math.floor((LW - w) / 2);
  const lignes = couper(msg, w - 30);
  const h = 8 + lignes.length * 9 + 14;
  // dernière étape : la porte doit rester visible, la bulle se met loin du héros
  const y = T.etape < 3 ? ST + HUDH + 3 : (G.heros.y > ARH / 2 ? OY + 30 : OY + ARH - h - 8);
  const ecrit = Math.floor(T.t * 45), parle = ecrit < msg.length;
  avec(0, () => {
    panneau(x, y, w, h, '#e3b44c', '#14101f');
    // Oscar claque des dents quand il parle
    const saut = parle ? (Math.floor(G.t * 14) % 2) : flotte(3, 1);
    panneau(x + 4, y + 4, 21, 18, '#3b3358', '#07050c');
    ctx.drawImage(SP.crane3.n, x + 7, y + 7 + saut);
    let reste = ecrit;
    lignes.forEach((l, k) => {
      if (reste > 0) texte(ctx, l.slice(0, reste), x + 29, y + 5 + k * 9, '#f2eefc', 1, 'g', null);
      reste -= l.length + 1;
    });
    bouton(L('PASSER', 'SKIP'), x + w - 46, y + h - 15, 42, 12, 'sombre', finTuto);
  }, T.t);
}


function ouvrirDon() {
  tirerOffres();
  G.scene = 'don';
  inp.actif = false;
  SFX.jouer('niveau');
}
function choisirDon(d) {
  const p = G.partie;
  d.f(G.heros);
  p.dons[d.id] = (p.dons[d.id] || 0) + 1;
  p.enAttente--;
  SFX.jouer(d.id === 'soin' ? 'soin' : 'choix');
  if (p.enAttente > 0) { tirerOffres(); setTimeout(() => SFX.jouer('niveau'), 200); }
  else { G.scene = 'jeu'; G.donDepart = false; }
}

// ------------------------------------------------------------------ dessin
// ------------------------------------------------------------------ animations des menus
function easeOutBack(x) { const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(x - 1, 3) + c1 * Math.pow(x - 1, 2); }
// Entrée d'un élément de menu : arrive avec un petit rebond, les éléments les uns après les autres.
function entree(i, t0) {
  const t = t0 - i * 0.07, k = Math.max(0, Math.min(1, t / 0.42));
  return { d: Math.round((1 - easeOutBack(k)) * 34), a: Math.max(0, Math.min(1, t / 0.12)) };
}
function avec(i, fn, t0 = G.sceneT, axe = 'y', sens = 1) {
  const e = entree(i, t0);
  if (e.a <= 0) return;
  ctx.save();
  ctx.globalAlpha = e.a;
  if (axe === 'y') ctx.translate(0, e.d * sens); else ctx.translate(e.d * sens * 2, 0);
  fn();
  ctx.restore();
}
function appuye(cle) { return !!(G.appui && G.appui.cle === cle && G.t - G.appui.t < 0.16); }
function flotte(vit = 2.5, amp = 1.5, ph = 0) { return Math.round(Math.sin(G.t * vit + ph) * amp); }

function bouton(label, x, y, w, h, style, fn, sc = 1, vivant = false) {
  const cle = label.split(' ')[0] + '|' + x + '|' + w;
  const st = {
    or: { fond: '#8e1b2a', bord: '#e3b44c', haut: '#b3263a', bas: '#5a0f1a', txt: '#fff6e0' },
    sombre: { fond: '#1f1830', bord: '#3b3358', haut: '#2e2848', bas: '#120e1c', txt: '#f2eefc' },
  }[style];
  const bas = appuye(cle);
  const y0 = y;
  if (bas) y += 1;
  let bord = st.bord;
  if (vivant) { const k = (Math.sin(G.t * 3) + 1) / 2; bord = k > 0.7 ? '#ffe08a' : (k > 0.35 ? '#f0c860' : st.bord); }
  if (bas) bord = '#ffffff';
  ctx.fillStyle = '#07050c'; ctx.fillRect(x - 1, y - 1, w + 2, h + 2);
  ctx.fillStyle = bord; ctx.fillRect(x, y, w, h);
  ctx.fillStyle = bas ? st.haut : st.fond; ctx.fillRect(x + 1, y + 1, w - 2, h - 2);
  ctx.fillStyle = bas ? st.bas : st.haut; ctx.fillRect(x + 1, y + 1, w - 2, 1);
  if (!bas) { ctx.fillStyle = st.bas; ctx.fillRect(x + 1, y + h - 3, w - 2, 2); }
  texte(ctx, label, x + w / 2, y + Math.floor((h - 7 * sc) / 2) - (sc > 1 ? 1 : 0) + (bas ? 1 : 0), st.txt, sc, 'c');
  if (vivant) {
    // petites lueurs qui font le tour du bouton
    const per = 2 * (w + h);
    const a0 = ctx.globalAlpha;
    for (let k = 0; k < 3; k++) {
      for (let q = 0; q < 3; q++) {
        let p = ((G.t * 46 + k * per / 3 - q * 2) % per + per) % per, px, py;
        if (p < w) { px = x + p; py = y - 1; } else if ((p -= w) < h) { px = x + w; py = y + p; } else if ((p -= h) < w) { px = x + w - p; py = y + h; } else { p -= w; px = x - 1; py = y + h - p; }
        ctx.globalAlpha = a0 * (1 - q * 0.35);
        ctx.fillStyle = '#fff6c8'; ctx.fillRect(Math.round(px), Math.round(py), 1, 1);
      }
    }
    ctx.globalAlpha = a0;
  }
  G.ui.push({ x, y: y0, w, h, fn, cle });
}

function panneau(x, y, w, h, bord = '#3b3358', fond = '#14101f') {
  ctx.fillStyle = '#07050c'; ctx.fillRect(x - 1, y - 1, w + 2, h + 2);
  ctx.fillStyle = bord; ctx.fillRect(x, y, w, h);
  ctx.fillStyle = fond; ctx.fillRect(x + 1, y + 1, w - 2, h - 2);
}

function dessinerSprite(sp, x, y, face, blanc, alpha = 1) {
  ctx.globalAlpha = alpha;
  const img = blanc ? (face < 0 ? sp.bf : sp.bn) : (face < 0 ? sp.f : sp.n);
  ctx.drawImage(img, Math.round(x), Math.round(y));
  ctx.globalAlpha = 1;
}

function spriteDe(e) {
  const s = CHAPITRES[G.partie.ch].suff;
  const ailes = Math.floor(e.anim * 9) % 2;
  switch (e.type) {
    case 'squelette': return SP['squelette' + (s === 'C' ? 'C' : 'A')];
    case 'chauve': return SP[(ailes ? 'chauve2' : 'chauve') + s];
    case 'fantome': return SP['fantome' + (s === 'C' ? 'C' : 'B')];
    case 'chevalier': return SP.chevalier;
    case 'nyctale': return ailes ? SP.bossNyctale2 : SP.bossNyctale;
    case 'gardien': return SP.bossGardien;
    case 'roi': return SP.bossRoi;
  }
  return SP.squeletteA;
}

function ombre(x, y, w) {
  ctx.fillStyle = '#000';
  ctx.globalAlpha = 0.35; ctx.fillRect(Math.round(x - w / 2 + 1), Math.round(y), w - 2, 1); ctx.fillRect(Math.round(x - w / 2), Math.round(y + 1), w, 1);
  ctx.globalAlpha = 0.22; ctx.fillRect(Math.round(x - w / 2 + 1), Math.round(y + 2), w - 2, 1);
  ctx.globalAlpha = 1;
}

function barre(x, y, w, frac, col) {
  x = Math.round(x); y = Math.round(y);
  ctx.fillStyle = '#07050c'; ctx.fillRect(x - 1, y - 1, w + 2, 4);
  ctx.fillStyle = '#3a1a22'; ctx.fillRect(x, y, w, 2);
  const f = Math.max(0, Math.round(w * Math.max(0, Math.min(1, frac))));
  ctx.fillStyle = col; ctx.fillRect(x, y, f, 2);
  ctx.fillStyle = '#ffffff'; ctx.globalAlpha = 0.35; ctx.fillRect(x, y, f, 1); ctx.globalAlpha = 1;
}

function flamme(x, y, grande) {
  const f = Math.floor(G.t * 12 + x) % 3;
  ctx.globalAlpha = 0.12; ctx.drawImage(SP.orbeOrHalo, x - 4, y - 4); ctx.drawImage(SP.orbeOrHalo, x - 4, y - 3);
  ctx.globalAlpha = 1;
  ctx.fillStyle = '#ffb347'; ctx.fillRect(x - 1, y - 1 - (grande ? 1 : 0), 3, grande ? 4 : 3);
  ctx.fillStyle = '#ffe08a'; ctx.fillRect(x, y - 3 + (f === 1 ? 1 : 0), 1, 3);
  ctx.fillStyle = '#ff7a2a'; ctx.fillRect(x + (f === 2 ? 1 : -1), y + 1, 1, 1);
}

function dessinerDecorVivant() {
  const C = CHAPITRES[G.partie.ch], mx = OX + ARW / 2;
  for (const l of G.lumieres) {
    const x = OX + l.x, y = OY + l.y;
    if (l.type === 'bougie') {
      ctx.fillStyle = '#e9e2c8'; ctx.fillRect(x - 1, y + 2, 3, 6);
      ctx.fillStyle = '#b8ae8e'; ctx.fillRect(x + 1, y + 2, 1, 6);
      ctx.fillStyle = '#8a6a2a'; ctx.fillRect(x - 2, y + 8, 5, 1);
      flamme(x, y, false);
    } else {
      ctx.fillStyle = '#3a2414'; ctx.fillRect(x - 1, y + 3, 3, 6);
      ctx.fillStyle = '#5a3a20'; ctx.fillRect(x - 2, y + 2, 5, 2);
      flamme(x, y, true);
    }
  }
  // grille de la porte
  const lever = Math.floor(G.porteT * 26);
  const bas = OY - lever, haut = OY - 22;
  if (bas > haut) {
    ctx.fillStyle = C.grille;
    for (let i = -8; i <= 8; i += 3) ctx.fillRect(mx + i, haut, 1, bas - haut);
    ctx.fillRect(mx - 9, bas - 2, 19, 1);
    if (!G.nettoyee) { ctx.fillStyle = '#5a1020'; ctx.fillRect(mx - 3, OY - 12, 6, 5); ctx.fillStyle = '#c23040'; ctx.fillRect(mx - 2, OY - 11, 4, 3); }
  }
  if (G.nettoyee) {
    ctx.globalAlpha = 0.25 + 0.15 * Math.sin(G.t * 4);
    ctx.fillStyle = C.accent; ctx.fillRect(mx - 8, OY - 20, 17, 20);
    ctx.globalAlpha = 1;
    const fy = OY + 6 + Math.round(Math.sin(G.t * 6) * 2);
    ctx.fillStyle = C.accent;
    ctx.fillRect(mx, fy, 1, 1); ctx.fillRect(mx - 1, fy + 1, 3, 1); ctx.fillRect(mx - 2, fy + 2, 5, 1); ctx.fillRect(mx, fy + 3, 1, 3);
  }
}

function dessinerMonde() {
  const h = G.heros, C = CHAPITRES[G.partie.ch];
  let sx = 0, sy = 0;
  if (G.secousse > 0) { sx = Math.round((Math.random() - 0.5) * 4); sy = Math.round((Math.random() - 0.5) * 4); }
  ctx.save(); ctx.translate(sx, sy);
  ctx.drawImage(decorCnv, 0, 0);
  dessinerDecorVivant();
  // âmes au sol
  for (const a of G.ames) {
    const x = OX + a.x, y = OY + a.y - (G.nettoyee ? 0 : Math.round(Math.sin(a.t * 4) * 1.5));
    ctx.globalAlpha = 0.6; ctx.drawImage(SP.ameHalo, Math.round(x - 5), Math.round(y - 5)); ctx.globalAlpha = 1;
    ctx.drawImage(SP.ame.n, Math.round(x - 1), Math.round(y - 1));
  }
  // cœurs
  for (const c of G.coeurs) {
    if (c.t > 9 && Math.floor(c.t * 8) % 2) continue;
    ctx.drawImage(SP.coeur.n, Math.round(OX + c.x - 3), Math.round(OY + c.y - 4 - Math.abs(Math.sin(c.t * 3)) * 2));
  }
  // cercles d'apparition et visées
  for (const e of G.ennemis) {
    if (e.apparition > 0) {
      const r = (e.boss ? 16 : 7) * (1 - e.apparition / (e.boss ? 1.2 : 0.7) * 0.5);
      ctx.globalAlpha = 0.5 + 0.3 * Math.sin(G.t * 20);
      disquePix(ctx, OX + e.x, OY + e.y, r, C.accent, 0.6, r - 1.2);
      ctx.globalAlpha = 1;
    }
    if (e.mode === 'vise') {
      ctx.fillStyle = '#ff3b3b';
      ctx.globalAlpha = 0.5 + 0.5 * Math.sin(G.t * 30);
      for (let k = 6; k < 70; k += 4) ctx.fillRect(Math.round(OX + e.x + Math.cos(e.ang) * k), Math.round(OY + e.y - 3 + Math.sin(e.ang) * k), 1, 1);
      ctx.globalAlpha = 1;
    }
  }
  // entités triées par profondeur
  const ents = G.ennemis.filter(e => e.apparition <= 0).map(e => ({ e, y: e.y }));
  ents.push({ e: h, y: h.y, heros: true });
  ents.sort((a, b) => a.y - b.y);
  for (const { e, heros } of ents) {
    if (heros) {
      ombre(OX + h.x, OY + h.y + 3, 12);
      if (h.inv > 0 && Math.floor(h.inv * 14) % 2) continue;
      const sp = h.bouge && Math.floor(h.marche * 7) % 2 ? SP.heros2 : SP.heros;
      dessinerSprite(sp, OX + h.x - 7, OY + h.y - 14 + (h.bouge ? 0 : Math.round(Math.sin(G.t * 3) * 0.6)), h.face, false);
      continue;
    }
    const sp = spriteDe(e);
    const flotte = e.vol ? 6 + Math.round(Math.sin(e.anim * 5) * 1.5) : 0;
    ombre(OX + e.x, OY + e.y + e.r - 2, Math.max(8, Math.round(sp.w * 0.7)));
    const sx2 = OX + e.x - sp.w / 2, sy2 = OY + e.y + e.r - sp.h - flotte;
    if (e.boss && e.mode === 'intro') ctx.globalAlpha = Math.min(1, e.t);
    dessinerSprite(sp, sx2, sy2, e.face, false, e.alpha * (e.boss && e.mode === 'intro' ? Math.min(1, e.t + 0.1) : 1));
    if (e.flash > 0) dessinerSprite(sp, sx2, sy2, e.face, true, 0.85 * e.alpha);
    if (!e.boss && e.pv < e.pvMax) barre(OX + e.x - 5, sy2 - 4, 10, e.pv / e.pvMax, '#e0303f');
  }
  // tirs du héros
  for (const t of G.tirs) {
    ctx.save();
    ctx.translate(Math.round(OX + t.x), Math.round(OY + t.y));
    ctx.rotate(t.a + Math.PI / 2);
    ctx.globalAlpha = 0.25; ctx.fillStyle = '#dfe6ff'; ctx.fillRect(0, 3, 1, 8); ctx.globalAlpha = 1;
    ctx.drawImage(t.crit ? SP.dague.bn : SP.dague.n, -1, -3);
    ctx.restore();
  }
  // lames orbitales
  if (h.s.orbes > 0) {
    for (let i = 0; i < h.s.orbes; i++) {
      const a = G.orbA + i * Math.PI * 2 / h.s.orbes;
      for (let k = 1; k < 5; k++) {
        const b = a - k * 0.16;
        ctx.globalAlpha = 0.4 - k * 0.08; ctx.fillStyle = '#7fffb0';
        ctx.fillRect(Math.round(OX + h.x + Math.cos(b) * 16), Math.round(OY + h.y - 5 + Math.sin(b) * 16), 1, 1);
      }
      ctx.globalAlpha = 1;
      ctx.drawImage(SP.lame.n, Math.round(OX + h.x + Math.cos(a) * 16 - 1), Math.round(OY + h.y - 5 + Math.sin(a) * 16 - 1));
    }
  }
  // tirs ennemis
  for (const b of G.tirsE) {
    const x = Math.round(OX + b.x), y = Math.round(OY + b.y);
    if (b.sorte === 'os') {
      ctx.save(); ctx.translate(x, y); ctx.rotate(b.rot);
      ctx.drawImage(G.partie.ch === 2 ? SP.osC.n : SP.os.n, -2, -1); ctx.restore();
    } else {
      const k = b.sorte === 'orbeV' ? 'Vert' : (b.sorte === 'orbeO' ? 'Or' : 'Rouge');
      ctx.drawImage(SP['orbe' + k + 'Halo'], x - 5, y - 5);
      ctx.drawImage(SP['orbe' + k], x - 3, y - 3);
      ctx.fillStyle = '#ffffff'; ctx.fillRect(x - 1, y - 1, 1, 1);
    }
  }
  // particules
  for (const q of G.parts) { ctx.globalAlpha = Math.min(1, q.t * 4); ctx.fillStyle = q.col; ctx.fillRect(Math.round(OX + q.x), Math.round(OY + q.y), 1, 1); }
  ctx.globalAlpha = 1;
  // barre de vie du héros
  barre(OX + h.x - 8, OY + h.y - 20, 16, h.pv / h.pvMax, '#4ccf6a');
  mini(ctx, Math.ceil(h.pv), OX + h.x, OY + h.y - 26, '#c8ffd2');
  for (const n of G.nombres) { ctx.globalAlpha = Math.min(1, n.t * 3); mini(ctx, n.txt, OX + n.x, OY + n.y, n.col); }
  ctx.globalAlpha = 1;
  ctx.restore();
  if (C.obscur) dessinerObscurite();
}

const BAYER = [0, 0.5, 0.75, 0.25];
function dessinerObscurite() {
  const gw = noirCnv.width, gh = noirCnv.height, v = noirV, h = G.heros;
  v.fill(1);
  const ajout = (lx, ly, r) => {
    const x0 = Math.max(0, Math.floor((lx - r) / 2)), x1 = Math.min(gw - 1, Math.ceil((lx + r) / 2));
    const y0 = Math.max(0, Math.floor((ly - r) / 2)), y1 = Math.min(gh - 1, Math.ceil((ly + r) / 2));
    for (let gy = y0; gy <= y1; gy++) for (let gx = x0; gx <= x1; gx++) {
      const d = Math.hypot(gx * 2 + 1 - lx, gy * 2 + 1 - ly) / r, i = gy * gw + gx;
      if (d < v[i]) v[i] = d;
    }
  };
  ajout(OX + h.x, OY + h.y - 6, 58);
  for (const l of G.lumieres) ajout(OX + l.x, OY + l.y, l.r + Math.sin(G.t * 9 + l.x) * 1.5);
  for (const t of G.tirs) ajout(OX + t.x, OY + t.y, 10);
  for (const a of G.ames) ajout(OX + a.x, OY + a.y, 8);
  for (const b of G.tirsE) if (b.sorte !== 'os') ajout(OX + b.x, OY + b.y, 9);
  for (const e of G.ennemis) {
    if (e.type === 'fantome' && e.alpha > 0.4) ajout(OX + e.x, OY + centreY(e), 15 * e.alpha);
    if (e.boss) ajout(OX + e.x, OY + centreY(e), 26);
    if (e.apparition > 0) ajout(OX + e.x, OY + e.y, 10);
  }
  if (h.s.orbes > 0) ajout(OX + h.x, OY + h.y - 5, 24);
  if (G.nettoyee) ajout(OX + ARW / 2, OY - 6, 22);
  const lim = Math.ceil((ST + HUDH) / 2), d = noirImg.data;
  const niveaux = [0, 70, 140, 205];
  for (let gy = 0; gy < gh; gy++) for (let gx = 0; gx < gw; gx++) {
    const i = gy * gw + gx;
    let a = 0;
    if (gy >= lim) {
      const idx = Math.max(0, Math.min(3, Math.floor(v[i] * 3.2 + BAYER[(gy % 2) * 2 + (gx % 2)] - 0.35)));
      a = niveaux[idx];
    }
    d[i * 4 + 3] = a;
  }
  noirCtx.putImageData(noirImg, 0, 0);
  ctx.drawImage(noirCnv, 0, 0, gw * 2, gh * 2);
}

function dessinerHud() {
  const p = G.partie, C = CHAPITRES[p.ch], y0 = ST;
  // bandeau translucide : le mur du décor reste visible au-dessus, jusque derrière l'encoche
  ctx.globalAlpha = 0.55; ctx.fillStyle = '#07050c'; ctx.fillRect(0, ST, LW, HUDH - 1);
  ctx.globalAlpha = 0.3; ctx.fillRect(0, ST - 2, LW, 2);
  ctx.globalAlpha = 1;
  ctx.fillStyle = '#1f1830'; ctx.fillRect(0, ST + HUDH - 1, LW, 1);
  panneau(4, y0 + 2, 16, 16);
  ctx.drawImage(SP.iconesP.pause.n, 10, y0 + 7);
  G.ui.push({ x: 0, y: 0, w: 26, h: y0 + 22, fn: () => { G.scene = 'pause'; inp.actif = false; SFX.jouer('ui'); } });
  if (p.tuto) texte(ctx, L('TUTORIEL', 'TUTORIAL'), LW / 2, y0 + 7, '#b9b2d6', 1, 'c');
  else {
    texte(ctx, nomChap(p.ch), LW / 2, y0 + 3, '#b9b2d6', 1, 'c');
    texte(ctx, G.boss ? 'BOSS' : L('SALLE ', 'ROOM ') + (p.salle + 1) + '/' + (SALLES - 1), LW / 2, y0 + 12, G.boss ? '#ff6a5a' : '#f2eefc', 1, 'c');
  }
  const ws = largeurTexte(String(p.ames)), saut = G.bump > 0 ? -Math.round(Math.sin(G.bump / 0.22 * Math.PI) * 2) : 0;
  texte(ctx, String(p.ames), LW - 5, y0 + 12 + saut, G.bump > 0 ? '#bfe0ff' : '#f2eefc', 1, 'd');
  ctx.drawImage(SP.ame.n, LW - 10 - ws, y0 + 14 + saut);
  const nv = L('NIV.', 'LV.') + p.niveau, wn = largeurTexte(nv);
  texte(ctx, nv, 4, y0 + 21, '#ffd27a', 1);
  const bx = 8 + wn, bw = LW - bx - 4;
  ctx.fillStyle = '#3b3358'; ctx.fillRect(bx, y0 + 21, bw, 7);
  ctx.fillStyle = '#07050c'; ctx.fillRect(bx + 1, y0 + 22, bw - 2, 5);
  const f = Math.round((bw - 2) * Math.min(1, p.xp / besoinXp(p.niveau)));
  ctx.fillStyle = C.accent; ctx.fillRect(bx + 1, y0 + 22, f, 5);
  ctx.fillStyle = '#ffffff'; ctx.globalAlpha = 0.35; ctx.fillRect(bx + 1, y0 + 22, f, 1); ctx.globalAlpha = 1;
  const boss = G.ennemis.find(e => e.boss);
  if (boss) {
    const by = OY - MURH + 3;
    texte(ctx, nomBoss(p.ch), LW / 2, by, '#ffd27a', 1, 'c');
    const w = ARW - 20, x = OX + 10;
    ctx.fillStyle = '#d9a441'; ctx.fillRect(x - 1, by + 10, w + 2, 6);
    ctx.fillStyle = '#07050c'; ctx.fillRect(x, by + 11, w, 4);
    ctx.fillStyle = '#c0202f'; ctx.fillRect(x, by + 11, Math.round(w * Math.max(0, boss.pv / boss.pvMax)), 4);
    ctx.fillStyle = '#ff8a8a'; ctx.fillRect(x, by + 11, Math.round(w * Math.max(0, boss.pv / boss.pvMax)), 1);
  }
}

function dessinerJoystick() {
  if (!inp.actif || G.scene !== 'jeu') return;
  const ox = Math.round(inp.ox), oy = Math.round(inp.oy);
  ctx.drawImage(SP.joyFond, ox - 19, oy - 19);
  ctx.drawImage(SP.joyAnneau, ox - 19, oy - 19);
  let dx = inp.x - inp.ox, dy = inp.y - inp.oy;
  const l = Math.hypot(dx, dy);
  if (l > 12) { dx = dx / l * 12; dy = dy / l * 12; }
  ctx.drawImage(SP.joyBouton, Math.round(ox + dx - 9), Math.round(oy + dy - 9));
  ctx.drawImage(SP.joyBord, Math.round(ox + dx - 9), Math.round(oy + dy - 9));
}

function dessinerBanniere() {
  const b = G.banniere;
  if (!b) return;
  const a = Math.min(1, b.t * 2, (2.6 - b.t) * 3);
  const y = OY + Math.floor(ARH * 0.32);
  const dx = Math.round((1 - easeOutBack(Math.min(1, (2.6 - b.t) / 0.5))) * -LW * 0.5) + Math.round(Math.min(0, b.t - 0.4) * -LW * 1.5);
  ctx.globalAlpha = 0.65 * a; ctx.fillStyle = '#07050c'; ctx.fillRect(0, y - 6, LW, 34); ctx.globalAlpha = a;
  ctx.fillStyle = CHAPITRES[G.partie.ch].accent; ctx.fillRect(0, y - 6, LW, 1); ctx.fillRect(0, y + 27, LW, 1);
  const l1 = b.l1(), l2 = b.l2();
  texte(ctx, l1, LW / 2 + dx, y, CHAPITRES[G.partie.ch].accent, 1, 'c');
  const sc = largeurTexte(l2, 2) <= LW - 8 ? 2 : 1;
  texte(ctx, l2, LW / 2 - dx, y + (sc === 2 ? 11 : 13) + flotte(3, 1), '#f2eefc', sc, 'c');
  ctx.globalAlpha = 1;
}

function voile(a) { ctx.globalAlpha = a; ctx.fillStyle = '#07050c'; ctx.fillRect(0, 0, LW, LH); ctx.globalAlpha = 1; }

function dessinerDon() {
  const p = G.partie, t0 = G.t - (G.offresT || 0);
  voile(Math.min(0.8, G.sceneT * 4));
  const w = Math.min(LW - 10, 152), x = Math.floor((LW - w) / 2);
  // les cartes sont posées en bas de l'écran, à portée du pouce
  const cartes = G.offres.map(d => { const lignes = couper(descDon(d), w - 40); return { d, lignes, h: Math.max(44, 27 + lignes.length * 9) }; });
  const total = cartes.reduce((s, c) => s + c.h + 6, 0) + 4 + 18;
  // entre le centre de l'écran et le bas : à portée du pouce sans être collé au bord
  const yCentre = Math.round((LH - total) / 2 + 17), yBas = LH - SB - 14 - total;
  let y = Math.max(ST + 64, Math.round(yCentre * 0.45 + yBas * 0.55));
  const yt = y - 34;
  avec(0, () => texte(ctx, G.donDepart ? L('GRIMOIRE', 'GRIMOIRE') : L('NIVEAU ', 'LEVEL ') + p.niveau, LW / 2, yt + flotte(2.5, 1.5), '#e3b44c', 2, 'c', '#07050c', '#5a0f1a'), G.sceneT, 'y', -1);
  avec(1, () => texte(ctx, L('CHOISIS UN DON', 'CHOOSE A SKILL'), LW / 2, yt + 20, '#f2eefc', 1, 'c'), G.sceneT);
  cartes.forEach(({ d, lignes, h }, i) => {
    const R = RARETES[d.rare];
    const cle = 'don' + i, bas = appuye(cle), yy = y + (bas ? 1 : 0);
    avec(i + 2, () => {
      let bord = R.col;
      if (d.rare === 2 && Math.sin(G.t * 5) > 0.55) bord = '#ffffff';
      if (bas) bord = '#ffffff';
      panneau(x, yy, w, h, bord, bas ? '#231a36' : '#14101f');
      ctx.fillStyle = '#07050c'; ctx.fillRect(x + 4, yy + 4, 28, 28);
      ctx.fillStyle = R.col; ctx.fillRect(x + 4, yy + 4, 28, 1); ctx.fillRect(x + 4, yy + 31, 28, 1); ctx.fillRect(x + 4, yy + 4, 1, 28); ctx.fillRect(x + 31, yy + 4, 1, 28);
      const ic = SP.icones[d.id];
      ctx.drawImage(ic.n, Math.round(x + 18 - ic.w / 2), Math.round(yy + 18 - ic.h / 2) + flotte(3, 1.5, i * 1.3));
      texte(ctx, L(R.nom, R.nomEn) + ((p.dons[d.id] || 0) ? ' · ' + ((p.dons[d.id] || 0) + 1) : ''), x + 37, yy + 4, R.col, 1);
      texte(ctx, nomDon(d), x + 37, yy + 13, '#ffffff', 1);
      lignes.forEach((l, k) => texte(ctx, l, x + 37, yy + 23 + k * 9, '#c9c3e0', 1, 'g', null));
    }, t0, 'x', i % 2 ? -1 : 1);
    G.ui.push({ x, y, w, h, fn: () => choisirDon(d), cle });
    y += h + 6;
  });
  y += 4;
  const yr = y;
  avec(5, () => {
    if (p.relances > 0) bouton(L('RELANCER (' + p.relances + (p.relances > 1 ? ' GRATUITES)' : ' GRATUITE)'), 'REROLL (' + p.relances + ' FREE)'), x + 10, yr, w - 20, 18, 'sombre', () => { p.relances--; tirerOffres(); });
    else texte(ctx, L('PLUS DE RELANCE POUR CETTE PARTIE', 'NO REROLL LEFT THIS RUN'), LW / 2, yr + 5, '#6b6798', 1, 'c', null);
  }, t0);
}

function dessinerPause() {
  const p = G.partie;
  voile(Math.min(0.82, G.sceneT * 5));
  const w = Math.min(LW - 20, 130), x = Math.floor((LW - w) / 2);
  let y = ST + 40;
  avec(0, () => texte(ctx, L('PAUSE', 'PAUSED'), LW / 2, y + flotte(2, 1.5), '#f2eefc', 2, 'c', '#07050c', '#3b3358'), G.sceneT, 'y', -1);
  y += 26;
  const y1 = y, y2 = y + 30, y3 = y + 56;
  avec(1, () => bouton(L('REPRENDRE', 'RESUME'), x, y1, w, 22, 'or', () => { G.scene = 'jeu'; }, 1, true));
  avec(2, () => bouton(L('RÉGLAGES', 'SETTINGS'), x, y2, w, 20, 'sombre', () => ouvrirReglages('pause')));
  avec(3, () => bouton(p.tuto ? L('PASSER LE TUTO', 'SKIP TUTORIAL') : L('ABANDONNER', 'GIVE UP'), x, y3, w, 20, 'sombre', () => p.tuto ? finTuto() : terminer(false)));
  y += 90;
  const ids = Object.keys(p.dons), y4 = y;
  avec(4, () => {
    texte(ctx, ids.length ? L('TES DONS', 'YOUR SKILLS') : L('AUCUN DON POUR L\'INSTANT', 'NO SKILLS YET'), LW / 2, y4, '#b9b2d6', 1, 'c');
    const par = Math.max(1, Math.floor((LW - 10) / 30));
    ids.forEach((id, i) => {
      const cx = Math.floor((LW - Math.min(ids.length, par) * 30) / 2) + (i % par) * 30, cy = y4 + 12 + Math.floor(i / par) * 32;
      panneau(cx, cy, 28, 28, '#3b3358', '#07050c');
      const ic = SP.icones[id];
      ctx.drawImage(ic.n, Math.round(cx + 14 - ic.w / 2), Math.round(cy + 14 - ic.h / 2) + flotte(3, 1, i));
      if (p.dons[id] > 1) mini(ctx, String(p.dons[id]), cx + 25, cy + 22, '#ffd27a');
    });
  });
}

function dessinerFin() {
  const f = G.fin;
  voile(Math.min(0.86, G.sceneT * 3));
  let y = ST + 50;
  const titre = f.victoire ? L('VICTOIRE !', 'VICTORY!') : L('TU ES TOMBÉ', 'YOU FELL');
  avec(0, () => texte(ctx, titre, LW / 2, y + flotte(2, 2), f.victoire ? '#e3b44c' : '#ff5a5a', 2, 'c', '#07050c', '#5a0f1a'), G.sceneT, 'y', -1);
  y += 26;
  const lignes = f.victoire
    ? [L('LA NUIT EST VAINCUE... POUR CETTE FOIS.', 'THE NIGHT IS BEATEN... FOR NOW.')]
    : [L('CHAPITRE ', 'CHAPTER ') + (f.ch + 1) + ' · ' + (f.salle === SALLES - 1 ? 'BOSS' : L('SALLE ', 'ROOM ') + (f.salle + 1))];
  lignes.push(L('NIVEAU ', 'LEVEL ') + f.niveau, L('ENNEMIS VAINCUS : ', 'ENEMIES SLAIN: ') + f.tues, L('ÂMES GAGNÉES : ', 'SOULS EARNED: ') + f.ames + (f.bonus ? ' +' + f.bonus : ''));
  lignes.forEach((l, i) => { const yl = y; avec(i + 1, () => texte(ctx, l, LW / 2, yl, '#f2eefc', 1, 'c')); y += 12; });
  y += 14;
  const w = Math.min(LW - 20, 130), x = Math.floor((LW - w) / 2), yb1 = y, yb2 = y + 32;
  avec(6, () => bouton(L('REJOUER', 'PLAY AGAIN'), x, yb1, w, 24, 'or', () => nouvellePartie(), 1, true));
  avec(7, () => bouton(L('ACCUEIL', 'HOME'), x, yb2, w, 20, 'sombre', () => { G.scene = 'accueil'; G.grille = null; }));
}

function dessinerAccueil() {
  ctx.drawImage(accueilCnv, 0, 0);
  const t0 = G.sceneT;
  // braises qui tombent doucement
  for (let i = 0; i < 18; i++) {
    const vy = 5 + (i % 4) * 3, yb = (i * 53 + G.t * vy) % (LH * 0.62);
    const xb = (((i * 37.7) % LW) + Math.sin(G.t * 0.8 + i) * 5 + LW) % LW;
    ctx.globalAlpha = 0.35 + 0.3 * Math.sin(G.t * 2 + i);
    ctx.fillStyle = i % 3 ? '#ff8a7a' : '#ffd27a';
    ctx.fillRect(Math.round(xb), Math.round(yb), 1, 1);
  }
  ctx.globalAlpha = 1;
  // chauves-souris qui passent devant la lune
  for (let i = 0; i < 3; i++) {
    const v = 12 + i * 6, xc = ((G.t * v + i * 70) % (LW + 40)) - 20;
    const yc = ST + 64 + i * 24 + Math.sin(G.t * 2.3 + i * 2) * 6;
    const sp = Math.floor(G.t * 8 + i) % 2 ? SP.chauveNuit2 : SP.chauveNuit;
    ctx.drawImage(sp.n, Math.round(xc), Math.round(yc));
  }
  // titre : lettres qui ondulent
  const titre = 'LUNACRYPT', sc = 3, e = entree(0, t0);
  // espacement resserré si l'écran est étroit (9 lettres en gros)
  const ecart = largeurTexte(titre, sc) > LW - 8 ? 1 : sc;
  const larg = [...titre].reduce((s, ch) => s + glyphe(ch).w * sc + ecart, -ecart);
  let cx = Math.round(LW / 2 - larg / 2);
  ctx.save(); ctx.globalAlpha = e.a; ctx.translate(0, -e.d);
  [...titre].forEach((ch, i) => {
    texte(ctx, ch, cx, ST + 22 + flotte(2.2, 2, i * 0.55), '#f2eefc', sc, 'g', '#07050c', '#8e1b2a');
    cx += glyphe(ch).w * sc + ecart;
  });
  ctx.restore();
  avec(1, () => texte(ctx, L('LA NUIT NE FINIT JAMAIS', 'THE NIGHT NEVER ENDS'), LW / 2, ST + 52, '#ffb1a3', 1, 'c'), t0);
  const sol = Math.floor(LH * 0.6) + 6;
  avec(2, () => {
    const saut = Math.sin(G.t * 2) * 2;
    ombre(LW / 2, sol - 2, saut < 0 ? 26 : 30);
    ctx.drawImage(SP.heros3.n, Math.round(LW / 2 - 21), Math.round(sol - 52 + saut));
  }, t0);
  const w = Math.min(LW - 20, 130), x = Math.floor((LW - w) / 2);
  let y = sol + 14;
  const m = sauve.meilleur;
  const meilleur = m < 0 ? L('AUCUNE PARTIE POUR L\'INSTANT', 'NO RUN YET') : L('MEILLEUR : CHAP. ', 'BEST: CH. ') + (Math.floor(m / SALLES) + 1) + ' · ' + (m % SALLES === SALLES - 1 ? 'BOSS' : L('SALLE ', 'ROOM ') + (m % SALLES + 1));
  const ym = y;
  avec(3, () => texte(ctx, meilleur, LW / 2, ym, '#7fb4ff', 1, 'c'), t0);
  y += 11;
  const ya = y;
  avec(4, () => texte(ctx, L('ÂMES : ', 'SOULS: ') + sauve.ames, LW / 2, ya, '#b9b2d6', 1, 'c'), t0);
  y = Math.max(y + 14, LH - SB - 84);
  const yj = y + flotte(3, 1), ys = y + 36, yt = y + 60;
  avec(5, () => bouton(L('JOUER', 'PLAY'), x, yj, w, 28, 'or', () => { SFX.jouer('choix'); if (sauve.tuto) nouvellePartie(); else lancerTuto(); }, 2, true), t0);
  const wd = Math.floor((w - 4) / 2);
  avec(6, () => {
    bouton('TALENTS', x, ys, wd, 18, 'sombre', () => { G.scene = 'talents'; }, 1, talentAchetable());
    bouton(L('RÉGLAGES', 'SETTINGS'), x + w - wd, ys, wd, 18, 'sombre', () => ouvrirReglages('accueil'));
  }, t0);
  avec(7, () => bouton(L('COMMENT JOUER ?', 'HOW TO PLAY?'), x + 10, yt, w - 20, 18, 'sombre', lancerTuto), t0);
}

// ------------------------------------------------------------------ réglages
function ouvrirReglages(retour) { G.retourReglages = retour; G.scene = 'reglages'; inp.actif = false; }
function dessinerReglages() {
  if (G.retourReglages === 'accueil') ctx.drawImage(accueilCnv, 0, 0);
  voile(Math.min(0.85, 0.5 + G.sceneT * 3));
  const w = Math.min(LW - 20, 130), x = Math.floor((LW - w) / 2), wd = Math.floor((w - 4) / 2);
  let y = Math.max(ST + 40, Math.floor(LH * 0.28));
  avec(0, () => texte(ctx, L('RÉGLAGES', 'SETTINGS'), LW / 2, y + flotte(2, 1.5), '#f2eefc', 2, 'c', '#07050c', '#3b3358'), G.sceneT, 'y', -1);
  y += 30;
  const ys = y;
  avec(1, () => {
    texte(ctx, L('SON', 'SOUND'), LW / 2, ys, '#b9b2d6', 1, 'c');
    bouton(L('OUI', 'ON'), x, ys + 11, wd, 20, SFX.actif ? 'or' : 'sombre', () => { if (!SFX.actif) basculerSon(); });
    bouton(L('NON', 'OFF'), x + w - wd, ys + 11, wd, 20, SFX.actif ? 'sombre' : 'or', () => { if (SFX.actif) basculerSon(); });
  });
  y += 44;
  const yl = y;
  avec(2, () => {
    texte(ctx, L('LANGUE', 'LANGUAGE'), LW / 2, yl, '#b9b2d6', 1, 'c');
    bouton('FRANÇAIS', x, yl + 11, wd, 20, LANG === 'fr' ? 'or' : 'sombre', () => { if (LANG !== 'fr') basculerLangue(); });
    bouton('ENGLISH', x + w - wd, yl + 11, wd, 20, LANG === 'en' ? 'or' : 'sombre', () => { if (LANG !== 'en') basculerLangue(); });
  });
  y += 56;
  const yr = y;
  avec(3, () => bouton(L('RETOUR', 'BACK'), x + 10, yr, w - 20, 20, 'sombre', () => { G.scene = G.retourReglages; }));
}

// ------------------------------------------------------------------ écran des talents
function dessinerTalents() {
  ctx.drawImage(accueilCnv, 0, 0);
  voile(Math.min(0.86, 0.5 + G.sceneT * 3));
  const w = Math.min(LW - 10, 152), x = Math.floor((LW - w) / 2);
  // en-tête : retour, titre, réserve d'âmes
  avec(0, () => {
    const bas = appuye('retourTalents');
    panneau(4, ST + 4 + (bas ? 1 : 0), 18, 16, bas ? '#ffffff' : '#3b3358', '#14101f');
    ctx.fillStyle = '#f2eefc';
    for (let k = 0; k < 4; k++) ctx.fillRect(9 + k, ST + 12 - k + (bas ? 1 : 0), 1, 1 + k * 2);
    ctx.fillRect(13, ST + 11 + (bas ? 1 : 0), 5, 2);
    texte(ctx, 'TALENTS', LW / 2, ST + 6 + flotte(2, 1), '#e3b44c', 2, 'c', '#07050c', '#5a0f1a');
  }, G.sceneT, 'y', -1);
  G.ui.push({ x: 0, y: 0, w: 28, h: ST + 26, fn: () => { G.scene = 'accueil'; }, cle: 'retourTalents' });
  const saut = G.achat && G.t - G.achat.t < 0.3 ? -Math.round(Math.sin((G.t - G.achat.t) / 0.3 * Math.PI) * 2) : 0;
  const ws = largeurTexte(String(sauve.ames));
  texte(ctx, String(sauve.ames), x + w / 2 + 6, ST + 28 + saut, '#bfe0ff', 1, 'c');
  ctx.drawImage(SP.ame.n, Math.round(x + w / 2 + 6 - ws / 2 - 6), ST + 30 + saut);
  const hc = 32, gap = 3, total = TALENTS.length * (hc + gap);
  let y = Math.max(ST + 40, LH - SB - 10 - total);
  TALENTS.forEach((t, i) => {
    const n = nivTalent(t.id), cout = coutTalent(t), max = n >= t.max, ok = !max && sauve.ames >= cout;
    const cle = 'talent' + i, bas = appuye(cle), yy = y + (bas ? 1 : 0);
    const brille = G.achat && G.achat.id === t.id && G.t - G.achat.t < 0.4;
    const refuse = G.refus && G.refus.id === t.id && G.t - G.refus.t < 0.5;
    avec(i + 1, () => {
      const bord = brille || bas ? '#ffffff' : (max ? '#e3b44c' : (ok ? '#7fb4ff' : '#3b3358'));
      panneau(x, yy, w, hc, bord, brille ? '#3a2a14' : (bas ? '#231a36' : '#14101f'));
      ctx.fillStyle = '#07050c'; ctx.fillRect(x + 3, yy + 3, 26, 26);
      const ic = SP.icones[t.icone];
      ctx.drawImage(ic.n, Math.round(x + 16 - ic.w / 2), Math.round(yy + 16 - ic.h / 2) + (brille ? -1 : 0));
      const nom = L(t.nom, t.nomEn);
      texte(ctx, nom, x + 33, yy + 4, '#ffffff', 1);
      texte(ctx, n + '/' + t.max, x + 37 + largeurTexte(nom), yy + 4, max ? '#e3b44c' : '#6b6798', 1, 'g', null);
      // prix (ou MAX) à droite
      if (max) texte(ctx, 'MAX', x + w - 5, yy + 4, '#e3b44c', 1, 'd');
      else {
        const dx = refuse ? Math.round(Math.sin((G.t - G.refus.t) * 40) * 2) : 0;
        const col = refuse ? '#ff5a5a' : (ok ? '#bfe0ff' : '#6b6798');
        texte(ctx, String(cout), x + w - 5 + dx, yy + 4, col, 1, 'd');
        ctx.drawImage(SP.ame.n, x + w - 10 - largeurTexte(String(cout)) + dx, yy + 6);
      }
      const effet = L(t.fr(Math.min(t.max, n + 1)), t.en(Math.min(t.max, n + 1)));
      couper(effet, w - 38).slice(0, 2).forEach((l, k) => texte(ctx, l, x + 33, yy + 14 + k * 8, max ? '#b9b2d6' : '#c9c3e0', 1, 'g', null));
    }, G.sceneT, 'x', i % 2 ? -1 : 1);
    G.ui.push({ x, y, w, h: hc, fn: () => acheterTalent(t), cle });
    y += hc + gap;
  });
}

// ------------------------------------------------------------------ victoire : le jour se lève
function dessinerVictoire() {
  const f = G.fin, t = G.sceneT;
  ctx.drawImage(accueilCnv, 0, 0);
  ctx.globalAlpha = Math.min(1, t / 3); ctx.drawImage(aubeCnv, 0, 0); ctx.globalAlpha = 1;
  // pétales de lumière qui montent
  for (let i = 0; i < 22; i++) {
    const v = 6 + (i % 5) * 3, yb = LH * 0.62 - ((i * 41 + t * v) % (LH * 0.62));
    const xb = (((i * 29.3) % LW) + Math.sin(t + i) * 6 + LW) % LW;
    ctx.globalAlpha = Math.min(1, t / 2) * (0.4 + 0.3 * Math.sin(t * 2 + i));
    ctx.fillStyle = i % 3 ? '#fff0b8' : '#ffb1a3';
    ctx.fillRect(Math.round(xb), Math.round(yb), 1, 1);
  }
  ctx.globalAlpha = 1;
  const sol = Math.floor(LH * 0.6) + 6;
  avec(2, () => {
    const saut = Math.abs(Math.sin(t * 3)) * -4;
    ombre(LW / 2, sol - 2, 30);
    ctx.drawImage(SP.heros3.n, Math.round(LW / 2 - 21), Math.round(sol - 52 + saut));
  }, t - 0.6);
  let y = ST + 26;
  avec(0, () => texte(ctx, L('VICTOIRE !', 'VICTORY!'), LW / 2, y + flotte(2, 2), '#ffe08a', 3, 'c', '#07050c', '#8e1b2a'), t - 0.4, 'y', -1);
  y += 30;
  avec(1, () => texte(ctx, L('LE JOUR SE LÈVE ENFIN', 'DAWN BREAKS AT LAST'), LW / 2, y, '#fff6e0', 1, 'c'), t - 0.4);
  y += 16;
  const yo = y;
  y = sol + 10;
  const lignes = [L('NIVEAU ', 'LEVEL ') + f.niveau, L('ENNEMIS VAINCUS : ', 'ENEMIES SLAIN: ') + f.tues, L('ÂMES GAGNÉES : ', 'SOULS EARNED: ') + f.ames + (f.bonus ? ' +' + f.bonus : '')];
  lignes.forEach((l, i) => { const yl = y; avec(i + 3, () => texte(ctx, l, LW / 2, yl, '#f2eefc', 1, 'c'), t - 1); y += 11; });
  avec(6, () => {
    const msg = couper(L('OSCAR : JE SAVAIS QUE TU Y ARRIVERAIS. ENFIN... PRESQUE.', 'OSCAR: I KNEW YOU COULD DO IT. WELL... ALMOST.'), LW - 20);
    msg.forEach((l, k) => texte(ctx, l, LW / 2, yo + k * 9, '#ffd27a', 1, 'c'));
  }, t - 1.4);
  const w = Math.min(LW - 20, 130), x = Math.floor((LW - w) / 2);
  const yb2 = LH - SB - 28, yb1 = yb2 - 32;
  avec(7, () => bouton(L('REJOUER', 'PLAY AGAIN'), x, yb1, w, 24, 'or', () => nouvellePartie(), 1, true), t - 1.6);
  avec(8, () => bouton(L('ACCUEIL', 'HOME'), x, yb2, w, 20, 'sombre', () => { G.scene = 'accueil'; G.grille = null; }), t - 1.6);
}

function libelleSon() { return L('SON : ', 'SOUND: ') + (SFX.actif ? L('OUI', 'ON') : L('NON', 'OFF')); }
function basculerSon() {
  sauve.son = !SFX.actif; sauver();
  SFX.regler(sauve.son);
}

function dessiner() {
  G.ui = [];
  ctx.fillStyle = '#07050c'; ctx.fillRect(0, 0, LW, LH);
  if (G.scene === 'accueil') dessinerAccueil();
  else if (G.scene === 'reglages' && G.retourReglages === 'accueil') dessinerReglages();
  else if (G.scene === 'talents') dessinerTalents();
  else if (G.scene === 'fin' && G.fin && G.fin.victoire) dessinerVictoire();
  else {
    dessinerMonde();
    dessinerHud();
    dessinerBanniere();
    dessinerTuto();
    dessinerJoystick();
    if (G.scene === 'don') { G.ui = []; dessinerDon(); }
    else if (G.scene === 'pause') { G.ui = []; dessinerPause(); }
    else if (G.scene === 'fin') { G.ui = []; dessinerFin(); }
    else if (G.scene === 'reglages') { G.ui = []; dessinerReglages(); }
    if (G.voile > 0) voile(G.voile);
  }
  ecran.imageSmoothingEnabled = false;
  ecran.drawImage(tampon, 0, 0, LW * SC, LH * SC);
}

// ------------------------------------------------------------------ entrées
function versLogique(e) {
  const r = cv.getBoundingClientRect();
  return { x: (e.clientX - r.left) / r.width * LW, y: (e.clientY - r.top) / r.height * LH };
}
function toucherUi(pt) {
  if (G.aFaire) return true;
  for (let i = G.ui.length - 1; i >= 0; i--) {
    const b = G.ui[i];
    if (pt.x >= b.x && pt.x <= b.x + b.w && pt.y >= b.y && pt.y <= b.y + b.h) {
      if (b.cle) { G.appui = { cle: b.cle, t: G.t }; G.aFaire = { fn: b.fn, t: G.t + 0.11 }; SFX.jouer('ui'); }
      else b.fn();
      return true;
    }
  }
  return false;
}
cv.addEventListener('pointerdown', e => {
  e.preventDefault();
  SFX.init();
  const pt = versLogique(e);
  if (toucherUi(pt)) return;
  if (G.scene === 'jeu' && !inp.actif) {
    inp.actif = true; inp.id = e.pointerId;
    inp.ox = inp.x = pt.x; inp.oy = inp.y = pt.y;
    try { cv.setPointerCapture(e.pointerId); } catch (err) { /* rien */ }
  }
});
cv.addEventListener('pointermove', e => {
  if (!inp.actif || e.pointerId !== inp.id) return;
  const pt = versLogique(e);
  inp.x = pt.x; inp.y = pt.y;
});
const lacher = e => { if (e.pointerId === inp.id) inp.actif = false; };
cv.addEventListener('pointerup', lacher);
cv.addEventListener('pointercancel', lacher);
window.addEventListener('keydown', e => {
  SFX.init();
  inp.touches[e.code] = true;
  if (e.code === 'Escape' && G.scene === 'jeu') { G.scene = 'pause'; return; }
  if (e.code === 'Escape' && G.scene === 'pause') { G.scene = 'jeu'; return; }
  if (e.code === 'Escape' && G.scene === 'reglages') { G.scene = G.retourReglages; return; }
  if (e.code === 'Escape' && G.scene === 'talents') { G.scene = 'accueil'; return; }
  if ((e.code === 'Enter' || e.code === 'Space') && G.scene === 'accueil') { if (sauve.tuto) nouvellePartie(); else lancerTuto(); }
  if (G.scene === 'don' && ['Digit1', 'Digit2', 'Digit3'].includes(e.code)) { const d = G.offres[+e.code.slice(5) - 1]; if (d) choisirDon(d); }
});
window.addEventListener('keyup', e => { inp.touches[e.code] = false; });
document.addEventListener('visibilitychange', () => {
  if (document.hidden) {
    if (G.scene === 'jeu') G.scene = 'pause';
    inp.actif = false; inp.touches = {};
    if (SFX.ctx) SFX.ctx.suspend();
  } else if (SFX.ctx) SFX.ctx.resume();
});
document.addEventListener('gesturestart', e => e.preventDefault());
document.addEventListener('contextmenu', e => e.preventDefault());
window.addEventListener('resize', redimensionner);

// ------------------------------------------------------------------ boucle
let tPrec = performance.now(), dimPrec = '', dimN = 0;
function cleDim() {
  const z = getComputedStyle(document.getElementById('zone')), zs = window.zoneSure || {};
  return window.innerWidth + 'x' + window.innerHeight + '@' + window.devicePixelRatio + '|' + z.paddingTop + '|' + z.paddingBottom + '|' + zs.top + '|' + zs.bottom;
}
window.majZoneSure = () => { dimPrec = ''; };
function boucle(t) {
  // l'iPhone donne parfois les marges de l'encoche après le démarrage : on revérifie souvent
  if (dimN-- <= 0 || !dimPrec) {
    dimN = 20;
    const dim = cleDim();
    if (dim !== dimPrec) { dimPrec = dim; redimensionner(); }
  }
  const dt = Math.min(0.033, Math.max(0, (t - tPrec) / 1000));
  tPrec = t;
  G.t += dt;
  if (G.scene !== G.scenePrec) { G.scenePrec = G.scene; G.sceneT = 0; }
  G.sceneT += dt;
  if (G.aFaire && G.t >= G.aFaire.t) { const f = G.aFaire.fn; G.aFaire = null; f(); }
  if (G.scene === 'jeu') maj(dt);
  dessiner();
  requestAnimationFrame(boucle);
}

chargerSprites();
requestAnimationFrame(boucle);
