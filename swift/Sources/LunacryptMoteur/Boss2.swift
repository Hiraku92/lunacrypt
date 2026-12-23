import Foundation

// Les trois nouveaux boss : la Dame aux ronces (monde 4), la Diva noyée (monde 5) et la Lune (monde 6).
// Même règle que partout : chaque attaque est annoncée, chacune a une réponse simple (un passage, un bloc, un pas de côté).

let BOSS_NOUVEAUX: Set<String> = ["dame", "diva", "lune"]

func creerBoss2(_ type: String) -> Ennemi {
    let base: Double = ["dame": 600, "diva": 620, "lune": 860][type] ?? 600
    let e = Ennemi(), pv = Math.round(base * multPv() * REGLAGES.boss)
    e.type = type; e.boss = true; e.x = Double(ARW) / 2; e.y = type == "lune" ? 74 : 66
    e.r = type == "lune" ? 22 : 12
    e.pv = pv; e.pvMax = pv; e.contact = 17; e.xp = 45; e.vol = type != "dame"; e.mode = "intro"; e.cycle = -1; e.apparition = 1.2
    return e
}
func spriteBoss2(_ e: Ennemi) -> Sprite {
    let deux = Int(Math.floor(e.anim * 3)) % 2 != 0
    if e.type == "lune" {
        let k = "bossLune" + String(max(0, min(4, e.phase - 1)))
        return deux ? (SP[k + "b"] ?? sp(k)) : sp(k)
    }
    let k = (e.type == "dame" ? "bossDame" : "bossDiva") + (e.phase == 2 ? "Rage" : "")
    return deux ? (SP[k + "2"] ?? sp(k)) : sp(k)
}
func centreBoss2(_ e: Ennemi) -> Double {
    let hs = Double(spriteBoss2(e).h)
    return e.type == "lune" ? e.y - 16 : e.y + e.r - Math.max(30, hs * 0.5)
}

private func pointBoss2() -> (x: Double, y: Double) { (28 + Math.random() * Double(ARW - 56), 52 + Math.random() * 46) }

