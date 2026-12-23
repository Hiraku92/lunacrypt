import Foundation

// jeu.js, 3e partie : compagnons, mise à jour d'une image de jeu (maj), effets, expérience.

/// setTimeout du JS : petites actions différées (en secondes de jeu)
var minuteries: [(t: Double, fn: () -> Void)] = []
func plusTard(_ s: Double, _ fn: @escaping () -> Void) { minuteries.append((G.t + s, fn)) }
func majMinuteries() {
    if minuteries.isEmpty { return }
    let pretes = minuteries.filter { $0.t <= G.t }
    minuteries.removeAll { $0.t <= G.t }
    for m in pretes { m.fn() }
}

func majAllies(_ dt: Double, _ combat: Bool) {
    let h = G.heros!, voulu = h.s.familiers + (h.s.oscar ? 1 : 0)
    while G.allies.count < voulu {
        let oscar = h.s.oscar && !G.allies.contains { $0.oscar }
        let a = Allie(); a.oscar = oscar; a.x = h.x; a.y = h.y - 12; a.cd = 0.5 + Double(G.allies.count) * 0.3; a.anim = Math.random() * 3
        G.allies.append(a)
    }
    var n = 0
    for a in G.allies {
        a.anim += dt
        var tx: Double, ty: Double
        if a.oscar { tx = h.x - 13 * h.face; ty = h.y - 24 }
        else { let ang = G.t * 1.6 + Double(n) * Math.PI; n += 1; tx = h.x + Math.cos(ang) * 15; ty = h.y - 17 + Math.sin(ang) * 5 }
        let k = Math.min(1, dt * 6)
        a.x += (tx - a.x) * k; a.y += (ty - a.y) * k
        if !combat { continue }
        a.cd -= dt
        if a.cd > 0 { continue }
        var c: Ennemi? = nil, bd = 1e9
        for e in G.ennemis {
            if e.mort || e.apparition > 0 || e.alpha < 0.5 { continue }
            let dd = Math.hypot(e.x - a.x, e.y - a.y)
            if dd < bd { bd = dd; c = e }
        }
        guard let cible = c else { a.cd = 0.2; continue }
        let ang = Math.atan2(centreY(cible) - a.y, cible.x - a.x)
        if a.oscar { lancer(a.x, a.y, ang, OptTir(k: 0.8, v: 125, rebond: 0, percant: true, vie: 1.6, sorte: "os")); a.cd = fusion("meute") ? 0.8 : 1.6; SFX.jouer("os") }
        else { lancer(a.x, a.y, ang, OptTir(k: 0.4, v: 160, rebond: 0, percant: false, vie: 1.2, sorte: "mini")); a.cd = fusion("meute") ? 0.45 : 0.9 }
    }
}

