import Foundation

// jeu.js, 2e partie : tirs, dégâts, mort des ennemis, blessures du héros, IA des ennemis et des boss.

// ------------------------------------------------------------------ tirs
func cibleProche() -> Ennemi? {
    let h = G.heros!
    var best: Ennemi? = nil, bd = 1e9
    let voitTout = armeDe(h.arme).traverse
    for e in G.ennemis {
        if e.apparition > 0 || e.alpha < 0.5 || e.mort || e.plonge { continue }
        // à distance égale, on préfère une cible visible à une cible cachée derrière un bloc
        let d = Math.hypot(e.x - h.x, e.y - h.y) + (voitTout || vueDegagee(h.x, h.y - 5, e.x, centreY(e)) ? 0 : 75)
        if d < bd { bd = d; best = e }
    }
    return best
}
/// bonus de dégâts du moment (rage, concentration)
func bonusDegats() -> Double {
    let h = G.heros!
    var k = 1.0
    if h.s.rage != 0 && h.pv < h.pvMax / 2 { k += h.s.rage }
    if h.s.concentration != 0 { k += Math.min(h.s.concentration, h.immobile * 0.45) }
    if h.s.froid != 0 && h.sansTouche { k += h.s.froid }
    if h.s.avarice != 0, let p = G.partie { k += 0.02 * Math.min(15, Math.floor(Double(p.ames) / 100)) }
    if G.rousseT > 0 { k += 0.4 }
    if G.partie?.pactes.contains("nuit") == true { k += 0.3 }
    return k
}
/// bonus de dégâts selon la cible (bourreau, tueur de géants, premier sang)
func bonusCible(_ e: Ennemi) -> Double {
    let s = G.heros!.s
    var k = 1.0
    if s.bourreau != 0 && e.pv < e.pvMax * 0.35 { k += s.bourreau }
    if s.geants != 0 && (e.boss || e.champion || e.elite) { k += s.geants }
    if s.premierSang != 0 && e.pv >= e.pvMax { k += s.premierSang }
    return k
}
func bonusDegats(_ e: Ennemi) -> Double { bonusDegats() * bonusCible(e) }
/// attaques par seconde, tout compris
func cadence() -> Double {
    let h = G.heros!
    return h.s.cadence * armeDe(h.arme).cadence * (h.surLune ? 1.3 : 1) * (G.partie?.pactes.contains("hate") == true ? 1.25 : 1)
}
struct OptTir {
    var k = 1.0, v = 175.0, rebond: Int? = nil, percant: Bool? = nil, touches: [ObjectIdentifier]? = nil
    var vie = 2.2, sorte = "dague", enfant = false
}
func lancer(_ x: Double, _ y: Double, _ a: Double, _ o: OptTir = OptTir()) {
    let h = G.heros!, crit = Math.random() < h.s.crit, v = o.v
    let t = Tir()
    t.x = x; t.y = y; t.vx = Math.cos(a) * v; t.vy = Math.sin(a) * v; t.a = a
    t.deg = h.s.degats * bonusDegats() * o.k * (crit ? 2 : 1); t.crit = crit
    t.rebond = o.rebond ?? h.s.rebond; t.percant = o.percant ?? h.s.percant
    t.touches = o.touches ?? []; t.vie = o.vie; t.sorte = o.sorte; t.enfant = o.enfant; t.rot = 0
    G.tirs.append(t)
}

