import Foundation

// La lune, l'idée propre à Lunacrypt : la phase réelle du ciel change un peu la partie, et une jauge de lune
// remplie en combattant déclenche un pouvoir par un bouton visible.

// ------------------------------------------------------------------ phase réelle
/// phase fixée par les tests (0 à 1), sinon celle du ciel
var phaseForcee: Double? = nil
/// 0 = nouvelle lune, 0,25 = premier quartier, 0,5 = pleine lune, 0,75 = dernier quartier
func phaseLune(_ date: Date = Date()) -> Double {
    if let p = phaseForcee { return p }
    // nouvelle lune de référence : 6 janvier 2000, 18 h 14 UTC ; mois lunaire moyen de 29,530588853 jours
    let jours = (date.timeIntervalSince1970 - 947182440) / 86400
    let p = (jours / 29.530588853).truncatingRemainder(dividingBy: 1)
    return p < 0 ? p + 1 : p
}
func indexLune(_ p: Double) -> Int { Int(Math.floor(p * 8 + 0.5)) % 8 }

struct Phase { let nom, nomEn, effet, effetEn: String }
let PHASES: [Phase] = [
    Phase(nom: "NOUVELLE LUNE", nomEn: "NEW MOON", effet: "+6 % D'ESQUIVE", effetEn: "+6 % DODGE"),
    Phase(nom: "PREMIER CROISSANT", nomEn: "WAXING CRESCENT", effet: "+5 % DE VITESSE", effetEn: "+5 % SPEED"),
    Phase(nom: "PREMIER QUARTIER", nomEn: "FIRST QUARTER", effet: "+5 % DE CADENCE", effetEn: "+5 % ATTACK SPEED"),
    Phase(nom: "LUNE GIBBEUSE", nomEn: "WAXING GIBBOUS", effet: "JAUGE DE LUNE +25 %", effetEn: "MOON GAUGE +25 %"),
    Phase(nom: "PLEINE LUNE", nomEn: "FULL MOON", effet: "ÂMES X1,5 · ENNEMIS VIFS", effetEn: "SOULS X1.5 · FASTER FOES"),
    Phase(nom: "LUNE GIBBEUSE", nomEn: "WANING GIBBOUS", effet: "+6 % DE VIE MAXIMALE", effetEn: "+6 % MAX LIFE"),
    Phase(nom: "DERNIER QUARTIER", nomEn: "LAST QUARTER", effet: "+5 % DE DÉGÂTS", effetEn: "+5 % DAMAGE"),
    Phase(nom: "DERNIER CROISSANT", nomEn: "WANING CRESCENT", effet: "+1 RELANCE DE DONS", effetEn: "+1 SKILL REROLL"),
]
func appliquerLune(_ p: Partie, _ h: Heros) {
    p.lune = indexLune(phaseLune())
    switch p.lune {
    case 0: h.s.esquive += 0.06
    case 1: h.vit *= 1.05
    case 2: h.s.cadence *= 1.05
    case 5: h.pvMax = Math.round(h.pvMax * 1.06); h.pv = h.pvMax
    case 6: h.s.degats *= 1.05
    case 7: p.relances += 1
    default: break
    }
}

/// lune dessinée au pixel, à la bonne phase (éclairée à droite quand elle croît, comme dans le ciel de France)
func dessinerLune(_ x: Toile, _ cx: Double, _ cy: Double, _ r: Double, _ phase: Double, _ clair: String, _ moyen: String, _ tache: String, _ nuit: String) {
    let k = Math.cos(2 * Math.PI * phase), croit = phase < 0.5
    let taches: [(Double, Double, Double)] = [(-0.33, -0.33, 0.17), (0.33, 0.33, 0.14), (0.17, -0.44, 0.09), (-0.44, 0.33, 0.1), (0.05, 0.05, 0.08)]
    var j = Math.floor(cy - r)
    while j <= cy + r {
        var i = Math.floor(cx - r)
        while i <= cx + r {
            defer { i += 1 }
            let dx = i + 0.5 - cx, dy = j + 0.5 - cy, d = Math.hypot(dx, dy)
            if d > r { continue }
            let w = Math.sqrt(Math.max(0, r * r - dy * dy)), t = k * w
            let eclaire = croit ? dx > t : dx < -t
            var c = nuit
            if eclaire {
                c = Math.hypot(dx + r * 0.12, dy + r * 0.12) < r * 0.86 ? clair : moyen
                for (tx, ty, tr) in taches where Math.hypot(dx - tx * r, dy - ty * r) < tr * r { c = tache }
            }
            x.fillStyle = c; x.fillRect(i, j, 1, 1)
        }
        j += 1
    }
}

