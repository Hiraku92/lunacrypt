import Foundation

// Portage de jeu/js/sprites.js.
// Sprites en pixel art décrits en texte : une lettre = une couleur de la palette, '.' = transparent.

let DESSINS: [String: [String]] = [
  "heros": [
    ".....kkkk.....",
    "...kkhhhhkk...",
    "..khhhhhhhhk..",
    "..khHhhhhHhk..",
    "..kHssssssHk..",
    "..kHsessesHk..",
    "..khssssssHk..",
    ".kkhHssdsHhkk.",
    "kcCkkggggkkCck",
    "kcCkwwrrwwkCck",
    "kcCkkwrrwkkCck",
    "kccCkppppkCcck",
    "kRcCkppppkCcRk",
    "kRccCkppkCccRk",
    ".kRcckbkkbkcRk",
    "..kRkkbk.kbkk.",
    "...kk.bk.kb...",
    "......kk.kk...",
  ],
  "heros2": [
    ".....kkkk.....",
    "...kkhhhhkk...",
    "..khhhhhhhhk..",
    "..khHhhhhHhk..",
    "..kHssssssHk..",
    "..kHsessesHk..",
    "..khssssssHk..",
    ".kkhHssdsHhkk.",
    "kcCkkggggkkCck",
    "kcCkwwrrwwkCck",
    "kcCkkwrrwkkCck",
    "kccCkppppkCcck",
    "kRcCkppppkCcRk",
    "kRccCkppkCccRk",
    ".kRcckbkbkkcRk",
    "..kRkbk..kbkk.",
    "...kkbk..kb...",
    "....kk...kk...",
  ],
  "squelette": [
    "...kkkkkk...",
    "..kbbbbbbk..",
    "..kbBbbBbk..",
    "..kbBbbBbk..",
    "..kbbbbbbk..",
    "...kbkbkbk..",
    "....kkkkk...",
    "..kkbkbkbkk.",
    ".kbkbbbbbkbk",
    ".kbkkbkbkkbk",
    ".kk.kbbbk.kk",
    "....kbkbk...",
    "...kbk.kbk..",
    "...kbk.kbk..",
    "..kkk...kkk.",
  ],
  "chauve": [
    "k...........k",
    "kk...kkk...kk",
    "kpk.kpppk.kpk",
    "kppkpepepkppk",
    ".kpppppppppk.",
    "..kpk.k.kpk..",
    "...k.....k...",
  ],
  "chauve2": [
    ".............",
    ".....kkk.....",
    "....kpppk....",
    "kkkkpepepkkkk",
    "kpppppppppppk",
    ".kpkpk.kpkpk.",
    "..k.k...k.k..",
  ],
  "fantome": [
    "...kkkkk...",
    "..kwwwwwk..",
    ".kwwwwwwwk.",
    ".kwkkwkkwk.",
    ".kwkkwkkwk.",
    ".kwwwwwwwk.",
    ".kwwwkwwwk.",
    ".kwwwwwwwk.",
    "kwwwwwwwwwk",
    "kwwwwwwwwwk",
    "kwwkwwwkwwk",
    "kwk.kwk.kwk",
    ".k...k...k.",
  ],
  "chevalier": [
    "....kkkk....",
    "..kkaaaakk..",
    ".kaaaaaaaak.",
    ".kaKeKKeKak.",
    ".kaaaaaaaak.",
    "..kaAaaAak..",
    ".kkkaaaakkk.",
    "kaaakaakaaak",
    "kAaakRRkaaAk",
    "kAakkRRkkaAk",
    ".kk.kRRk.kk.",
    "....kRRk....",
    "...kaakaak..",
    "...kak.kak..",
    "...kak.kak..",
    "..kkk...kkk.",
  ],
  "archer": [
    "...kkkkkk...",
    "..kbbbbbbk..",
    "..kbBbbBbk..",
    "..kbBbbBbk..",
    "..kbbbbbbk..",
    "...kbkbkbk..",
    "....kkkkk.a.",
    "..kkbkbkbkka",
    ".kbkbbbbbkba",
    ".kbkkbkbkkba",
    ".kk.kbbbk.ka",
    "....kbkbk..a",
    "...kbk.kbka.",
    "...kbk.kbk..",
    "..kkk...kkk.",
  ],
  "gargouille": [
    ".k........k.",
    "kgk.kkkk.kgk",
    "kggkggggkggk",
    "kgggGggGgggk",
    ".kggeggeggk.",
    "..kggggggk..",
    "..kgkwwkgk..",
    ".kggggggggk.",
    "kgkggggggkgk",
    "kgk.kggk.kgk",
    ".k..kggk..k.",
    "...kkkkkk...",
  ],
  "dague": [".w.", ".w.", "wWw", ".w.", ".g.", "ggg", ".g."],
  "os": ["b...b", ".bbb.", "b...b"],
  "ame": [".o.", "oOo", ".o."],
  "crane": [".bbb.", "bkbkb", "bbbbb", ".b.b."],
  "lame": [".a.", "aWa", ".a."],
]

