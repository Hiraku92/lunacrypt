import Foundation

// Attaques partagées par les nouveaux ennemis, les nouveaux boss et certains dons :
// zones au sol, ondes qui s'élargissent, rayons, frappes annoncées par un cercle.
// Règle du jeu : tout ce qui blesse le héros est annoncé avant (cercle, ligne, onde visible), et un bloc protège des ondes et des rayons.

/// qui attaque en ce moment (« qui a eu le dernier mot » à la fin d'une partie, et mesures d'équilibrage)
var attaquant = ""

// ------------------------------------------------------------------ création
func poserZone(_ x: Double, _ y: Double, _ r: Double, _ duree: Double, _ sorte: String, _ deg: Double, ami: Bool = false) {
    if G.zones.count > 80 { G.zones.removeFirst() }
    G.zones.append(Zone(x: x, y: y, r: r, t: duree, t0: duree, sorte: sorte, deg: deg, ami: ami, source: attaquant))
}
/// onde circulaire ; trou = direction du passage, large = demi-ouverture (0 : pas de passage, il faut un bloc)
func lancerOnde(_ x: Double, _ y: Double, _ v: Double, _ rMax: Double, _ trou: Double, _ large: Double, _ deg: Double, _ col: String) {
    G.ondes.append(Onde(x: x, y: y, r: 6, v: v, rMax: rMax, trou: trou, large: large, deg: deg, col: col, source: attaquant))
}
/// rayon : la ligne suit le héros (suivi en rad/s), se fige 0,25 s, puis brûle pendant duree (en tournant de va rad/s)
func lancerRayon(_ e: Ennemi?, _ x: Double, _ y: Double, _ a: Double, _ attente: Double, _ duree: Double, _ deg: Double, va: Double = 0, suivi: Double = 0) {
    G.rayons.append(Rayon(x: x, y: y, a: a, attente: attente, duree: duree, deg: deg, va: va, suivi: suivi, de: e, source: attaquant))
}
func frapper(_ x: Double, _ y: Double, _ r: Double, _ delai: Double, _ deg: Double, _ sorte: String) {
    let px = Math.max(4, Math.min(Double(ARW) - 4, x)), py = Math.max(6, Math.min(Double(ARH) - 4, y))
    G.frappes.append(Frappe(x: px, y: py, r: r, t: delai, t0: delai, deg: deg, sorte: sorte, source: attaquant))
}

func ecartAngle(_ a: Double, _ b: Double) -> Double {
    var d = (a - b).truncatingRemainder(dividingBy: 2 * Math.PI)
    if d > Math.PI { d -= 2 * Math.PI }
    if d < -Math.PI { d += 2 * Math.PI }
    return d
}
/// longueur d'un rayon jusqu'au premier bloc ou au bord
func porteeRayon(_ x: Double, _ y: Double, _ a: Double) -> Double {
    var l = 4.0
    let cx = Math.cos(a), cy = Math.sin(a)
    while l < 420 && !solideTir(x + cx * l, y + cy * l) { l += 3 }
    return l
}
/// distance d'un point au segment partant de (x, y) dans la direction a
func distanceRayon(_ px: Double, _ py: Double, _ x: Double, _ y: Double, _ a: Double, _ l: Double) -> Double {
    let dx = px - x, dy = py - y, k = Math.max(0, Math.min(l, dx * Math.cos(a) + dy * Math.sin(a)))
    return Math.hypot(dx - Math.cos(a) * k, dy - Math.sin(a) * k)
}

