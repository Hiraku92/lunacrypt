'use strict';
// Police bitmap maison : majuscules 5x7 (+ une ligne d'accent au-dessus) et petits chiffres 3x5.
const GLYPHES = {
  'A': ['.###.', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
  'B': ['####.', '#...#', '#...#', '####.', '#...#', '#...#', '####.'],
  'C': ['.###.', '#...#', '#....', '#....', '#....', '#...#', '.###.'],
  'D': ['####.', '#...#', '#...#', '#...#', '#...#', '#...#', '####.'],
  'E': ['#####', '#....', '#....', '####.', '#....', '#....', '#####'],
  'F': ['#####', '#....', '#....', '####.', '#....', '#....', '#....'],
  'G': ['.###.', '#...#', '#....', '#.###', '#...#', '#...#', '.####'],
  'H': ['#...#', '#...#', '#...#', '#####', '#...#', '#...#', '#...#'],
  'I': ['###', '.#.', '.#.', '.#.', '.#.', '.#.', '###'],
  'J': ['..###', '...#.', '...#.', '...#.', '#..#.', '#..#.', '.##..'],
  'K': ['#...#', '#..#.', '#.#..', '##...', '#.#..', '#..#.', '#...#'],
  'L': ['#....', '#....', '#....', '#....', '#....', '#....', '#####'],
  'M': ['#...#', '##.##', '#.#.#', '#.#.#', '#...#', '#...#', '#...#'],
  'N': ['#...#', '#...#', '##..#', '#.#.#', '#..##', '#...#', '#...#'],
  'O': ['.###.', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
  'P': ['####.', '#...#', '#...#', '####.', '#....', '#....', '#....'],
  'Q': ['.###.', '#...#', '#...#', '#...#', '#.#.#', '#..#.', '.##.#'],
  'R': ['####.', '#...#', '#...#', '####.', '#.#..', '#..#.', '#...#'],
  'S': ['.####', '#....', '#....', '.###.', '....#', '....#', '####.'],
  'T': ['#####', '..#..', '..#..', '..#..', '..#..', '..#..', '..#..'],
  'U': ['#...#', '#...#', '#...#', '#...#', '#...#', '#...#', '.###.'],
  'V': ['#...#', '#...#', '#...#', '#...#', '#...#', '.#.#.', '..#..'],
  'W': ['#...#', '#...#', '#...#', '#.#.#', '#.#.#', '#.#.#', '.#.#.'],
  'X': ['#...#', '#...#', '.#.#.', '..#..', '.#.#.', '#...#', '#...#'],
  'Y': ['#...#', '#...#', '.#.#.', '..#..', '..#..', '..#..', '..#..'],
  'Z': ['#####', '....#', '...#.', '..#..', '.#...', '#....', '#####'],
  '0': ['.###.', '#...#', '#..##', '#.#.#', '##..#', '#...#', '.###.'],
  '1': ['.#.', '##.', '.#.', '.#.', '.#.', '.#.', '###'],
  '2': ['.###.', '#...#', '....#', '...#.', '..#..', '.#...', '#####'],
  '3': ['####.', '....#', '....#', '.###.', '....#', '....#', '####.'],
  '4': ['...#.', '..##.', '.#.#.', '#..#.', '#####', '...#.', '...#.'],
  '5': ['#####', '#....', '####.', '....#', '....#', '#...#', '.###.'],
  '6': ['.###.', '#....', '#....', '####.', '#...#', '#...#', '.###.'],
  '7': ['#####', '....#', '...#.', '..#..', '.#...', '.#...', '.#...'],
  '8': ['.###.', '#...#', '#...#', '.###.', '#...#', '#...#', '.###.'],
  '9': ['.###.', '#...#', '#...#', '.####', '....#', '....#', '.###.'],
  '.': ['.', '.', '.', '.', '.', '.', '#'],
  ',': ['..', '..', '..', '..', '..', '.#', '#.'],
  ':': ['.', '.', '#', '.', '.', '#', '.'],
  '!': ['#', '#', '#', '#', '#', '.', '#'],
  '?': ['.###.', '#...#', '....#', '...#.', '..#..', '.....', '..#..'],
  '-': ['...', '...', '...', '###', '...', '...', '...'],
  '+': ['.....', '..#..', '..#..', '#####', '..#..', '..#..', '.....'],
  '/': ['....#', '...#.', '...#.', '..#..', '.#...', '.#...', '#....'],
  "'": ['#', '#', '.', '.', '.', '.', '.'],
  '%': ['##...', '##..#', '...#.', '..#..', '.#...', '#..##', '...##'],
  '·': ['.', '.', '.', '#', '.', '.', '.'],
  '(': ['.#', '#.', '#.', '#.', '#.', '#.', '.#'],
  ')': ['#.', '.#', '.#', '.#', '.#', '.#', '#.'],
  'x': ['.....', '.....', '#...#', '.#.#.', '..#..', '.#.#.', '#...#'],
};
const ACCENTS = {
  'É': ['E', ['...#.', '..#..']], 'È': ['E', ['.#...', '..#..']], 'Ê': ['E', ['..#..', '.#.#.']], 'Ë': ['E', ['.#.#.']],
  'À': ['A', ['.#...', '..#..']], 'Â': ['A', ['..#..', '.#.#.']], 'Ù': ['U', ['.#...', '..#..']], 'Û': ['U', ['..#..', '.#.#.']],
  'Ô': ['O', ['..#..', '.#.#.']], 'Î': ['I', ['.#.', '#.#']], 'Ï': ['I', ['#.#']], 'Ç': ['C', null],
};
const MINI = {
  '0': ['###', '#.#', '#.#', '#.#', '###'], '1': ['.#.', '##.', '.#.', '.#.', '###'],
  '2': ['###', '..#', '###', '#..', '###'], '3': ['###', '..#', '.##', '..#', '###'],
  '4': ['#.#', '#.#', '###', '..#', '..#'], '5': ['###', '#..', '###', '..#', '###'],
  '6': ['###', '#..', '###', '#.#', '###'], '7': ['###', '..#', '.#.', '.#.', '.#.'],
  '8': ['###', '#.#', '###', '#.#', '###'], '9': ['###', '#.#', '###', '..#', '###'],
  '-': ['...', '...', '###', '...', '...'], '+': ['...', '.#.', '###', '.#.', '...'],
  '!': ['#', '#', '#', '.', '#'],
};

function glyphe(ch) {
  if (ch === ' ') return { rows: null, w: 3 };
  let acc = null;
  if (ACCENTS[ch]) { acc = ACCENTS[ch][1]; ch = ACCENTS[ch][0]; }
  const rows = GLYPHES[ch] || GLYPHES[ch.toUpperCase()] || GLYPHES['?'];
  return { rows, w: rows[0].length, acc };
}

function largeurTexte(str, sc = 1) {
  let w = 0;
  for (const ch of str) w += (glyphe(ch).w + 1) * sc;
  return Math.max(0, w - sc);
}

const _cacheTexte = new Map();
// Rend un texte dans un petit canvas mis en cache. contour : couleur de contour (1 px * sc) ou null.
function rendreTexte(str, couleur, sc = 1, contour = '#07050c', ombre = null) {
  const cle = str + '|' + couleur + '|' + sc + '|' + contour + '|' + ombre;
  let c = _cacheTexte.get(cle);
  if (c) return c;
  const pad = contour ? sc : 0;
  const w = largeurTexte(str, sc) + pad * 2 + (ombre ? sc : 0);
  const h = 10 * sc + pad * 2 + (ombre ? sc : 0);
  c = document.createElement('canvas');
  c.width = Math.max(1, w); c.height = h;
  const x = c.getContext('2d');
  const dessine = (col, dx, dy) => {
    x.fillStyle = col;
    let cx = pad + dx;
    for (const ch of str) {
      const g = glyphe(ch);
      if (g.rows) {
        g.rows.forEach((row, j) => {
          for (let i = 0; i < row.length; i++) if (row[i] === '#') x.fillRect(cx + i * sc, pad + dy + (j + 2) * sc, sc, sc);
        });
        if (g.acc) g.acc.forEach((r, k) => { for (let i = 0; i < r.length; i++) if (r[i] === '#') x.fillRect(cx + i * sc, pad + dy + k * sc, sc, sc); });
        if (ch === 'Ç') x.fillRect(cx + 2 * sc, pad + dy + 9 * sc, sc, sc);
      }
      cx += (g.w + 1) * sc;
    }
  };
  if (ombre) dessine(ombre, sc, sc);
  if (contour) {
    for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [-1, 1], [1, -1]]) dessine(contour, dx * sc, dy * sc);
  }
  dessine(couleur, 0, 0);
  if (_cacheTexte.size > 400) _cacheTexte.clear();
  _cacheTexte.set(cle, c);
  return c;
}

