import Foundation

// Mondes 4 à 6 : le Jardin des ronces, l'Opéra englouti, la Crypte de la Lune.
// Données des chapitres, tuiles spéciales (ronces, eau, dalles de lune) et décors.

let CHAPITRES_PLUS: [Chapitre] = [
    Chapitre(
        nom: "JARDIN DES RONCES", nomEn: "GARDEN OF THORNS", suff: "A", orbe: "Rouge", obscur: false,
        sol: Teintes(base: "#1f3028", joint: "#14211b", clair: "#2c4436", sombre: "#192720"), damier: nil,
        mur: Teintes(base: "#18281f", joint: "#0d1711", clair: "#27402f", sombre: "#122018"),
        bloc: TeintesBloc(dessus: "#2f5c38", clair: "#4d8a4c", face: "#1a3422", joint: "#24482c"),
        cadre: "#5a5a72", plafond: "#060c0a", grille: "#3a4a52", fond: "#050a08",
        ennemis: ["ronceuse", "corbeau"], vagues: [(1, ["corbeau", "spore"]), (6, ["ronceuse"]), (13, ["epouvantail"]), (22, ["loup"]), (33, ["feufollet"])],
        champions: ["corbeau", "spore", "epouvantail", "ronceuse"], boss: "dame", nomBoss: "LA DAME AUX RONCES", nomBossEn: "THE BRIAR LADY",
        accent: "#ff7fb2"
    ),
    Chapitre(
        nom: "OPÉRA ENGLOUTI", nomEn: "THE DROWNED OPERA", suff: "B", orbe: "Or", obscur: false,
        sol: Teintes(base: "#1a3238", joint: "#0f2126", clair: "#28484e", sombre: "#15292e"), damier: nil,
        mur: Teintes(base: "#152a30", joint: "#0a171b", clair: "#214048", sombre: "#102226"),
        bloc: TeintesBloc(dessus: "#8a6a30", clair: "#e8c46a", face: "#3a2a14", joint: "#5a431e"),
        cadre: "#c49a48", plafond: "#050c0e", grille: "#6a5a2e", fond: "#040a0c",
        ennemis: ["masque", "noye"], vagues: [(1, ["noye", "masque"]), (7, ["danseuse"]), (15, ["choriste"]), (25, ["fantome"]), (35, ["chauve", "acolyte"])],
        champions: ["masque", "danseuse", "choriste", "noye"], boss: "diva", nomBoss: "LA DIVA NOYÉE", nomBossEn: "THE DROWNED DIVA",
        accent: "#58e0d0"
    ),
    Chapitre(
        nom: "CRYPTE DE LA LUNE", nomEn: "THE MOON CRYPT", suff: "B", orbe: "Rouge", obscur: false,
        sol: Teintes(base: "#20203a", joint: "#141428", clair: "#30305a", sombre: "#19192f"), damier: nil,
        mur: Teintes(base: "#17162c", joint: "#0b0a18", clair: "#262446", sombre: "#110f22"),
        bloc: TeintesBloc(dessus: "#8a88b8", clair: "#dcd8f4", face: "#3a3866", joint: "#5a5890"),
        cadre: "#b0a8d8", plafond: "#04030a", grille: "#5a5890", fond: "#020208",
        ennemis: ["oeil", "comete"], vagues: [(1, ["oeil", "comete"]), (7, ["golem"]), (14, ["acolyte"]), (23, ["feufollet", "gargouille"]), (34, ["danseuse", "loup"])],
        champions: ["comete", "oeil", "golem", "oeil"], boss: "lune", nomBoss: "LA LUNE", nomBossEn: "THE MOON",
        accent: "#c0a8ff"
    ),
]

// ------------------------------------------------------------------ tuiles
/// une case où l'on peut marcher (les ronces blessent, l'eau ralentit, la dalle de lune accélère les tirs)
@inline(__always) func marchable(_ c: Character?) -> Bool { c == "." || c == "e" || c == "*" || c == "r" }
/// une case où l'on peut poser quelque chose sans danger
@inline(__always) func sure(_ c: Character?) -> Bool { c == "." || c == "e" || c == "*" }

