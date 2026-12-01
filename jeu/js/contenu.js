'use strict';
// Contenu : salles générées, carte du monde, dialogues d'Oscar, sanctuaires et Nuit du jour.

const NIVEAUX = 50;      // salles par monde
const NUIT_SALLES = 20;  // salles de la Nuit du jour

// ------------------------------------------------------------------ hasard reproductible
function hash32(n) {
  n = n | 0;
  n = Math.imul(n ^ (n >>> 16), 0x45d9f3b);
  n = Math.imul(n ^ (n >>> 16), 0x45d9f3b);
  return (n ^ (n >>> 16)) >>> 0;
}

// ------------------------------------------------------------------ salles générées
// Obstacles symétriques ; la porte, l'entrée et toutes les cases libres restent accessibles.
function connexe(g) {
  const H = g.length, W = g[0].length;
  if (g[H - 2][7] !== '.' || g[0][7] !== '.') return false;
  const vu = Array.from({ length: H }, () => Array(W).fill(false));
  const file = [[7, H - 2]];
  vu[H - 2][7] = true;
  let n = 0;
  while (file.length) {
    const [x, y] = file.pop(); n++;
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= W || ny >= H || vu[ny][nx] || g[ny][nx] !== '.') continue;
      vu[ny][nx] = true; file.push([nx, ny]);
    }
  }
  let libres = 0;
  for (const l of g) for (const c of l) if (c === '.') libres++;
  return n === libres;
}

function genererPlan(r) {
  if (r() < 0.18) return PLANS[Math.floor(r() * PLANS.length)];
  const H = AH, yMin = 3, yMax = H - 5;
  const ent = (a, b) => a + Math.floor(r() * (b - a + 1));
  for (let essai = 0; essai < 14; essai++) {
    const plan = [];
    const sym = (x, y, w, h, t) => { plan.push([x, y, w, h, t]); const mx = AW - x - w; if (mx !== x) plan.push([mx, y, w, h, t]); };
    const motif = ent(0, 6);
    if (motif === 0) {            // piliers
      for (let k = ent(2, 4); k > 0; k--) { const s = r() < 0.35 ? 2 : 1; sym(ent(1, 5), ent(yMin, yMax - s), s, s, '#'); }
    } else if (motif === 1) {     // murets
      const n = ent(2, 3);
      for (let k = 0; k < n; k++) sym(ent(0, 1), yMin + 1 + Math.floor((k + 0.3 + r() * 0.4) * (yMax - yMin - 2) / n), ent(3, 5), 1, '#');
    } else if (motif === 2) {     // fosses
      for (let k = ent(1, 3); k > 0; k--) { const w = ent(2, 3), h = ent(2, 3); sym(ent(1, 4), ent(yMin, yMax - h), w, h, 'o'); }
    } else if (motif === 3) {     // croix au centre
      const cy = Math.floor(H / 2);
      plan.push([5, cy, 5, 1, '#'], [7, cy - 2, 1, 5, '#']);
      sym(1, yMin + 1, 2, 1, '#'); sym(1, yMax - 1, 2, 1, '#');
    } else if (motif === 4) {     // allée de colonnes
      for (let y = yMin + 1; y < yMax; y += ent(3, 4)) sym(3, y, 1, 1, '#');
    } else if (motif === 5) {     // fosse centrale
      const cy = Math.floor(H / 2) - 1;
      plan.push([6, cy, 3, ent(2, 3), 'o']);
      sym(2, ent(yMin, cy - 3), 2, 1, '#'); sym(2, ent(cy + 4, yMax - 1), 1, 2, '#');
    } else {                      // arène presque vide
      sym(ent(1, 3), Math.floor(H * 0.35), 1, 1, '#'); sym(ent(1, 3), Math.floor(H * 0.7), 1, 1, '#');
    }
    if (connexe(creerGrille(plan))) return plan;
  }
  return PLANS[Math.floor(r() * PLANS.length)];
}