let PALETTES: [String: [Character: String]] = [
  "heros": ["k": "#0e0a16", "h": "#e6e2f2", "H": "#a7a0c8", "s": "#f0d2bc", "d": "#c99c86", "e": "#d0303f", "c": "#22305e", "C": "#3b4f94", "R": "#b3263a", "g": "#e3b44c", "w": "#e8e4f4", "r": "#b3263a", "p": "#2a1f45", "b": "#1a1426"],
  "squeletteA": ["k": "#120e14", "b": "#e9e2c8", "B": "#c23040"],
  "squeletteC": ["k": "#14130c", "b": "#cfc6a0", "B": "#6cff9e"],
  "chauveA": ["k": "#0d0a12", "p": "#5b3a7a", "e": "#ff3b4f"],
  "chauveB": ["k": "#120608", "p": "#7a2a3a", "e": "#ffd27a"],
  "chauveC": ["k": "#0b0d0a", "p": "#3d4a32", "e": "#7fffb0"],
  "fantomeB": ["k": "#2a2f4a", "w": "#dfe8ff"],
  "fantomeC": ["k": "#1d3a2a", "w": "#8affc1"],
  "chevalier": ["k": "#0f0d12", "a": "#8f97a8", "A": "#c5ccd8", "K": "#1a1a22", "e": "#ff3030", "R": "#8e1b2a"],
  "dague": ["w": "#dfe6ff", "W": "#ffffff", "g": "#e3b44c"],
  "archerA": ["k": "#120e14", "b": "#e9e2c8", "B": "#c23040", "a": "#8a5a2a"],
  "archerC": ["k": "#14130c", "b": "#cfc6a0", "B": "#6cff9e", "a": "#6f5a32"],
  "gargouille": ["k": "#141218", "g": "#6b6a7a", "G": "#9a99aa", "e": "#ff3b3b", "w": "#ffffff"],
  "os": ["b": "#e9e2c8"],
  "osC": ["b": "#cfc6a0"],
  "ame": ["o": "#7fb4ff", "O": "#ffffff"],
  "crane": ["b": "#cfc6a0", "k": "#14120c"],
  "lame": ["a": "#7fffb0", "W": "#ffffff"],
]

// Icônes des dons (12x12 environ)
func iconeRicochet() -> [String] {
    var g: [[Character]] = Array(repeating: Array(repeating: ".", count: 12), count: 12)
    func trace(_ x0In: Int, _ y0In: Int, _ x1: Int, _ y1: Int) {
        var x0 = x0In, y0 = y0In
        let dx = abs(x1 - x0), dy = -abs(y1 - y0), sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1
        var err = dx + dy
        while true {
            g[y0][x0] = "w"
            if x0 == x1 && y0 == y1 { break }
            let e2 = 2 * err
            if e2 >= dy { err += dy; x0 += sx }
            if e2 <= dx { err += dx; y0 += sy }
        }
    }
    trace(1, 1, 5, 9); trace(5, 9, 10, 2)
    for (x, y) in [(8, 1), (9, 1), (10, 1), (11, 1), (11, 2), (11, 3)] { g[y][x] = "W" }
    for x in 0..<12 { g[11][x] = "k" }
    return g.map { String($0) }
}