// ------------------------------------------------------------------ mise à jour
/// dt : temps du héros (zones amies), dtE : temps des ennemis (ralenti par l'éclipse).
/// Boucles « while » : une mort ou un changement de phase peut vider ces listes en cours de route.
func majAttaques(_ dt: Double, _ dtE: Double) {
    let h = G.heros!
    h.lent = Math.max(0, h.lent - dt)
    // zones
    var i = -1
    while i + 1 < G.zones.count {
        i += 1
        G.zones[i].t -= G.zones[i].ami ? dt : dtE
        let z = G.zones[i]
        if z.t <= 0 { continue }
        if z.ami {
            for e in G.ennemis where !e.mort && e.apparition <= 0 && !e.intangible && Math.hypot(e.x - z.x, e.y - z.y) < z.r + e.r * 0.6 {
                dot(e, z.deg * dt, z.sorte == "brasier" ? "#ffb347" : "#bfe0ff", dt)
            }
            continue
        }
        if Math.hypot(h.x - z.x, h.y - z.y) > z.r + 1 { continue }
        if z.sorte == "toile" || z.sorte == "glace" { h.lent = 0.25 }
        else if z.t0 - z.t > 0.25 { blesserHeros(z.deg, z.source) }
    }
    G.zones.removeAll { $0.t <= 0 }
    // ondes
    i = -1
    while i + 1 < G.ondes.count {
        i += 1
        G.ondes[i].r += G.ondes[i].v * dtE
        let o = G.ondes[i]
        if o.fait { continue }
        let dx = h.x - o.x, dy = h.y - 4 - o.y, d = Math.hypot(dx, dy)
        if Math.abs(d - o.r) > 4.5 { continue }
        if o.large > 0 && Math.abs(ecartAngle(Math.atan2(dy, dx), o.trou)) < o.large { continue }
        if !vueDegagee(o.x, o.y, h.x, h.y - 4) { continue }
        if blesserHeros(o.deg, o.source) && i < G.ondes.count { G.ondes[i].fait = true }
    }
    G.ondes.removeAll { $0.r > $0.rMax }
    // rayons
    var ir = 0
    while ir < G.rayons.count {
        defer { ir += 1 }
        if let e = G.rayons[ir].de {
            if e.mort { G.rayons[ir].duree = -1; continue }
            G.rayons[ir].x = e.x; G.rayons[ir].y = centreY(e)
        }
        if G.rayons[ir].attente > 0 {
            G.rayons[ir].attente -= dtE
            let r = G.rayons[ir]
            if r.suivi > 0 && r.attente > 0.25 {
                let but = Math.atan2(h.y - 5 - r.y, h.x - r.x), da = ecartAngle(but, r.a)
                G.rayons[ir].a += Math.max(-r.suivi * dtE, Math.min(r.suivi * dtE, da))
            }
            if G.rayons[ir].attente <= 0 { SFX.jouer("rayon"); G.secousse = Math.max(G.secousse, 0.12) }
        } else {
            G.rayons[ir].duree -= dtE
            G.rayons[ir].a += G.rayons[ir].va * dtE
            let r = G.rayons[ir]
            if r.duree > 0 && distanceRayon(h.x, h.y - 5, r.x, r.y, r.a, r.l) < 5.5 { blesserHeros(r.deg, r.source) }
            if ir >= G.rayons.count { break }
        }
        G.rayons[ir].l = porteeRayon(G.rayons[ir].x, G.rayons[ir].y, G.rayons[ir].a)
    }
    G.rayons.removeAll { $0.attente <= 0 && $0.duree <= 0 }
    // frappes
    i = -1
    while i + 1 < G.frappes.count {
        i += 1
        G.frappes[i].t -= dtE
        let f = G.frappes[i]
        if f.t > 0 || f.fait { continue }
        G.frappes[i].fait = true
        attaquant = f.source
        switch f.sorte {
        case "meteore":
            SFX.jouer("explosion"); G.secousse = Math.max(G.secousse, 0.2)
            etincelles(f.x, f.y, "#ffe08a", 10, 70)
            poserZone(f.x, f.y, f.r * 0.7, 1.6, "feu", degE(7))
        case "poing":
            SFX.jouer("poing"); G.secousse = Math.max(G.secousse, 0.25)
            etincelles(f.x, f.y, "#cfd6f0", 10, 60)
        case "projecteur":
            SFX.jouer("rayon"); etincelles(f.x, f.y - 4, "#fff6c8", 8, 40)
        default:
            SFX.jouer("ronce")
            for _ in 0..<6 { G.parts.append(Part(x: f.x + (Math.random() - 0.5) * f.r, y: f.y, vx: (Math.random() - 0.5) * 30, vy: -30 - Math.random() * 40, t: 0.45, col: Math.random() < 0.6 ? "#5a8a3a" : "#ff5fa2", g: 150)) }
        }
        if Math.hypot(h.x - f.x, h.y - f.y) < f.r + 2 { blesserHeros(f.deg, f.source) }
    }
    G.frappes.removeAll { $0.t < -0.4 }
}