// ------------------------------------------------------------------ pouvoirs de lune
struct Pouvoir { let id, nom, nomEn, desc, descEn, icone: String; let prix: Int }
let POUVOIRS: [Pouvoir] = [
    Pouvoir(id: "croissant", nom: "CROISSANT", nomEn: "CRESCENT", desc: "UN CROISSANT TOURNE AUTOUR DE TOI : IL TRANCHE, ET EFFACE LES TIRS.", descEn: "A CRESCENT SPINS AROUND YOU: IT CUTS FOES AND ERASES SHOTS.", icone: "pvCroissant", prix: 0),
    Pouvoir(id: "eclipse", nom: "ÉCLIPSE", nomEn: "ECLIPSE", desc: "PENDANT 4 S, ENNEMIS ET TIRS SONT PRESQUE FIGÉS.", descEn: "FOR 4 S, ENEMIES AND SHOTS ALMOST FREEZE.", icone: "pvEclipse", prix: 350),
    Pouvoir(id: "maree", nom: "MARÉE", nomEn: "TIDE", desc: "UNE VAGUE DE LUMIÈRE REPOUSSE TOUT ET BLESSE FORT.", descEn: "A WAVE OF LIGHT PUSHES EVERYTHING BACK AND HITS HARD.", icone: "pvMaree", prix: 500),
    Pouvoir(id: "rousse", nom: "LUNE ROUSSE", nomEn: "BLOOD MOON", desc: "PENDANT 6 S : +40 % DE DÉGÂTS, ET CHAQUE COUP TE SOIGNE.", descEn: "FOR 6 S: +40 % DAMAGE, AND EVERY HIT HEALS YOU.", icone: "pvRousse", prix: 700),
]
func pouvoirDe(_ id: String) -> Pouvoir { POUVOIRS.first { $0.id == id } ?? POUVOIRS[0] }

func gagnerLune(_ x: Double) {
    guard let p = G.partie, !p.tuto, p.jauge < 1 else { return }
    var k = 1 + G.heros.s.maree
    if !p.quotidien { k += 0.1 * Double(nivTalent("lune")) }
    if p.lune == 3 { k += 0.25 }
    p.jauge = Math.min(1, p.jauge + x * k)
    if p.jauge >= 1 { p.jaugePrete = true; SFX.jouer("lunePrete") }
}
func pouvoirPret() -> Bool { guard let p = G.partie else { return false }; return p.jauge >= 1 && !p.tuto }