/// ajoute les tuiles du monde à une salle déjà validée ; les ronces ne coupent jamais le passage
func habillerGrille(_ g0: [[Character]], _ ch: Int, _ boss: Bool, _ r: () -> Double) -> [[Character]] {
    var g = g0
    if ch < 3 { return g }
    let H = g.count, W = g[0].count
    func ent(_ a: Int, _ b: Int) -> Int { a + Int(Math.floor(r() * Double(b - a + 1))) }
    func poser(_ g: inout [[Character]], _ x: Int, _ y: Int, _ w: Int, _ h: Int, _ t: Character) {
        for j in y..<(y + h) { for i in x..<(x + w) where j > 1 && j < H - 4 && i >= 0 && i < W && g[j][i] == "." { g[j][i] = t } }
    }
    func sym(_ g: inout [[Character]], _ x: Int, _ y: Int, _ w: Int, _ h: Int, _ t: Character) { poser(&g, x, y, w, h, t); poser(&g, W - x - w, y, w, h, t) }
    if ch == 3 {
        // les fosses se remplissent de ronces, et des massifs poussent
        for y in 0..<H { for x in 0..<W where g[y][x] == "o" && r() < 1.1 { g[y][x] = "r" } }
        var k = boss ? 1 : ent(1, 3)
        while k > 0 {
            var essai = g
            if boss { sym(&essai, 0, 7, 1, 6, "r") } else if r() < 0.5 { sym(&essai, ent(0, 4), ent(3, H - 8), ent(1, 3), ent(1, 2), "r") } else { sym(&essai, 0, ent(3, H - 9), 1, ent(2, 5), "r") }
            if connexe(essai) { g = essai }
            k -= 1
        }
    } else if ch == 4 {
        // flaques et bassins (l'eau ralentit mais se traverse)
        var k = boss ? 1 : ent(1, 3)
        while k > 0 {
            if boss { poser(&g, 5, H / 2, 5, 3, "e") } else {
                let x = ent(0, 5), y = ent(3, H - 9), w = ent(2, 4), h = ent(2, 4)
                sym(&g, x, y, w, h, "e")
                if r() < 0.5 { sym(&g, x + 1, y - 1, max(1, w - 2), 1, "e"); sym(&g, x + 1, y + h, max(1, w - 2), 1, "e") }
            }
            k -= 1
        }
    } else {
        // dalles de lune : +30 % de cadence tant qu'on s'y tient
        var k = boss ? 2 : ent(1, 2)
        while k > 0 {
            if boss { sym(&g, k == 2 ? 3 : 5, k == 2 ? H - 9 : H - 13, 1, 1, "*") } else if r() < 0.4 { poser(&g, 7, ent(6, H - 8), 1, 1, "*") } else { sym(&g, ent(1, 5), ent(5, H - 8), 1, 1, "*") }
            k -= 1
        }
    }
    return g
}

// ------------------------------------------------------------------ décors
private func rose(_ x: Toile, _ px: Double, _ py: Double, _ r: Double) {
    x.fillStyle = r < 0.5 ? "#d8336a" : (r < 0.8 ? "#ff7fb2" : "#f4e0ea")
    x.fillRect(px, py, 2, 2)
    x.fillStyle = "#7a1438"; x.fillRect(px + 1, py + 1, 1, 1)
}
private func feuillage(_ x: Toile, _ x0: Double, _ y0: Double, _ w: Double, _ h: Double, _ rnd: () -> Double) {
    let cols = ["#1c3a22", "#27502e", "#33683a", "#14281a"]
    let n = Int(w * h / 7)
    for _ in 0..<n {
        x.fillStyle = cols[Int(Math.floor(rnd() * 4))]
        x.fillRect(x0 + Math.floor(rnd() * (w - 1)), y0 + Math.floor(rnd() * (h - 1)), 2, rnd() < 0.5 ? 1 : 2)
    }
}
private func rideauOpera(_ x: Toile, _ x0: Double, _ y0: Double, _ w: Double, _ h: Double) {
    for i in 0..<Int(w) {
        let k = i % 6
        x.fillStyle = k == 0 ? "#4a0f22" : (k < 3 ? "#8e1f3a" : (k == 3 ? "#b8324e" : "#741730"))
        let bas = Math.round(Math.sin(Double(i) / Math.max(1, w) * Math.PI) * 2)
        x.fillRect(x0 + Double(i), y0, 1, h - 2 + bas)
    }
    x.fillStyle = "#e8c46a"; x.fillRect(x0, y0, w, 1)
}