// ------------------------------------------------------------------ dessin
private var disques: [String: Toile] = [:]
/// disque ou anneau en cache (évite de redessiner pixel par pixel à chaque image)
func disque(_ r0: Double, _ col: String, _ trou: Double = -1) -> Toile {
    let r = Math.max(1, Math.round(r0))
    let cle = col + String(Int(r)) + "/" + String(Int(trou * 2))
    if let t = disques[cle] { return t }
    if disques.count > 700 { disques.removeAll() }
    let t = creerDisque(r, col, 1, trou)
    disques[cle] = t
    return t
}
func poserDisque(_ x: Double, _ y: Double, _ r: Double, _ col: String, _ a: Double, _ trou: Double = -1) {
    if a <= 0 || r < 1 { return }
    let d = disque(r, col, trou)
    ctx.globalAlpha = Math.min(1, a)
    ctx.drawImage(d, Math.round(x - Double(d.width) / 2), Math.round(y - Double(d.height) / 2))
    ctx.globalAlpha = 1
}

/// sous les personnages : zones, ondes, cercles d'annonce
func dessinerAttaquesSol() {
    for (n, z) in G.zones.enumerated() {
        let x = OX + z.x, y = OY + z.y, fin = Math.min(1, z.t * 3) * Math.min(1, (z.t0 - z.t) * 6 + 0.2)
        switch z.sorte {
        case "feu", "brasier":
            poserDisque(x, y, z.r, "#ff5a2a", 0.22 * fin)
            poserDisque(x, y, z.r * 0.6, "#ffb347", 0.25 * fin)
            let nf = Math.max(2, Math.round(z.r / 3))
            ctx.globalAlpha = 0.85 * fin
            for k in 0..<Int(nf) {
                let a = Double(k) * 2.4 + Double(n), rr = z.r * 0.7 * Math.sqrt(Double(k + 1) / nf)
                let hh = 2 + Math.floor((Math.sin(G.t * 14 + Double(k * 3 + n)) + 1) * 1.6)
                let fx = Math.round(x + Math.cos(a) * rr), fy = Math.round(y + Math.sin(a) * rr * 0.8)
                ctx.fillStyle = "#ff7a2a"; ctx.fillRect(fx - 1, fy - hh + 1, 3, hh)
                ctx.fillStyle = "#ffe08a"; ctx.fillRect(fx, fy - hh, 1, hh)
            }
            ctx.globalAlpha = 1
        case "feuLune":
            poserDisque(x, y, z.r, "#7fb4ff", 0.24 * fin)
            ctx.globalAlpha = 0.9 * fin
            for k in 0..<3 {
                let hh = 2 + Math.floor((Math.sin(G.t * 12 + Double(k * 2 + n)) + 1) * 1.4)
                let fx = Math.round(x + Double(k - 1) * z.r * 0.5)
                ctx.fillStyle = "#7fb4ff"; ctx.fillRect(fx - 1, Math.round(y) - hh + 1, 2, hh)
                ctx.fillStyle = "#ffffff"; ctx.fillRect(fx, Math.round(y) - hh, 1, 2)
            }
            ctx.globalAlpha = 1
        case "spore":
            for k in 0..<5 {
                let a = Double(k) * 1.26 + G.t * 0.5 + Double(n), rr = z.r * 0.5
                poserDisque(x + Math.cos(a) * rr, y + Math.sin(a) * rr, z.r * 0.55, k % 2 == 0 ? "#b86ad0" : "#7a3a9a", 0.2 * fin)
            }
        case "toile":
            ctx.globalAlpha = 0.75 * fin
            let s = SP["toile"]
            if let s = s { ctx.drawImage(s.n, Math.round(x - Double(s.w) / 2), Math.round(y - Double(s.h) / 2)) }
            ctx.globalAlpha = 1
            poserDisque(x, y, z.r, "#e8e4f4", 0.16 * fin)
            poserDisque(x, y, z.r, "#ffffff", 0.35 * fin, z.r - 1.2)
        case "glace":
            poserDisque(x, y, z.r, "#bfe8ff", 0.25 * fin)
            poserDisque(x, y, z.r, "#ffffff", 0.4 * fin, z.r - 1.2)
        default:   // ronces poussées pendant un combat
            poserDisque(x, y, z.r, "#1c3a1c", 0.4 * fin)
            ctx.globalAlpha = fin
            for k in 0..<4 { dessinerRonce(x + Double(k % 2 * 6 - 3), y + Double(k / 2 * 6 - 3), k + n) }
            ctx.globalAlpha = 1
        }
    }
    for f in G.frappes where f.t > 0 {
        let x = OX + f.x, y = OY + f.y, k = 1 - f.t / f.t0
        let col = f.sorte == "meteore" ? "#ffb347" : (f.sorte == "poing" ? "#9a7bff" : (f.sorte == "projecteur" ? "#fff0a8" : "#ff5fa2"))
        poserDisque(x, y, f.r, col, 0.1 + 0.25 * k)
        poserDisque(x, y, Math.max(2, f.r * k), col, 0.25)
        poserDisque(x, y, f.r, k > 0.7 && Int(Math.floor(G.t * 16)) % 2 != 0 ? "#ffffff" : col, 0.75, f.r - 1.2)
    }
    for o in G.ondes {
        let fin = Math.min(1, (o.rMax - o.r) / 20), pas = 1.6 / Math.max(6, o.r)
        var a = 0.0
        ctx.globalAlpha = 0.85 * fin
        while a < 2 * Math.PI {
            let ouvert = o.large > 0 && Math.abs(ecartAngle(a, o.trou)) < o.large
            if !ouvert {
                let px = o.x + Math.cos(a) * o.r, py = o.y + Math.sin(a) * o.r
                if px > 0 && px < Double(ARW) && py > 0 && py < Double(ARH) {
                    ctx.fillStyle = o.col; ctx.fillRect(Math.round(OX + px) - 1, Math.round(OY + py) - 1, 2, 2)
                    ctx.fillStyle = "#ffffff"; ctx.fillRect(Math.round(OX + px), Math.round(OY + py), 1, 1)
                }
            }
            a += pas
        }
        ctx.globalAlpha = 1
    }
}
func dessinerRonce(_ x0: Double, _ y0: Double, _ n: Int) {
    let x = Math.round(x0), y = Math.round(y0)
    ctx.fillStyle = "#2c5a2a"; ctx.fillRect(x - 2, y, 5, 1); ctx.fillRect(x - 1, y - 1, 1, 3); ctx.fillRect(x + 1, y - 2, 1, 3)
    ctx.fillStyle = "#6fae4a"; ctx.fillRect(x - 2, y - 1, 1, 1); ctx.fillRect(x + 2, y - 1, 1, 1); ctx.fillRect(x, y + 1, 1, 1)
    if n % 3 == 0 { ctx.fillStyle = "#ff5fa2"; ctx.fillRect(x, y - 1, 2, 2) }
}