func declencherPouvoir() {
    guard let p = G.partie, pouvoirPret(), G.scene == "jeu" else { return }
    p.jauge = 0; p.jaugePrete = false; p.pouvoirs += 1
    compter("pouvoirs")
    let h = G.heros!
    G.flashL = 0.35; G.secousse = Math.max(G.secousse, 0.2)
    h.inv = Math.max(h.inv, 0.6); h.garde = 0.6      // protégé un instant, sans clignoter
    SFX.jouer("pouvoir")
    switch p.pouvoir {
    case "eclipse": G.eclipseT = 4
    case "maree": G.mareeT = 0.9; G.mareeY = 0; G.mareeTouches = []
    case "rousse": G.rousseT = 6
    default: G.croissantT = 3.4; G.croissantA = 0
    }
}
func majPouvoirs(_ dt: Double) {
    let h = G.heros!
    G.eclipseT = Math.max(0, G.eclipseT - dt)
    G.rousseT = Math.max(0, G.rousseT - dt)
    G.flashL = Math.max(0, G.flashL - dt)
    if G.croissantT > 0 {
        G.croissantT -= dt; G.croissantA += dt * 7.5
        let R = 30.0
        for b in G.tirsE where Math.hypot(b.x - h.x, b.y - (h.y - 5)) < R + 5 { b.vie = 0; etincelles(b.x, b.y, "#bfe0ff", 2) }
        var i = 0
        while i < G.ennemis.count {
            let e = G.ennemis[i]
            i += 1
            if e.mort || e.apparition > 0 || e.lameCd > 0 { continue }
            if Math.hypot(e.x - h.x, centreY(e) - (h.y - 5)) < R + e.r { blesser(e, h.s.degats * 1.1 * bonusDegats(e), false, "orbite"); e.lameCd = 0.3 }
        }
    }
    if G.mareeT > 0 {
        G.mareeT -= dt; G.mareeY += dt * 290
        for b in G.tirsE where Math.hypot(b.x - h.x, b.y - h.y) < G.mareeY { b.vie = 0 }
        G.ondes = []
        var i = 0
        while i < G.ennemis.count {
            let e = G.ennemis[i]
            i += 1
            let id = ObjectIdentifier(e)
            if e.mort || e.apparition > 0 || G.mareeTouches.contains(id) { continue }
            let dx = e.x - h.x, dy = e.y - h.y, d = Math.max(1, Math.hypot(dx, dy))
            if d > G.mareeY { continue }
            G.mareeTouches.insert(id)
            blesser(e, h.s.degats * 5 * bonusDegats(e), true, "explosion")
            if !e.boss { for _ in 0..<8 { deplacer(e, dx / d * 4, dy / d * 4, e.vol) }; e.gel = Math.max(e.gel, 1) }
        }
    }
}
/// vitesse du temps pour les ennemis et leurs tirs
func tempsEnnemis() -> Double { G.eclipseT > 0 ? 0.18 : 1 }

/// effets des pouvoirs, par-dessus le monde
func dessinerPouvoirs() {
    let h = G.heros!, x = OX + h.x, y = OY + h.y - 5
    if G.croissantT > 0 {
        let fin = Math.min(1, G.croissantT * 3), R = 26.0
        for k in 0..<9 {
            let a = G.croissantA - Double(k) * 0.13
            poserDisque(x + Math.cos(a) * R, y + Math.sin(a) * R, 6 - Double(k) * 0.5, k < 2 ? "#ffffff" : "#9ac4ff", fin * (0.6 - Double(k) * 0.06))
        }
        let s = sp("grandCroissant")
        if s.w > 2 {
            ctx.save(); ctx.globalAlpha = fin; ctx.translate(Math.round(x + Math.cos(G.croissantA) * R), Math.round(y + Math.sin(G.croissantA) * R)); ctx.rotate(G.croissantA + Math.PI / 2)
            ctx.drawImage(s.n, -Double(s.w) / 2, -Double(s.h) / 2); ctx.restore(); ctx.globalAlpha = 1
        }
    }
    if G.mareeT > 0 {
        let fin = Math.min(1, G.mareeT * 2)
        for k in 0..<3 {
            let r = G.mareeY - Double(k) * 7
            if r < 4 { continue }
            var a = 0.0
            let pas = 1.8 / r
            ctx.fillStyle = k == 0 ? "#ffffff" : "#9ac4ff"; ctx.globalAlpha = fin * (0.9 - Double(k) * 0.28)
            while a < 2 * Math.PI {
                let px = h.x + Math.cos(a) * r, py = h.y + Math.sin(a) * r
                if px > 0 && px < Double(ARW) && py > 0 && py < Double(ARH) { ctx.fillRect(Math.round(OX + px) - 1, Math.round(OY + py) - 1, 2, 2) }
                a += pas
            }
        }
        ctx.globalAlpha = 1
    }
    let L0 = Double(LW), H0 = Double(LH)
    if G.eclipseT > 0 {
        let k = Math.min(1, G.eclipseT * 2)
        ctx.globalAlpha = 0.34 * k; ctx.fillStyle = "#0a0824"; ctx.fillRect(0, 0, L0, H0); ctx.globalAlpha = 1
        poserDisque(OX + Double(ARW) / 2, OY + 26, 15, "#ffe9c0", 0.5 * k, 13); poserDisque(OX + Double(ARW) / 2, OY + 26, 13, "#05030a", 0.8 * k)
    }
    if G.rousseT > 0 { ctx.globalAlpha = 0.12 * Math.min(1, G.rousseT) * (0.8 + 0.2 * Math.sin(G.t * 6)); ctx.fillStyle = "#ff5a1a"; ctx.fillRect(0, 0, L0, H0); ctx.globalAlpha = 1 }
    if G.flashL > 0 { ctx.globalAlpha = Math.min(0.5, G.flashL * 1.6); ctx.fillStyle = "#dfe8ff"; ctx.fillRect(0, 0, L0, H0); ctx.globalAlpha = 1 }
}