/// mur du fond des mondes 4 à 6 ; renvoie les lumières
func murMonde2(_ x: Toile, _ chap: Int, _ OX: Double, _ hautMur: Double, _ LW: Double, _ rnd: () -> Double) -> [Lumiere] {
    let A = Double(ARW), mx = OX + A / 2, H = Double(MURH)
    if chap == 3 {
        // ciel violet, grille de fer forgé, haie de roses
        x.fillStyle = "#1c1a3a"; x.fillRect(0, hautMur, LW, H - 9)
        x.fillStyle = "#2c2450"; x.fillRect(0, hautMur + 9, LW, H - 18)
        for _ in 0..<16 { x.globalAlpha = 0.4 + rnd() * 0.5; x.fillStyle = "#dfe0ff"; x.fillRect(Math.floor(rnd() * LW), hautMur + 1 + Math.floor(rnd() * 9), 1, 1) }
        x.globalAlpha = 1
        dessinerLune(x, OX + 26, hautMur + 9, 6, 0.5, "#f4eed2", "#d8cfa8", "#c9bf95", "#1c1a3a")
        var ix = 2.0
        while ix < LW {
            if abs(ix - mx) > 13 { x.fillStyle = "#0c0d16"; x.fillRect(ix, hautMur + 4, 1, H - 8); x.fillRect(ix - 1, hautMur + 5, 3, 1); x.fillStyle = "#4a4e6a"; x.fillRect(ix, hautMur + 3, 1, 2) }
            ix += 5
        }
        x.fillStyle = "#0c0d16"; x.fillRect(0, hautMur + 9, LW, 1); x.fillRect(0, hautMur + 16, LW, 1)
        feuillage(x, 0, hautMur + 17, LW, H - 17, rnd)
        for _ in 0..<13 { let px = Math.floor(rnd() * (LW - 2)); if abs(px - mx) > 14 { rose(x, px, hautMur + 18 + Math.floor(rnd() * 7), rnd()) } }
        return [Lumiere(x: 46, y: -14, r: 24, type: "bougie"), Lumiere(x: A - 46, y: -14, r: 24, type: "bougie")]
    }
    if chap == 4 {
        // rideaux de scène, dorures, miroir d'eau
        x.fillStyle = "#0c1d22"; x.fillRect(0, hautMur, LW, H)
        rideauOpera(x, 0, hautMur + 3, mx - 14, 22)
        rideauOpera(x, mx + 14, hautMur + 3, LW - mx - 14, 22)
        x.fillStyle = "#8a6a30"; x.fillRect(0, hautMur, LW, 3)
        x.fillStyle = "#e8c46a"; x.fillRect(0, hautMur, LW, 1)
        var gx = 3.0
        while gx < LW { x.fillStyle = "#e8c46a"; x.fillRect(gx, hautMur + 3, 3, 2); x.fillRect(gx + 1, hautMur + 5, 1, 1); gx += 8 }
        for sx in [OX + 30, OX + A - 30] {
            // masques de théâtre dorés
            x.fillStyle = "#e8c46a"; x.fillRect(sx - 4, hautMur + 9, 9, 7); x.fillRect(sx - 3, hautMur + 16, 7, 2); x.fillRect(sx - 1, hautMur + 18, 3, 1)
            x.fillStyle = "#2a1a10"; x.fillRect(sx - 3, hautMur + 11, 2, 2); x.fillRect(sx + 2, hautMur + 11, 2, 2); x.fillRect(sx - 1, hautMur + (sx < mx ? 15 : 16), 3, 1)
        }
        // ligne d'eau au pied du mur
        x.fillStyle = "#1f6a70"; x.fillRect(0, hautMur + H - 3, LW, 3)
        x.fillStyle = "#58e0d0"; x.globalAlpha = 0.6
        var wx = 0.0
        while wx < LW { x.fillRect(wx, hautMur + H - 3, 3, 1); wx += 7 }
        x.globalAlpha = 1
        return [Lumiere(x: 52, y: -14, r: 24, type: "bougie"), Lumiere(x: A - 52, y: -14, r: 24, type: "bougie")]
    }
    // la Crypte : une paroi ouverte sur le ciel, piliers d'argent, croissants gravés
    x.fillStyle = "#05040e"; x.fillRect(0, hautMur, LW, H)
    for _ in 0..<60 {
        x.globalAlpha = 0.3 + rnd() * 0.7; x.fillStyle = rnd() < 0.7 ? "#e8e4ff" : (rnd() < 0.5 ? "#ffe0a0" : "#9ac4ff")
        x.fillRect(Math.floor(rnd() * LW), hautMur + Math.floor(rnd() * H), 1, 1)
    }
    x.globalAlpha = 0.25; x.fillStyle = "#6a4aff"
    for i in 0..<Int(LW) { let y = hautMur + 12 + Math.round(Math.sin(Double(i) / 17) * 5); x.fillRect(Double(i), y, 1, 5) }
    x.globalAlpha = 1
    var px = OX + 6
    while px < OX + A {
        if abs(px - mx) > 16 {
            x.fillStyle = "#3a3866"; x.fillRect(px - 2, hautMur, 6, H); x.fillStyle = "#8a88b8"; x.fillRect(px - 2, hautMur, 1, H); x.fillStyle = "#5a5890"; x.fillRect(px - 3, hautMur, 8, 2); x.fillRect(px - 3, hautMur + H - 3, 8, 3)
        }
        px += 24
    }
    for (i, sx) in [OX + 19, OX + 43, OX + A - 43, OX + A - 19].enumerated() { dessinerLune(x, sx, hautMur + 13, 5, [0.12, 0.27, 0.73, 0.88][i], "#f4eed2", "#d8cfa8", "#c9bf95", "#1b1930") }
    return [Lumiere(x: 31, y: -13, r: 26, type: "lampe"), Lumiere(x: A - 31, y: -13, r: 26, type: "lampe")]
}

