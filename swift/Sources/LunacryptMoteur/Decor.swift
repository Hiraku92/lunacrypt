import Foundation

// Portage de jeu/js/decor.js.
// Chapitres, plans des salles et dessin des décors (pré-rendus dans une Toile à chaque salle).
// Les dimensions sont des Int (tuiles, index de grille) ; convertir en Double pour les calculs de position.
let TUILE = 10, AW = 15, ARW = AW * TUILE, HUDH = 30, MURH = 28
var AH = 24, ARH = AH * TUILE // la hauteur de salle s'adapte à l'écran (24 à 32 tuiles)

/// couleurs d'un dallage (sol, mur)
struct Teintes {
    let base: String, joint: String, clair: String, sombre: String
}
/// couleurs des blocs
struct TeintesBloc {
    let dessus: String, clair: String, face: String, joint: String
}

struct Chapitre {
    let nom: String, nomEn: String, suff: String, orbe: String, obscur: Bool
    let sol: Teintes
    let damier: String?          // seulement la Cathédrale
    let mur: Teintes
    let bloc: TeintesBloc
    let cadre: String, plafond: String, grille: String, fond: String
    let ennemis: [String]
    let vagues: [(Int, [String])]
    let champions: [String]
    let boss: String, nomBoss: String, nomBossEn: String
    let accent: String
}

let CHAPITRES: [Chapitre] = [
    Chapitre(
        nom: "CLAIR DE LUNE", nomEn: "MOONLIGHT", suff: "A", orbe: "Rouge", obscur: false,
        sol: Teintes(base: "#2a2d48", joint: "#1b1d33", clair: "#363b5e", sombre: "#222540"), damier: nil,
        mur: Teintes(base: "#1f1b33", joint: "#110e20", clair: "#2e2848", sombre: "#18152a"),
        bloc: TeintesBloc(dessus: "#4a4670", clair: "#6b6798", face: "#2e2a4a", joint: "#3a3660"),
        cadre: "#4a4670", plafond: "#0a0812", grille: "#3b3a52", fond: "#07060d",
        ennemis: ["squelette", "chauve"], vagues: [(1, ["squelette", "chauve"]), (7, ["archer"]), (15, ["loup"]), (26, ["feufollet"])], champions: ["squelette", "chauve", "loup", "archer"], boss: "nyctale", nomBoss: "LA NYCTALE", nomBossEn: "THE NYCTALE",
        accent: "#7fb4ff"
    ),
    Chapitre(
        nom: "CATHÉDRALE ÉCARLATE", nomEn: "SCARLET CATHEDRAL", suff: "B", orbe: "Or", obscur: false,
        sol: Teintes(base: "#2f1920", joint: "#1a0c11", clair: "#47262f", sombre: "#24121a"), damier: "#3d2028",
        mur: Teintes(base: "#2a1a1f", joint: "#160c10", clair: "#3d262d", sombre: "#20131a"),
        bloc: TeintesBloc(dessus: "#5a341f", clair: "#7a4a2c", face: "#2a170e", joint: "#3a2014"),
        cadre: "#5a3a40", plafond: "#0c0608", grille: "#4a2a30", fond: "#0a0406",
        ennemis: ["fantome", "chevalier", "chauve"], vagues: [(1, ["fantome", "chauve"]), (7, ["chevalier"]), (16, ["gargouille"]), (24, ["acolyte"]), (34, ["archer"])], champions: ["chevalier", "fantome", "gargouille", "acolyte"], boss: "comte", nomBoss: "LE COMTE UTAREFSON", nomBossEn: "COUNT UTAREFSON",
        accent: "#e3b44c"
    ),
    Chapitre(
        nom: "CATACOMBES", nomEn: "CATACOMBS", suff: "C", orbe: "Vert", obscur: true,
        sol: Teintes(base: "#2b2a1f", joint: "#1c1b13", clair: "#3a3828", sombre: "#23221a"), damier: nil,
        mur: Teintes(base: "#3b3628", joint: "#211e15", clair: "#4d4734", sombre: "#2d291e"),
        bloc: TeintesBloc(dessus: "#5a5440", clair: "#7a7258", face: "#2d291e", joint: "#46402f"),
        cadre: "#4d4734", plafond: "#070806", grille: "#040403", fond: "#040403",
        ennemis: ["squelette", "fantome", "chauve"], vagues: [(1, ["squelette", "crane"]), (8, ["fantome"]), (14, ["araignee"]), (22, ["archer"]), (32, ["chauve", "gargouille"])], champions: ["crane", "araignee", "archer", "fantome"], boss: "roi", nomBoss: "LE ROI DES OSSEMENTS", nomBossEn: "THE BONE KING",
        accent: "#7fffb0"
    ),
] + CHAPITRES_PLUS