@discardableResult
func attaquer() -> Bool {
    let h = G.heros!, A = armeDe(h.arme)
    guard let c = cibleProche() else { return false }
    // la faux n'attaque qu'à portée
    if Math.hypot(c.x - h.x, centreY(c) - (h.y - 5)) > A.portee + c.r { return false }
    let a = Math.atan2(centreY(c) - (h.y - 5), c.x - h.x)
    h.face = Math.cos(a) < 0 ? -1 : 1
    h.attaques += 1
    var elan = 1.0
    if h.s.elan != 0 && h.course > 0.5 { elan += h.s.elan; etincelles(h.x, h.y - 6, "#bfe0ff", 6, 60) }
    h.course = 0
    let n = h.s.multi, kMs = [1, 0.8, 0.67, 0.58], kM = (n >= 1 && n <= 4 ? kMs[n - 1] : 0.55) * elan
    for i in 0..<n {
        let d = Double(i) - Double(n - 1) / 2
        // la faux élargit son coup, les autres armes tirent côte à côte
        if A.id == "faux" { tirArme(h.x, h.y - 5, a + d * 0.5, kM) }
        else { let off = d * (A.id == "orbe" ? 8 : 4); tirArme(h.x - Math.sin(a) * off, h.y - 5 + Math.cos(a) * off, a, kM) }
    }
    if h.s.eventail > 0 {
        for k in 1...h.s.eventail { tirArme(h.x, h.y - 5, a + 0.38 * Double(k), 0.5 * elan); tirArme(h.x, h.y - 5, a - 0.38 * Double(k), 0.5 * elan) }
    }
    if h.s.arriere != 0 { tirArme(h.x, h.y - 5, a + Math.PI, 0.6 * elan) }
    if h.s.tourbillon > 0 && h.attaques % 5 == 0 { tirAnneau(8, 0.3 + 0.2 * Double(h.s.tourbillon)); SFX.jouer("faux") }
    if h.s.reflet > 0 {
        let m = posReflet()
        tirArme(m.x, m.y - 5, Math.atan2(centreY(c) - (m.y - 5), c.x - m.x), 0.4 * Double(h.s.reflet))
    }
    SFX.jouer(["arbalete": "arbalete", "faux": "faux", "orbe": "orbeTir"][A.id] ?? "lancer")
    return true
}
func tirE(_ x: Double, _ y: Double, _ a: Double, _ v: Double, _ sorte: String, _ deg: Double) {
    let b = TirE()
    b.x = x; b.y = y; b.vx = Math.cos(a) * v; b.vy = Math.sin(a) * v; b.r = sorte == "os" ? 2 : 2.5; b.sorte = sorte; b.deg = deg; b.source = attaquant
    G.tirsE.append(b)
}
func eventailE(_ x: Double, _ y: Double, _ a: Double, _ n: Int, _ ecart: Double, _ v: Double, _ sorte: String, _ deg: Double) {
    for i in 0..<n { tirE(x, y, a + (Double(i) - Double(n - 1) / 2) * ecart, v, sorte, deg) }
}
func anneauE(_ x: Double, _ y: Double, _ n: Int, _ dec: Double, _ v: Double, _ sorte: String, _ deg: Double) {
    for i in 0..<n { tirE(x, y, dec + Double(i) * Math.PI * 2 / Double(n), v, sorte, deg) }
}
func sorteTir() -> String { ["orbe", "orbeO", "orbeV", "petale", "goutte", "eclat"][G.partie!.ch] }

