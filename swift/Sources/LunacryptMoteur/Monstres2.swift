import Foundation

// Les quinze ennemis de la grande mise à jour. Chacun pose une question différente au joueur :
// le loup oblige à garder l'œil sur les flancs, l'épouvantail punit l'arrêt, l'acolyte se tue en premier,
// la choriste se contre derrière un bloc, le noyé fait bouger, l'œil fait couper une ligne…

let TYPES_PLUS: [String: TypeEnnemi] = [
    "loup": TypeEnnemi(pv: 27, r: 5, vit: 34, contact: 11, xp: 4, vol: false),
    "feufollet": TypeEnnemi(pv: 18, r: 4, vit: 22, contact: 8, xp: 4, vol: true),
    "acolyte": TypeEnnemi(pv: 28, r: 5, vit: 13, contact: 7, xp: 6, vol: false, distance: true),
    "araignee": TypeEnnemi(pv: 25, r: 5, vit: 46, contact: 9, xp: 4, vol: false),
    "ronceuse": TypeEnnemi(pv: 40, r: 5, vit: 0, contact: 10, xp: 5, vol: false, distance: true),
    "corbeau": TypeEnnemi(pv: 18, r: 5, vit: 38, contact: 10, xp: 4, vol: true),
    "epouvantail": TypeEnnemi(pv: 58, r: 6, vit: 44, contact: 15, xp: 7, vol: false),
    "spore": TypeEnnemi(pv: 24, r: 5, vit: 12, contact: 7, xp: 4, vol: false),
    "masque": TypeEnnemi(pv: 24, r: 5, vit: 18, contact: 8, xp: 5, vol: true, distance: true),
    "danseuse": TypeEnnemi(pv: 30, r: 5, vit: 32, contact: 10, xp: 5, vol: false),
    "choriste": TypeEnnemi(pv: 34, r: 5, vit: 10, contact: 8, xp: 6, vol: false, distance: true),
    "noye": TypeEnnemi(pv: 42, r: 6, vit: 32, contact: 13, xp: 6, vol: false),
    "oeil": TypeEnnemi(pv: 28, r: 5, vit: 14, contact: 8, xp: 6, vol: true, distance: true),
    "comete": TypeEnnemi(pv: 26, r: 5, vit: 62, contact: 12, xp: 5, vol: true),
    "golem": TypeEnnemi(pv: 100, r: 7, vit: 10, contact: 17, xp: 9, vol: false),
]
let NOMS_CHAMPIONS_PLUS: [String: (String, String)] = [
    "loup": ("LOUP ALPHA", "ALPHA WOLF"), "feufollet": ("FEU FOLLET ROYAL", "ROYAL WISP"), "acolyte": ("GRAND ACOLYTE", "HIGH ACOLYTE"),
    "araignee": ("MÈRE ARAIGNÉE", "SPIDER MATRON"), "ronceuse": ("RONCEUSE ANCIENNE", "ELDER BRAMBLE"), "corbeau": ("CORBEAU D'ENCRE", "INK RAVEN"),
    "epouvantail": ("ÉPOUVANTAIL AFFAMÉ", "HUNGRY SCARECROW"), "spore": ("REINE DES SPORES", "SPORE QUEEN"), "masque": ("MASQUE TRAGIQUE", "TRAGIC MASK"),
    "danseuse": ("DANSEUSE ÉTOILE", "PRIMA BALLERINA"), "choriste": ("CHEF DE CHŒUR", "CHOIR MASTER"), "noye": ("NOYÉ GÉANT", "GIANT DROWNED"),
    "oeil": ("ŒIL DU ZÉNITH", "ZENITH EYE"), "comete": ("GRANDE COMÈTE", "GREAT COMET"), "golem": ("GOLEM LUNAIRE", "MOON GOLEM"),
]

/// direction de fuite ou d'approche pour garder ses distances ; renvoie false s'il a heurté un mur
@discardableResult
func garderDistance(_ e: Ennemi, _ dt: Double, _ dx: Double, _ dy: Double, _ d: Double, _ mini: Double, _ maxi: Double) -> Bool {
    var vx = 0.0, vy = 0.0
    if d < mini { vx = -dx / d; vy = -dy / d }
    else if d > maxi { if e.vol { vx = dx / d; vy = dy / d } else { (vx, vy) = directionVers(e) } }
    else {
        if e.sens == 0 { e.sens = Math.random() < 0.5 ? -1 : 1 }
        vx = -dy / d * e.sens; vy = dx / d * e.sens
    }
    if deplacer(e, vx * e.vit * dt, vy * e.vit * dt, e.vol) { e.sens = -(e.sens != 0 ? e.sens : 1); return false }
    return true
}