// ------------------------------------------------------------------ dialogues (Oscar a toujours le dernier mot)
const DIALOGUES = {
  debut0: [
    ['oscar', 'ON Y EST : LE CLAIR DE LUNE. CINQUANTE SALLES, DES SQUELETTES, DES CHAUVES-SOURIS. LE PARADIS.', 'HERE WE ARE: MOONLIGHT. FIFTY ROOMS, SKELETONS, BATS. PARADISE.'],
    ['heros', '...', '...'],
    ['oscar', 'BON, J\'EXAGÈRE. LE PARADIS A MOINS DE DENTS.', 'FINE, I EXAGGERATE. PARADISE HAS FEWER TEETH.'],
    ['oscar', 'AU BOUT, LA NYCTALE. ELLE DORT LE JOUR. MANQUE DE CHANCE, ICI IL FAIT TOUJOURS NUIT.', 'AT THE END, THE NYCTALE. SHE SLEEPS BY DAY. BAD LUCK: IT\'S ALWAYS NIGHT HERE.'],
  ],
  fin0: [
    ['nyctale', 'IIIIIIH ! MES OREILLES ! MA NUIT !', 'EEEEEEK! MY EARS! MY NIGHT!'],
    ['oscar', 'ELLE VA S\'EN REMETTRE. ENFIN, NON. MAIS C\'EST GENTIL DE LE PENSER.', 'SHE\'LL GET OVER IT. WELL, NO. BUT IT\'S NICE TO THINK SO.'],
    ['heros', '...', '...'],
    ['oscar', 'PROCHAINE ÉTAPE : LA CATHÉDRALE ÉCARLATE. ESSUIE TES BOTTES, C\'EST DU TAPIS D\'ÉPOQUE.', 'NEXT STOP: THE SCARLET CATHEDRAL. WIPE YOUR BOOTS, THE CARPET IS ANTIQUE.'],
  ],
  debut1: [
    ['oscar', 'LA CATHÉDRALE ÉCARLATE. ICI, MÊME LES FANTÔMES CHANTENT FAUX.', 'THE SCARLET CATHEDRAL. EVEN THE GHOSTS SING OFF-KEY HERE.'],
    ['oscar', 'LES CHEVALIERS FONCENT DÈS QU\'ILS TE VOIENT. COMME MON ANCIEN PROPRIÉTAIRE.', 'THE KNIGHTS CHARGE AS SOON AS THEY SEE YOU. LIKE MY OLD LANDLORD.'],
    ['heros', '...', '...'],
    ['oscar', 'OUI, J\'AI EU UN PROPRIÉTAIRE. LONGUE HISTOIRE. ELLE FINIT MAL, SURTOUT POUR MOI.', 'YES, I HAD A LANDLORD. LONG STORY. IT ENDS BADLY, MOSTLY FOR ME.'],
    ['oscar', 'AU FOND DE LA NEF DORT LE COMTE UTAREFSON. UN CONSEIL : NE LIS JAMAIS SON NOM À L\'ENVERS. IL DÉTESTE ÇA.', 'AT THE END OF THE NAVE SLEEPS COUNT UTAREFSON. TIP: NEVER READ HIS NAME BACKWARDS. HE HATES THAT.'],
    ['heros', '...', '...'],
    ['oscar', 'TU L\'AS FAIT, HEIN ? BRAVO. MAINTENANT IL EST RÉVEILLÉ.', 'YOU DID IT, DIDN\'T YOU? GREAT. NOW HE\'S AWAKE.'],
  ],
  fin1: [
    ['comte', 'IMPOSSIBLE... JE SUIS... ÉTERNEL...', 'IMPOSSIBLE... I AM... ETERNAL...'],
    ['oscar', 'ÉTERNEL, C\'EST LONG. SURTOUT VERS LA FIN.', 'ETERNITY IS LONG. ESPECIALLY TOWARDS THE END.'],
    ['heros', '...', '...'],
    ['oscar', 'ET IL A LAISSÉ SA CAPE. NON, ON NE LA PREND PAS. ELLE SENT LE CAVEAU.', 'AND HE LEFT HIS CAPE. NO, WE\'RE NOT TAKING IT. IT SMELLS LIKE A CRYPT.'],
    ['oscar', 'DERNIER ARRÊT : LES CATACOMBES. C\'EST CHEZ MOI. PARDON D\'AVANCE POUR LA FAMILLE.', 'LAST STOP: THE CATACOMBS. THAT\'S MY PLACE. SORRY IN ADVANCE ABOUT THE FAMILY.'],
  ],
  debut2: [
    ['oscar', 'BIENVENUE CHEZ MOI ! FAIS PAS ATTENTION AU DÉSORDRE, CE SONT MES COUSINS.', 'WELCOME HOME! IGNORE THE MESS, THOSE ARE MY COUSINS.'],
    ['heros', '...', '...'],
    ['oscar', 'OUI, ILS VONT ESSAYER DE TE MANGER. ON EST UNE FAMILLE TRÈS ACCUEILLANTE.', 'YES, THEY\'LL TRY TO EAT YOU. WE\'RE A VERY WELCOMING FAMILY.'],
    ['oscar', 'IL FAIT NOIR. RESTE PRÈS DE LA LUMIÈRE, ET SURTOUT, NE MARCHE PAS SUR TONTON.', 'IT\'S DARK. STAY NEAR THE LIGHT, AND WHATEVER YOU DO, DON\'T STEP ON UNCLE.'],
  ],
  fin2: [
    ['roi', 'MÊME MORT... J\'ÉTAIS ROI...', 'EVEN DEAD... I WAS KING...'],
    ['oscar', 'ET MOI, MÊME MORT, JE RESTE DRÔLE. CHACUN SON TALENT.', 'AND EVEN DEAD, I\'M STILL FUNNY. TO EACH THEIR OWN.'],
    ['heros', '...', '...'],
    ['oscar', 'REGARDE. LE JOUR SE LÈVE. JE CROIS QUE JE VAIS ME METTRE À L\'OMBRE.', 'LOOK. THE SUN IS COMING UP. I THINK I\'LL STEP INTO THE SHADE.'],
  ],
};