// ------------------------------------------------------------------ dégâts
func etincelles(_ x: Double, _ y: Double, _ col: String, _ n: Int, _ vit: Double = 40) {
    for _ in 0..<n {
        let a = Math.random() * Math.PI * 2, v = vit * (0.4 + Math.random())
        G.parts.append(Part(x: x, y: y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, t: 0.25 + Math.random() * 0.25, col: col, g: 0))
    }
}
func blesser(_ e: Ennemi, _ deg: Double, _ crit: Bool, _ son: String? = "touche") {
    if e.mort || e.plonge { return }
    if e.garde > 0 {
        // cuirasse d'élite : elle absorbe quelques coups avant de céder
        e.garde -= G.heros.arme == "arbalete" ? 3 : 1; e.flash = 0.05
        etincelles(e.x, centreY(e), "#d8dcec", 4, 45); SFX.jouer(e.garde <= 0 ? "mortChevalier" : "bouclier")
        return
    }
    if e.intangible { if Math.random() < 0.3 { etincelles(e.x, centreY(e), "#ffd27a", 2, 30) }; return }
    e.pv -= deg; e.flash = 0.09
    G.nombres.append(Nombre(x: e.x + (Math.random() - 0.5) * 6, y: centreY(e) - (e.boss ? 18 : 9), t: 0.7, txt: chaine(Math.round(deg)) + (crit ? "!" : ""), col: crit ? "#ffd27a" : "#ffffff"))
    if son != nil || crit { SFX.jouer(crit ? "crit" : son!) }
    etincelles(e.x, centreY(e), "#ffffff", 2, 30)
    if e.boss { gagnerLune(deg / e.pvMax * 1.4) }
    if e.pv <= 0 { tuer(e) }
}
/// effets des dons quand une dague touche
func effetsTouche(_ e: Ennemi, _ t: Tir) {
    let h = G.heros!
    if h.s.feu != 0 { e.feu = 2; e.feuDps = Math.max(e.feu > 0 && e.feuDps != 0 ? e.feuDps : 0, t.deg * h.s.feu) }
    if h.s.givre != 0 { e.gel = 1.5 }
    if h.s.poison != 0 { e.poison = Math.min(4 * Double(h.s.poison), e.poison + 1); e.poisonT = 3 }
    if h.s.foudre != 0 && Math.random() < h.s.foudre { foudroyer(e, t.deg * 0.6) }
    if t.crit && fusion("vampire") && h.vampT <= 0 { h.vampT = 0.2; soignerHeros(0.01) }
    if G.rousseT > 0 && h.vampT <= 0 { h.vampT = 0.2; soignerHeros(0.012) }
    if h.s.division && !t.enfant && t.sorte != "faux" && t.sorte != "os" && t.sorte != "mini" {
        for s in [-0.55, 0.55] { lancer(t.x, t.y, t.a + s, OptTir(k: 0.5, rebond: 0, percant: false, touches: [ObjectIdentifier(e)], vie: 0.8, sorte: "mini", enfant: true)) }
    }
}
/// petit soin sans nombre affiché
func soignerHeros(_ part: Double) {
    let h = G.heros!
    if h.pv > 0 && h.pv < h.pvMax { h.pv = Math.min(h.pvMax, h.pv + h.pvMax * part); G.parts.append(Part(x: h.x + (Math.random() - 0.5) * 8, y: h.y - 8, vx: 0, vy: -20, t: 0.4, col: "#7dff9a", g: 0)) }
}
func foudroyer(_ src: Ennemi, _ deg: Double) {
    let tempete = fusion("tempete")
    let autres = G.ennemis.filter { $0 !== src && !$0.mort && $0.apparition <= 0 && Math.hypot($0.x - src.x, $0.y - src.y) < (tempete ? 95 : 75) }
        .sorted { Math.hypot($0.x - src.x, $0.y - src.y) < Math.hypot($1.x - src.x, $1.y - src.y) }.prefix(tempete ? 4 : 2)
    var de = src
    for z in autres { G.eclairs.append(Eclair(x1: de.x, y1: centreY(de), x2: z.x, y2: centreY(z), t: 0.18)); blesser(z, deg, false, "foudre"); if tempete { z.gel = Math.max(z.gel, 1.2) }; de = z }
}
/// dégâts qui durent (feu, poison) : un nombre toutes les demi-secondes
func dot(_ e: Ennemi, _ d: Double, _ col: String, _ dt: Double) {
    if e.mort || d <= 0 || e.plonge { return }
    e.pv -= d; e.dotAcc += d; e.dotN += dt
    if e.dotN > 0.5 {
        if e.dotAcc >= 1 { G.nombres.append(Nombre(x: e.x + 4, y: centreY(e) - 8, t: 0.6, txt: chaine(Math.round(e.dotAcc)), col: col)) }
        e.dotAcc = 0; e.dotN = 0
    }
    if e.pv <= 0 { tuer(e) }
}
func etats(_ e: Ennemi, _ dt: Double) {
    let h = G.heros!
    let part = { (col: String, vy: Double) in G.parts.append(Part(x: e.x + (Math.random() - 0.5) * 8, y: centreY(e) + (Math.random() - 0.5) * 6, vx: 0, vy: vy, t: 0.4, col: col, g: 0)) }
    if e.feu > 0 { e.feu -= dt; dot(e, e.feuDps * dt, "#ffb347", dt); if Math.random() < dt * 12 { part(Math.random() < 0.5 ? "#ff7a2a" : "#ffd27a", -22) } }
    if e.poisonT > 0 {
        e.poisonT -= dt; dot(e, e.poison * h.s.degats * 0.12 * dt, "#7dff6a", dt)
        if e.poisonT <= 0 { e.poison = 0 }
        if Math.random() < dt * 6 { part("#7dff6a", -10) }
    }
    if e.gel > 0 { e.gel -= dt; if Math.random() < dt * 6 { part("#bfe8ff", 6) } }
}