func maj(_ dt: Double) {
    let h = G.heros!, p = G.partie!
    if G.banniere != nil { G.banniere!.t -= dt; if G.banniere!.t <= 0 { G.banniere = nil } }
    G.secousse = Math.max(0, G.secousse - dt)
    G.bump = Math.max(0, G.bump - dt)
    if G.versSuivante {
        G.voile += dt * 3.2
        if G.voile >= 1 { G.voile = 1; G.versSuivante = false; salleSuivante() }
        return
    }
    G.voile = Math.max(0, G.voile - dt * 2.6)
    if !G.apparus { G.attente -= dt; if G.attente <= 0 { apparaitre() } }
    let combat = G.apparus && !G.nettoyee
    p.duree += dt
    let dtE = dt * tempsEnnemis()          // l'éclipse fige presque les ennemis, pas le héros
    G.eauT = Math.max(0, G.eauT - dtE)
    if combat { gagnerLune(0.011 * dt) }

    // héros
    var mx = 0.0, my = 0.0
    if inp.actif {
        let dx = inp.x - inp.ox, dy = inp.y - inp.oy, l = Math.hypot(dx, dy)
        if l > 2.5 { mx = dx / l; my = dy / l }
        if l > 18 { inp.ox = inp.x - dx / l * 18; inp.oy = inp.y - dy / l * 18 }
    }
    let T = inp.touches
    if T["ArrowLeft"] == true || T["KeyA"] == true || T["KeyQ"] == true { mx -= 1 }
    if T["ArrowRight"] == true || T["KeyD"] == true { mx += 1 }
    if T["ArrowUp"] == true || T["KeyW"] == true || T["KeyZ"] == true { my -= 1 }
    if T["ArrowDown"] == true || T["KeyS"] == true { my += 1 }
    let l = Math.hypot(mx, my)
    if l > 1 { mx /= l; my /= l }
    h.bouge = l > 0.1
    let tuile = tuileHeros()
    h.dansEau = tuile == "e" || G.eauT > 0; h.surLune = tuile == "*"
    if tuile == "r" { blesserHeros(degE(8), "ronces") }
    let allure = (h.lent > 0 ? 0.62 : 1) * (h.dansEau ? 0.74 : 1)
    h.allureX = mx * allure; h.allureY = my * allure
    if h.bouge {
        deplacer(h, mx * h.vit * allure * dt, my * h.vit * allure * dt, false, true)
        h.marche += dt
        if Math.abs(mx) > 0.2 { h.face = mx < 0 ? -1 : 1 }
        h.cd = Math.max(h.cd, 0.12)
        h.immobile = 0
        if h.s.mobile && combat { h.mobileCd -= dt; if h.mobileCd <= 0 { h.mobileCd = attaquer() ? (fusion("danse") ? 1 : 2) / cadence() : 0.1 } }
    } else {
        h.immobile += dt
        h.cd -= dt
        if h.cd <= 0 { h.cd = attaquer() ? 1 / cadence() : 0.05 }
    }
    h.inv = Math.max(0, h.inv - dt); h.garde = Math.max(0, h.garde - dt)
    h.bouclierT = Math.max(0, h.bouclierT - dt)
    h.vampT = Math.max(0, h.vampT - dt)
    majDons2(dt, combat)
    majPouvoirs(dt)
    if G.nettoyee && h.y < -3 && !G.versSuivante { G.versSuivante = true; SFX.jouer("salle") }
    if let s = G.sanctuaire, !s.pris, Math.hypot(h.x - Double(ARW) / 2, h.y - autelY()) < 14 { G.scene = "sanctuaire"; inp.actif = false; SFX.jouer("choix"); return }
    if G.special != nil && majSpecial() { return }

    // compagnons et pluie de lames
    majAllies(dt, combat)
    if h.s.pluie != 0 && combat {
        h.pluieT -= dt
        if h.pluieT <= 0 {
            h.pluieT = Math.max(2, 4.5 - Double(h.s.pluie)) * (fusion("jugement") ? 0.5 : 1)
            let cibles = G.ennemis.filter { !$0.mort && $0.apparition <= 0 }
            var k = 0
            while k < 3 && !cibles.isEmpty {
                let z = cibles[Int(Math.floor(Math.random() * Double(cibles.count)))]
                G.chutes.append(Chute(x: z.x + (Math.random() - 0.5) * 8, y: z.y + (Math.random() - 0.5) * 6, t: 0.45))
                k += 1
            }
        }
    }
    for i in G.chutes.indices {
        G.chutes[i].t -= dt
        if G.chutes[i].t <= 0 && !G.chutes[i].fait {
            G.chutes[i].fait = true
            let c = G.chutes[i]
            for z in G.ennemis where !z.mort && z.apparition <= 0 && Math.hypot(z.x - c.x, z.y - c.y) < 11 { blesser(z, h.s.degats * bonusDegats(z), false) }
            etincelles(c.x, c.y - 2, "#dfe6ff", 6)
        }
    }
    G.chutes = G.chutes.filter { $0.t > -0.12 }

    // ennemis (copie : l'IA peut en ajouter pendant la boucle, comme en JS où les ajoutés sont aussi traités)
    champT -= dt
    if champT <= 0 { champT = 0.25; majChamp() }
    var i = 0
    while i < G.ennemis.count {
        let e = G.ennemis[i]
        i += 1
        e.flash = Math.max(0, e.flash - dt); e.orbCd = Math.max(0, e.orbCd - dt); e.lameCd = Math.max(0, e.lameCd - dt)
        if e.apparition > 0 { e.apparition -= dtE; continue }
        etats(e, dt)
        if e.mort { continue }
        let vif = vifE() * (e.affixe == "vif" ? 1.35 : 1)
        iaEnnemi(e, dtE * vif * (e.gel > 0 ? 1 - Math.max(0.3, h.s.givre) : 1))
        if e.alpha >= 0.5 && !e.plonge && Math.hypot(e.x - h.x, e.y - h.y) < e.r + h.r {
            if e.affixe == "givre" { h.lent = Math.max(h.lent, 1.2) }
            if blesserHeros(degE(e.contact), e.type) && h.s.epines != 0 { blesser(e, h.s.degats * h.s.epines, false) }
        }
    }
    let n = G.ennemis.count
    if n > 1 {
        for i in 0..<(n - 1) {
            for j in (i + 1)..<n {
                let a = G.ennemis[i], b = G.ennemis[j]
                if a.boss || b.boss || a.vol != b.vol { continue }
                let dx = b.x - a.x, dy = b.y - a.y, d = Math.hypot(dx, dy), m = a.r + b.r
                if d > 0 && d < m { let pz = (m - d) / 2; deplacer(a, -dx / d * pz, -dy / d * pz, a.vol); deplacer(b, dx / d * pz, dy / d * pz, b.vol) }
            }
        }
    }

    // tirs du héros (la division en ajoute pendant la boucle)
    var it = 0
    while it < G.tirs.count {
        let t = G.tirs[it]
        it += 1
        t.vie -= dt; t.rot += dt * 14
        // le boomerang revient vers la main
        t.vole += Math.hypot(t.vx, t.vy) * dt
        if t.boom && !t.retour && (t.vole > 150 || t.vie < 0.1) { t.retour = true; t.vie = 2.5; t.touches.removeAll() }
        if t.retour {
            let bx = h.x - t.x, by = h.y - 5 - t.y, bd = Math.max(0.1, Math.hypot(bx, by)), v = Math.hypot(t.vx, t.vy)
            t.vx = bx / bd * v; t.vy = by / bd * v; t.a = Math.atan2(by, bx)
            if bd < 9 { t.vie = 0 }
        } else if (h.s.chercheuse && t.sorte != "faux" || t.guide) && t.sorte != "os" {
            var best: Ennemi? = nil, bd = t.guide ? 110.0 : 70.0
            for e in G.ennemis {
                if e.mort || e.plonge || e.apparition > 0 || e.alpha < 0.5 || t.touche(e) { continue }
                let dd = Math.hypot(e.x - t.x, centreY(e) - t.y)
                if dd < bd { bd = dd; best = e }
            }
            if let b = best {
                let v = Math.hypot(t.vx, t.vy)
                var da = Math.atan2(centreY(b) - t.y, b.x - t.x) - t.a
                while da > Math.PI { da -= 2 * Math.PI }
                while da < -Math.PI { da += 2 * Math.PI }
                t.a += Math.max(-4 * dt, Math.min(4 * dt, da))
                t.vx = Math.cos(t.a) * v; t.vy = Math.sin(t.a) * v
            }
        }
        let nx = t.x + t.vx * dt, ny = t.y + t.vy * dt
        if t.sorte == "faux" {
            // la faux fauche les tirs
            for b in G.tirsE where b.vie > 0 && Math.hypot(b.x - t.x, b.y - t.y) < t.rayon + b.r + 1 { b.vie = 0; b.sorte = "coupe"; etincelles(b.x, b.y, "#dfe6ff", 2) }
        }
        if t.traverse || t.retour || t.sorte == "faux" {
            if nx < 0 || ny < -4 || nx > Double(ARW) || ny > Double(ARH) { t.vie = 0; continue }
        } else if solideTir(nx, ny) {
            if t.boom { t.retour = true; t.vie = 2; t.touches.removeAll(); continue }
            if t.rebond > 0 {
                t.rebond -= 1
                let sx = solideTir(nx, t.y), sy = solideTir(t.x, ny)
                if sx || !sy { t.vx = -t.vx }
                if sy || !sx { t.vy = -t.vy }
                t.a = Math.atan2(t.vy, t.vx); t.touches.removeAll()
                etincelles(t.x, t.y, "#dfe6ff", 2)
            } else { etincelles(t.x, t.y, "#dfe6ff", 3); t.vie = 0 }
            continue
        }
        t.x = nx; t.y = ny
        var ie = 0
        while ie < G.ennemis.count {
            let e = G.ennemis[ie]
            ie += 1
            if e.apparition > 0 || e.alpha < 0.5 || e.mort || t.touche(e) { continue }
            if e.plonge { continue }
            if Math.hypot(e.x - t.x, centreY(e) - t.y) < e.r + t.rayon {
                blesser(e, t.deg * bonusCible(e), t.crit)
                effetsTouche(e, t)
                t.touches.append(ObjectIdentifier(e))
                if t.retour { continue }
                if !t.percant {
                    if t.boom { t.retour = true; t.vie = 2 } else { t.vie = 0 }
                    break
                }
            }
        }
    }
    G.tirs = G.tirs.filter { $0.vie > 0 }

    // lames orbitales
    if h.s.orbes > 0 {
        G.orbA += 3.4 * dt
        for i in 0..<h.s.orbes {
            let a = G.orbA + Double(i) * Math.PI * 2 / Double(h.s.orbes), ox = h.x + Math.cos(a) * 16, oy = h.y - 5 + Math.sin(a) * 16
            var ie = 0
            while ie < G.ennemis.count {
                let e = G.ennemis[ie]
                ie += 1
                if e.apparition > 0 || e.alpha < 0.5 || e.mort || e.plonge || e.orbCd > 0 { continue }
                if Math.hypot(e.x - ox, centreY(e) - oy) < e.r + 4 { blesser(e, h.s.degats * 0.7 * bonusCible(e), false, "orbite"); e.orbCd = 0.4 }
            }
            for b in G.tirsE where Math.hypot(b.x - ox, b.y - oy) < 4 { b.vie = 0; etincelles(b.x, b.y, "#7fffb0", 3) }
        }
    }

    majComteFx(dtE)
    majAttaques(dt, dtE)
    // tirs ennemis
    for b in G.tirsE {
        if b.vie <= 0 { continue }
        b.vie -= dtE; b.rot += dtE * 12
        if b.guide > 0 {
            b.guide -= dtE
            let v = Math.hypot(b.vx, b.vy), a = Math.atan2(b.vy, b.vx), n = a + Math.max(-1.7 * dtE, Math.min(1.7 * dtE, ecartAngle(Math.atan2(h.y - 5 - b.y, h.x - b.x), a)))
            b.vx = Math.cos(n) * v; b.vy = Math.sin(n) * v
        }
        if b.courbe != 0 {
            let v = Math.hypot(b.vx, b.vy), n = Math.atan2(b.vy, b.vx) + b.courbe * dtE
            b.vx = Math.cos(n) * v; b.vy = Math.sin(n) * v
        }
        b.x += b.vx * dtE; b.y += b.vy * dtE
        if b.vie <= 0 && b.sorte == "toile" { attaquant = b.source; poserZone(b.x, b.y, 12, 4, "toile", 0); continue }
        if solideTir(b.x, b.y) { b.vie = 0; etincelles(b.x, b.y, b.sorte == "os" ? "#e9e2c8" : "#ff8a6a", 2); continue }
        if Math.hypot(b.x - h.x, b.y - (h.y - 5)) < b.r + 3 {
            b.vie = 0
            if b.sorte == "toile" { h.lent = 1.4 }
            blesserHeros(b.deg, b.source)
        }
    }
    G.tirsE = G.tirsE.filter { $0.vie > 0 }
    G.ennemis = G.ennemis.filter { !$0.mort }

    // salle nettoyée
    if G.apparus && !G.nettoyee && G.vagues > 0 && G.ennemis.count <= (G.typeSalle == "epreuve" ? 0 : 1) {
        // vague suivante
        G.vagueT += dt
        if G.vagueT > 0.9 {
            G.vagueT = 0
            peupler(G.salleRng ?? Math.random, 1)
            G.vagues -= 1
            G.toast = Toast(txt: G.typeSalle == "epreuve" ? L("VAGUE \(3 - G.vagues) SUR 3", "WAVE \(3 - G.vagues) OF 3") : L("DU RENFORT !", "REINFORCEMENTS!"), t: 1.4)
        }
    }
    if G.apparus && !G.nettoyee && G.ennemis.isEmpty && G.vagues == 0 { salleNettoyee() }
    if G.nettoyee { G.porteT = Math.min(1, G.porteT + dt * 1.2) }

    // âmes
    for a in G.ames {
        a.t += dt
        if (G.nettoyee || h.s.aimant > 0) && a.t > 0.5 {
            let dx = h.x - a.x, dy = (h.y - 6) - a.y
            var d = Math.hypot(dx, dy); if d == 0 { d = 1 }
            a.v = Math.min(260, a.v + 380 * dt)
            a.x += dx / d * a.v * dt; a.y += dy / d * a.v * dt
            if d < 5 {
                a.pris = true; p.xp += 1; p.ames += 1; G.bump = 0.22
                p.amesReste += h.s.avarice + (p.lune == 4 ? 0.5 : 0)
                if p.amesReste >= 1 { p.amesReste -= 1; p.ames += 1 }
                if h.s.aimant > 0 { h.amesAimant += 1; if h.amesAimant % 6 == 0 { soignerHeros(0.01) } }
                SFX.jouer("ame")
                if p.xp >= besoinXp(p.niveau) { p.xp -= besoinXp(p.niveau); p.niveau += 1; p.enAttente += 1 }
            }
        } else {
            a.x += a.vx * dt; a.y += a.vy * dt; a.vx *= Math.pow(0.02, dt); a.vy *= Math.pow(0.02, dt)
            a.x = Math.max(2, Math.min(Double(ARW) - 2, a.x)); a.y = Math.max(2, Math.min(Double(ARH) - 2, a.y))
        }
    }
    G.ames = G.ames.filter { !$0.pris }
    var gardes: [Coeur] = []
    for var c in G.coeurs {
        c.t += dt
        if Math.hypot(c.x - h.x, c.y - h.y) < (h.s.aimant > 0 ? 26 : 9) {
            let g = Math.round(h.pvMax * 0.12)
            h.pv = Math.min(h.pvMax, h.pv + g)
            G.nombres.append(Nombre(x: h.x, y: h.y - 24, t: 0.8, txt: "+" + chaine(g), col: "#7dff9a"))
            SFX.jouer("soin")
        } else if c.t < 12 { gardes.append(c) }
    }
    G.coeurs = gardes
    let lireOscar = p.tuto && G.tuto != nil && G.tuto!.etape == 2 && G.tuto!.t < 3   // laisse le temps de lire avant les dons
    if G.nettoyee && G.ames.isEmpty && p.enAttente > 0 && !lireOscar && G.scene == "jeu" { ouvrirDon() }
    if p.tuto { majTuto(dt) }
    majEffets(dt)
}

func majEffets(_ dt: Double) {
    for i in G.parts.indices {
        G.parts[i].t -= dt; G.parts[i].x += G.parts[i].vx * dt; G.parts[i].y += G.parts[i].vy * dt
        G.parts[i].vy += G.parts[i].g * dt; G.parts[i].vx *= Math.pow(0.1, dt)
    }
    G.parts = G.parts.filter { $0.t > 0 }
    for i in G.nombres.indices { G.nombres[i].t -= dt; G.nombres[i].y -= 16 * dt }
    G.nombres = G.nombres.filter { $0.t > 0 }
    for i in G.eclairs.indices { G.eclairs[i].t -= dt }
    G.eclairs = G.eclairs.filter { $0.t > 0 }
    for i in G.explosions.indices { G.explosions[i].t -= dt }
    G.explosions = G.explosions.filter { $0.t > 0 }
}

func besoinXp(_ niv: Int) -> Int { 6 + niv * 5 }