/// ICONES[k] = (lignes, palette). Un dictionnaire Swift n'a pas d'ordre : ICONES_CLES garde l'ordre du JS.
let ICONES: [String: ([String], [Character: String])] = [
  "double": (["...w....w...", "...w....w...", "..wWw..wWw..", "...w....w...", "...w....w...", "...w....w...", "..ggg..ggg..", "...b....b...", "...b....b...", "..ggg..ggg.."], ["w": "#dfe6ff", "W": "#ffffff", "g": "#e3b44c", "b": "#8a5a2a"]),
  "eventail": (["w....w....w", ".w...w...w.", "..w..w..w..", "...w.w.w...", "....www....", ".....g.....", "....ggg....", ".....b.....", ".....b....."], ["w": "#dfe6ff", "g": "#e3b44c", "b": "#8a5a2a"]),
  "arriere": ([".....w.....", "....www....", "...w.w.w...", ".....w.....", ".....g.....", "...........", ".....g.....", ".....w.....", "...w.w.w...", "....www....", ".....w....."], ["w": "#dfe6ff", "g": "#e3b44c"]),
  "ricochet": (iconeRicochet(), ["w": "#dfe6ff", "W": "#ffffff", "k": "#6b6798"]),
  "percant": (["...rrrr.....", "..r....r....", ".r......r...", "wwwwwwwwwwwW", ".r......r...", "..r....r....", "...rrrr....."], ["r": "#c23040", "w": "#dfe6ff", "W": "#ffffff"]),
  "soif": ([".....r......", ".....r......", "....rrr.....", "....rrr.....", "...rrrrr....", "..rrrrrrr...", "..rRrrrrr...", "..rRrrrrr...", "..rrrrrrr...", "...rrrrr....", "....rrr....."], ["r": "#c0202f", "R": "#ff8a8a"]),
  "orbites": (["....aa......", "...a..a.....", "..a....a.W..", ".a......aWW.", ".a..ww..a...", "a..wwww..a..", ".a..ww..a...", ".WW.....a...", "..W....a....", "...a..a.....", "....aa......"], ["a": "#7fffb0", "w": "#cfd8c6", "W": "#ffffff"]),
  "cadence": (["......yy", ".....yy.", "....yy..", "...yyyyy", "....yy..", "...yy...", "..yy....", ".y......"], ["y": "#ffd27a"]),
  "force": ([".....w.....", "....wWw....", "....wWw....", "....wWw....", "....wWw....", "..ggggggg..", ".....b.....", ".....b.....", "....ggg...."], ["w": "#dfe6ff", "W": "#ffffff", "g": "#e3b44c", "b": "#8a5a2a"]),
  "critique": ([".....y.....", "..y..y..y..", "...y.y.y...", "....yYy....", "yyyyYYYyyyy", "....yYy....", "...y.y.y...", "..y..y..y..", ".....y....."], ["y": "#ffd27a", "Y": "#ffffff"]),
  "vitalite": ([".rr...rr.", "rRrr.rrrr", "rRrrrrrrr", "rrrrrrrrr", ".rrrrrrr.", "..rrrrr..", "...rrr...", "....r...."], ["r": "#c0202f", "R": "#ff8a8a"]),
  "soin": ([".rr...rr.", "rrrr.rrrr", "rrrrwrrrr", "rrrwwwrrr", ".rrrwrrr.", "..rrrrr..", "...rrr...", "....r...."], ["r": "#c0202f", "w": "#ffffff"]),
  "armure": (["sssssssss", "sWWWrWWWs", "sWWWrWWWs", "srrrrrrrs", "sWWWrWWWs", ".sWWrWWs.", "..sWrWs..", "...sss...", "....s...."], ["s": "#e3b44c", "W": "#c5ccd8", "r": "#c0202f"]),
  "recolte": (["....b....", "...bb....", "...bbb...", "..bbBbb..", ".bbBBBbb.", ".bBBwBBb.", "bbBwwwBbb", "bBBwwwBBb", ".bBBwBBb.", "..bbbbb.."], ["b": "#3a6aff", "B": "#7fb4ff", "w": "#ffffff"]),
  "relance": ([".ddddddd.", "dwwwwwwwd", "dwkwwwkwd", "dwwwwwwwd", "dwwwkwwwd", "dwwwwwwwd", "dwkwwwkwd", "dwwwwwwwd", ".ddddddd."], ["d": "#6b6798", "w": "#f2eefc", "k": "#07050c"]),
  "premier": ([".pppppppp.", "pPPPPPPPPp", "pPPPyPPPPp", "pPPyyyPPPp", "pPyyyyyPPp", "pPPyyyPPPp", "pPPyPyPPPp", "pPPPPPPPPp", "pggggggggp", ".pppppppp."], ["p": "#5a0f1a", "P": "#8e1b2a", "y": "#ffd27a", "g": "#e9e2c8"]),
  "feu": ([".....r.....", "....rr.....", "....ryr....", "...rryr.r..", "..rryyyrr..", "..ryyYyyr..", ".rryYYYyrr.", ".ryyYYYYyr.", ".ryyYYYyyr.", "..ryyyyyr..", "...rrrrr..."], ["r": "#e04a1f", "y": "#ffb347", "Y": "#fff0b8"]),
  "givre": ([".....w.....", "..w..w..w..", "...w.w.w...", "....wWw....", ".w..wWw..w.", "wwwWWWWWwww", ".w..wWw..w.", "....wWw....", "...w.w.w...", "..w..w..w..", ".....w....."], ["w": "#7fd4ff", "W": "#ffffff"]),
  "foudre": (["..ccc......", ".cCCCc.cc..", "cCCCCCcCCc.", "cccccccccc.", "....yy.....", "...yy......", "..yyyy.....", "....yy.....", "...yy......", "..y........"], ["c": "#6b6798", "C": "#9a94c8", "y": "#ffe08a"]),
  "poison": (["....kk....", "....gg....", "....gg....", "...gGGg...", "..gGGGGg..", ".gGvvvvGg.", ".gvvVvvvg.", ".gvvvvVvg.", "..gvvvvg..", "...gggg..."], ["k": "#8a5a2a", "g": "#cfd8c6", "G": "#ffffff", "v": "#4ccf4c", "V": "#d0ffb0"]),
  "explosion": ([".y...o...y.", "..y..o..y..", "...yoYoy...", ".o.oYYYo.o.", "ooYYYWYYYoo", ".o.oYYYo.o.", "...yoYoy...", "..y..o..y..", ".y...o...y."], ["y": "#ff7a2a", "o": "#ffb347", "Y": "#ffe08a", "W": "#ffffff"]),
  "division": (["w.......w", ".w.....w.", "..w...w..", "...w.w...", "....W....", "....w....", "....g....", "...ggg...", "....b....", "....b...."], ["w": "#dfe6ff", "W": "#ffffff", "g": "#e3b44c", "b": "#8a5a2a"]),
  "chercheuse": (["...rrrrr...", "..r.....r..", ".r..rrr..r.", "r..r...r..r", "r..r.W.r..r", "r..r...r..r", ".r..rrr..r.", "..r.....r..", "...rrrrr..."], ["r": "#c23040", "W": "#ffffff"]),
  "lourde": (["....www....", "...wWWWw...", "...wWWWw...", "...wWWWw...", "...wWWWw...", "...wWWWw...", ".ggggggggg.", ".ggggggggg.", "....bbb....", "....bbb....", "...ggggg..."], ["w": "#9aa3b5", "W": "#dfe6ff", "g": "#e3b44c", "b": "#8a5a2a"]),
  "bouclier": (["...rrrrr...", "..rRRRRRr..", ".rRRrrrRRr.", ".rRrWWWrRr.", ".rRrWrWrRr.", ".rRrWWWrRr.", ".rRRrrrRRr.", "..rRRRRRr..", "...rrrrr..."], ["r": "#5a0f1a", "R": "#c0202f", "W": "#ff8a8a"]),
  "esquive": (["...wwww....", "..w....w...", ".......w...", "..wwwww....", ".w.........", ".w...www...", "..www...w..", ".........w.", "....wwwww.."], ["w": "#cfe6ff"]),
  "familier": (["k...........k", "kk...kkk...kk", "kbk.kbbbk.kbk", "kbbkbebebkbbk", ".kbbbbbbbbbk.", "..kbk.k.kbk..", "...k.....k..."], ["k": "#0d0a12", "b": "#3a6aff", "e": "#ffffff"]),
  "oscar": (["..bbbbb..", ".bbbbbbb.", "bbbbbbbbb", "bkkbbbkkb", "bkkbbbkkb", "bbbbkbbbb", ".bbbbbbb.", "..b.b.b..", "..bbbbb.."], ["b": "#e9e2c8", "k": "#14120c"]),
  "rage": (["r.........r", "rr.......rr", ".rrr...rrr.", "..rrrrrrr..", ".rrRrrrRrr.", ".rRRRrRRRr.", "..rrrrrrr..", "...rWrWr...", "....rrr...."], ["r": "#8e1b2a", "R": "#ff3b3b", "W": "#ffffff"]),
  "vitesse": ([".....ww....", "....wwww...", ".bb.www....", ".bb........", ".bb........", ".bbb.......", ".bbbbbb....", ".bbbbbbb...", ".kkkkkkk..."], ["w": "#ffffff", "b": "#8a5a2a", "k": "#3a2414"]),
  "mobile": (["w.......w", ".w.....w.", "..w...w..", "...w.w...", "....w....", "...g.g...", "..g...g..", ".b.....b.", "b.......b"], ["w": "#dfe6ff", "g": "#e3b44c", "b": "#8a5a2a"]),
  "concentration": (["...ppppp...", ".pp.....pp.", "p...www...p", "p..wwkww..p", "p..wkKkw..p", "p..wwkww..p", "p...www...p", ".pp.....pp.", "...ppppp..."], ["p": "#e06aff", "w": "#ffffff", "k": "#5a2a8a", "K": "#000000"]),
  "pluie": (["w...w...w", "w...w...w", "W...W...W", "g...g...g", ".........", "..w...w..", "..w...w..", "..W...W..", "..g...g.."], ["w": "#dfe6ff", "W": "#ffffff", "g": "#e3b44c"]),
  "epines": (["....g....", "...ggg...", "g..ggg..g", "gg.ggg.gg", ".ggggggg.", "..ggggg..", ".ggggggg.", "gg.ggg.gg", "g...g...g"], ["g": "#7a9a3a"]),
  "pause": (["kk.kk", "kk.kk", "kk.kk", "kk.kk", "kk.kk", "kk.kk"], ["k": "#f2eefc"]),
]
let ICONES_CLES: [String] = ["double", "eventail", "arriere", "ricochet", "percant", "soif", "orbites", "cadence", "force", "critique", "vitalite", "soin", "armure", "recolte", "relance", "premier", "feu", "givre", "foudre", "poison", "explosion", "division", "chercheuse", "lourde", "bouclier", "esquive", "familier", "oscar", "rage", "vitesse", "mobile", "concentration", "pluie", "epines", "pause"]

