import Foundation

// Police bitmap maison : majuscules 5x7 (+ une ligne d'accent au-dessus) et petits chiffres 3x5. (police.js)
let GLYPHES: [Character: [String]] = [
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
    "D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
    "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".####"],
    "H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "I": ["###", ".#.", ".#.", ".#.", ".#.", ".#.", "###"],
    "J": ["..###", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."],
    "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
    "N": ["#...#", "#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#"],
    "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    "Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "V": ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
    "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "#.#.#", ".#.#."],
    "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    "Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
    "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
    "1": [".#.", "##.", ".#.", ".#.", ".#.", ".#.", "###"],
    "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
    "3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
    "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
    "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    "6": [".###.", "#....", "#....", "####.", "#...#", "#...#", ".###."],
    "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
    "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
    "9": [".###.", "#...#", "#...#", ".####", "....#", "....#", ".###."],
    ".": [".", ".", ".", ".", ".", ".", "#"],
    ",": ["..", "..", "..", "..", "..", ".#", "#."],
    ":": [".", ".", "#", ".", ".", "#", "."],
    "!": ["#", "#", "#", "#", "#", ".", "#"],
    "<": ["...#", "..##", ".###", "####", ".###", "..##", "...#"],
    ">": ["#...", "##..", "###.", "####", "###.", "##..", "#..."],
    "?": [".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.."],
    "-": ["...", "...", "...", "###", "...", "...", "..."],
    "+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
    "/": ["....#", "...#.", "...#.", "..#..", ".#...", ".#...", "#...."],
    "'": ["#", "#", ".", ".", ".", ".", "."],
    "%": ["##...", "##..#", "...#.", "..#..", ".#...", "#..##", "...##"],
    "·": [".", ".", ".", "#", ".", ".", "."],
    "(": [".#", "#.", "#.", "#.", "#.", "#.", ".#"],
    ")": ["#.", ".#", ".#", ".#", ".#", ".#", "#."],
    "x": [".....", ".....", "#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
    "=": ["...", "...", "###", "...", "###", "...", "..."],
    ";": ["..", "..", ".#", "..", "..", ".#", "#."],
    "Œ": [".######", "#..#...", "#..#...", "#..###.", "#..#...", "#..#...", ".######"],
    "Æ": [".######", "#..#...", "#..#...", "######.", "#..#...", "#..#...", "#..####"],
]
let ACCENTS: [Character: (Character, [String]?)] = [
    "É": ("E", ["...#.", "..#.."]), "È": ("E", [".#...", "..#.."]), "Ê": ("E", ["..#..", ".#.#."]), "Ë": ("E", [".#.#."]),
    "À": ("A", [".#...", "..#.."]), "Â": ("A", ["..#..", ".#.#."]), "Ù": ("U", [".#...", "..#.."]), "Û": ("U", ["..#..", ".#.#."]),
    "Ô": ("O", ["..#..", ".#.#."]), "Î": ("I", [".#.", "#.#"]), "Ï": ("I", ["#.#"]), "Ç": ("C", nil),
]
let MINI: [Character: [String]] = [
    "0": ["###", "#.#", "#.#", "#.#", "###"], "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["###", "..#", "###", "#..", "###"], "3": ["###", "..#", ".##", "..#", "###"],
    "4": ["#.#", "#.#", "###", "..#", "..#"], "5": ["###", "#..", "###", "..#", "###"],
    "6": ["###", "#..", "###", "#.#", "###"], "7": ["###", "..#", ".#.", ".#.", ".#."],
    "8": ["###", "#.#", "###", "#.#", "###"], "9": ["###", "#.#", "###", "..#", "###"],
    "-": ["...", "...", "###", "...", "..."], "+": ["...", ".#.", "###", ".#.", "..."],
    "!": ["#", "#", "#", ".", "#"],
]

struct Glyphe { let rows: [[Bool]]?; let w: Int; let acc: [[Bool]]? }
private func bits(_ r: [String]) -> [[Bool]] { r.map { $0.map { $0 == "#" } } }
private var _cacheGlyphes: [Character: Glyphe] = [:]

func glyphe(_ c0: Character) -> Glyphe {
    if c0 == " " { return Glyphe(rows: nil, w: 3, acc: nil) }
    if let g = _cacheGlyphes[c0] { return g }
    var ch = c0
    var acc: [String]? = nil
    if let a = ACCENTS[ch] { acc = a.1; ch = a.0 }
    let rows = GLYPHES[ch] ?? GLYPHES[Character(String(ch).uppercased())] ?? GLYPHES["?"]!
    let g = Glyphe(rows: bits(rows), w: rows[0].count, acc: acc.map(bits))
    _cacheGlyphes[c0] = g
    return g
}

func largeurTexte(_ str: String, _ sc: Int = 1) -> Int {
    var w = 0
    for ch in str { w += (glyphe(ch).w + 1) * sc }
    return max(0, w - sc)
}

private var _cacheTexte: [String: Toile] = [:]
private let HUIT = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, 1), (-1, 1), (1, -1)]