/// renvoie false si le type n'est pas un nouvel ennemi
func iaMonstre2(_ e: Ennemi, _ dt: Double, _ dx: Double, _ dy: Double, _ d: Double) -> Bool {
    let h = G.heros!, dif = difficulte(), sorte = sorteTir()
    switch e.type {
    case "loup":
        // tourne autour de sa proie, se tasse, bondit
        if e.mode == "vise" {
            e.ang = Math.atan2(dy, dx)
            if e.t > 0.42 { e.mode = "bond"; e.t = 0; e.vx = Math.cos(e.ang) * 150; e.vy = Math.sin(e.ang) * 150; SFX.jouer("loup") }
        } else if e.mode == "bond" {
            if deplacer(e, e.vx * dt, e.vy * dt, false) || e.t > 0.42 { e.mode = "marche"; e.t = Math.random() * 0.7 }
        } else {
            garderDistance(e, dt, dx, dy, d, 34, 58)
            if e.t > 1.9 && d < 85 { e.mode = "vise"; e.t = 0 }
        }
    case "feufollet":
        // ondule vers le héros en laissant des flammes : ne pas rester sur place
        let onde = Math.sin(e.anim * 3) * 0.9
        deplacer(e, (dx / d - dy / d * onde) * e.vit * dt, (dy / d + dx / d * onde) * e.vit * dt, true)
        e.emT += dt
        if e.emT > 0.8 { e.emT = 0; poserZone(e.x, e.y + 4, 5, 1.7, "feu", degE(7)) }
    case "acolyte":
        // reste loin et répare les autres : à vaincre en premier
        garderDistance(e, dt, dx, dy, d, 75, 120)
        if e.aide > 0 { e.aide -= dt; if e.aide <= 0 { e.protege = nil } }
        if e.t > 3 {
            let blesses = G.ennemis.filter { $0 !== e && !$0.mort && $0.apparition <= 0 && $0.pv < $0.pvMax }
            if let z = blesses.min(by: { $0.pv / $0.pvMax < $1.pv / $1.pvMax }) {
                e.t = 0; e.protege = z; e.aide = 0.7
                let soin = Math.round(z.pvMax * (z.boss ? 0.04 : 0.28))
                z.pv = Math.min(z.pvMax, z.pv + soin)
                G.nombres.append(Nombre(x: z.x, y: centreY(z) - 10, t: 0.8, txt: "+" + chaine(soin), col: "#7dff9a"))
                SFX.jouer("soinEnnemi")
            } else if e.t > 4.2 {
                e.t = 0
                eventailE(e.x, e.y - 8, Math.atan2(h.y - 5 - (e.y - 8), dx), 2, 0.3, 50, sorte, degE(9)); SFX.jouer("tirE")
            }
        }
    case "araignee":
        // avance par à-coups ; ses toiles ralentissent
        if e.mode == "pause" {
            if e.t > 0.55 { e.mode = "marche"; e.t = 0; e.n += 1 }
            if e.n >= 2 && e.t > 0.25 {
                e.n = 0
                let a = Math.atan2(h.y - 5 - (e.y - 4), dx)
                tirE(e.x, e.y - 4, a, 88, "toile", degE(6)); let b = G.tirsE[G.tirsE.count - 1]; b.vie = Math.min(1.4, d / 88); b.r = 4
                SFX.jouer("toile")
            }
        } else {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false)
            if e.t > 0.5 { e.mode = "pause"; e.t = 0 }
        }
    case "ronceuse":
        // plantée : ses racines courent sous le sol jusqu'au héros
        if e.t > 2.7 {
            e.t = Math.random() * 0.4
            let n = dif > 0.45 ? 5 : 4, a = Math.atan2(dy, dx)
            for k in 1...n { let q = Double(k) / Double(n); frapper(e.x + Math.cos(a) * d * q, e.y + Math.sin(a) * d * q, 8, 0.55 + Double(k) * 0.13, degE(12), "ronce") }
            if dif > 0.7 { frapper(h.x + h.hvx(0.5), h.y + h.hvy(0.5), 8, 1.1, degE(12), "ronce") }
            SFX.jouer("racines")
        }
    case "corbeau":
        // plane en haut de la salle, annonce sa ligne, plonge à travers tout
        if e.mode == "vise" {
            e.ang = Math.atan2(dy, dx)
            if e.t > 0.62 { e.mode = "plonge"; e.t = 0; e.vx = Math.cos(e.ang) * 200; e.vy = Math.sin(e.ang) * 200; SFX.jouer("corbeau") }
        } else if e.mode == "plonge" {
            if deplacer(e, e.vx * dt, e.vy * dt, true) || e.t > 0.75 { e.mode = "marche"; e.t = Math.random() * 0.6; e.cible = pointHaut() }
        } else {
            if e.cible.x == 0 { e.cible = pointHaut() }
            let cx = e.cible.x - e.x, cy = e.cible.y - e.y, cd = Math.hypot(cx, cy)
            if cd > 3 { deplacer(e, cx / cd * e.vit * dt, cy / cd * e.vit * dt, true) } else { e.cible = pointHaut() }
            if e.t > 2.4 { e.mode = "vise"; e.t = 0 }
        }
    case "epouvantail":
        // un, deux, trois, soleil à l'envers : il ne court que quand le héros s'arrête
        let court = h.immobile > 0.15
        e.ouvert = court ? Math.min(1, e.ouvert + dt * 2.5) : Math.max(0, e.ouvert - dt * 6)
        let v = 6 + (e.vit - 6) * e.ouvert, (vx, vy) = directionVers(e)
        deplacer(e, vx * v * dt, vy * v * dt, false)
        if !court { e.anim -= dt * 0.8 }
    case "spore":
        let (vx, vy) = directionVers(e)
        deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false)
        if e.t > 3.4 { e.t = Math.random() * 0.6; anneauE(e.x, e.y - 5, 6, Math.random() * 6, 34, "spore", degE(9)); SFX.jouer("spore") }
    case "masque":
        // flotte et souffle des notes qui cherchent le héros
        garderDistance(e, dt, dx, dy, d, 60, 105)
        if e.t > 2.8 {
            e.t = Math.random() * 0.5
            for k in 0..<(dif > 0.5 ? 2 : 1) {
                tirE(e.x, e.y - 8, Math.atan2(h.y - 5 - (e.y - 8), dx) + (k == 0 ? -0.5 : 0.5), 52, "note", degE(11))
                let b = G.tirsE[G.tirsE.count - 1]; b.guide = 2.6; b.vie = 4.2; b.r = 3
            }
            SFX.jouer("note")
        }
    case "danseuse":
        // tourne sur elle-même en semant une spirale, puis salue
        if e.mode == "danse" {
            if e.cap == nil { e.cap = Math.random() * 6.28 }
            e.cap! += 1.5 * dt * (e.sens == 0 ? 1 : e.sens)
            if deplacer(e, Math.cos(e.cap!) * e.vit * dt, Math.sin(e.cap!) * e.vit * dt, false) { e.cap! += Math.PI * 0.7 }
            e.emT += dt
            while e.emT > 0.2 {
                e.emT -= 0.2; e.spA += 0.55
                tirE(e.x, e.y - 6, e.spA, 50, "petale", degE(10)); tirE(e.x, e.y - 6, e.spA + Math.PI, 50, "petale", degE(10))
            }
            if e.t > 1.7 { e.mode = "marche"; e.t = Math.random() * 0.4; e.sens = Math.random() < 0.5 ? -1 : 1 }
        } else {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * 12 * dt, vy * 12 * dt, false)
            if e.t > 1.7 { e.mode = "danse"; e.t = 0; e.emT = 0; SFX.jouer("danse") }
        }
    case "choriste":
        // tient sa note : une onde avec un passage (ou un bloc pour s'abriter)
        garderDistance(e, dt, dx, dy, d, 50, 115)
        if e.mode == "vise" {
            if e.t > 0.55 {
                e.mode = "marche"; e.t = Math.random() * 0.5
                let trou = Math.atan2(dy, dx) + (Math.random() < 0.5 ? -1 : 1) * (0.7 + Math.random() * 0.5)
                lancerOnde(e.x, e.y - 6, 62, 170, trou, 0.5, degE(11), "#58e0d0")
                SFX.jouer("onde")
            }
        } else if e.t > 3 { e.mode = "vise"; e.t = 0 }
    case "noye":
        // rampe sous la surface, puis surgit
        if e.mode == "plonge" || e.mode == "marche" {
            e.mode = "plonge"; e.intangible = true; e.plonge = true; e.alpha = 1
            let (vx, vy) = directionVers(e)
            if d > 10 { deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false) }
            if e.t > 2.2 || (e.t > 1 && d < 16) { e.mode = "monte"; e.t = 0; SFX.jouer("bulles") }
        } else if e.mode == "monte" {
            if e.t > 0.65 {
                e.mode = "surface"; e.t = 0; e.intangible = false; e.plonge = false
                anneauE(e.x, e.y - 6, dif > 0.5 ? 8 : 6, Math.random() * 6, 56, "goutte", degE(10))
                SFX.jouer("eau"); for _ in 0..<10 { G.parts.append(Part(x: e.x + (Math.random() - 0.5) * 12, y: e.y, vx: (Math.random() - 0.5) * 50, vy: -40 - Math.random() * 40, t: 0.5, col: "#8ff0e8", g: 170)) }
            }
        } else {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * 11 * dt, vy * 11 * dt, false)
            if e.t > 2.3 { e.mode = "plonge"; e.t = 0; SFX.jouer("eau") }
        }
    case "oeil":
        if e.mode == "vise" {
            if e.t > 1.5 { e.mode = "marche"; e.t = Math.random() * 0.5 }
        } else {
            garderDistance(e, dt, dx, dy, d, 55, 110)
            if e.t > 2.6 { e.mode = "vise"; e.t = 0; lancerRayon(e, e.x, centreY(e), Math.atan2(h.y - 5 - centreY(e), dx), 0.95, 0.45, degE(14), suivi: 2.2); SFX.jouer("vise") }
        }
    case "comete":
        // rebondit sans fin, laisse des braises
        if e.vx == 0 && e.vy == 0 { let a = Math.PI / 4 + Math.floor(Math.random() * 4) * Math.PI / 2 + (Math.random() - 0.5) * 0.5; e.vx = Math.cos(a) * e.vit; e.vy = Math.sin(a) * e.vit }
        let mx = e.vx * dt, my = e.vy * dt
        if bloque(e.x + mx, e.y, e.r, false) { e.vx = -e.vx } else { e.x += mx }
        if bloque(e.x, e.y + my, e.r, false) || e.y + my < 8 { e.vy = -e.vy } else { e.y += my }
        e.emT += dt
        if e.emT > 0.42 { e.emT = 0; poserZone(e.x, e.y + 3, 4, 0.9, "feu", degE(7)) }
    case "golem":
        if e.mode == "leve" {
            if e.t > 0.8 {
                e.mode = "marche"; e.t = Math.random() * 0.5
                lancerOnde(e.x, e.y, 74, dif > 0.5 ? 120 : 85, Math.atan2(dy, dx) + 1.2, 0.45, degE(12), "#b9a0ff")
            }
        } else {
            let (vx, vy) = directionVers(e)
            deplacer(e, vx * e.vit * dt, vy * e.vit * dt, false)
            if e.t > 3 || (e.t > 1.6 && d < 34) { e.mode = "leve"; e.t = 0; frapper(e.x, e.y + 2, e.champion ? 32 : 24, 0.8, degE(16), "poing") }
        }
    default:
        return false
    }
    return true
}