function orateur(qui) {
  switch (qui) {
    case 'oscar': return { nom: 'OSCAR', col: '#ffd27a', sp: SP.crane3 };
    case 'heros': return { nom: L('TOI', 'YOU'), col: '#7fb4ff', sp: SP.heros };
    case 'nyctale': return { nom: nomBoss(0), col: '#ff6a5a', sp: SP.portraitNyctale };
    case 'gardien': return { nom: nomBoss(1), col: '#ff6a5a', sp: SP.chevalier };
    case 'comte': spritesComte(); return { nom: nomBoss(1), col: '#ff6a5a', sp: SP.portraitComte };
    default: return { nom: nomBoss(2), col: '#ff6a5a', sp: SP.portraitRoi };
  }
}

function lancerDialogue(cle, fond, ensuite) {
  G.dialogue = { lignes: DIALOGUES[cle], i: 0, t: 0, fond, ensuite };
  G.scene = 'dialogue';
  inp.actif = false;
}
function avancerDialogue() {
  const D = G.dialogue;
  if (!D) return;
  const l = D.lignes[D.i], msg = L(l[1], l[2]);
  if (D.t * 45 < msg.length) { D.t = 99; return; } // d'abord, afficher toute la phrase
  D.i++; D.t = 0; SFX.jouer('ui');
  if (D.i >= D.lignes.length) finDialogue();
}
function finDialogue() {
  const D = G.dialogue;
  if (!D) return;
  G.dialogue = null;
  D.ensuite();
}
function dessinerDialogue() {
  const D = G.dialogue;
  if (D.fond === 'carte') dessinerCarte(); else { dessinerMonde(); dessinerHud(); }
  G.ui = [];
  voile(Math.min(0.55, G.sceneT * 3));
  const l = D.lignes[Math.min(D.i, D.lignes.length - 1)], o = orateur(l[0]), msg = L(l[1], l[2]);
  const w = Math.min(LW - 10, 156), x = Math.floor((LW - w) / 2);
  const lignes = couper(msg, w - 48);
  const h = Math.max(44, 18 + lignes.length * 9 + 6);
  const y = Math.floor(LH * 0.56);
  G.ui.push({ x: 0, y: 0, w: LW, h: LH, fn: avancerDialogue });
  const parle = D.t * 45 < msg.length;
  avec(0, () => {
    panneau(x, y, w, h, o.col, '#14101f');
    panneau(x + 4, y + 5, 36, 34, '#3b3358', '#07050c');
    const saut = parle && l[0] !== 'heros' ? Math.floor(G.t * 14) % 2 : 0;
    ctx.save(); ctx.beginPath(); ctx.rect(x + 5, y + 6, 34, 32); ctx.clip();
    ctx.drawImage(o.sp.n, Math.round(x + 22 - o.sp.w / 2), Math.round(y + 22 - o.sp.h / 2) + saut);
    ctx.restore();
    texte(ctx, o.nom, x + 45, y + 5, o.col, 1);
    let reste = Math.floor(D.t * 45);
    lignes.forEach((t, k) => { if (reste > 0) texte(ctx, t.slice(0, reste), x + 45, y + 16 + k * 9, '#f2eefc', 1, 'g', null); reste -= t.length + 1; });
    if (!parle && Math.floor(G.t * 3) % 2) {
      ctx.fillStyle = o.col;
      ctx.fillRect(x + w - 10, y + h - 7, 5, 1); ctx.fillRect(x + w - 9, y + h - 6, 3, 1); ctx.fillRect(x + w - 8, y + h - 5, 1, 1);
    }
  });
  bouton(L('PASSER', 'SKIP'), LW - 52, ST + 6, 46, 14, 'sombre', finDialogue);
}