/// le bouton du pouvoir : une lune qui se remplit, en bas, du côté du pouce
func dessinerBoutonLune() {
    guard let p = G.partie, !p.tuto, G.scene == "jeu" else { return }
    let r = 13.0, cx = sauve.gaucher ? r + 5 : Double(LW) - r - 5, cy = Double(LH - SB) - r - 4
    let pret = pouvoirPret(), actif = G.croissantT > 0 || G.eclipseT > 0 || G.mareeT > 0 || G.rousseT > 0
    let cle = "pouvoir", bas = appuye(cle)
    // plus discret quand le héros passe dessous
    let proche = Math.hypot(OX + G.heros.x - cx, OY + G.heros.y - 6 - cy) < 26
    let a = pret ? (proche ? 0.6 : 1) : (proche ? 0.2 : 0.5)
    ctx.globalAlpha = a
    ctx.save(); ctx.globalAlpha = a
    let fond = disque(r + 2, "#07050c"), bord = disque(r + 1, pret ? (Math.sin(G.t * 8) > 0 ? "#ffffff" : "#ffe08a") : "#4a4670", r - 0.4)
    ctx.drawImage(fond, Math.round(cx - Double(fond.width) / 2), Math.round(cy - Double(fond.height) / 2) + (bas ? 1 : 0))
    let t = luneJauge(p.jauge)
    ctx.drawImage(t, Math.round(cx - Double(t.width) / 2), Math.round(cy - Double(t.height) / 2) + (bas ? 1 : 0))
    ctx.drawImage(bord, Math.round(cx - Double(bord.width) / 2), Math.round(cy - Double(bord.height) / 2) + (bas ? 1 : 0))
    ctx.restore()
    if pret {
        let ic = SPiconesP[pouvoirDe(p.pouvoir).icone] ?? sp("")
        ctx.globalAlpha = a; ctx.drawImage(ic.n, Math.round(cx - Double(ic.w) / 2), Math.round(cy - Double(ic.h) / 2) + flotte(6, 1)); ctx.globalAlpha = 1
        G.ui.append(ZoneUi(x: cx - r - 5, y: cy - r - 5, w: r * 2 + 10, h: r * 2 + 10 + Double(SB), fn: declencherPouvoir, cle: cle))
    }
    ctx.globalAlpha = 1
    if actif {
        let reste = Math.max(G.croissantT / 3.4, Math.max(G.eclipseT / 4, G.rousseT / 6))
        barre(cx - 10, cy - r - 7, 20, reste, "#9ac4ff")
    }
}
private var _lunesJauge: [Int: Toile] = [:]
private func luneJauge(_ q: Double) -> Toile {
    let n = Int(Math.floor(q * 24))
    if let t = _lunesJauge[n] { return t }
    let t = Toile(26, 26)
    dessinerLune(t, 13, 13, 12, 0.5 * Double(n) / 24, "#f4eed2", "#d8cfa8", "#c9bf95", "#1b1730")
    _lunesJauge[n] = t
    return t
}