extension Heros {
    /// déplacement prévu dans s secondes (pour viser là où il va)
    func hvx(_ s: Double) -> Double { bouge ? allureX * vit * s : 0 }
    func hvy(_ s: Double) -> Double { bouge ? allureY * vit * s : 0 }
}

/// ce que laisse un nouvel ennemi vaincu
func mortMonstre2(_ e: Ennemi) {
    switch e.type {
    case "spore": poserZone(e.x, e.y, e.champion ? 28 : 15, 3.2, "spore", degE(9)); SFX.jouer("spore")
    case "comete": poserZone(e.x, e.y, 10, 1.5, "feu", degE(8))
    case "golem": if e.champion { lancerOnde(e.x, e.y, 60, 150, Math.random() * 6, 0.6, degE(12), "#b9a0ff") }
    default: break
    }
}

let COULEURS_MORT_PLUS: [String: String] = [
    "loup": "#8a90b0", "feufollet": "#7fe0ff", "acolyte": "#a06aff", "araignee": "#b8b0c8", "ronceuse": "#6fae4a", "corbeau": "#3a3a5a", "epouvantail": "#d9b45a",
    "spore": "#c87ae0", "masque": "#f4e8d0", "danseuse": "#ffb0d0", "choriste": "#58e0d0", "noye": "#6ac0b8", "oeil": "#f4eed2", "comete": "#ffb347", "golem": "#b0b4d8",
    "dame": "#ff5fa2", "diva": "#58e0d0", "lune": "#f4eed2",
]
let SONS_MORT_PLUS: [String: String] = [
    "loup": "mortLoup", "feufollet": "mortFantome", "acolyte": "mortFantome", "araignee": "mortChauve", "ronceuse": "ronce", "corbeau": "mortChauve", "epouvantail": "mortSquelette",
    "spore": "spore", "masque": "mortChevalier", "danseuse": "mortChauve", "choriste": "mortFantome", "noye": "eau", "oeil": "mortFantome", "comete": "explosion", "golem": "mortChevalier",
]