// ------------------------------------------------------------------ carte du monde
function mondeDebloque(i) { return i === 0 || !!(sauve.mondes[i - 1] && sauve.mondes[i - 1].fini); }
function ouvrirCarte() { G.scene = 'carte'; G.grille = null; G.partie = null; inp.actif = false; }
function lancerMonde(i) {
  const m = sauve.mondes[i];
  const partir = () => nouvellePartie({ ch: i });
  if (!m.vu) { m.vu = true; sauver(); lancerDialogue('debut' + i, 'carte', partir); }
  else partir();
}
function positionsCarte() {
  const haut = ST + 40, bas = LH - SB - 72, pas = (bas - haut) / 3;
  return [0, 1, 2].map(i => ({ x: Math.round(LW / 2 + (i === 1 ? 32 : -30)), y: Math.round(bas - pas * (i + 0.5)) }));
}
function embleme(i, x, y) {
  if (i === 0) {
    disquePix(ctx, x, y, 9, '#d8473f'); disquePix(ctx, x - 1, y - 1, 7.5, '#e8584a');
    disquePix(ctx, x - 3, y - 2, 1.8, '#b83a36'); disquePix(ctx, x + 3, y + 2, 1.5, '#b83a36');
  } else if (i === 1) rosace(ctx, x, y, 10);
  else ctx.drawImage(SP.crane3.n, x - 7, y - 6);
}
function cadenas(x, y) {
  ctx.fillStyle = '#b9b2d6';
  ctx.fillRect(x - 3, y - 7, 1, 5); ctx.fillRect(x + 3, y - 7, 1, 5); ctx.fillRect(x - 2, y - 8, 5, 1);
  ctx.fillStyle = '#e3b44c'; ctx.fillRect(x - 5, y - 2, 11, 8);
  ctx.fillStyle = '#8a5a2a'; ctx.fillRect(x - 5, y + 5, 11, 1); ctx.fillRect(x, y + 1, 1, 3);
}
function boutonRetour(fn) {
  const bas = appuye('retour');
  panneau(4, ST + 4 + (bas ? 1 : 0), 18, 16, bas ? '#ffffff' : '#3b3358', '#14101f');
  ctx.fillStyle = '#f2eefc';
  for (let k = 0; k < 4; k++) ctx.fillRect(9 + k, ST + 12 - k + (bas ? 1 : 0), 1, 1 + k * 2);
  ctx.fillRect(13, ST + 11 + (bas ? 1 : 0), 5, 2);
  G.ui.push({ x: 0, y: 0, w: 28, h: ST + 26, fn, cle: 'retour' });
}
function dessinerCarte() {
  ctx.drawImage(accueilCnv, 0, 0);
  voile(0.55);
  boutonRetour(() => { G.scene = 'accueil'; });
  avec(0, () => texte(ctx, L('CARTE DU MONDE', 'WORLD MAP'), LW / 2, ST + 8, '#e3b44c', 1, 'c'), G.sceneT, 'y', -1);
  const P = positionsCarte();
  // chemin en pointillés
  for (let i = 0; i < 2; i++) {
    const a = P[i], b = P[i + 1], ouvert = mondeDebloque(i + 1);
    const n = Math.floor(Math.hypot(b.x - a.x, b.y - a.y) / 4);
    ctx.fillStyle = ouvert ? '#e3b44c' : '#4a4670';
    for (let k = 2; k < n - 1; k++) {
      const t = k / n, bx = a.x + (b.x - a.x) * t + Math.sin(t * Math.PI) * (i ? -16 : 16), by = a.y + (b.y - a.y) * t;
      ctx.fillRect(Math.round(bx), Math.round(by), 2, 2);
    }
  }
  P.forEach((p, i) => {
    const ok = mondeDebloque(i), m = sauve.mondes[i], C = CHAPITRES[i];
    const cle = 'monde' + i, bas = appuye(cle), refus = G.refus && G.refus.id === cle && G.t - G.refus.t < 0.4;
    const y = p.y + (bas ? 1 : 0) + (ok ? flotte(2, 1, i * 1.7) : 0);
    const x = p.x + (refus ? Math.round(Math.sin(G.t * 50) * 2) : 0);
    avec(i + 1, () => {
      disquePix(ctx, x, y, 19, ok ? C.accent : '#3b3358');
      disquePix(ctx, x, y, 17, '#07050c');
      disquePix(ctx, x, y, 16, ok ? C.mur.clair : '#141018');
      embleme(i, x, y);
      if (!ok) { disquePix(ctx, x, y, 16, '#07050c', 0.6); cadenas(x, y); }
      const nom = nomChap(i), demi = largeurTexte(nom) / 2;
      const tx = Math.max(demi + 3, Math.min(LW - demi - 3, x));
      texte(ctx, nom, tx, y + 23, ok ? '#f2eefc' : '#6b6798', 1, 'c');
      const etat = !ok ? L('VERROUILLÉ', 'LOCKED') : (m.fini ? L('LIBÉRÉ', 'CLEARED') : (m.meilleur ? L('RECORD ', 'BEST ') + m.meilleur + '/' + NIVEAUX : L('NOUVEAU', 'NEW')));
      const de = largeurTexte(etat) / 2;
      texte(ctx, etat, Math.max(de + 3, Math.min(LW - de - 3, x)), y + 32, m.fini ? '#e3b44c' : (ok ? '#7fb4ff' : '#4a4670'), 1, 'c', null);
    });
    G.ui.push({ x: p.x - 42, y: p.y - 22, w: 84, h: 62, cle, fn: () => { if (ok) lancerMonde(i); else G.refus = { id: cle, t: G.t }; } });
  });
  // le héros attend devant le dernier monde ouvert
  const dernier = [2, 1, 0].find(i => mondeDebloque(i)), ph = P[dernier];
  avec(4, () => ctx.drawImage((Math.floor(G.t * 2) % 2 ? SP.heros : SP.heros2).n, ph.x + (dernier === 1 ? -40 : 25), ph.y - 12 + flotte(3, 1)));
  dessinerCarteNuit();
}