/// normal, retourné horizontalement, silhouette blanche, silhouette blanche retournée
struct Sprite {
    let w: Int
    let h: Int
    let n: Toile
    let f: Toile
    let bn: Toile
    let bf: Toile
}

func creerSprite(_ rows: [String], _ pal: [Character: String], _ ps: Int = 1) -> Sprite {
    let lignes = rows.map { Array($0) }
    let w = lignes.map { $0.count }.max() ?? 0, h = lignes.count
    func fab(_ flip: Bool, _ blanc: Bool) -> Toile {
        let c = Toile(w * ps, h * ps)
        let x = c
        for (j, row) in lignes.enumerated() {
            for i in 0..<row.count {
                let ch = row[i]
                if ch == "." || ch == " " { continue }
                // en JS, fillStyle = undefined (lettre absente de la palette) est ignoré : la couleur précédente reste
                if blanc { x.fillStyle = "#ffffff" } else if let col = pal[ch] { x.fillStyle = col }
                x.fillRect(Double((flip ? (w - 1 - i) : i) * ps), Double(j * ps), Double(ps), Double(ps))
            }
        }
        return c
    }
    return Sprite(w: w * ps, h: h * ps, n: fab(false, false), f: fab(true, false), bn: fab(false, true), bf: fab(true, true))
}