// ------------------------------------------------------------------ élites : un pouvoir en plus, visible à la couleur du contour
struct Affixe { let id, nom, nomEn, col: String }
let AFFIXES: [Affixe] = [
    Affixe(id: "", nom: "", nomEn: "", col: "#ffd27a"),
    Affixe(id: "vif", nom: "VIF", nomEn: "SWIFT", col: "#6ad0ff"),
    Affixe(id: "explosif", nom: "EXPLOSIF", nomEn: "VOLATILE", col: "#ff7a2a"),
    Affixe(id: "garde", nom: "CUIRASSÉ", nomEn: "ARMORED", col: "#d8dcec"),
    Affixe(id: "givre", nom: "GLACÉ", nomEn: "FROZEN", col: "#bfe8ff"),
    Affixe(id: "sangsue", nom: "SANGSUE", nomEn: "LEECH", col: "#ff4a6a"),
]
func affixeDe(_ e: Ennemi) -> Affixe { AFFIXES.first { $0.id == e.affixe } ?? AFFIXES[0] }
func donnerAffixe(_ e: Ennemi, _ r: () -> Double) {
    let a = AFFIXES[Int(Math.floor(r() * Double(AFFIXES.count)))]
    e.affixe = a.id
    if a.id == "garde" { e.garde = 4 }
}
func mortElite(_ e: Ennemi) {
    if e.affixe == "explosif" { attaquant = e.type; frapper(e.x, e.y, 20, 0.7, degE(14), "meteore") }
    if e.affixe == "givre" { poserZone(e.x, e.y, 20, 3, "glace", 0) }
}