/// sol des mondes 4 à 6
func solMonde2(_ x: Toile, _ chap: Int, _ grille: [[Character]], _ OX: Double, _ OY: Double, _ rnd: () -> Double) {
    let C = CHAPITRES[chap], A = Double(ARW), HH = Double(ARH), mx = OX + A / 2
    if chap == 3 {
        x.fillStyle = C.sol.base; x.fillRect(OX, OY, A, HH)
        // herbe : touffes et nuances
        for _ in 0..<Int(A * HH / 26) {
            x.fillStyle = [C.sol.clair, C.sol.sombre, "#2a4a34", "#223a2c"][Int(Math.floor(rnd() * 4))]
            let px = OX + Math.floor(rnd() * (A - 2)), py = OY + Math.floor(rnd() * (HH - 2))
            x.fillRect(px, py, 1, 2); if rnd() < 0.4 { x.fillRect(px + 1, py + 1, 1, 1) }
        }
        // allée de pierres irrégulières
        var y = OY
        while y < OY + HH {
            let off = Math.round(Math.sin(y / 21) * 4)
            for k in 0..<3 {
                let w = 6 + Math.floor(rnd() * 3), px = mx - 12 + Double(k) * 8 + off, py = y + Math.floor(rnd() * 2)
                x.fillStyle = "#3a4050"; x.fillRect(px, py, w - 1, 5); x.fillStyle = "#545c70"; x.fillRect(px, py, w - 1, 1); x.fillStyle = "#262b38"; x.fillRect(px, py + 5, w - 1, 1)
            }
            y += 8
        }
        for _ in 0..<26 { x.fillStyle = rnd() < 0.6 ? "#ff7fb2" : "#f4e0ea"; x.globalAlpha = 0.75; x.fillRect(OX + Math.floor(rnd() * A), OY + Math.floor(rnd() * HH), 1, 1) }
        x.globalAlpha = 1
    } else if chap == 4 {
        // planches de scène gonflées d'eau
        var y = OY
        var l = 0
        while y < OY + HH {
            let hh = Math.min(6, OY + HH - y)
            x.fillStyle = l % 2 == 0 ? C.sol.base : "#1d363c"; x.fillRect(OX, y, A, hh)
            x.fillStyle = C.sol.joint; x.fillRect(OX, y + hh - 1, A, 1)
            x.fillStyle = C.sol.clair; x.globalAlpha = 0.5
            for _ in 0..<5 { x.fillRect(OX + Math.floor(rnd() * (A - 12)), y + 1 + Math.floor(rnd() * 3), 4 + Math.floor(rnd() * 8), 1) }
            x.globalAlpha = 1
            x.fillStyle = C.sol.joint
            for k in 0..<4 { x.fillRect(OX + Double((l * 37 + k * 43) % ARW), y, 1, hh) }
            y += 6; l += 1
        }
        // tapis bleu nuit bordé d'or
        x.globalAlpha = 0.55; x.fillStyle = "#1a2050"; x.fillRect(mx - 12, OY, 24, HH); x.globalAlpha = 1
        x.fillStyle = "#c49a48"; x.fillRect(mx - 13, OY, 1, HH); x.fillRect(mx + 12, OY, 1, HH)
        // reflets d'eau
        for _ in 0..<34 { x.globalAlpha = 0.16 + rnd() * 0.16; x.fillStyle = "#58e0d0"; x.fillRect(OX + Math.floor(rnd() * (A - 8)), OY + Math.floor(rnd() * HH), 3 + Math.floor(rnd() * 5), 1) }
        x.globalAlpha = 1
    } else {
        dalles(x, OX, OY, OX + A, OY + HH, C.sol, rnd, 10, 10, true, nil, 1)
        // grande lune incrustée au centre et constellations d'argent
        let cy = OY + Math.floor(HH / 2)
        poserSur(x, mx, cy, 34, "#c9c4f0", 0.16, 32.6); poserSur(x, mx, cy, 29, "#c9c4f0", 0.12, 28)
        for k in 0..<12 { let a = Double(k) * Math.PI / 6; x.globalAlpha = 0.3; x.fillStyle = "#dcd8f4"; x.fillRect(Math.round(mx + Math.cos(a) * 31), Math.round(cy + Math.sin(a) * 31), 2, 2) }
        x.globalAlpha = 1
        for _ in 0..<5 {
            var px = OX + 8 + Math.floor(rnd() * (A - 16)), py = OY + 10 + Math.floor(rnd() * (HH - 20))
            for _ in 0..<3 {
                let nx = Math.max(OX + 4, Math.min(OX + A - 4, px + Math.floor((rnd() - 0.5) * 44))), ny = Math.max(OY + 4, Math.min(OY + HH - 4, py + Math.floor((rnd() - 0.5) * 34)))
                let n = Math.max(1, Math.round(Math.hypot(nx - px, ny - py) / 2))
                x.fillStyle = "#8a88c8"; x.globalAlpha = 0.28
                for q in 0..<Int(n) { x.fillRect(Math.round(px + (nx - px) * Double(q) / n), Math.round(py + (ny - py) * Double(q) / n), 1, 1) }
                x.globalAlpha = 0.8; x.fillStyle = "#f4f0ff"; x.fillRect(px, py, 1, 1); x.globalAlpha = 0.35; x.fillRect(px - 1, py, 3, 1); x.fillRect(px, py - 1, 1, 3)
                px = nx; py = ny
            }
            x.globalAlpha = 1
        }
    }
}
private func poserSur(_ x: Toile, _ cx: Double, _ cy: Double, _ r: Double, _ col: String, _ a: Double, _ r0: Double) {
    let d = disque(r, col, r0)
    x.globalAlpha = a; x.drawImage(d, Math.round(cx - Double(d.width) / 2), Math.round(cy - Double(d.height) / 2)); x.globalAlpha = 1
}