func tuer(_ e: Ennemi) {
    if e.mort { return }
    e.mort = true
    let p = G.partie!, h = G.heros!, C = CHAPITRES[p.ch]
    p.tues += 1
    sauve.vus[e.type] = (sauve.vus[e.type] ?? 0) + 1
    if e.boss { compter("boss") } else { gagnerLune(e.champion ? 0.25 : (e.elite ? 0.12 : 0.05)) }
    if e.elite { p.elites += 1; compter("elites"); mortElite(e) }
    let cols: [String: String] = ["squelette": "#e9e2c8", "chauve": "#7a4a9a", "fantome": C.suff == "C" ? "#8affc1" : "#dfe8ff", "chevalier": "#c5ccd8", "archer": "#e9e2c8", "gargouille": "#9a99aa", "crane": "#cfc6a0", "cranePetit": "#cfc6a0", "nyctale": "#8a3a7a", "comte": "#c41e3a", "gardien": "#c5ccd8", "roi": "#e0d6aa"]
    let coul = cols[e.type] ?? COULEURS_MORT_PLUS[e.type] ?? "#ffffff"
    for _ in 0..<(e.boss ? 40 : 12) {
        let a = Math.random() * Math.PI * 2, v = 20 + Math.random() * (e.boss ? 80 : 45)
        G.parts.append(Part(x: e.x, y: centreY(e), vx: Math.cos(a) * v, vy: Math.sin(a) * v - 20, t: 0.4 + Math.random() * 0.5, col: coul, g: 90))
    }
    for _ in 0..<e.xp {
        let a = Math.random() * Math.PI * 2, v = 15 + Math.random() * 35
        let am = Ame(); am.x = e.x; am.y = e.y - 2; am.vx = Math.cos(a) * v; am.vy = Math.sin(a) * v; am.t = Math.random() * 6; am.v = 0
        G.ames.append(am)
    }
    if h.s.vol > 0 { h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * h.s.vol)) }
    if e.champion { h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * 0.15)) }
    if !e.boss && Math.random() < (e.elite ? 0.25 : 0.08) { G.coeurs.append(Coeur(x: e.x, y: e.y, t: 0)) }
    // le crâne volant se brise en deux petits crânes
    if e.type == "crane" {
        for sgn in [-1.0, 1.0] {
            let c = creerEnnemi("cranePetit", Math.max(6, Math.min(Double(ARW) - 6, e.x + sgn * 7)), e.y)
            c.apparition = 0.2
            if e.champion { c.pv = c.pv * 3; c.pvMax = c.pv }
            G.ennemis.append(c)
        }
    }
    if h.s.explosion != 0 {
        G.explosions.append(Explosion(x: e.x, y: centreY(e), t: 0.3))
        SFX.jouer("explosion")
        let dg = h.s.degats * 0.6 * Double(h.s.explosion)
        for z in G.ennemis where z !== e && !z.mort && z.apparition <= 0 && Math.hypot(z.x - e.x, z.y - e.y) < 26 { blesser(z, dg, false, nil) }
    }
    if h.s.explosion != 0 && fusion("brasier") { attaquant = ""; poserZone(e.x, e.y, 15, 2.4, "brasier", h.s.degats * 0.9, ami: true) }
    if e.poison > 0 && fusion("peste") {
        for z in G.ennemis where z !== e && !z.mort && z.apparition <= 0 && Math.hypot(z.x - e.x, z.y - e.y) < 46 { z.poison = Math.max(z.poison, e.poison); z.poisonT = 3; G.eclairs.append(Eclair(x1: e.x, y1: centreY(e), x2: z.x, y2: centreY(z), t: 0.12)) }
    }
    mortMonstre2(e)
    let sons = ["squelette": "mortSquelette", "chauve": "mortChauve", "fantome": "mortFantome", "chevalier": "mortChevalier", "archer": "mortSquelette", "gargouille": "mortChevalier", "crane": "mortSquelette", "cranePetit": "mortSquelette"]
    if e.type == "comte" { mortComte(e) }
    if BOSS_NOUVEAUX.contains(e.type) { mortBoss2(e) }
    if e.boss {
        SFX.jouer("bossMort")
        G.secousse = 0.5
        if !G.ennemis.contains(where: { $0.boss && !$0.mort }) {
            for z in G.ennemis where !z.boss && !z.mort { z.mort = true; etincelles(z.x, centreY(z), "#ffffff", 8) }
            G.tirsE = []; G.ralenti = 1.3; G.arret = 0.14
        }
    } else if let s = sons[e.type] ?? SONS_MORT_PLUS[e.type] { SFX.jouer(s); if e.champion { G.arret = 0.08; G.secousse = Math.max(G.secousse, 0.3) } }
}