// Plans des salles : obstacles en tuiles [x, y, largeur, hauteur, type] ; '#' bloc, 'o' fosse.
let PLANS: [[(Int, Int, Int, Int, Character)]] = [
    [(2, 5, 2, 2, "#"), (11, 5, 2, 2, "#"), (2, 15, 2, 2, "#"), (11, 15, 2, 2, "#")],
    [(5, 8, 5, 1, "#"), (1, 13, 3, 1, "#"), (11, 13, 3, 1, "#")],
    [(3, 6, 3, 3, "o"), (9, 11, 3, 3, "o"), (6, 16, 3, 1, "#")],
    [(0, 9, 5, 1, "#"), (10, 9, 5, 1, "#"), (7, 14, 1, 1, "#")],
    [(7, 6, 1, 5, "#"), (5, 8, 5, 1, "#"), (2, 15, 1, 1, "#"), (12, 15, 1, 1, "#")],
    [(2, 10, 4, 2, "o"), (9, 10, 4, 2, "o"), (7, 5, 1, 1, "#")],
    [(1, 7, 4, 1, "#"), (10, 7, 4, 1, "#"), (1, 12, 4, 1, "#"), (10, 12, 4, 1, "#")],
    [(4, 4, 1, 1, "#"), (10, 4, 1, 1, "#"), (7, 9, 1, 1, "#"), (4, 14, 1, 1, "#"), (10, 14, 1, 1, "#"), (6, 18, 3, 1, "o")],
]
let PLAN_BOSS: [(Int, Int, Int, Int, Character)] = [(2, 4, 1, 1, "#"), (12, 4, 1, 1, "#"), (2, 15, 1, 1, "#"), (12, 15, 1, 1, "#")]

// aleaSeme : voir Hasard.swift

func creerGrille(_ plan: [(Int, Int, Int, Int, Character)]) -> [[Character]] {
    var g: [[Character]] = Array(repeating: Array(repeating: ".", count: AW), count: AH)
    for (x, y, w, h, t) in plan {
        var j = y
        while j < y + h {
            var i = x
            while i < x + w {
                if j >= 0 && j < g.count && i >= 0 && i < g[j].count { g[j][i] = t }
                i += 1
            }
            j += 1
        }
    }
    return g
}

/// grille[ty][tx] sans planter (nil hors de la grille, comme undefined en JS)
@inline(__always) func caseGrille(_ grille: [[Character]], _ ty: Int, _ tx: Int) -> Character? {
    if ty < 0 || ty >= grille.count || tx < 0 || tx >= grille[ty].count { return nil }
    return grille[ty][tx]
}

