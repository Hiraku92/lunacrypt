'use strict';
// Sprites en pixel art décrits en texte : une lettre = une couleur de la palette, '.' = transparent.
const DESSINS = {
  heros: [
    '.....kkkk.....',
    '...kkhhhhkk...',
    '..khhhhhhhhk..',
    '..khHhhhhHhk..',
    '..kHssssssHk..',
    '..kHsessesHk..',
    '..khssssssHk..',
    '.kkhHssdsHhkk.',
    'kcCkkggggkkCck',
    'kcCkwwrrwwkCck',
    'kcCkkwrrwkkCck',
    'kccCkppppkCcck',
    'kRcCkppppkCcRk',
    'kRccCkppkCccRk',
    '.kRcckbkkbkcRk',
    '..kRkkbk.kbkk.',
    '...kk.bk.kb...',
    '......kk.kk...',
  ],
  heros2: [
    '.....kkkk.....',
    '...kkhhhhkk...',
    '..khhhhhhhhk..',
    '..khHhhhhHhk..',
    '..kHssssssHk..',
    '..kHsessesHk..',
    '..khssssssHk..',
    '.kkhHssdsHhkk.',
    'kcCkkggggkkCck',
    'kcCkwwrrwwkCck',
    'kcCkkwrrwkkCck',
    'kccCkppppkCcck',
    'kRcCkppppkCcRk',
    'kRccCkppkCccRk',
    '.kRcckbkbkkcRk',
    '..kRkbk..kbkk.',
    '...kkbk..kb...',
    '....kk...kk...',
  ],
  squelette: [
    '...kkkkkk...',
    '..kbbbbbbk..',
    '..kbBbbBbk..',
    '..kbBbbBbk..',
    '..kbbbbbbk..',
    '...kbkbkbk..',
    '....kkkkk...',
    '..kkbkbkbkk.',
    '.kbkbbbbbkbk',
    '.kbkkbkbkkbk',
    '.kk.kbbbk.kk',
    '....kbkbk...',
    '...kbk.kbk..',
    '...kbk.kbk..',
    '..kkk...kkk.',
  ],
  chauve: [
    'k...........k',
    'kk...kkk...kk',
    'kpk.kpppk.kpk',
    'kppkpepepkppk',
    '.kpppppppppk.',
    '..kpk.k.kpk..',
    '...k.....k...',
  ],
  chauve2: [
    '.............',
    '.....kkk.....',
    '....kpppk....',
    'kkkkpepepkkkk',
    'kpppppppppppk',
    '.kpkpk.kpkpk.',
    '..k.k...k.k..',
  ],
  fantome: [
    '...kkkkk...',
    '..kwwwwwk..',
    '.kwwwwwwwk.',
    '.kwkkwkkwk.',
    '.kwkkwkkwk.',
    '.kwwwwwwwk.',
    '.kwwwkwwwk.',
    '.kwwwwwwwk.',
    'kwwwwwwwwwk',
    'kwwwwwwwwwk',
    'kwwkwwwkwwk',
    'kwk.kwk.kwk',
    '.k...k...k.',
  ],
  chevalier: [
    '....kkkk....',
    '..kkaaaakk..',
    '.kaaaaaaaak.',
    '.kaKeKKeKak.',
    '.kaaaaaaaak.',
    '..kaAaaAak..',
    '.kkkaaaakkk.',
    'kaaakaakaaak',
    'kAaakRRkaaAk',
    'kAakkRRkkaAk',
    '.kk.kRRk.kk.',
    '....kRRk....',
    '...kaakaak..',
    '...kak.kak..',
    '...kak.kak..',
    '..kkk...kkk.',
  ],
  dague: ['.w.', '.w.', 'wWw', '.w.', '.g.', 'ggg', '.g.'],
  os: ['b...b', '.bbb.', 'b...b'],
  ame: ['.o.', 'oOo', '.o.'],
  crane: ['.bbb.', 'bkbkb', 'bbbbb', '.b.b.'],
  lame: ['.a.', 'aWa', '.a.'],
};