/// en JS, un simple canvas ; ici une Toile (rangée dans SP comme un Sprite dont n, f, bn et bf sont cette Toile)
func creerDisque(_ r: Double, _ couleur: String, _ alpha: Double = 1, _ r0: Double = -1) -> Toile {
    let s = Int(Math.ceil(r)) * 2 + 2
    let c = Toile(s, s)
    let x = c
    x.fillStyle = couleur
    x.globalAlpha = alpha
    let m = Double(s) / 2
    for j in 0..<s {
        for i in 0..<s {
            let d = Math.hypot(Double(i) + 0.5 - m, Double(j) + 0.5 - m)
            if d <= r && d > r0 { x.fillRect(Double(i), Double(j), 1, 1) }
        }
    }
    return c
}

/// une Toile seule rangée comme Sprite (n = f = bn = bf)
func spriteToile(_ t: Toile) -> Sprite { Sprite(w: t.width, h: t.height, n: t, f: t, bn: t, bf: t) }

var SP: [String: Sprite] = [:]
/// SP.icones et SP.iconesP du JS
var SPicones: [String: Sprite] = [:]
var SPiconesP: [String: Sprite] = [:]

private let spriteVide = spriteToile(Toile(1, 1))
/// SP[k] sans planter : sprite 1×1 transparent si la clé manque
func sp(_ k: String) -> Sprite { SP[k] ?? spriteVide }
func spT(_ k: String) -> Toile { sp(k).n }