// ------------------------------------------------------------------ dessin
/// sprite d'un nouvel ennemi (ou d'un nouveau boss), avec sa 2e image d'animation
func sprite2(_ e: Ennemi) -> Sprite? {
    var nom = e.type
    if e.type == "noye" && e.plonge { nom = "noyeEau" }
    let vite = e.type == "corbeau" || e.type == "feufollet" ? 8.0 : (e.type == "danseuse" && e.mode == "danse" ? 10.0 : 4.0)
    let deux = Int(Math.floor(e.anim * vite)) % 2 != 0
    if deux, let s = SP[nom + "2"] { return s }
    return SP[nom]
}
/// détails par ennemi : lien de l'acolyte, visée du corbeau, bulles du noyé
func dessinerDetail2(_ e: Ennemi) {
    if e.type == "acolyte", let z = e.protege, !z.mort, e.aide > 0 { lignePix(OX + e.x, OY + centreY(e), OX + z.x, OY + centreY(z), "#7dff9a", Math.min(1, e.aide * 2)) }
    if e.type == "corbeau" && e.mode == "vise" {
        ctx.fillStyle = "#ff5fa2"
        ctx.globalAlpha = 0.45 + 0.4 * Math.sin(G.t * 26)
        var k = 6.0
        while k < 130 { ctx.fillRect(Math.round(OX + e.x + Math.cos(e.ang) * k), Math.round(OY + e.y - 3 + Math.sin(e.ang) * k), 1, 1); k += 4 }
        ctx.globalAlpha = 1
    }
    if e.type == "loup" && e.mode == "vise" { texte(ctx, "!", OX + e.x, OY + e.y - 24, "#ff5a5a", 1, "c") }
    if e.type == "choriste" && e.mode == "vise" { poserDisque(OX + e.x, OY + centreY(e), 6 + e.t * 10, "#58e0d0", 0.5, 5 + e.t * 10) }
    if e.type == "noye" && e.mode == "monte" { poserDisque(OX + e.x, OY + e.y, 10, "#58e0d0", 0.3 + 0.3 * Math.sin(G.t * 20), 8.6) }
    if e.garde > 0 && e.elite { poserDisque(OX + e.x, OY + centreY(e), e.r + 6, "#d8dcec", 0.55, e.r + 4.8) }
}
