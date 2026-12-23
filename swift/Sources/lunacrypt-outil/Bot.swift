import Foundation
@testable import LunacryptMoteur

// Joueur automatique : il voit les tirs, les cercles, les ondes et les rayons, s'écarte, s'arrête pour attaquer,
// et joue la partie entière (dons, colporteur, pactes, sanctuaires, pouvoir de lune).
// reflexe = images entre deux décisions ; attention = part des dangers qu'il remarque à chaque décision.

struct Profil { var reflexe = 9, attention = 0.88 }

/// case suivante vers le but (parcours en largeur sur les cases où l'on marche ; les ronces seulement en dernier recours)
func chemin(_ but: (Int, Int)) -> (Int, Int)? {
    let h = G.heros!
    let sx = max(0, min(AW - 1, Int(h.x / Double(TUILE)))), sy = max(0, min(AH - 1, Int(h.y / Double(TUILE))))
    for ronces in [false, true] {
        var prec = [Int](repeating: -2, count: AW * AH), file = [sy * AW + sx], q = 0
        prec[sy * AW + sx] = -1
        while q < file.count {
            let k = file[q]; q += 1
            let x = k % AW, y = k / AW
            if x == but.0 && y == but.1 {
                var c = k, suivant = k
                while prec[c] >= 0 { suivant = c; c = prec[c] }
                return (suivant % AW, suivant / AW)
            }
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                let nx = x + dx, ny = y + dy
                if nx < 0 || ny < 0 || nx >= AW || ny >= AH || prec[ny * AW + nx] != -2 { continue }
                let c = caseGrille(nx, ny)
                if !marchable(c) || (c == "r" && !ronces) { continue }
                prec[ny * AW + nx] = k; file.append(ny * AW + nx)
            }
        }
    }
    return nil
}

/// danger d'un point dans t secondes ; vus : masque des dangers remarqués
func dangerEn(_ x: Double, _ y: Double, _ t: Double, _ vu: (Int) -> Bool) -> Double {
    let h = G.heros!
    var s = 0.0, i = 0
    let lent = tempsEnnemis(), te = t * lent
    for b in G.tirsE {
        i += 1
        if b.vie <= 0 || !vu(i) { continue }
        let d = Math.hypot(b.x + b.vx * te - x, b.y + b.vy * te - (y - 5)), m = b.r + 4
        if d < m { s += b.sorte == "toile" ? 3 : 10 } else if d < m + 6 { s += 2.5 * (1 - (d - m) / 6) }
    }
    for e in G.ennemis {
        i += 1
        if e.mort || e.plonge || e.alpha < 0.5 || e.apparition > 0.5 { continue }
        let d = Math.hypot(e.x - x, e.y - y), m = e.r + h.r + 2 + Math.min(14, e.vit * te * 0.7)
        if d < m { s += 9 } else if d < m + 12 { s += 2 * (1 - (d - m) / 12) }
    }
    for z in G.zones where !z.ami && te < z.t {
        i += 1
        if vu(i) && Math.hypot(z.x - x, z.y - y) < z.r + 3 { s += z.sorte == "toile" || z.sorte == "glace" ? 0.8 : 6 }
    }
    for f in G.frappes where !f.fait {
        i += 1
        if !vu(i) || Math.hypot(f.x - x, f.y - y) > f.r + 4 { continue }
        s += Math.abs(te - f.t) < 0.15 ? 11 : (te < f.t ? 1.6 : 0)
    }
    for p in G.pieges where !p.fait {
        i += 1
        if vu(i) && Math.hypot(p.x - x, p.y - y) < p.r + 4 { s += 3 }
    }
    for r in G.rayons {
        i += 1
        if !vu(i) || distanceRayon(x, y - 5, r.x, r.y, r.a, r.l) > 8 { continue }
        s += te >= r.attente - 0.1 && te < r.attente + r.duree ? 10 : 2
    }
    for o in G.ondes where !o.fait {
        i += 1
        if !vu(i) { continue }
        let dx = x - o.x, dy = y - 4 - o.y, d = Math.hypot(dx, dy)
        if Math.abs(d - (o.r + o.v * te)) > 7 || o.r + o.v * te > o.rMax { continue }
        if o.large > 0 && Math.abs(ecartAngle(Math.atan2(dy, dx), o.trou)) < o.large * 0.85 { continue }
        if !vueDegagee(o.x, o.y, x, y - 4) { continue }
        s += 8
    }
    let c = caseGrille(Int(x / Double(TUILE)), Int(y / Double(TUILE)))
    if c == "r" { s += 7 } else if c == "e" { s += 0.35 } else if c == "*" { s -= 0.25 }
    return s
}