func dalles(_ x: Toile, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ c: Teintes, _ rnd: () -> Double,
            _ tw: Double = 10, _ th: Double = 10, _ decale: Bool = true, _ damier: String? = nil, _ points: Int = 2) {
    x.fillStyle = c.base; x.fillRect(x0, y0, x1 - x0, y1 - y0)
    var ligne = 0
    var y = y0
    while y < y1 {
        let hh = Math.min(th, y1 - y)
        let off = (decale && ligne % 2 != 0) ? Math.floor(tw / 2) : 0
        var col = 0
        var xx = x0 - off
        while xx < x1 {
            defer { xx += tw; col += 1 }
            let a = Math.max(xx, x0), b = Math.min(xx + tw, x1)
            if b <= a { continue }
            if let dm = damier, (ligne + col) % 2 != 0 { x.fillStyle = dm; x.fillRect(a, y, b - a, hh) }
            if rnd() < 0.55 { x.fillStyle = c.clair; x.fillRect(a, y, b - a - 1, 1) }
            if rnd() < 0.35 && hh > 3 { x.fillStyle = c.sombre; x.fillRect(a, y + hh - 2, b - a - 1, 1) }
            for _ in 0..<max(0, points) {
                x.fillStyle = rnd() < 0.5 ? c.clair : c.sombre
                let px = a + Math.floor(rnd() * Math.max(1, b - a - 1))
                let py = y + 1 + Math.floor(rnd() * Math.max(1, hh - 2))
                x.fillRect(px, py, 1, 1)
            }
            if rnd() < 0.07 && hh >= 8 && b - a >= 6 {
                var cx = a + 2, cy = y + 2
                x.fillStyle = c.joint
                for _ in 0..<4 { x.fillRect(cx, cy, 1, 1); cx += rnd() < 0.5 ? 1 : 0; cy += 1 }
            }
            x.fillStyle = c.joint; x.fillRect(b - 1, y, 1, hh)
        }
        x.fillStyle = c.joint; x.fillRect(x0, y + hh - 1, x1 - x0, 1)
        y += th; ligne += 1
    }
}

func disquePix(_ x: Toile, _ cx: Double, _ cy: Double, _ r: Double, _ couleur: String, _ alpha: Double = 1, _ r0: Double = -1) {
    x.fillStyle = couleur; x.globalAlpha = alpha
    var j = Math.floor(cy - r) - 1
    while j <= cy + r + 1 {
        var i = Math.floor(cx - r) - 1
        while i <= cx + r + 1 {
            let d = Math.hypot(i + 0.5 - cx, j + 0.5 - cy)
            if d <= r && d > r0 { x.fillRect(i, j, 1, 1) }
            i += 1
        }
        j += 1
    }
    x.globalAlpha = 1
}

/// fn(i, j, dedans) renvoie la couleur du pixel (nil = rien) ; dedans(rr) dit si le pixel est dans l'arche de rayon rr
func arche(_ x: Toile, _ cx: Double, _ haut: Double, _ w: Int, _ h: Int, _ fn: (Int, Int, (Double) -> Bool) -> String?) {
    let x0 = cx - Math.floor(Double(w) / 2), r = Double(w) / 2
    for j in 0..<max(0, h) {
        for i in 0..<max(0, w) {
            let dedans: (Double) -> Bool = { rr in
                Double(j) >= r ? Math.abs(Double(i) + 0.5 - r) <= rr : Math.hypot(Double(i) + 0.5 - r, Double(j) + 0.5 - r) <= rr
            }
            if let c = fn(i, j, dedans) { x.fillStyle = c; x.fillRect(x0 + Double(i), haut + Double(j), 1, 1) }
        }
    }
}

func fenetre(_ x: Toile, _ cx: Double, _ haut: Double, _ w: Int, _ h: Int, _ cadre: String, _ ciel: String, _ lune: Bool, _ rnd: () -> Double) {
    let wd = Double(w), hd = Double(h)
    arche(x, cx, haut, w, h) { _, _, d in d(wd / 2 - 2) ? ciel : (d(wd / 2) ? cadre : nil) }
    let x0 = cx - Math.floor(wd / 2)
    for _ in 0..<6 {
        x.globalAlpha = 0.5 + rnd() * 0.5; x.fillStyle = "#c9d3ff"
        let px = x0 + 3 + Math.floor(rnd() * (wd - 6))
        let py = haut + 4 + Math.floor(rnd() * (hd - 7))
        x.fillRect(px, py, 1, 1)
    }
    x.globalAlpha = 1
    if lune { disquePix(x, cx, haut + 9, 4.4, "#f2ecd0"); disquePix(x, cx + 1.6, haut + 8, 4, ciel) }
    x.fillStyle = cadre; x.fillRect(cx, haut + 2, 1, hd - 2); x.fillRect(x0 + 2, haut + Math.floor(hd / 2) + 2, wd - 4, 1)
}