func iaBoss2(_ e: Ennemi, _ dt: Double, _ dx: Double, _ dy: Double) {
    let h = G.heros!
    if e.mode == "intro" {
        if e.t > 1.2 { e.mode = "marche"; e.t = 0; e.cible = pointBoss2(); SFX.jouer(e.type == "diva" ? "diva" : (e.type == "dame" ? "dame" : "luneBoss")) }
        return
    }
    if e.type == "lune" { iaLune(e, dt, dx, dy); return }
    // la Dame et la Diva : seconde phase sous la moitié de leur vie
    let p2 = e.phase == 2, k = p2 ? 1.22 : 1.0
    e.t += dt * (k - 1)
    let cy = centreY(e), dg = degE(12)
    let viser = { Math.atan2(h.y - 5 - cy, h.x - e.x) }
    if !p2 && e.pv < e.pvMax * 0.5 && e.mode != "mue" {
        e.mode = "mue"; e.t = 0; e.n = 0; e.intangible = true; G.tirsE = []; G.frappes = []; G.ondes = []; G.rayons = []
        SFX.jouer("transfo"); G.secousse = 0.5
    }
    if e.mode == "mue" {
        if e.t > 0.7 && e.n == 0 { e.n = 1; e.phase = 2; G.flashR = 0.6; anneauE(e.x, cy, 18, 0, 48, e.type == "dame" ? "petale" : "goutte", dg) }
        if e.t > 1.8 { e.intangible = false; e.cycle = -1; e.mode = "marche"; e.t = 0 }
        return
    }
    let cycle: [String]
    if e.type == "dame" { cycle = p2 ? ["haie", "petales", "marche", "couronne", "racines", "invoque", "petales", "couronne"] : ["racines", "marche", "petales", "marche", "couronne", "invoque"] }
    else { cycle = p2 ? ["crue", "aria", "rideau", "projecteurs", "choeur", "rideau", "aria"] : ["aria", "marche", "projecteurs", "rideau", "marche", "choeur"] }
    let suivant = { e.cycle += 1; e.mode = cycle[e.cycle % cycle.count]; e.t = 0; e.n = 0; e.emT = 0 }
    let glisser = { (v: Double) in
        let tx = e.cible.x - e.x, ty = e.cible.y - e.y, td = Math.hypot(tx, ty)
        if td > 2 { deplacer(e, tx / td * v * dt, ty / td * v * dt, true) } else { e.cible = pointBoss2() }
    }
    switch e.mode {
    case "marche":
        glisser(34 * k)
        e.tirT += dt * k
        if e.tirT > 1 {
            e.tirT = 0
            if e.type == "dame" { eventailE(e.x, cy, viser(), p2 ? 5 : 3, 0.24, 60, "petale", dg); SFX.jouer("tirE") }
            else { tirE(e.x, cy, viser() + 0.4, 50, "note", dg); let b = G.tirsE[G.tirsE.count - 1]; b.guide = 2.4; b.vie = 4; b.r = 3; SFX.jouer("note") }
        }
        if e.t > 2.2 { suivant() }
    // ---------------- la Dame aux ronces
    case "racines":
        let vagues = p2 ? 3 : 2
        for i in 0..<vagues where e.t > 0.2 + Double(i) * 0.75 && e.n == i {
            e.n += 1
            let a = viser(), nb = i % 2 == 0 ? [-0.55, 0.0, 0.55] : [-0.28, 0.28]
            for da in nb { for q in 1...11 { frapper(e.x + Math.cos(a + da) * Double(q) * 15, e.y + Math.sin(a + da) * Double(q) * 15, 7, 0.5 + Double(q) * 0.07, dg, "ronce") } }
            SFX.jouer("racines")
        }
        if e.t > 0.9 + Double(vagues) * 0.75 { suivant() }
    case "petales":
        glisser(16)
        e.emT += dt * k
        while e.emT > 0.15 {
            e.emT -= 0.15; e.spA += 0.31
            let bras = p2 ? 4 : 3, s = e.cycle % 2 == 0 ? 1.0 : -1.0
            for i in 0..<bras { tirE(e.x, cy, e.spA * s + Double(i) * 2 * Math.PI / Double(bras), 52, "petale", dg); G.tirsE[G.tirsE.count - 1].courbe = 0.42 * s }
            SFX.jouer("tirE")
        }
        if e.t > 3 { suivant() }
    case "couronne":
        // une couronne d'épines autour du héros, ouverte d'un côté, puis une au centre
        let vagues = p2 ? 2 : 1
        for i in 0..<vagues where e.t > 0.2 + Double(i) * 1.35 && e.n == i {
            e.n += 1
            let ouvert = Math.random() * 6.28, cx = h.x, cyy = h.y
            for q in 0..<14 {
                let a = Double(q) / 14 * 2 * Math.PI
                if Math.abs(ecartAngle(a, ouvert)) < 0.62 { continue }
                frapper(cx + Math.cos(a) * 27, cyy + Math.sin(a) * 27, 7, 0.62, dg, "ronce")
            }
            frapper(cx, cyy, 17, 1.15, dg, "ronce")
            SFX.jouer("racines")
        }
        if e.t > 0.6 + Double(vagues) * 1.35 { suivant() }
    case "invoque":
        if e.t > 0.5 && e.n == 0 {
            e.n = 1
            let nb = G.ennemis.filter { !$0.boss && !$0.mort }.count
            for i in 0..<max(0, min(2, 3 - nb)) { let c = caseLibre(45); G.ennemis.append(creerEnnemi(i == 0 ? "ronceuse" : "spore", c.x, c.y)) }
            SFX.jouer("apparition")
        }
        if e.t > 0.9 { suivant() }
    case "haie":
        // des haies d'épines ferment les côtés de la salle
        if e.n == 0 {
            e.n = 1; SFX.jouer("racines")
            var y = 10.0
            while y < Double(ARH) { for x in [7.0, Double(ARW) - 7] { poserZone(x, y, 7, 9, "ronce", degE(9)) }; y += 12 }
        }
        if e.t > 0.7 { suivant() }
    // ---------------- la Diva noyée
    case "aria":
        let vagues = p2 ? 5 : 3
        for i in 0..<vagues where e.t > 0.35 + Double(i) * 0.8 && e.n == i {
            e.n += 1
            if i == 0 { e.ang = viser() + (Math.random() - 0.5) }
            e.ang += (e.cycle % 2 == 0 ? 0.5 : -0.5) + (Math.random() - 0.5) * 0.3
            lancerOnde(e.x, cy, 72, 280, e.ang, p2 ? 0.36 : 0.42, dg, i % 2 == 0 ? "#58e0d0" : "#e8c46a")
            SFX.jouer("onde")
        }
        if e.t > 0.9 + Double(vagues) * 0.8 { suivant() }
    case "projecteurs":
        glisser(26)
        let nb = p2 ? 9 : 6
        for i in 0..<nb where e.t > 0.2 + Double(i) * 0.34 && e.n == i {
            e.n += 1
            frapper(h.x + h.hvx(0.45), h.y + h.hvy(0.45), 13, 0.85, dg, "projecteur")
            SFX.jouer("vise")
        }
        if e.t > 0.8 + Double(nb) * 0.34 { suivant() }
    case "rideau":
        // rideaux de gouttes avec un passage
        let vagues = p2 ? 5 : 4
        for i in 0..<vagues where e.t > 0.2 + Double(i) * 0.85 && e.n == i {
            e.n += 1
            let trou = 20 + Math.random() * Double(ARW - 40), demi = p2 ? 13.0 : 15.0
            var x = 5.0
            while x < Double(ARW) { if Math.abs(x - trou) > demi { tirE(x, 3, Math.PI / 2, 64, "goutte", dg) }; x += 9 }
            SFX.jouer("eau")
        }
        if e.t > 0.6 + Double(vagues) * 0.85 { suivant() }
    case "choeur":
        if e.t > 0.5 && e.n == 0 {
            e.n = 1
            let nb = G.ennemis.filter { !$0.boss && !$0.mort }.count
            for i in 0..<max(0, min(2, 3 - nb)) { let c = caseLibre(45); G.ennemis.append(creerEnnemi(i == 0 ? "masque" : "noye", c.x, c.y)) }
            SFX.jouer("apparition")
        }
        if e.t > 0.9 { suivant() }
    case "crue":
        if e.n == 0 { e.n = 1; G.eauT = 11; SFX.jouer("eau"); SFX.jouer("onde") }
        if e.t > 0.8 { suivant() }
    default:
        suivant()
    }
}