func chargerSprites() {
    let P = PALETTES, D = DESSINS
    func d(_ k: String) -> [String] { D[k] ?? [] }
    func p(_ k: String) -> [Character: String] { P[k] ?? [:] }
    SP["heros"] = creerSprite(d("heros"), p("heros"))
    SP["heros2"] = creerSprite(d("heros2"), p("heros"))
    SP["heros3"] = creerSprite(d("heros"), p("heros"), 3)
    for k in ["A", "C"] { SP["squelette" + k] = creerSprite(d("squelette"), p("squelette" + k)) }
    for k in ["A", "B", "C"] { SP["chauve" + k] = creerSprite(d("chauve"), p("chauve" + k)); SP["chauve2" + k] = creerSprite(d("chauve2"), p("chauve" + k)) }
    for k in ["B", "C"] { SP["fantome" + k] = creerSprite(d("fantome"), p("fantome" + k)) }
    SP["chevalier"] = creerSprite(d("chevalier"), p("chevalier"))
    SP["chauveNuit"] = creerSprite(d("chauve"), ["k": "#050309", "p": "#160c20", "e": "#ff3b4f"])
    SP["chauveNuit2"] = creerSprite(d("chauve2"), ["k": "#050309", "p": "#160c20", "e": "#ff3b4f"])
    // boss choisis par Benjamin (BossSprites.swift) : Archonte nocturne et Liche aux flammes
    SP["bossNyctale"] = creerSprite(BOSS_NYCTALE_LIGNES, BOSS_NYCTALE_PAL)
    SP["bossNyctale2"] = creerSprite(battreAiles(BOSS_NYCTALE_LIGNES), BOSS_NYCTALE_PAL)
    SP["bossGardien"] = creerSprite(d("chevalier"), p("chevalier"), 2)
    SP["bossRoi"] = creerSprite(BOSS_ROI_LIGNES, BOSS_ROI_PAL)
    SP["dague"] = creerSprite(d("dague"), p("dague"))
    SP["os"] = creerSprite(d("os"), p("os"))
    SP["osC"] = creerSprite(d("os"), p("osC"))
    SP["ame"] = creerSprite(d("ame"), p("ame"))
    SP["crane"] = creerSprite(d("crane"), p("crane"))
    SP["crane3"] = creerSprite(d("crane"), p("crane"), 3)
    SP["lame"] = creerSprite(d("lame"), p("lame"))
    for k in ["A", "C"] { SP["archer" + k] = creerSprite(d("archer"), p("archer" + k)) }
    SP["gargouille"] = creerSprite(d("gargouille"), p("gargouille"))
    SP["craneVol"] = creerSprite(d("crane"), ["b": "#cfc6a0", "k": "#3aff8a"], 2)
    SP["craneVolP"] = creerSprite(d("crane"), ["b": "#cfc6a0", "k": "#3aff8a"])
    SP["chauveAmi"] = creerSprite(d("chauve"), ["k": "#0d0a12", "p": "#3a6aff", "e": "#ffffff"])
    SP["chauveAmi2"] = creerSprite(d("chauve2"), ["k": "#0d0a12", "p": "#3a6aff", "e": "#ffffff"])
    SP["craneAmi"] = creerSprite(d("crane"), p("crane"), 2)
    SP["portraitNyctale"] = creerSprite(recadrer(BOSS_NYCTALE_LIGNES, 26, 40), BOSS_NYCTALE_PAL)
    SP["portraitRoi"] = creerSprite(recadrer(BOSS_ROI_LIGNES, 28, 40), BOSS_ROI_PAL)
    SP["bouclierAura"] = spriteToile(creerDisque(9.5, "#ff5a6a", 0.55, 8.5))
    SP["coeur"] = creerSprite([".rr.rr.", "rWrrrrr", "rrrrrrr", ".rrrrr.", "..rrr..", "...r..."], ["r": "#e0303f", "W": "#ffd0d0"])
    SP["orbeRouge"] = spriteToile(creerDisque(2.6, "#ff3b3b"))
    SP["orbeRougeHalo"] = spriteToile(creerDisque(4.5, "#ff3b3b", 0.3))
    SP["orbeVert"] = spriteToile(creerDisque(2.6, "#6cff9e"))
    SP["orbeVertHalo"] = spriteToile(creerDisque(4.5, "#6cff9e", 0.3))
    SP["orbeOr"] = spriteToile(creerDisque(2.6, "#ffb347"))
    SP["orbeOrHalo"] = spriteToile(creerDisque(4.5, "#ffb347", 0.3))
    SP["ameHalo"] = spriteToile(creerDisque(4, "#7fb4ff", 0.2))
    SP["joyAnneau"] = spriteToile(creerDisque(18, "#ffffff", 0.3, 16.4))
    SP["joyFond"] = spriteToile(creerDisque(18, "#000000", 0.22))
    SP["joyBouton"] = spriteToile(creerDisque(7.5, "#ffffff", 0.55))
    SP["joyBord"] = spriteToile(creerDisque(7.5, "#ffffff", 0.5, 6.4))
    SPicones = [:]
    for k in ICONES_CLES { if let ic = ICONES[k] { SPicones[k] = creerSprite(ic.0, ic.1, 2) } }
    SPiconesP = [:]
    for k in ICONES_CLES { if let ic = ICONES[k] { SPiconesP[k] = creerSprite(ic.0, ic.1, 1) } }
    // grande mise à jour : ennemis, objets, tirs, boss des mondes 4 à 6 et nouvelles icônes
    for b in DESSINS_PLUS + BOSS_PLUS { SP[b.nom] = creerSprite(b.grille(), b.couleurs()) }
    for b in ICONES_PLUS { SPicones[b.nom] = creerSprite(b.grille(), b.couleurs(), 2); SPiconesP[b.nom] = creerSprite(b.grille(), b.couleurs(), 1) }
}