func rosace(_ x: Toile, _ cx: Double, _ cy: Double, _ r: Double) {
    let cols = ["#c0392b", "#2e86c1", "#f1c40f", "#27ae60", "#8e44ad", "#2e86c1", "#e67e22", "#c0392b"]
    disquePix(x, cx, cy, r + 4, "#ff6a4a", 0.08)
    var j = Math.floor(cy - r) - 1
    while j <= cy + r + 1 {
        defer { j += 1 }
        var i = Math.floor(cx - r) - 1
        while i <= cx + r + 1 {
            defer { i += 1 }
            let px = i + 0.5 - cx, py = j + 0.5 - cy, d = Math.hypot(px, py)
            if d > r { continue }
            let c: String
            if d > r - 1.5 { c = "#8a7a5a" }
            else if d < 1.8 { c = "#f1c40f" }
            else if d < 2.8 { c = "#0d0a0c" }
            else {
                let a = (Math.atan2(py, px) + Math.PI) / (2 * Math.PI) * 8
                if Math.abs(a - Math.round(a)) < 0.1 || Math.abs(d - r * 0.6) < 0.6 { c = "#0d0a0c" }
                else { c = cols[(Int(Math.floor(a)) % 8 + (d < r * 0.6 ? 1 : 0)) % 8] }
            }
            x.fillStyle = c; x.fillRect(i, j, 1, 1)
        }
    }
}

/// source de lumière fixe (coordonnées de salle)
struct Lumiere {
    var x: Double, y: Double, r: Double
    var type: String
}