// ------------------------------------------------------------------ la Lune : cinq visages
func iaLune(_ e: Ennemi, _ dt: Double, _ dx: Double, _ dy: Double) {
    let h = G.heros!, cy = centreY(e), dg = degE(12)
    let q = e.pv / e.pvMax, voulue = q > 0.8 ? 1 : (q > 0.6 ? 2 : (q > 0.4 ? 3 : (q > 0.2 ? 4 : 5)))
    let viser = { Math.atan2(h.y - 5 - cy, h.x - e.x) }
    if voulue > e.phase && e.mode != "mue" {
        e.mode = "mue"; e.t = 0; e.n = 0; e.intangible = true
        G.tirsE = []; G.frappes = []; G.ondes = []; G.rayons = []; G.zones.removeAll { !$0.ami }
        SFX.jouer("transfo"); G.secousse = 0.4
    }
    if e.mode == "mue" {
        e.x += (Double(ARW) / 2 - e.x) * Math.min(1, dt * 3)
        if e.t > 0.7 && e.n == 0 { e.n = 1; e.phase = voulue; G.flashR = voulue == 5 ? 0 : 0.35; G.nuitT = voulue == 5 ? 1e6 : 0; SFX.jouer("luneBoss") }
        if e.t > 1.6 { e.mode = "combat"; e.t = 0; e.n = 0; e.emT = 0; e.tirT = 0; e.intangible = false }
        return
    }
    if e.mode != "combat" { e.mode = "combat"; e.t = 0; e.n = 0 }
    // dérive lentement au-dessus de la salle
    let but = Double(ARW) / 2 + Math.sin(e.anim * 0.5) * (e.phase == 3 ? 8 : 34)
    e.x += (but - e.x) * Math.min(1, dt * 1.2)
    e.emT += dt; e.tirT += dt
    let anneauTroue = { (n: Int, v: Double, trou: Double, large: Double) in
        for i in 0..<n { let a = Double(i) * 2 * Math.PI / Double(n); if Math.abs(ecartAngle(a, trou)) > large { tirE(e.x, cy, a, v, "eclat", dg) } }
        SFX.jouer("tirE")
    }
    switch e.phase {
    case 1:   // pleine : anneaux serrés avec un passage qui tourne
        if e.emT > 1.15 { e.emT = 0; e.n += 1; e.ang = viser() + Math.sin(Double(e.n) * 1.7) * 0.75; anneauTroue(30, 54, e.ang, 0.33) }
        if e.tirT > 5.2 { e.tirT = 0; eventailE(e.x, cy, viser(), 5, 0.2, 76, "eclat", dg) }
    case 2:   // gibbeuse : pluie de météores
        if e.emT > 0.5 { e.emT = 0; frapper(h.x + h.hvx(0.5) + (Math.random() - 0.5) * 16, h.y + h.hvy(0.5) + (Math.random() - 0.5) * 16, 12, 0.95, dg, "meteore") }
        if e.tirT > 2.7 { e.tirT = 0; eventailE(e.x, cy, viser(), 5, 0.26, 62, "eclat", dg); SFX.jouer("tirE") }
    case 3:   // quartier : deux faisceaux qui balaient la salle
        if e.n == 0 && e.t > 0.4 {
            e.n = 1
            let s = Math.random() < 0.5 ? -1.0 : 1, a = viser() - s * 1.25
            lancerRayon(e, e.x, cy, a, 0.95, 3.1, dg, va: s * 0.72); lancerRayon(e, e.x, cy, a + Math.PI, 0.95, 3.1, dg, va: s * 0.72)
            SFX.jouer("vise")
        }
        if e.emT > 0.95 { e.emT = 0; tirE(e.x, cy, viser() + (Math.random() - 0.5) * 0.5, 56, "eclat", dg); SFX.jouer("tirE") }
        if e.t > 5 { e.t = 0; e.n = 0 }
    case 4:   // croissant : lames qui décrivent de grands arcs
        if e.emT > 1.5 {
            e.emT = 0; e.n += 1
            for s in [-1.0, 1.0] {
                tirE(e.x, cy, viser() - s * 0.95, 98, "lameLune", dg); let b = G.tirsE[G.tirsE.count - 1]; b.courbe = s * 0.78; b.vie = 4.5; b.r = 5
            }
            SFX.jouer("lameLune")
        }
        if e.tirT > 2.2 { e.tirT = 0; anneauTroue(16, 46, viser() + 0.6, 0.3) }
    default:  // nouvelle : il fait noir, tout revient, plus lentement
        if e.emT > 2.1 { e.emT = 0; e.n += 1; e.ang = viser() + Math.sin(Double(e.n) * 2.1) * 0.6; anneauTroue(26, 46, e.ang, 0.4) }
        if e.tirT > 1.25 { e.tirT = 0; frapper(h.x + h.hvx(0.4), h.y + h.hvy(0.4), 12, 1.05, dg, "meteore") }
        if e.t > 6 { e.t = 0; let s = Math.random() < 0.5 ? -1.0 : 1; lancerRayon(e, e.x, cy, viser() - s * 0.9, 1.1, 2, dg, va: s * 0.6); SFX.jouer("vise") }
    }
}