// align : 'g' gauche, 'c' centre, 'd' droite. y = haut des majuscules.
function texte(ctx, str, x, y, couleur = '#f2eefc', sc = 1, align = 'g', contour = '#07050c', ombre = null) {
  const c = rendreTexte(String(str), couleur, sc, contour, ombre);
  const pad = contour ? sc : 0;
  let dx = x - pad;
  if (align === 'c') dx = x - Math.floor((c.width - (ombre ? sc : 0)) / 2);
  else if (align === 'd') dx = x - c.width + pad + (ombre ? sc : 0);
  ctx.drawImage(c, Math.round(dx), Math.round(y - 2 * sc - pad));
}

function rendreMini(str, couleur, contour = '#07050c') {
  const cle = 'm|' + str + '|' + couleur + '|' + contour;
  let c = _cacheTexte.get(cle);
  if (c) return c;
  let w = 0;
  for (const ch of str) w += ((MINI[ch] || MINI['-'])[0].length + 1);
  c = document.createElement('canvas');
  c.width = w + 1; c.height = 7;
  const x = c.getContext('2d');
  const dessine = (col, dx, dy) => {
    x.fillStyle = col;
    let cx = 1 + dx;
    for (const ch of str) {
      const g = MINI[ch] || MINI['-'];
      g.forEach((row, j) => { for (let i = 0; i < row.length; i++) if (row[i] === '#') x.fillRect(cx + i, 1 + dy + j, 1, 1); });
      cx += g[0].length + 1;
    }
  };
  if (contour) for (const [dx, dy] of [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [-1, 1], [1, -1]]) dessine(contour, dx, dy);
  dessine(couleur, 0, 0);
  _cacheTexte.set(cle, c);
  return c;
}

function mini(ctx, str, x, y, couleur = '#ffffff', align = 'c') {
  const c = rendreMini(String(str), couleur);
  let dx = x - 1;
  if (align === 'c') dx = x - Math.floor(c.width / 2);
  ctx.drawImage(c, Math.round(dx), Math.round(y - 1));
}

// Coupe un texte en lignes qui tiennent dans une largeur donnée.
function couper(str, largeur, sc = 1) {
  const mots = str.split(' ');
  const lignes = [];
  let l = '';
  for (const m of mots) {
    const essai = l ? l + ' ' + m : m;
    if (largeurTexte(essai, sc) <= largeur || !l) l = essai;
    else { lignes.push(l); l = m; }
  }
  if (l) lignes.push(l);
  return lignes;
}