// Dessine le décor complet d'une salle. Retourne les sources de lumière fixes (coordonnées de salle).
func construireDecor(_ cnv: Toile, _ chap: Int, _ grille: [[Character]], _ graine: Double, _ OX: Double, _ OY: Double, _ LW: Double, _ LH: Double) -> [Lumiere] {
    let x = cnv
    let C = CHAPITRES[chap]
    let rnd = aleaSeme(graine)
    let ARWd = Double(ARW), ARHd = Double(ARH), TUILEd = Double(TUILE), MURHd = Double(MURH)
    x.fillStyle = C.plafond; x.fillRect(0, 0, LW, LH)
    let hautMur = OY - MURHd
    // le mur continue jusqu'en haut de l'écran (derrière l'encoche et le bandeau), assombri vers le haut
    let debutMur = hautMur - Math.ceil(hautMur / 8) * 8
    dalles(x, 0, debutMur, LW, LH, C.mur, rnd, 8, 4, true, nil, 1)
    var yy0 = 0.0
    while yy0 < hautMur {
        let k = 1 - yy0 / Math.max(1, hautMur)
        x.globalAlpha = 0.25 + 0.5 * k; x.fillStyle = "#07050c"; x.fillRect(0, yy0, LW, 2)
        yy0 += 2
    }
    x.globalAlpha = 1
    // corniche au-dessus du mur de la salle
    x.fillStyle = "#07050c"; x.fillRect(0, hautMur - 2, LW, 2)
    x.fillStyle = C.mur.clair; x.fillRect(0, hautMur - 3, LW, 1)
    // assombrir les côtés
    x.fillStyle = "#000"; x.globalAlpha = 0.25
    x.fillRect(0, OY, OX, LH - OY); x.fillRect(OX + ARWd, OY, LW - OX - ARWd, LH - OY)
    x.globalAlpha = 1
    var lumieres: [Lumiere] = []
    let mx = OX + ARWd / 2
    if chap >= 3 {
        lumieres = murMonde2(x, chap, OX, hautMur, LW, rnd)
    } else if chap == 0 {
        fenetre(x, OX + 24, hautMur + 3, 15, 23, C.cadre, "#0d1030", true, rnd)
        fenetre(x, OX + ARWd - 24, hautMur + 3, 15, 23, C.cadre, "#0d1030", false, rnd)
        lumieres.append(contentsOf: [Lumiere(x: 46, y: -12, r: 22, type: "bougie"), Lumiere(x: ARWd - 46, y: -12, r: 22, type: "bougie")])
    } else if chap == 1 {
        rosace(x, OX + 30, hautMur + 13, 10)
        rosace(x, OX + ARWd - 30, hautMur + 13, 10)
        lumieres.append(contentsOf: [Lumiere(x: 52, y: -12, r: 22, type: "bougie"), Lumiere(x: ARWd - 52, y: -12, r: 22, type: "bougie")])
    } else {
        x.fillStyle = "#2d291e"; x.fillRect(0, hautMur, LW, MURHd)
        for ry in 0..<3 {
            var cx = Double((ry % 2) * 5 - 10)
            while cx < LW {
                defer { cx += 10 }
                let ax = cx - OX
                if ax > ARWd / 2 - 14 && ax < ARWd / 2 + 12 { continue }
                let yy = hautMur + 2 + Double(ry * 9)
                x.fillStyle = "#14120c"; x.fillRect(cx, yy, 8, 7)
                x.fillStyle = "#4d4734"; x.fillRect(cx, yy + 7, 8, 1)
                x.drawImage(sp("crane").n, cx + 1, yy + 2)
            }
        }
        lumieres.append(contentsOf: [Lumiere(x: 22, y: -13, r: 30, type: "torche"), Lumiere(x: ARWd - 22, y: -13, r: 30, type: "torche")])
    }
    // porte
    arche(x, mx, OY - 24, 22, 24) { _, _, d in d(9) ? C.fond : (d(11) ? C.cadre : nil) }
    // sol
    if chap >= 3 {
        solMonde2(x, chap, grille, OX, OY, rnd)
    } else if chap == 1 {
        dalles(x, OX, OY, OX + ARWd, OY + ARHd, C.sol, rnd, 10, 10, false, C.damier, 1)
        x.fillStyle = "#8e1b2a"; x.fillRect(mx - 13, OY, 26, ARHd)
        x.fillStyle = "#d9a441"; x.fillRect(mx - 13, OY, 1, ARHd); x.fillRect(mx + 12, OY, 1, ARHd)
        x.fillStyle = "#6e1220"; x.fillRect(mx - 11, OY, 1, ARHd); x.fillRect(mx + 10, OY, 1, ARHd)
        x.fillStyle = "#d9a441"
        var yy = OY + 8
        while yy < OY + ARHd { x.fillRect(mx - 1, yy, 2, 1); x.fillRect(mx - 2, yy + 1, 4, 1); x.fillRect(mx - 1, yy + 2, 2, 1); yy += 14 }
    } else if chap == 2 {
        dalles(x, OX, OY, OX + ARWd, OY + ARHd, C.sol, rnd, 12, 8, true, nil, 4)
        for _ in 0..<9 {
            let bx = OX + 6 + Math.floor(rnd() * (ARWd - 14))
            let by = OY + 6 + Math.floor(rnd() * (ARHd - 12))
            let tx = Int(Math.floor((bx - OX) / TUILEd)), ty = Int(Math.floor((by - OY) / TUILEd))
            if caseGrille(grille, ty, tx) == "." { x.drawImage(creerSprite(DESSINS["os"] ?? [], ["b": "#6f6850"]).n, bx, by) }
        }
    } else {
        dalles(x, OX, OY, OX + ARWd, OY + ARHd, C.sol, rnd, 10, 10, true, nil, 2)
        x.fillStyle = "#3a2050"; x.globalAlpha = 0.3; x.fillRect(mx - 11, OY, 22, ARHd); x.globalAlpha = 1
    }
    // ombres des murs
    x.fillStyle = "#000"; x.globalAlpha = 0.4; x.fillRect(OX, OY, ARWd, 3)
    x.globalAlpha = 0.22; x.fillRect(OX, OY, 3, ARHd); x.fillRect(OX + ARWd - 3, OY, 3, ARHd)
    x.globalAlpha = 1
    x.fillStyle = C.cadre; x.fillRect(OX - 1, OY + ARHd, ARWd + 2, 1)
    dessinerTuiles(x, grille, OX, OY, rnd)
    // fosses
    for ty in 0..<AH {
        for tx in 0..<AW {
            if caseGrille(grille, ty, tx) != "o" { continue }
            let px = OX + Double(tx * TUILE), py = OY + Double(ty * TUILE)
            let haut = caseGrille(grille, ty - 1, tx) != "o"
            x.fillStyle = "#050504"; x.fillRect(px, py, TUILEd, TUILEd)
            if haut { x.fillStyle = "#14130c"; x.fillRect(px, py, TUILEd, 3); x.fillStyle = C.sol.sombre; x.fillRect(px, py, TUILEd, 1) }
            x.fillStyle = C.sol.clair
            if caseGrille(grille, ty + 1, tx) != "o" { x.fillRect(px, py + TUILEd - 1, TUILEd, 1) }
            if caseGrille(grille, ty, tx - 1) != "o" { x.fillRect(px, py, 1, TUILEd) }
            if caseGrille(grille, ty, tx + 1) != "o" { x.fillRect(px + TUILEd - 1, py, 1, TUILEd) }
        }
    }
    // blocs (vue 3/4 : dessus clair, face sombre)
    for ty in 0..<AH {
        for tx in 0..<AW {
            if caseGrille(grille, ty, tx) != "#" { continue }
            let px = OX + Double(tx * TUILE), py = OY + Double(ty * TUILE)
            let dessous = caseGrille(grille, ty + 1, tx) == "#"
            if !dessous { x.fillStyle = "#000"; x.globalAlpha = 0.3; x.fillRect(px + 2, py + TUILEd, TUILEd, 3); x.globalAlpha = 1 }
            x.fillStyle = C.bloc.face; x.fillRect(px, py + 3, TUILEd, TUILEd - 3)
            x.fillStyle = C.bloc.joint; x.fillRect(px, py + 6, TUILEd, 1)
            x.fillStyle = C.bloc.dessus; x.fillRect(px, py - 4, TUILEd, 7)
            x.fillStyle = C.bloc.clair; x.fillRect(px, py - 4, TUILEd, 1)
            if caseGrille(grille, ty, tx - 1) != "#" { x.fillRect(px, py - 4, 1, 7) }
            x.fillStyle = C.bloc.joint
            if caseGrille(grille, ty, tx + 1) != "#" { x.fillRect(px + TUILEd - 1, py - 4, 1, TUILEd + 4) }
            if chap == 1 { x.fillStyle = C.bloc.joint; x.fillRect(px, py - 1, TUILEd, 1) }
            if chap >= 3 { ornerBloc(x, chap, px, py, tx, ty, rnd) }
            if chap == 2 && (tx + ty) % 2 == 0 { x.drawImage(sp("crane").n, px + 3, py - 3) }
        }
    }
    return lumieres
}