final class Joueur {
    var profil = Profil()
    var dir = (0.0, 0.0), dans = 0, graine = 1
    var visite = -1
    /// secondes sans avoir blessé personne : il s'approche, puis change franchement de place
    var ennui = 0.0, pvVus = -1.0
    func viser(_ x: Double, _ y: Double) { inp.actif = true; inp.ox = 0; inp.oy = 0; inp.x = x; inp.y = y }

    func decider() {
        let h = G.heros!
        graine &+= 7919
        let g = graine, att = profil.attention
        let vu: (Int) -> Bool = { i in Double((i &* 2654435 &+ g) & 1023) / 1023 < att }
        let cibles = G.ennemis.filter { !$0.mort && $0.apparition <= 0 && !$0.plonge && $0.alpha >= 0.5 }
        let A = armeDe(h.arme), faux = A.portee < 1000
        // case vers l'ennemi le plus proche, si on ne peut pas tirer d'ici
        var vers: (Double, Double)? = nil
        let proche = cibles.min { Math.hypot($0.x - h.x, $0.y - h.y) < Math.hypot($1.x - h.x, $1.y - h.y) }
        func tirable(_ x: Double, _ y: Double) -> Bool {
            for e in cibles {
                let d = Math.hypot(e.x - x, centreY(e) - (y - 5))
                if d > A.portee + e.r - 3 { continue }
                if A.traverse || h.s.rebond > 2 || vueDegagee(x, y - 5, e.x, centreY(e)) { return true }
            }
            return false
        }
        let ici = tirable(h.x, h.y)
        if !ici || ennui > 12, let p = proche, let c = chemin((max(0, min(AW - 1, Int(p.x / Double(TUILE)))), max(0, min(AH - 1, Int(p.y / Double(TUILE)))))) {
            vers = (Double(c.0 * TUILE + 5) - h.x, Double(c.1 * TUILE + 5) - h.y)
        }
        if ennui > 17 { let a = Double((graine / 7919 / 12) % 8) * Math.PI / 4; vers = (Math.cos(a) * 20, Math.sin(a) * 20) }
        var mieux = -1e9, choix = (0.0, 0.0)
        for k in 0..<9 {
            let dx = k == 0 ? 0.0 : Math.cos(Double(k) * Math.PI / 4), dy = k == 0 ? 0.0 : Math.sin(Double(k) * Math.PI / 4)
            let x0 = h.x, y0 = h.y
            var s = 0.0, x = x0, y = y0
            for j in 1...9 {
                if k > 0 { _ = deplacer(h, dx * h.vit * 0.06, dy * h.vit * 0.06, false, true); x = h.x; y = h.y }
                let t = Double(j) * 0.06
                s -= dangerEn(x, y, t, vu) * (1.25 - t)
            }
            h.x = x0; h.y = y0
            if k > 0 && Math.hypot(x - x0, y - y0) < 6 { s -= 4 }       // bloqué par un mur
            // rester sur place attaque (l'impatience le fait tenter sa chance) ; bouger ne sert qu'à éviter ou à se placer
            if k == 0 { s += ici ? 3 + Math.min(7, Math.max(0, ennui - 3)) : -1 } else { s += tirable(x, y) ? (ici ? 0.4 : 1.8) : 0 }
            if let v = vers, k > 0 { let l = Math.max(1, Math.hypot(v.0, v.1)); s += (ennui > 12 ? 4 : 2.2) * (v.0 * dx + v.1 * dy) / l }
            // garder ses distances, éviter les coins
            if let p = proche { let d = Math.hypot(p.x - x, p.y - y), voulu = ennui > 12 ? 20.0 : (faux ? 34.0 + p.r : 62); if d < voulu { s -= (voulu - d) * 0.045 } }
            let bord = Math.min(Math.min(x, Double(ARW) - x), Math.min(y, Double(ARH) - y)); if bord < 16 { s -= (16 - bord) * 0.07 }
            if k > 0 && dx * dir.0 + dy * dir.1 > 0.7 { s += 0.35 }      // garde son élan
            if s > mieux { mieux = s; choix = (dx, dy) }
        }
        dir = choix
    }