/// haut d'un grand sprite, centré, pour les portraits des dialogues
func recadrer(_ l: [String], _ hauteur: Int, _ largeur: Int) -> [String] {
    let w = l.first?.count ?? 0, x0 = max(0, (w - largeur) / 2)
    return l.prefix(hauteur).map { String(Array($0)[x0..<min(w, x0 + largeur)]) }
}
/// 2e image du vol : le bout des ailes (tiers gauche et droit) remonte d'un pixel
func battreAiles(_ l: [String]) -> [String] {
    guard let w = l.first?.count, w > 6 else { return l }
    let a = w / 3, b = w - w / 3
    var g = l.map { Array($0) }
    for y in 0..<(g.count - 1) { for x in 0..<w where x < a || x >= b { g[y][x] = g[y + 1][x] } }
    for x in 0..<w where x < a || x >= b { g[g.count - 1][x] = "." }
    return g.map { String($0) }
}

/// dessins écrits par les générateurs de maquette/ : une chaîne pour la palette, une pour les lignes
extension DessinBrut {
    func grille() -> [String] {
        let l = lignes.split(separator: "\n").map { String($0) }, w = l.map { $0.count }.max() ?? 1
        return l.map { $0.count < w ? $0 + String(repeating: ".", count: w - $0.count) : $0 }
    }
    func couleurs() -> [Character: String] {
        var d: [Character: String] = [:]
        for q in pal.split(separator: " ") where q.count > 2 { d[q.first!] = String(q.dropFirst(2)) }
        return d
    }
}