/// halo et ornements autour des nouveaux boss (sous le sprite)
func dessinerHaloBoss2(_ e: Ennemi) {
    let x = OX + e.x, y = OY + centreY(e), pul = 0.5 + 0.5 * Math.sin(G.t * 3)
    if e.type == "lune" {
        let c = ["#f4eed2", "#ffe0a0", "#cfd8ff", "#b9a0ff", "#6a4aff"][max(0, min(4, e.phase - 1))]
        poserDisque(x, y, 44 + pul * 3, c, 0.07); poserDisque(x, y, 37 + pul * 2, c, 0.1)
    } else {
        poserDisque(x, y, 26 + pul * 2, e.type == "dame" ? "#ff5fa2" : "#58e0d0", e.phase == 2 ? 0.16 : 0.08)
    }
    if e.intangible { poserDisque(x, y, 34 + pul * 6, "#ffffff", 0.35, 32 + pul * 6) }
}
func mortBoss2(_ e: Ennemi) {
    G.flashR = 0; G.nuitT = 0; G.eauT = 0; G.zones.removeAll { !$0.ami }; G.frappes = []; G.ondes = []; G.rayons = []
    let col = COULEURS_MORT_PLUS[e.type] ?? "#ffffff"
    for i in 0..<50 { let a = Double(i) * 0.6, v = 20 + Double(i) * 2.2; G.parts.append(Part(x: e.x, y: centreY(e), vx: Math.cos(a) * v, vy: Math.sin(a) * v, t: 0.8 + Math.random() * 0.8, col: i % 3 == 0 ? "#ffffff" : col, g: 0)) }
}