// ------------------------------------------------------------------ la Nuit du jour : la même partie pour tout le monde, une fois par jour
function nuitDuJour() {
  const d = new Date();
  const dd = String(d.getDate()).padStart(2, '0'), mm = String(d.getMonth() + 1).padStart(2, '0');
  const jour = Math.floor(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 864e5);
  return { date: d.getFullYear() + '-' + mm + '-' + dd, jour, graine: hash32(jour * 2654435761 + 97), ch: jour % 3, libelle: dd + '/' + mm };
}
function nuitFaite() { const n = nuitDuJour(); return !!(sauve.nuit && sauve.nuit.date === n.date); }
function lancerNuit() {
  const n = nuitDuJour();
  if (nuitFaite()) return;
  sauve.nuit = { date: n.date, libelle: n.libelle, ch: n.ch, salle: 1, niveau: 1, tues: 0, victoire: false }; sauver();
  nouvellePartie({ ch: n.ch, quotidien: true, graine: n.graine });
}
function texteNuit() {
  const s = sauve.nuit;
  let barre = '';
  for (let i = 1; i <= NUIT_SALLES; i++) barre += i < s.salle ? '🟪' : (i === s.salle ? (s.victoire ? '🌅' : '💀') : '⬛');
  return 'LUNACRYPT · ' + L('NUIT DU ', 'NIGHT OF ') + s.libelle + '\n' + nomChap(s.ch) + '\n' + barre + '\n' +
    L('Salle ', 'Room ') + s.salle + '/' + NUIT_SALLES + ' · ' + L('niveau ', 'level ') + s.niveau + ' · ' + s.tues + L(' ennemis', ' enemies');
}
function toast(txt) { G.toast = { txt, t: 2.2 }; }