    func marcher(_ x: Double, _ y: Double) {
        let h = G.heros!
        if let c = chemin((max(0, min(AW - 1, Int(x / Double(TUILE)))), max(0, min(AH - 1, Int(y / Double(TUILE)))))) {
            var cx = Double(c.0 * TUILE + 5), cy = Double(c.1 * TUILE + 5)
            if Math.hypot(x - h.x, y - h.y) < 14 { cx = x; cy = y }
            viser(cx - h.x, cy - h.y)
        } else { viser(x - h.x, y - h.y) }
    }

    /// une image de jeu
    func jouer() {
        let h = G.heros!, p = G.partie!
        if G.nettoyee && (G.ames.isEmpty || G.porteT >= 1) {
            if let s = G.sanctuaire, !s.pris { marcher(Double(ARW) / 2, autelY()); return }
            if let s = G.special, !s.pris, visite != p.salle { marcher(s.x, s.y); if !s.loin { visite = p.salle }; return }
            if h.y < Double(TUILE) * 1.2 && Math.abs(h.x - 75) < 4 { viser(75 - h.x, -20); return }
            marcher(75, 5); return
        }
        if G.nettoyee { inp.actif = false; return }
        if p.jaugePrete && !p.tuto && (G.ennemis.contains { $0.boss || $0.elite || $0.champion } || G.ennemis.count >= 4 || h.pv < h.pvMax * 0.4) { declencherPouvoir() }
        let pvs = G.ennemis.reduce(0) { $0 + $1.pv }
        if pvs != pvVus { if pvs < pvVus { ennui = Math.max(0, ennui - 1.5) }; pvVus = pvs }
        ennui += 1.0 / 60
        if ennui > 20 { ennui = 7 }
        dans -= 1
        if dans <= 0 { dans = profil.reflexe; decider() }
        if dir.0 == 0 && dir.1 == 0 { inp.actif = false } else { viser(dir.0 * 10, dir.1 * 10) }
    }

    /// un choix raisonnable : une fusion si elle se présente, sinon une fois sur deux le don le plus rare, sinon au hasard
    func don() -> Don {
        if let f = G.offres.first(where: { $0.rare == 3 }) { return f }
        if G.offres.contains(where: { $0.id == "soin" }) && G.heros.pv < G.heros.pvMax * 0.5 { return G.offres.first { $0.id == "soin" }! }
        if Math.random() < 0.5 { return G.offres.max { $0.rare < $1.rare }! }
        return G.offres[Int(Math.floor(Math.random() * Double(G.offres.count)))]
    }
    func boutique() {
        let h = G.heros!
        for id in h.pv < h.pvMax * 0.55 ? ["fiole", "don", "vie"] : ["don", "vie", "lune"] {
            guard let a = ARTICLES.first(where: { $0.id == id }), !G.special!.achetes.contains(id), G.partie!.ames >= prixArticle(a) else { continue }
            acheterArticle(a, ""); if G.scene != "boutique" { return }
        }
        G.scene = "jeu"
    }
}