/// tuiles spéciales, dessinées une fois dans le décor
func dessinerTuiles(_ x: Toile, _ grille: [[Character]], _ OX: Double, _ OY: Double, _ rnd: () -> Double) {
    let T = Double(TUILE)
    for ty in 0..<grille.count {
        for tx in 0..<grille[ty].count {
            let c = grille[ty][tx], px = OX + Double(tx) * T, py = OY + Double(ty) * T
            if c == "r" {
                x.globalAlpha = 0.45; x.fillStyle = "#0c1a10"; x.fillRect(px, py, T, T); x.globalAlpha = 1
                for k in 0..<4 {
                    let ax = px + Double(k % 2) * 5 + Math.floor(rnd() * 3), ay = py + Double(k / 2) * 5 + Math.floor(rnd() * 3)
                    x.fillStyle = "#1e4424"; x.fillRect(ax - 1, ay, 6, 1); x.fillRect(ax + 1, ay - 2, 1, 5)
                    x.fillStyle = "#4d8a3c"; x.fillRect(ax, ay - 1, 1, 1); x.fillRect(ax + 3, ay - 1, 1, 1)
                    x.fillStyle = "#e8f0c8"; x.fillRect(ax + 2, ay - 2, 1, 1)
                }
                if rnd() < 0.4 { rose(x, px + 2 + Math.floor(rnd() * 5), py + 2 + Math.floor(rnd() * 5), rnd()) }
            } else if c == "e" {
                x.globalAlpha = 0.62; x.fillStyle = "#1f7a80"; x.fillRect(px, py, T, T); x.globalAlpha = 1
                x.fillStyle = "#124e56"
                if caseGrille(grille, ty - 1, tx) != "e" { x.fillRect(px, py, T, 2) }
                if caseGrille(grille, ty, tx - 1) != "e" { x.fillRect(px, py, 1, T) }
                if caseGrille(grille, ty, tx + 1) != "e" { x.fillRect(px + T - 1, py, 1, T) }
                x.fillStyle = "#6fe8dc"; x.globalAlpha = 0.5
                if caseGrille(grille, ty + 1, tx) != "e" { x.fillRect(px, py + T - 1, T, 1) }
                x.fillRect(px + 1 + Math.floor(rnd() * 5), py + 3 + Math.floor(rnd() * 5), 3, 1)
                x.globalAlpha = 1
            } else if c == "*" {
                // dalle ronde de pierre de lune, un vrai croissant gravé dedans
                x.fillStyle = "#4a4884"; x.fillRect(px + 1, py, T - 2, T); x.fillRect(px, py + 1, T, T - 2)
                x.fillStyle = "#2c2a58"; x.fillRect(px + 1, py + 1, T - 2, T - 2)
                x.fillStyle = "#6a68b0"; x.fillRect(px + 2, py, T - 4, 1); x.fillRect(px, py + 2, 1, T - 5)
                x.fillStyle = "#f4eed2"
                for (cx, cy, cw) in [(4.0, 1.0, 3.0), (3, 2, 2), (2, 3, 3), (2, 4, 2), (2, 5, 3), (3, 6, 3), (4, 7, 4)] { x.fillRect(px + cx, py + cy, cw, 1) }
                x.fillStyle = "#c9bf95"; x.fillRect(px + 7, py + 6, 1, 1); x.fillRect(px + 3, py + 4, 1, 1)
            }
        }
    }
}
/// ce qui pousse sur les blocs des mondes 4 à 6
func ornerBloc(_ x: Toile, _ chap: Int, _ px: Double, _ py: Double, _ tx: Int, _ ty: Int, _ rnd: () -> Double) {
    let T = Double(TUILE)
    if chap == 3 {
        feuillage(x, px, py - 4, T, 8, rnd)
        x.fillStyle = "#5fa05a"; x.fillRect(px + Math.floor(rnd() * 7), py - 4, 2, 1)
        if rnd() < 0.45 { rose(x, px + 1 + Math.floor(rnd() * 6), py - 3 + Math.floor(rnd() * 4), rnd()) }
    } else if chap == 4 {
        // loge dorée : velours rouge sur le dessus
        x.fillStyle = "#8e1f3a"; x.fillRect(px + 1, py - 3, T - 2, 4); x.fillStyle = "#b8324e"; x.fillRect(px + 1, py - 3, T - 2, 1)
        x.fillStyle = "#e8c46a"; x.fillRect(px + 4, py + 5, 2, 3)
    } else if chap == 5 {
        x.fillStyle = "#f4f0ff"; x.fillRect(px + 4, py - 3, 1, 5); x.fillRect(px + 2, py - 1, 5, 1)
        x.fillStyle = "#9a7bff"; x.globalAlpha = 0.6; x.fillRect(px + 4, py - 1, 1, 1); x.globalAlpha = 1
        if (tx + ty) % 3 == 0 { x.fillStyle = "#c0a8ff"; x.fillRect(px + 2, py + 6, 1, 2); x.fillRect(px + 7, py + 5, 1, 3) }
    }
}