// ------------------------------------------------------------------ pont vers l'app iPhone (vibrations, Game Center)
function natif(msg) {
  try {
    const h = window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.natif;
    if (h) { h.postMessage(msg); return true; }
  } catch (e) { /* pas dans l'app */ }
  return false;
}
// chaque son important a sa vibration
const VIBRATIONS = { blesse: 'moyen', bouclier: 'leger', boss: 'fort', bossMort: 'succes', mortJoueur: 'echec', victoire: 'succes', transfo: 'fort', choix: 'leger', niveau: 'leger', sang: 'leger', rire: 'moyen' };
function vibrer(nom) {
  const t = VIBRATIONS[nom];
  if (!t || sauve.vibrations === false) return;
  if (!natif({ action: 'vibrer', type: t }) && navigator.vibrate) navigator.vibrate(t === 'fort' || t === 'echec' ? 60 : (t === 'moyen' ? 30 : 12));
}
// Nuit du jour : salle atteinte d'abord, ennemis vaincus pour départager
function scoreNuit(s) { return (s.victoire ? NUIT_SALLES + 1 : s.salle) * 1000 + Math.min(999, s.tues); }
function classementDispo() { return !!window.gameCenterPret; }
function ouvrirClassement() { natif({ action: 'classement' }); }
function partagerNuit() {
  if (!sauve.nuit) return;
  const t = texteNuit();
  try {
    if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.partager) { window.webkit.messageHandlers.partager.postMessage(t); return; }
  } catch (e) { /* on essaie autrement */ }
  if (navigator.share) { navigator.share({ text: t }).catch(() => {}); return; }
  if (navigator.clipboard) navigator.clipboard.writeText(t).then(() => toast(L('RÉSULTAT COPIÉ !', 'RESULT COPIED!')), () => toast(L('PARTAGE IMPOSSIBLE', 'CANNOT SHARE')));
}
function dessinerCarteNuit() {
  const w = Math.min(LW - 16, 150), x = Math.floor((LW - w) / 2), h = 46, y = LH - SB - h - 12;
  const n = nuitDuJour(), fait = nuitFaite(), s = sauve.nuit;
  const bas = appuye('nuit'), yy = y + (bas ? 1 : 0);
  avec(5, () => {
    let bord = fait ? '#3b3358' : '#e3b44c';
    if (!fait && Math.sin(G.t * 3) > 0.6) bord = '#ffe08a';
    panneau(x, yy, w, h, bas ? '#ffffff' : bord, '#14101f');
    disquePix(ctx, x + 15, yy + 15, 9, '#e9e2c8'); disquePix(ctx, x + 19, yy + 12, 8, '#14101f');
    texte(ctx, L('LA NUIT DU JOUR', 'NIGHT OF THE DAY'), x + 29, yy + 5, '#e3b44c', 1);
    texte(ctx, nomChap(n.ch), x + 29, yy + 14, '#b9b2d6', 1, 'g', null);
    if (fait) {
      texte(ctx, L('SALLE ', 'ROOM ') + s.salle + '/' + NUIT_SALLES + (s.victoire ? ' · ' + L('GAGNÉ', 'WON') : ''), x + 29, yy + 23, '#7fb4ff', 1, 'g', null);
      if (classementDispo()) bouton(L('CLASSEMENT', 'RANKING'), x + 4, yy + h - 17, 70, 14, 'sombre', ouvrirClassement);
      else texte(ctx, L('REVIENS DEMAIN', 'BACK TOMORROW'), x + 6, yy + h - 11, '#6b6798', 1, 'g', null);
      bouton(L('PARTAGER', 'SHARE'), x + w - 62, yy + h - 17, 58, 14, 'or', partagerNuit);
    } else {
      texte(ctx, n.libelle + ' · ' + NUIT_SALLES + L(' SALLES', ' ROOMS'), x + 29, yy + 23, '#f2eefc', 1, 'g', null);
      texte(ctx, L('UN SEUL ESSAI', 'ONE TRY ONLY'), x + 6, yy + h - 11, '#6b6798', 1, 'g', null);
      texte(ctx, L('JOUER', 'PLAY'), x + w - 6, yy + h - 11, '#ffe08a', 1, 'd');
    }
  });
  if (!fait) G.ui.push({ x, y, w, h, cle: 'nuit', fn: lancerNuit });
}