struct Resultat {
    var ch = 0, victoire = false, salle = 0, niveau = 0, duree = 0.0, tueur = "", ames = 0, bloque = false
    var dons: [String] = [], degats: [String: Double] = [:], pvSalle: [Int] = [], diag = "", secondes: [Int] = []
}
/// la salle en texte, pour comprendre un blocage
func decrire() -> String {
    let h = G.heros!
    var l = G.grille!.map { String($0) }
    func poser(_ x: Double, _ y: Double, _ c: Character) {
        let tx = max(0, min(AW - 1, Int(x / Double(TUILE)))), ty = max(0, min(AH - 1, Int(y / Double(TUILE))))
        var a = Array(l[ty]); a[tx] = c; l[ty] = String(a)
    }
    for (i, e) in G.ennemis.enumerated() { poser(e.x, e.y, Character(String(i % 10))) }
    poser(h.x, h.y, "H")
    let qui = G.ennemis.enumerated().map { "\($0):\($1.type)\($1.affixe.isEmpty ? "" : "/" + $1.affixe) \($1.mode) x\(Int($1.x)) y\(Int($1.y)) pv\(Int($1.pv))/\(Int($1.pvMax)) a\($1.alpha) app\($1.apparition) pl\($1.plonge) g\($1.garde)" }
    return "scène \(G.scene) type \(G.typeSalle) vagues \(G.vagues) nettoyée \(G.nettoyee) apparus \(G.apparus) âmes \(G.ames.count) arme \(h.arme) x\(Int(h.x)) y\(Int(h.y)) tirs \(G.tirs.count) | " + qui.joined(separator: " ; ") + " | " + l.joined(separator: "/")
}
/// joue la partie en cours jusqu'au bout, sans dessiner
func jouerPartie(_ profil: Profil, _ limite: Double = 2400) -> Resultat {
    let j = Joueur(); j.profil = profil
    let dt = 1.0 / 60
    var n = 0, salle = -1, depuis = 0
    var r = Resultat(); r.ch = G.partie!.ch
    let p = G.partie!
    let max = Int(limite * 60)
    while n < max && G.scene != "fin" && G.partie != nil {
        n += 1
        switch G.scene {
        case "don": choisirDon(j.don()); continue
        case "sanctuaire":
            let h = G.heros!
            choisirSanctuaire(OFFRES_SANCTUAIRE[h.pv < h.pvMax * 0.5 ? 0 : 1]); continue
        case "boutique": j.boutique(); continue
        case "pacte":
            if let id = G.special?.pactes.first, G.heros.pv > G.heros.pvMax * 0.6, Math.random() < 0.6 { signerPacte(PACTES.first { $0.id == id }!) } else { G.scene = "jeu" }
            continue
        case "dialogue": finDialogue(); continue
        case "pause": G.scene = "jeu"
        case "jeu": break
        default: G.scene = "jeu"
        }
        if p.salle != salle { if salle >= 0 { r.secondes.append((n - depuis) / 60) }; salle = p.salle; depuis = n; r.pvSalle.append(Int(100 * G.heros.pv / Swift.max(1, G.heros.pvMax))) }
        if n - depuis > 60 * 200 { r.bloque = true; r.diag = decrire(); break }      // 4 minutes dans la même salle : quelque chose coince
        j.jouer()
        G.t += dt
        if G.scene != G.scenePrec { G.scenePrec = G.scene; G.sceneT = 0 }
        G.sceneT += dt
        majMinuteries()
        maj(dt)
    }
    inp.actif = false
    r.victoire = G.fin?.victoire ?? false
    r.salle = p.salle + 1; r.niveau = p.niveau; r.duree = p.duree; r.tueur = r.victoire ? "" : p.tueur; r.ames = p.ames
    r.secondes.append((n - depuis) / 60)
    r.dons = p.donsOrdre; r.degats = p.degatsPar
    return r
}
func json(_ r: Resultat, _ plus: [String: Any] = [:]) -> String {
    var d: [String: Any] = ["ch": r.ch, "victoire": r.victoire, "salle": r.salle, "niveau": r.niveau, "duree": Int(r.duree), "tueur": r.tueur, "ames": r.ames, "bloque": r.bloque,
                            "dons": r.dons, "degats": r.degats.mapValues { Int($0) }, "pv": r.pvSalle, "secondes": r.secondes, "diag": r.diag]
    for (k, v) in plus { d[k] = v }
    let data = (try? JSONSerialization.data(withJSONObject: d, options: [.sortedKeys])) ?? Data()
    return String(data: data, encoding: .utf8) ?? "{}"
}

/// talents plausibles d'un joueur qui arrive dans ce monde
func talentsMonde(_ ch: Int) -> [String: Int] {
    let part = [0.0, 0.18, 0.3, 0.45, 0.58, 0.7][ch]
    var t: [String: Int] = [:]
    for x in TALENTS { let n = Int(Math.round(Double(x.max) * part)); if n > 0 { t[x.id] = n } }
    return t
}