const PALETTES = {
  heros: { k: '#0e0a16', h: '#e6e2f2', H: '#a7a0c8', s: '#f0d2bc', d: '#c99c86', e: '#d0303f', c: '#22305e', C: '#3b4f94', R: '#b3263a', g: '#e3b44c', w: '#e8e4f4', r: '#b3263a', p: '#2a1f45', b: '#1a1426' },
  squeletteA: { k: '#120e14', b: '#e9e2c8', B: '#c23040' },
  squeletteC: { k: '#14130c', b: '#cfc6a0', B: '#6cff9e' },
  chauveA: { k: '#0d0a12', p: '#5b3a7a', e: '#ff3b4f' },
  chauveB: { k: '#120608', p: '#7a2a3a', e: '#ffd27a' },
  chauveC: { k: '#0b0d0a', p: '#3d4a32', e: '#7fffb0' },
  fantomeB: { k: '#2a2f4a', w: '#dfe8ff' },
  fantomeC: { k: '#1d3a2a', w: '#8affc1' },
  chevalier: { k: '#0f0d12', a: '#8f97a8', A: '#c5ccd8', K: '#1a1a22', e: '#ff3030', R: '#8e1b2a' },
  dague: { w: '#dfe6ff', W: '#ffffff', g: '#e3b44c' },
  os: { b: '#e9e2c8' },
  osC: { b: '#cfc6a0' },
  ame: { o: '#7fb4ff', O: '#ffffff' },
  crane: { b: '#cfc6a0', k: '#14120c' },
  lame: { a: '#7fffb0', W: '#ffffff' },
};

// Icônes des dons (12x12 environ)
function iconeRicochet() {
  const g = Array.from({ length: 12 }, () => Array(12).fill('.'));
  const trace = (x0, y0, x1, y1) => {
    const dx = Math.abs(x1 - x0), dy = -Math.abs(y1 - y0), sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
    let err = dx + dy;
    for (;;) {
      g[y0][x0] = 'w';
      if (x0 === x1 && y0 === y1) break;
      const e2 = 2 * err;
      if (e2 >= dy) { err += dy; x0 += sx; }
      if (e2 <= dx) { err += dx; y0 += sy; }
    }
  };
  trace(1, 1, 5, 9); trace(5, 9, 10, 2);
  for (const [x, y] of [[8, 1], [9, 1], [10, 1], [11, 1], [11, 2], [11, 3]]) g[y][x] = 'W';
  for (let x = 0; x < 12; x++) g[11][x] = 'k';
  return g.map(r => r.join(''));
}