/// au-dessus des personnages : faisceaux, impacts
func dessinerAttaquesDessus() {
    for r in G.rayons {
        let x = OX + r.x, y = OY + r.y, cx = Math.cos(r.a), cy = Math.sin(r.a)
        if r.attente > 0 {
            let fige = r.attente < 0.25
            ctx.fillStyle = fige ? "#ffffff" : "#b9a0ff"
            ctx.globalAlpha = fige ? 0.9 : 0.35 + 0.3 * Math.sin(G.t * 24)
            var k = 5.0
            while k < r.l { ctx.fillRect(Math.round(x + cx * k), Math.round(y + cy * k), 1, 1); k += fige ? 2 : 4 }
            ctx.globalAlpha = 1
        } else if r.duree > 0 {
            let large = 2 + (Int(Math.floor(G.t * 30)) % 2)
            var k = 3.0
            while k < r.l {
                let px = Math.round(x + cx * k), py = Math.round(y + cy * k)
                ctx.globalAlpha = 0.35; ctx.fillStyle = "#9a7bff"; ctx.fillRect(px - Double(large), py - Double(large), Double(large * 2 + 1), Double(large * 2 + 1))
                k += 3
            }
            k = 3
            ctx.globalAlpha = 1; ctx.fillStyle = "#ffffff"
            while k < r.l { ctx.fillRect(Math.round(x + cx * k) - 1, Math.round(y + cy * k) - 1, 3, 3); k += 2 }
            poserDisque(x + cx * r.l, y + cy * r.l, 5, "#e8dcff", 0.7)
        }
    }
    for f in G.frappes {
        let x = Math.round(OX + f.x), y = Math.round(OY + f.y)
        if f.t > 0 {
            if f.sorte == "meteore" && f.t < 0.45 {
                let d = f.t * 260
                poserDisque(x + d * 0.35, y - d, 4, "#ffb347", 0.9); poserDisque(x + d * 0.35, y - d, 2, "#fff6c8", 1)
                ctx.globalAlpha = 0.5; ctx.fillStyle = "#ff7a2a"
                for k in 1..<6 { ctx.fillRect(x + Math.round((d + Double(k * 6)) * 0.35), y - Math.round(d + Double(k * 6)), 2, 3) }
                ctx.globalAlpha = 1
            } else if f.sorte == "projecteur" {
                // cône de lumière qui descend des cintres
                ctx.fillStyle = "#fff0a8"
                let k = 1 - f.t / f.t0, haut = Math.max(0, OY - 20)
                var yy = haut
                while yy < y {
                    let q = (yy - haut) / Math.max(1, y - haut), larg = 2 + (f.r * 2 - 2) * q
                    ctx.globalAlpha = 0.05 + 0.12 * k; ctx.fillRect(Math.round(x - larg / 2), yy, Math.round(larg), 2); yy += 2
                }
                ctx.globalAlpha = 1
            }
            continue
        }
        let q = Math.max(0, 1 + f.t / 0.4)
        switch f.sorte {
        case "meteore", "poing":
            let e = 1 - q
            poserDisque(x, y, f.r * (0.6 + 0.6 * e), f.sorte == "poing" ? "#b9a0ff" : "#ffb347", 0.6 * q, f.r * (0.6 + 0.6 * e) - 3)
        case "projecteur":
            ctx.globalAlpha = 0.6 * q; ctx.fillStyle = "#fffbe0"
            ctx.fillRect(x - Math.round(f.r * 0.7), Math.max(0, OY - 20), Math.round(f.r * 1.4), y - Math.max(0, OY - 20)); ctx.globalAlpha = 1
        default:
            // tige d'épines qui jaillit
            let k = Math.min(1, -f.t / 0.07), n = Int(f.r / 2.5)
            ctx.globalAlpha = q
            for i in -n...n {
                let hh = Math.round((15 - Double(Swift.abs(i)) * 2.4 + Double(((i + 9) * 7) % 4)) * k)
                if hh <= 0 { continue }
                let xi = x + Double(i) * 2
                ctx.fillStyle = "#1c3a1c"; ctx.fillRect(xi, y - hh, 2, hh)
                ctx.fillStyle = "#5a8a3a"; ctx.fillRect(xi, y - hh, 1, hh)
                ctx.fillStyle = "#ffb0d0"; ctx.fillRect(xi, y - hh, 1, 1)
            }
            ctx.globalAlpha = 1
        }
    }
}