@discardableResult
func blesserHeros(_ d0: Double, _ source: String = "") -> Bool {
    let h = G.heros!, p = G.partie!
    if h.inv > 0 || G.scene != "jeu" { return false }
    if h.s.esquive != 0 && Math.random() < h.s.esquive {
        h.inv = 0.35
        G.nombres.append(Nombre(x: h.x, y: h.y - 24, t: 0.7, txt: L("ESQUIVE", "DODGE"), col: "#cfe6ff", mot: true))
        SFX.jouer("esquive")
        return false
    }
    if h.s.bouclier != 0 && h.bouclierT <= 0 {
        h.bouclierT = Math.max(3, 8 - 2 * Double(h.s.bouclier - 1)); h.inv = 0.5
        etincelles(h.x, h.y - 6, "#ff8a8a", 12, 50)
        SFX.jouer("bouclier")
        if fusion("forteresse") { ondeForteresse() }
        return true
    }
    var prise = h.s.armure != 0 ? h.s.armure : 1
    if h.pv < h.pvMax * 0.3 && !p.quotidien { prise *= 1 - 0.1 * Double(nivTalent("sangfroid")) }
    let d = Math.max(1, Math.round(d0 * prise))
    h.pv -= d; h.inv = 0.8; G.secousse = 0.22; G.arret = Math.max(G.arret, 0.05)
    h.sansTouche = false; p.sansBlessure = false; p.coups += 1
    p.degatsPar[source, default: 0] += d; p.tueur = source
    if h.s.miroir != 0 { tirAnneau(8, 0.6 * h.s.miroir) }
    SFX.jouer("blesse")
    G.nombres.append(Nombre(x: h.x, y: h.y - 24, t: 0.7, txt: "-" + chaine(d), col: "#ff5a5a"))
    etincelles(h.x, h.y - 6, "#ff3b4f", 6)
    if h.pv <= 0 {
        if p.tuto { h.pv = 1 }   // personne ne meurt pendant le tutoriel
        else if h.s.souffle > 0 && !h.secondSouffle {
            h.secondSouffle = true; h.pv = Math.round(h.pvMax * 0.4); h.inv = 2.2; G.tirsE = []; G.flashL = 0.5; G.arret = 0.25
            etincelles(h.x, h.y - 6, "#ffffff", 30, 90); SFX.jouer("souffle")
            G.nombres.append(Nombre(x: h.x, y: h.y - 30, t: 1.3, txt: L("SECOND SOUFFLE", "SECOND WIND"), col: "#ffe08a", mot: true))
        }
        else { h.pv = 0; terminer(false) }
    }
    return true
}

// ------------------------------------------------------------------ IA
// Carte des distances jusqu'au héros (recalculée souvent) : les marcheurs contournent les obstacles.
var champ: [Int16]? = nil, champT = 0.0
func majChamp() {
    let h = G.heros!
    var c = [Int16](repeating: -1, count: AW * AH)
    let sx = max(0, min(AW - 1, Int(Math.floor(h.x / Double(TUILE))))), sy = max(0, min(AH - 1, Int(Math.floor(h.y / Double(TUILE)))))
    var file = [sy * AW + sx]
    c[file[0]] = 0
    var q = 0
    while q < file.count {
        let i = file[q], x = i % AW, y = (i - x) / AW
        q += 1
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let nx = x + dx, ny = y + dy
            if nx < 0 || ny < 0 || nx >= AW || ny >= AH { continue }
            let j = ny * AW + nx
            if c[j] >= 0 || !marchable(caseGrille(nx, ny)) { continue }
            c[j] = c[i] + 1; file.append(j)
        }
    }
    champ = c
}
func libre(_ tx: Int, _ ty: Int) -> Bool { tx >= 0 && ty >= 0 && tx < AW && ty < AH && marchable(caseGrille(tx, ty)) }
func directionVers(_ e: Ennemi) -> (Double, Double) {
    let h = G.heros!, dx = h.x - e.x, dy = h.y - e.y
    var d = Math.hypot(dx, dy); if d == 0 { d = 1 }
    guard let champ = champ, champ.count == AW * AH else { return (dx / d, dy / d) }
    let tx = Int(Math.floor(e.x / Double(TUILE))), ty = Int(Math.floor(e.y / Double(TUILE)))
    let ici = libre(tx, ty) ? Int(champ[ty * AW + tx]) : -1
    if ici >= 0 && ici <= 1 { return (dx / d, dy / d) }
    var best: (Int, Int)? = nil, bd = ici >= 0 ? ici : 9999
    for (ox, oy) in [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)] {
        let nx = tx + ox, ny = ty + oy
        if !libre(nx, ny) { continue }
        if ox != 0 && oy != 0 && (!libre(tx + ox, ty) || !libre(tx, ty + oy)) { continue }
        let v = Int(champ[ny * AW + nx])
        if v >= 0 && v < bd { bd = v; best = (nx, ny) }
    }
    guard let b = best else { return (dx / d, dy / d) }
    let cx = Double(b.0 * TUILE + 5) - e.x, cy = Double(b.1 * TUILE + 5) - e.y
    var cd = Math.hypot(cx, cy); if cd == 0 { cd = 1 }
    return (cx / cd, cy / cd)
}
func pointHaut() -> (x: Double, y: Double) { (25 + Math.random() * Double(ARW - 50), 30 + Math.random() * 80) }