const ICONES = {
  double: [['...w....w...', '...w....w...', '..wWw..wWw..', '...w....w...', '...w....w...', '...w....w...', '..ggg..ggg..', '...b....b...', '...b....b...', '..ggg..ggg..'], { w: '#dfe6ff', W: '#ffffff', g: '#e3b44c', b: '#8a5a2a' }],
  eventail: [['w....w....w', '.w...w...w.', '..w..w..w..', '...w.w.w...', '....www....', '.....g.....', '....ggg....', '.....b.....', '.....b.....'], { w: '#dfe6ff', g: '#e3b44c', b: '#8a5a2a' }],
  arriere: [['.....w.....', '....www....', '...w.w.w...', '.....w.....', '.....g.....', '...........', '.....g.....', '.....w.....', '...w.w.w...', '....www....', '.....w.....'], { w: '#dfe6ff', g: '#e3b44c' }],
  ricochet: [iconeRicochet(), { w: '#dfe6ff', W: '#ffffff', k: '#6b6798' }],
  percant: [['...rrrr.....', '..r....r....', '.r......r...', 'wwwwwwwwwwwW', '.r......r...', '..r....r....', '...rrrr.....'], { r: '#c23040', w: '#dfe6ff', W: '#ffffff' }],
  soif: [['.....r......', '.....r......', '....rrr.....', '....rrr.....', '...rrrrr....', '..rrrrrrr...', '..rRrrrrr...', '..rRrrrrr...', '..rrrrrrr...', '...rrrrr....', '....rrr.....'], { r: '#c0202f', R: '#ff8a8a' }],
  orbites: [['....aa......', '...a..a.....', '..a....a.W..', '.a......aWW.', '.a..ww..a...', 'a..wwww..a..', '.a..ww..a...', '.WW.....a...', '..W....a....', '...a..a.....', '....aa......'], { a: '#7fffb0', w: '#cfd8c6', W: '#ffffff' }],
  cadence: [['......yy', '.....yy.', '....yy..', '...yyyyy', '....yy..', '...yy...', '..yy....', '.y......'], { y: '#ffd27a' }],
  force: [['.....w.....', '....wWw....', '....wWw....', '....wWw....', '....wWw....', '..ggggggg..', '.....b.....', '.....b.....', '....ggg....'], { w: '#dfe6ff', W: '#ffffff', g: '#e3b44c', b: '#8a5a2a' }],
  critique: [['.....y.....', '..y..y..y..', '...y.y.y...', '....yYy....', 'yyyyYYYyyyy', '....yYy....', '...y.y.y...', '..y..y..y..', '.....y.....'], { y: '#ffd27a', Y: '#ffffff' }],
  vitalite: [['.rr...rr.', 'rRrr.rrrr', 'rRrrrrrrr', 'rrrrrrrrr', '.rrrrrrr.', '..rrrrr..', '...rrr...', '....r....'], { r: '#c0202f', R: '#ff8a8a' }],
  soin: [['.rr...rr.', 'rrrr.rrrr', 'rrrrwrrrr', 'rrrwwwrrr', '.rrrwrrr.', '..rrrrr..', '...rrr...', '....r....'], { r: '#c0202f', w: '#ffffff' }],
  armure: [['sssssssss', 'sWWWrWWWs', 'sWWWrWWWs', 'srrrrrrrs', 'sWWWrWWWs', '.sWWrWWs.', '..sWrWs..', '...sss...', '....s....'], { s: '#e3b44c', W: '#c5ccd8', r: '#c0202f' }],
  recolte: [['....b....', '...bb....', '...bbb...', '..bbBbb..', '.bbBBBbb.', '.bBBwBBb.', 'bbBwwwBbb', 'bBBwwwBBb', '.bBBwBBb.', '..bbbbb..'], { b: '#3a6aff', B: '#7fb4ff', w: '#ffffff' }],
  relance: [['.ddddddd.', 'dwwwwwwwd', 'dwkwwwkwd', 'dwwwwwwwd', 'dwwwkwwwd', 'dwwwwwwwd', 'dwkwwwkwd', 'dwwwwwwwd', '.ddddddd.'], { d: '#6b6798', w: '#f2eefc', k: '#07050c' }],
  premier: [['.pppppppp.', 'pPPPPPPPPp', 'pPPPyPPPPp', 'pPPyyyPPPp', 'pPyyyyyPPp', 'pPPyyyPPPp', 'pPPyPyPPPp', 'pPPPPPPPPp', 'pggggggggp', '.pppppppp.'], { p: '#5a0f1a', P: '#8e1b2a', y: '#ffd27a', g: '#e9e2c8' }],
  pause: [['kk.kk', 'kk.kk', 'kk.kk', 'kk.kk', 'kk.kk', 'kk.kk'], { k: '#f2eefc' }],
};

function creerSprite(rows, pal, ps = 1) {
  const w = Math.max(...rows.map(r => r.length)), h = rows.length;
  const fab = (flip, blanc) => {
    const c = document.createElement('canvas');
    c.width = w * ps; c.height = h * ps;
    const x = c.getContext('2d');
    rows.forEach((row, j) => {
      for (let i = 0; i < row.length; i++) {
        const ch = row[i];
        if (ch === '.' || ch === ' ') continue;
        x.fillStyle = blanc ? '#ffffff' : pal[ch];
        x.fillRect((flip ? (w - 1 - i) : i) * ps, j * ps, ps, ps);
      }
    });
    return c;
  };
  return { w: w * ps, h: h * ps, n: fab(false, false), f: fab(true, false), bn: fab(false, true), bf: fab(true, true) };
}