// Ciel de l'accueil : lune de sang et château
func construireAccueil(_ cnv: Toile, _ LW: Double, _ LH: Double, _ aube: Bool = false) {
    let x = cnv
    let bandes = aube
        ? ["#2a2450", "#3c2c5e", "#5a3468", "#7e3f6a", "#a8506a", "#d0675e", "#ec8a5a", "#ffb565"]
        : ["#07061a", "#0d0a24", "#140d2e", "#1d1036", "#2a1238", "#3a1436", "#4e1832", "#62202e"]
    let hb = Math.ceil(LH * 0.62 / Double(bandes.count))
    for (i, c) in bandes.enumerated() {
        let id = Double(i)
        x.fillStyle = c; x.fillRect(0, id * hb, LW, hb)
        if i + 1 < bandes.count {
            x.fillStyle = bandes[i + 1]
            var dx = 0.0
            while dx < LW { x.fillRect(dx, id * hb + hb - 2, 1, 1); x.fillRect(dx + 1, id * hb + hb - 1, 1, 1); dx += 2 }
        }
    }
    let rnd = aleaSeme(42)
    for _ in 0..<50 {
        x.globalAlpha = (0.4 + rnd() * 0.6) * (aube ? 0.25 : 1); x.fillStyle = "#e8e4ff"
        let px = Math.floor(rnd() * LW)
        let py = Math.floor(rnd() * LH * 0.35)
        x.fillRect(px, py, 1, 1)
    }
    x.globalAlpha = 1
    if aube {
        // soleil levant, en partie caché par le château
        let sx = LW * 0.5, sy = LH * 0.5
        disquePix(x, sx, sy, 46, "#ffe08a", 0.08); disquePix(x, sx, sy, 36, "#ffd27a", 0.12)
        disquePix(x, sx, sy, 26, "#ffd27a"); disquePix(x, sx - 2, sy - 2, 23, "#fff0b8")
        x.fillStyle = "#ffe9a8"; x.globalAlpha = 0.5
        for k in 0..<7 {
            let a = -Math.PI * (0.1 + Double(k) * 0.13)
            var r = 32.0
            while r < 70 { x.fillRect(Math.round(sx + Math.cos(a) * r), Math.round(sy + Math.sin(a) * r), 1, 1); r += 3 }
        }
        x.globalAlpha = 1
    } else {
        let lx = LW * 0.68, ly = LH * 0.2
        disquePix(x, lx, ly, 30, "#ff5a4a", 0.06); disquePix(x, lx, ly, 24, "#ff5a4a", 0.1)
        dessinerLune(x, lx, ly, 18, phaseLune(), "#e8584a", "#d8473f", "#b83a36", "#2a0f24")
    }
    let sil = aube ? "#1c1226" : "#0a0712", sol = Math.floor(LH * 0.6)
    x.fillStyle = sil
    var i = 0.0
    while i < LW { let h = Math.floor(10 * Math.sin((i + 10) / 26)); x.fillRect(i, sol - 20 + h, 1, LH); i += 1 }
    let tours: [(Double, Int, Double)] = [(0.06, 6, 0.36), (0.17, 9, 0.27), (0.26, 7, 0.33), (0.37, 12, 0.22), (0.48, 8, 0.3), (0.58, 14, 0.18), (0.71, 7, 0.28), (0.8, 10, 0.24), (0.91, 7, 0.34)]
    let r2 = aleaSeme(7)
    for (fx, w, fh) in tours {
        let wd = Double(w)
        let tx = Math.floor(fx * LW), top = Math.floor(LH * fh) + 30
        x.fillStyle = sil; x.fillRect(tx, top, wd, sol - top + 5)
        var k = tx
        while k < tx + wd { x.fillRect(k, top - 2, 1, 2); k += 2 }
        if w >= 9 {
            for j in 0..<(w / 2 + 2) { let ww = w + 2 - 2 * j; if ww > 0 { x.fillRect(tx + Double(j) - 1, top - 1 - Double(j * 2), Double(ww), 2) } }
            x.fillRect(tx + Double(w / 2), top - wd - 4, 1, 4)
        }
        for _ in 0..<2 {
            if r2() < 0.8 {
                let wx = tx + 1 + Math.floor(r2() * Math.max(1, wd - 3))
                let wy = top + 6 + Math.floor(r2() * 30)
                x.fillStyle = "#ffb347"; x.fillRect(wx, wy, 1, 2); x.fillStyle = "#ffe08a"; x.fillRect(wx, wy, 1, 1)
            }
        }
    }
    x.fillStyle = aube ? "#ffc890" : "#8a6aa8"
    let brumes: [(Double, Double)] = [(sol - 10, 0.1), (sol - 4, 0.14), (sol + 2, 0.08)]
    for (yy, a) in brumes { x.globalAlpha = a; x.fillRect(0, yy, LW, 3) }
    x.globalAlpha = 1
    x.fillStyle = "#07050c"; x.fillRect(0, sol + 6, LW, LH)
}