// ------------------------------------------------------------------ vie du décor
/// poussières, lucioles, pétales, bulles et étoiles filantes : une ambiance par monde, sans gêner la lecture des tirs
func dessinerAmbiance() {
    let ch = G.partie!.ch, A = Double(ARW), H = Double(ARH), t = G.t
    if ch == 4 || ch == 5 {
        guard let g = G.grille else { return }
        for ty in 0..<g.count { for tx in 0..<g[ty].count {
            let c = g[ty][tx]
            if c == "e" && (tx * 7 + ty * 13 + Int(Math.floor(t * 1.5))) % 11 == 0 {
                ctx.globalAlpha = 0.6; ctx.fillStyle = "#bff6f0"; ctx.fillRect(OX + Double(tx * TUILE + (tx * 3 + ty) % 7), OY + Double(ty * TUILE + (ty * 5) % 8), 3, 1)
            } else if c == "*" {
                let sur = G.heros.surLune && abs(G.heros.x - Double(tx * TUILE + 5)) < 9 && abs(G.heros.y - Double(ty * TUILE + 5)) < 9
                poserDisque(OX + Double(tx * TUILE + 5), OY + Double(ty * TUILE + 5), 9, "#e8dcff", (sur ? 0.4 : 0.14) + 0.08 * Math.sin(t * 3 + Double(tx)))
            }
        } }
        ctx.globalAlpha = 1
    }
    let n = ch == 3 ? 12 : (ch == 2 ? 6 : 9)
    for i in 0..<n {
        let d = Double(i), v = 4 + Double(i % 4) * 2
        var px = (d * 47.3 + Math.sin(t * 0.7 + d * 1.7) * 9).truncatingRemainder(dividingBy: A), py = (d * 61.7).truncatingRemainder(dividingBy: H)
        var col = "#c9d3ff", a = 0.25 + 0.25 * Math.sin(t * 1.6 + d * 2)
        switch ch {
        case 0: py = (py + H - (t * v * 0.5).truncatingRemainder(dividingBy: H)).truncatingRemainder(dividingBy: H); col = i % 3 == 0 ? "#e8ffb0" : "#9ab4ff"      // lucioles
        case 1: py = (py + t * v).truncatingRemainder(dividingBy: H); col = "#e3b44c"; a *= 0.7                                                                      // poussière d'or
        case 2: py = (py + H - (t * v).truncatingRemainder(dividingBy: H)).truncatingRemainder(dividingBy: H); col = "#7fffb0"; a *= 0.6
        case 3: py = (py + t * v * 1.6).truncatingRemainder(dividingBy: H); px = (px + t * 5).truncatingRemainder(dividingBy: A); col = i % 3 == 0 ? "#f4e0ea" : "#ff7fb2"; a = 0.55  // pétales
        case 4: py = (py + H - (t * v * 1.4).truncatingRemainder(dividingBy: H)).truncatingRemainder(dividingBy: H); col = "#8ff0e8"                                  // bulles
        default: py = (py + H - (t * v * 0.6).truncatingRemainder(dividingBy: H)).truncatingRemainder(dividingBy: H); col = i % 2 == 0 ? "#f4eed2" : "#c0a8ff"        // poussière de lune
        }
        if px < 0 { px += A }
        ctx.globalAlpha = Math.max(0, Math.min(0.6, a)); ctx.fillStyle = col
        ctx.fillRect(Math.round(OX + px), Math.round(OY + py), ch == 3 ? 2 : 1, 1)
        if ch == 4 && i % 3 == 0 { ctx.fillRect(Math.round(OX + px) + 1, Math.round(OY + py) - 1, 1, 1) }
    }
    ctx.globalAlpha = 1
    // salle inondée par la Diva
    if G.eauT > 0 {
        let k = Math.min(1, G.eauT) * Math.min(1, (11 - G.eauT) * 1.2)
        ctx.globalAlpha = 0.3 * k; ctx.fillStyle = "#1f8a90"; ctx.fillRect(OX, OY, A, H)
        ctx.fillStyle = "#8ff0e8"; ctx.globalAlpha = 0.4 * k
        for i in 0..<26 { let d = Double(i); ctx.fillRect(Math.round(OX + (d * 31.7 + t * 9).truncatingRemainder(dividingBy: A - 6)), Math.round(OY + (d * 43.1).truncatingRemainder(dividingBy: H)), 5, 1) }
        ctx.globalAlpha = 1
    }
}