function creerDisque(r, couleur, alpha = 1, r0 = -1) {
  const s = Math.ceil(r) * 2 + 2;
  const c = document.createElement('canvas');
  c.width = s; c.height = s;
  const x = c.getContext('2d');
  x.fillStyle = couleur;
  x.globalAlpha = alpha;
  const m = s / 2;
  for (let j = 0; j < s; j++) for (let i = 0; i < s; i++) {
    const d = Math.hypot(i + .5 - m, j + .5 - m);
    if (d <= r && d > r0) x.fillRect(i, j, 1, 1);
  }
  return c;
}

const SP = {};
function chargerSprites() {
  const P = PALETTES, D = DESSINS;
  SP.heros = creerSprite(D.heros, P.heros);
  SP.heros2 = creerSprite(D.heros2, P.heros);
  SP.heros3 = creerSprite(D.heros, P.heros, 3);
  for (const k of ['A', 'C']) SP['squelette' + k] = creerSprite(D.squelette, P['squelette' + k]);
  for (const k of ['A', 'B', 'C']) { SP['chauve' + k] = creerSprite(D.chauve, P['chauve' + k]); SP['chauve2' + k] = creerSprite(D.chauve2, P['chauve' + k]); }
  for (const k of ['B', 'C']) SP['fantome' + k] = creerSprite(D.fantome, P['fantome' + k]);
  SP.chevalier = creerSprite(D.chevalier, P.chevalier);
  SP.chauveNuit = creerSprite(D.chauve, { k: '#050309', p: '#160c20', e: '#ff3b4f' });
  SP.chauveNuit2 = creerSprite(D.chauve2, { k: '#050309', p: '#160c20', e: '#ff3b4f' });
  SP.bossNyctale = creerSprite(D.chauve, { k: '#0d0a12', p: '#6a2a5a', e: '#ff3b4f' }, 3);
  SP.bossNyctale2 = creerSprite(D.chauve2, { k: '#0d0a12', p: '#6a2a5a', e: '#ff3b4f' }, 3);
  SP.bossGardien = creerSprite(D.chevalier, P.chevalier, 2);
  SP.bossRoi = creerSprite(D.squelette, { k: '#14130c', b: '#e0d6aa', B: '#6cff9e' }, 3);
  SP.dague = creerSprite(D.dague, P.dague);
  SP.os = creerSprite(D.os, P.os);
  SP.osC = creerSprite(D.os, P.osC);
  SP.ame = creerSprite(D.ame, P.ame);
  SP.crane = creerSprite(D.crane, P.crane);
  SP.crane3 = creerSprite(D.crane, P.crane, 3);
  SP.lame = creerSprite(D.lame, P.lame);
  SP.coeur = creerSprite(['.rr.rr.', 'rWrrrrr', 'rrrrrrr', '.rrrrr.', '..rrr..', '...r...'], { r: '#e0303f', W: '#ffd0d0' });
  SP.orbeRouge = creerDisque(2.6, '#ff3b3b');
  SP.orbeRougeHalo = creerDisque(4.5, '#ff3b3b', .3);
  SP.orbeVert = creerDisque(2.6, '#6cff9e');
  SP.orbeVertHalo = creerDisque(4.5, '#6cff9e', .3);
  SP.orbeOr = creerDisque(2.6, '#ffb347');
  SP.orbeOrHalo = creerDisque(4.5, '#ffb347', .3);
  SP.ameHalo = creerDisque(4, '#7fb4ff', .2);
  SP.joyAnneau = creerDisque(18, '#ffffff', .3, 16.4);
  SP.joyFond = creerDisque(18, '#000000', .22);
  SP.joyBouton = creerDisque(7.5, '#ffffff', .55);
  SP.joyBord = creerDisque(7.5, '#ffffff', .5, 6.4);
  SP.icones = {};
  for (const k in ICONES) SP.icones[k] = creerSprite(ICONES[k][0], ICONES[k][1], 2);
  SP.iconesP = {};
  for (const k in ICONES) SP.iconesP[k] = creerSprite(ICONES[k][0], ICONES[k][1], 1);
}