func iaEnnemi(_ e: Ennemi, _ dt: Double) {
    let h = G.heros!, dx = h.x - e.x, dy = h.y - e.y
    var d = Math.hypot(dx, dy); if d == 0 { d = 1 }
    let sorte = sorteTir()
    e.t += dt; e.anim += dt
    attaquant = e.type
    if e.affixe == "sangsue" && e.pv < e.pvMax { e.pv = Math.min(e.pvMax, e.pv + e.pvMax * 0.03 * dt) }
    switch e.type {
    case "squelette":
        if e.mode != "lance" {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false)
            if e.t > 1.7 { e.mode = "lance"; e.t = 0; e.lance = false }
        } else if e.t > 0.45 && !e.lance {
            e.lance = true
            tirE(e.x, e.y - 8, Math.atan2(h.y - 5 - (e.y - 8), dx), 62, "os", degE(12))
            SFX.jouer("os")
        } else if e.t > 0.9 { e.mode = "marche"; e.t = Math.random() * 0.5 }
    case "chauve":
        if e.mode == "ruee" {
            deplacer(e, e.vx * dt, e.vy * dt, true)
            if e.t > 0.45 { e.mode = "erre"; e.t = 0 }
        } else {
            e.cap = (e.cap ?? Math.random() * 6.28) + (Math.random() - 0.5) * 5 * dt
            if deplacer(e, Math.cos(e.cap!) * 26 * dt + dx / d * 8 * dt, Math.sin(e.cap!) * 26 * dt + dy / d * 8 * dt, true) { e.cap! += Math.PI }
            if e.t > 2.3 { e.mode = "ruee"; e.t = 0; e.vx = dx / d * 95; e.vy = dy / d * 95; SFX.jouer("charge") }
        }
    case "fantome":
        if e.t > 4.4 { e.t -= 4.4; e.tirs = 0; e.tp = false }
        let q = e.t
        e.alpha = q < 2.8 ? 1 : (q < 3.6 ? 1 - (q - 2.8) / 0.8 * 0.85 : 0.15 + (q - 3.6) / 0.8 * 0.85)
        if q < 2.8 { deplacer(e, dx / d * e.vit * dt, dy / d * e.vit * dt, true) }
        if (q > 1.0 && e.tirs == 0) || (q > 2.2 && e.tirs == 1) {
            e.tirs += 1
            eventailE(e.x, e.y - 8, Math.atan2(h.y - 5 - (e.y - 8), dx), 3, 0.28, 48, sorte, degE(8.5))
            SFX.jouer("tirE")
        }
        if q >= 3.6 && !e.tp { e.tp = true; let c = caseLibre(45); e.x = c.x; e.y = c.y }
    case "chevalier":
        if e.mode == "vise" {
            if e.t > 0.65 { e.mode = "charge"; e.t = 0; e.vx = Math.cos(e.ang) * 110; e.vy = Math.sin(e.ang) * 110; SFX.jouer("charge") }
        } else if e.mode == "charge" {
            if deplacer(e, e.vx * dt, e.vy * dt, false) || e.t > 0.55 { e.mode = "marche"; e.t = 0 }
        } else {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false)
            if e.t > 2.6 { e.mode = "vise"; e.t = 0; e.ang = Math.atan2(dy, dx) }
        }
    case "archer":
        if e.mode == "vise" {
            e.ang = Math.atan2(h.y - 5 - (e.y - 8), dx)
            if e.t > 0.55 { tirE(e.x, e.y - 8, e.ang, 118, "fleche", degE(11)); SFX.jouer("tirE"); e.mode = "marche"; e.t = Math.random() * 0.6 }
        } else {
            // garde ses distances : recule si on approche, se rapproche si on fuit, tourne autour sinon
            var vx = 0.0, vy = 0.0
            if d < 55 { vx = -dx / d; vy = -dy / d }
            else if d > 95 { (vx, vy) = directionVers(e) }
            else {
                if e.sens == 0 { e.sens = Math.random() < 0.5 ? -1 : 1 }
                vx = -dy / d * e.sens; vy = dx / d * e.sens
            }
            if deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false) { e.sens = -(e.sens != 0 ? e.sens : 1) }
            if e.t > 2.1 { e.mode = "vise"; e.t = 0 }
        }
    case "gargouille":
        // statue : tire en croix, puis en diagonale
        if e.t > 2.4 {
            e.t = 0; e.croix = !e.croix
            anneauE(e.x, e.y - 8, difficulte() > 0.5 ? 8 : 4, e.croix ? Math.PI / 4 : 0, 52, sorte, degE(10))
            SFX.jouer("tirE")
        }
    case "crane", "cranePetit":
        let vv = e.type == "crane" ? 24.0 : 34.0, ruee = e.type == "crane" ? 85.0 : 105.0
        if e.mode == "ruee" {
            deplacer(e, e.vx * dt, e.vy * dt, true)
            if e.t > 0.4 { e.mode = "erre"; e.t = 0 }
        } else {
            e.cap = (e.cap ?? Math.random() * 6.28) + (Math.random() - 0.5) * 6 * dt
            if deplacer(e, Math.cos(e.cap!) * vv * dt + dx / d * 12 * dt, Math.sin(e.cap!) * vv * dt + dy / d * 12 * dt, true) { e.cap! += Math.PI }
            if e.t > (e.type == "crane" ? 2.6 : 1.8) { e.mode = "ruee"; e.t = 0; e.vx = dx / d * ruee; e.vy = dy / d * ruee; SFX.jouer("charge") }
        }
    default:
        if !iaMonstre2(e, dt, dx, dy, d) { iaBoss(e, dt, dx, dy, d) }
    }
    // les champions lâchent en plus un anneau de tirs
    if e.champion {
        e.anneauT += dt
        if e.anneauT > 3.4 { e.anneauT = 0; anneauE(e.x, centreY(e), 12, Math.random(), 50, sorte, degE(11)); SFX.jouer("tirE") }
    }
    if Math.abs(dx) > 1 { e.face = dx < 0 ? -1 : 1 }
}