/// Rend un texte dans une petite Toile mise en cache. contour : couleur de contour (1 px × sc) ou nil.
func rendreTexte(_ str: String, _ couleur: String, _ sc: Int = 1, _ contour: String? = "#07050c", _ ombre: String? = nil) -> Toile {
    let cle = str + "|" + couleur + "|" + String(sc) + "|" + (contour ?? "null") + "|" + (ombre ?? "null")
    if let c = _cacheTexte[cle] { return c }
    let pad = contour != nil ? sc : 0
    let w = largeurTexte(str, sc) + pad * 2 + (ombre != nil ? sc : 0)
    let h = 10 * sc + pad * 2 + (ombre != nil ? sc : 0)
    let x = Toile(max(1, w), h)
    let dessine = { (col: String, dx: Int, dy: Int) in
        x.fillStyle = col
        var cx = pad + dx
        for ch in str {
            let g = glyphe(ch)
            if let rows = g.rows {
                for (j, row) in rows.enumerated() {
                    for (i, on) in row.enumerated() where on { x.fillRect(Double(cx + i * sc), Double(pad + dy + (j + 2) * sc), Double(sc), Double(sc)) }
                }
                if let acc = g.acc {
                    for (k, r) in acc.enumerated() { for (i, on) in r.enumerated() where on { x.fillRect(Double(cx + i * sc), Double(pad + dy + k * sc), Double(sc), Double(sc)) } }
                }
                if ch == "Ç" { x.fillRect(Double(cx + 2 * sc), Double(pad + dy + 9 * sc), Double(sc), Double(sc)) }
            }
            cx += (g.w + 1) * sc
        }
    }
    if let o = ombre { dessine(o, sc, sc) }
    if let c = contour { for (dx, dy) in HUIT { dessine(c, dx * sc, dy * sc) } }
    dessine(couleur, 0, 0)
    if _cacheTexte.count > 400 { _cacheTexte.removeAll() }
    _cacheTexte[cle] = x
    return x
}

/// align : "g" gauche, "c" centre, "d" droite. y = haut des majuscules.
func texte(_ ctx: Toile, _ str: Any, _ x: Double, _ y: Double, _ couleur: String = "#f2eefc", _ sc: Int = 1, _ align: String = "g", _ contour: String? = "#07050c", _ ombre: String? = nil) {
    let c = rendreTexte(chaine(str), couleur, sc, contour, ombre)
    let pad = Double(contour != nil ? sc : 0), o = Double(ombre != nil ? sc : 0)
    var dx = x - pad
    if align == "c" { dx = x - Math.floor((Double(c.width) - o) / 2) }
    else if align == "d" { dx = x - Double(c.width) + pad + o }
    ctx.drawImage(c, Math.round(dx), Math.round(y - 2 * Double(sc) - pad))
}

func rendreMini(_ str: String, _ couleur: String, _ contour: String? = "#07050c") -> Toile {
    let cle = "m|" + str + "|" + couleur + "|" + (contour ?? "null")
    if let c = _cacheTexte[cle] { return c }
    var w = 0
    for ch in str { w += (MINI[ch] ?? MINI["-"]!)[0].count + 1 }
    let x = Toile(w + 1, 7)
    let dessine = { (col: String, dx: Int, dy: Int) in
        x.fillStyle = col
        var cx = 1 + dx
        for ch in str {
            let g = MINI[ch] ?? MINI["-"]!
            for (j, row) in g.enumerated() { for (i, c) in row.enumerated() where c == "#" { x.fillRect(Double(cx + i), Double(1 + dy + j), 1, 1) } }
            cx += g[0].count + 1
        }
    }
    if let c = contour { for (dx, dy) in HUIT { dessine(c, dx, dy) } }
    dessine(couleur, 0, 0)
    _cacheTexte[cle] = x
    return x
}

func mini(_ ctx: Toile, _ str: Any, _ x: Double, _ y: Double, _ couleur: String = "#ffffff", _ align: String = "c") {
    let c = rendreMini(chaine(str), couleur)
    var dx = x - 1
    if align == "c" { dx = x - Math.floor(Double(c.width) / 2) }
    ctx.drawImage(c, Math.round(dx), Math.round(y - 1))
}

/// Coupe un texte en lignes qui tiennent dans une largeur donnée (résultats gardés : les écrans le demandent à chaque image).
private var _cacheLignes: [Int: [String: [String]]] = [:]
func couper(_ str: String, _ largeur: Int, _ sc: Int = 1) -> [String] {
    let cle = largeur * 8 + sc
    if let l = _cacheLignes[cle]?[str] { return l }
    let l = calculerLignes(str, largeur, sc)
    if _cacheLignes[cle, default: [:]].count > 300 { _cacheLignes[cle] = [:] }
    _cacheLignes[cle, default: [:]][str] = l
    return l
}
private func calculerLignes(_ str: String, _ largeur: Int, _ sc: Int) -> [String] {
    // la ponctuation double et les unités restent collées au mot d'avant (jamais « : » ou « % » en début de ligne)
    var mots: [String] = []
    for m in str.components(separatedBy: " ") {
        if let d = mots.last, [":", "!", "?", ";", "%", "»", "S"].contains(m) || m == "%." || m == "%," { mots[mots.count - 1] = d + " " + m } else { mots.append(m) }
    }
    var lignes: [String] = []
    var l = ""
    for m in mots {
        let essai = l.isEmpty ? m : l + " " + m
        if largeurTexte(essai, sc) <= largeur || l.isEmpty { l = essai } else { lignes.append(l); l = m }
    }
    if !l.isEmpty { lignes.append(l) }
    return lignes
}

/// String(x) du JS : les nombres entiers s'écrivent sans « .0 »
func chaine(_ v: Any) -> String {
    if let d = v as? Double { return d == d.rounded() && Swift.abs(d) < 1e15 ? String(Int(d)) : String(d) }
    if let i = v as? Int { return String(i) }
    if let s = v as? String { return s }
    return "\(v)"
}