// ------------------------------------------------------------------ sanctuaires (toutes les dix salles, en milieu de dizaine)
const PHRASES_SANCTUAIRE = [
  ['UNE PAUSE ? MOI, JE SUIS EN PAUSE DEPUIS TROIS SIÈCLES.', 'A BREAK? I\'VE BEEN ON A BREAK FOR THREE CENTURIES.'],
  ['SERS-TOI. C\'EST GRATUIT. ENFIN, C\'EST VOLÉ.', 'HELP YOURSELF. IT\'S FREE. WELL, IT\'S STOLEN.'],
  ['CET AUTEL EST BÉNI. OU MAUDIT. JE N\'AI JAMAIS SU LIRE LES PANCARTES.', 'THIS ALTAR IS BLESSED. OR CURSED. I NEVER COULD READ THE SIGNS.'],
  ['SOUFFLE UN PEU. LES MONSTRES, EUX, NE SOUFFLENT JAMAIS.', 'CATCH YOUR BREATH. THE MONSTERS NEVER DO.'],
];
const OFFRES_SANCTUAIRE = [
  { id: 'soin', nom: 'SOIN', nomEn: 'HEAL', desc: 'TU RÉCUPÈRES 50 % DE TA VIE.', descEn: 'YOU RECOVER 50 % OF YOUR LIFE.', f: h => { h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * 0.5)); SFX.jouer('soin'); } },
  { id: 'premier', nom: 'UN DON', nomEn: 'A SKILL', desc: 'CHOISIS UN DON TOUT DE SUITE.', descEn: 'PICK A SKILL RIGHT NOW.', f: () => { G.partie.enAttente++; ouvrirDon(); } },
  { id: 'vitalite', nom: 'SANG NEUF', nomEn: 'FRESH BLOOD', desc: 'VIE MAXIMALE +12 %.', descEn: 'MAX LIFE +12 %.', f: h => { const g = Math.round(h.pvMax * 0.12); h.pvMax += g; h.pv += g; SFX.jouer('choix'); } },
];
function choisirSanctuaire(o) {
  G.sanctuaire.pris = true;
  G.scene = 'jeu';
  o.f(G.heros);
}
function dessinerSanctuaire() {
  voile(Math.min(0.8, G.sceneT * 4));
  const w = Math.min(LW - 28, 134), x = Math.floor((LW - w) / 2);
  const phrase = PHRASES_SANCTUAIRE[G.sanctuaire.phrase % PHRASES_SANCTUAIRE.length];
  const lp = couper(L(phrase[0], phrase[1]), w - 26);
  const total = 30 + lp.length * 9 + 10 + OFFRES_SANCTUAIRE.length * 40;
  let y = Math.max(ST + 30, Math.round((LH - total) / 2));
  avec(0, () => texte(ctx, L('SANCTUAIRE', 'SANCTUARY'), LW / 2, y + flotte(2, 1.5), '#7fffb0', 2, 'c', '#07050c', '#1d3a2a'), G.sceneT, 'y', -1);
  y += 24;
  const yo = y;
  avec(1, () => {
    ctx.drawImage(SP.crane3.n, x, yo + flotte(3, 1));
    lp.forEach((l, k) => texte(ctx, l, x + 20, yo + k * 9, '#ffd27a', 1, 'g', null));
  });
  y += lp.length * 9 + 10;
  OFFRES_SANCTUAIRE.forEach((o, i) => {
    const cle = 'sanct' + i, bas = appuye(cle), yy = y + (bas ? 1 : 0);
    avec(i + 2, () => {
      panneau(x, yy, w, 34, bas ? '#ffffff' : '#7fffb0', bas ? '#1a2a22' : '#14101f');
      ctx.fillStyle = '#07050c'; ctx.fillRect(x + 4, yy + 4, 26, 26);
      const ic = SP.icones[o.id];
      ctx.drawImage(ic.n, Math.round(x + 17 - ic.w / 2), Math.round(yy + 17 - ic.h / 2) + flotte(3, 1, i));
      texte(ctx, L(o.nom, o.nomEn), x + 35, yy + 5, '#ffffff', 1);
      couper(L(o.desc, o.descEn), w - 39).slice(0, 2).forEach((l, k) => texte(ctx, l, x + 35, yy + 15 + k * 9, '#c9c3e0', 1, 'g', null));
    }, G.sceneT, 'x', i % 2 ? -1 : 1);
    G.ui.push({ x, y, w, h: 34, cle, fn: () => choisirSanctuaire(o) });
    y += 40;
  });
}