func iaBoss(_ e: Ennemi, _ dt: Double, _ dx: Double, _ dy: Double, _ d: Double) {
    if e.type == "comte" { iaComte(e, dt, dx, dy); return }
    if BOSS_NOUVEAUX.contains(e.type) { iaBoss2(e, dt, dx, dy); return }
    let h = G.heros!, rage = e.pv < e.pvMax / 2, k = rage ? 1.3 : 1.0
    let sorte = sorteTir(), dg = degE(12)
    e.t += dt * (k - 1)
    let viser = { Math.atan2(h.y - 5 - (e.y - e.r), dx) }
    if e.mode == "intro" { if e.t > 1 { e.mode = "marche"; e.t = 0; e.cible = pointHaut() }; return }
    if e.type == "nyctale" {
        if e.mode == "marche" {
            let cx = e.cible.x - e.x, cy = e.cible.y - e.y, cd = Math.hypot(cx, cy)
            if cd > 2 { deplacer(e, cx / cd * 42 * dt * k, cy / cd * 42 * dt * k, true) } else { e.cible = pointHaut() }
            e.tirT += dt * k
            if e.tirT > 1.1 { e.tirT = 0; eventailE(e.x, e.y - 8, viser(), rage ? 7 : 5, 0.22, 62, sorte, dg); SFX.jouer("tirE") }
            if e.t > 3.2 { e.t = 0; e.cycle += 1; e.mode = e.cycle % 3 == 0 ? "invoque" : "vise" }
        } else if e.mode == "vise" {
            e.ang = Math.atan2(dy, dx)
            if e.t > 0.7 { e.mode = "ruee"; e.t = 0; e.vx = Math.cos(e.ang) * 130; e.vy = Math.sin(e.ang) * 130; SFX.jouer("charge") }
        } else if e.mode == "ruee" {
            deplacer(e, e.vx * dt, e.vy * dt, true)
            if e.t > 0.55 { e.mode = "marche"; e.t = 0; e.cible = pointHaut(); if rage { anneauE(e.x, e.y - 8, 10, 0, 55, sorte, dg) } }
        } else if e.mode == "invoque" {
            if e.t > 0.5 {
                let nb = G.ennemis.filter { $0.type == "chauve" && !$0.mort }.count
                var i = 0
                while i < min(2, 4 - nb) { G.ennemis.append(creerEnnemi("chauve", Math.max(8, Math.min(Double(ARW) - 8, e.x + (i > 0 ? 16 : -16))), e.y + 4)); i += 1 }
                SFX.jouer("apparition")
                e.mode = "marche"; e.t = 0
            }
        }
    } else if e.type == "gardien" {
        let cycle = ["marche", "anneau", "marche", "vise", "marche", "rafale"]
        let suivant = { e.cycle += 1; e.mode = cycle[e.cycle % cycle.count]; e.t = 0; e.n = 0 }
        if e.mode == "marche" {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * 14 * dt * k, vy * 14 * dt * k, false)
            if e.t > 1.6 { suivant() }
        } else if e.mode == "anneau" {
            if e.t > 0.3 && e.n == 0 { e.n = 1; anneauE(e.x, e.y - 12, 14, 0, 52, sorte, dg); SFX.jouer("tirE") }
            if e.t > 0.8 && e.n == 1 { e.n = 2; anneauE(e.x, e.y - 12, 14, Math.PI / 14, 52, sorte, dg); SFX.jouer("tirE") }
            if rage && e.t > 1.3 && e.n == 2 { e.n = 3; anneauE(e.x, e.y - 12, 14, 0, 66, sorte, dg); SFX.jouer("tirE") }
            if e.t > 1.6 { suivant() }
        } else if e.mode == "vise" {
            e.ang = Math.atan2(dy, dx)
            if e.t > 0.8 { e.mode = "charge"; e.t = 0; e.vx = Math.cos(e.ang) * 150; e.vy = Math.sin(e.ang) * 150; SFX.jouer("charge") }
        } else if e.mode == "charge" {
            if deplacer(e, e.vx * dt, e.vy * dt, false) || e.t > 0.7 {
                anneauE(e.x, e.y - 6, 8, 0.2, 48, sorte, dg); G.secousse = 0.2; SFX.jouer("mortChevalier")
                suivant()
            }
        } else if e.mode == "rafale" {
            for i in 0..<3 where e.t > 0.3 + Double(i) * 0.3 && e.n == i { e.n += 1; eventailE(e.x, e.y - 12, viser(), 3, 0.12, 80, sorte, dg); SFX.jouer("tirE") }
            if e.t > 1.3 { suivant() }
        }
    } else if e.type == "roi" {
        let cycle = ["marche", "spirale", "invoque", "eventail", "marche", "spirale", "eventail"]
        let suivant = { e.cycle += 1; e.mode = cycle[e.cycle % cycle.count]; e.t = 0; e.n = 0; e.emT = 0 }
        if e.mode == "marche" {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * 12 * dt * k, vy * 12 * dt * k, false)
            if e.t > 1.5 { suivant() }
        } else if e.mode == "spirale" {
            e.emT += dt * k
            while e.emT > 0.12 {
                e.emT -= 0.12; e.spA += 0.35
                tirE(e.x, e.y - 14, e.spA, 58, "os", dg); tirE(e.x, e.y - 14, e.spA + Math.PI, 58, "os", dg)
                if rage { tirE(e.x, e.y - 14, e.spA + Math.PI / 2, 58, "os", dg) }
                SFX.jouer("os")
            }
            if e.t > 2.8 { suivant() }
        } else if e.mode == "invoque" {
            if e.t > 0.6 && e.n == 0 {
                e.n = 1
                let nb = G.ennemis.filter { $0.type == "squelette" && !$0.mort }.count
                var i = 0
                while i < min(2, 4 - nb) { let c = caseLibre(40); G.ennemis.append(creerEnnemi("squelette", c.x, c.y)); i += 1 }
                SFX.jouer("apparition")
            }
            if e.t > 1 { suivant() }
        } else if e.mode == "eventail" {
            for i in 0..<3 where e.t > 0.3 + Double(i) * 0.5 && e.n == i { e.n += 1; eventailE(e.x, e.y - 14, viser(), 5, 0.25, 64, "os", dg); SFX.jouer("os") }
            if e.t > 1.8 { suivant() }
        }
    }
}
