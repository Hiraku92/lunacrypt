import Foundation

// jeu.js, 5e partie : écrans (dons, pause, fin, accueil, réglages, talents, victoire), dessin général, entrées, boucle.

func dessinerDon() {
    let p = G.partie!, t0 = G.t - G.offresT
    voile(Math.min(0.82, G.sceneT * 4))
    let w = Double(min(LW - 28, 134)), x = Math.floor((Double(LW) - w) / 2)
    // une fusion rappelle les deux dons dont elle vient (sur deux lignes si les noms sont longs)
    func origine(_ d: Don) -> [String] {
        guard d.rare == 3, let f = FUSIONS.first(where: { $0.don.id == d.id }) else { return [] }
        return couper([f.a, f.b].compactMap { donDe($0) }.map { nomDon($0) }.joined(separator: " + "), Int(w) - 10)
    }
    let cartes = G.offres.map { d -> (d: Don, lignes: [String], h: Double) in
        let lignes = couper(descDon(d), Int(w) - 38)
        return (d, lignes, Math.max(36, Double(23 + lignes.count * 9)) + Double(9 * (d.rare == 3 ? origine(d).count : (amorceFusion(d.id, p) != nil ? 1 : 0))))
    }
    let total = cartes.reduce(0.0) { $0 + $1.h + 5 } + 4 + 16
    var y = Math.max(Double(ST + 64), Math.round((Double(LH) - total) / 2 + 14))
    let yt = y - 32
    avec(0, { texte(ctx, G.donDepart ? "GRIMOIRE" : L("NIVEAU ", "LEVEL ") + String(p.niveau), Double(LW) / 2, yt + flotte(2.5, 1.5), "#e3b44c", 2, "c", "#07050c", "#5a0f1a") }, G.sceneT, "y", -1)
    avec(1, { texte(ctx, L("CHOISIS UN DON", "CHOOSE A SKILL"), Double(LW) / 2, yt + 19, "#f2eefc", 1, "c") }, G.sceneT)
    for (i, c) in cartes.enumerated() {
        let d = c.d, lignes = c.lignes, h = c.h
        let R = RARETES[d.rare], deja = p.dons[d.id] ?? 0
        let cle = "don" + String(i), bas = appuye(cle), yy = y + (bas ? 1 : 0)
        avec(i + 2, {
            var bord = R.col
            if d.rare >= 2 && Math.sin(G.t * 5 + (d.rare == 3 ? Double(i) : 0)) > (d.rare == 3 ? 0.1 : 0.55) { bord = "#ffffff" }
            if bas { bord = "#ffffff" }
            panneau(x, yy, w, h, bord, bas ? "#231a36" : (d.rare == 3 ? "#241a10" : "#14101f"))
            ctx.fillStyle = "#07050c"; ctx.fillRect(x + 4, yy + 4, 28, 28)
            ctx.fillStyle = R.col; ctx.fillRect(x + 4, yy + 4, 28, 1); ctx.fillRect(x + 4, yy + 31, 28, 1); ctx.fillRect(x + 4, yy + 4, 1, 28); ctx.fillRect(x + 31, yy + 4, 1, 28)
            let ic = SPicones[d.id] ?? sp("")
            ctx.drawImage(ic.n, Math.round(x + 18 - Double(ic.w) / 2), Math.round(yy + 18 - Double(ic.h) / 2) + flotte(3, 1.5, Double(i) * 1.3))
            if deja > 0 { mini(ctx, String(deja + 1), x + 28, yy + 27, "#ffd27a") }
            texte(ctx, nomDon(d), x + 36, yy + 4, "#ffffff", 1)
            for (k, l) in lignes.enumerated() { texte(ctx, l, x + 36, yy + 14 + Double(k * 9), "#c9c3e0", 1, "g", nil) }
            // une fusion, ou le premier pas vers une fusion
            let yb = yy + 15 + Double(lignes.count * 9)
            let de = origine(d)
            for (k, l) in de.enumerated() { texte(ctx, l, x + w / 2, yy + h - 1 - Double((de.count - k) * 9), "#ffd27a", 1, "c", nil) }
            if d.rare != 3, let f = amorceFusion(d.id, p) { texte(ctx, "FUSION : " + nomDon(f.don), x + 36, yb, "#ffd27a", 1, "g", nil) }
        }, t0, "x", i % 2 != 0 ? -1 : 1)
        G.ui.append(ZoneUi(x: x, y: y, w: w, h: h, fn: { choisirDon(d) }, cle: cle))
        y += h + 5
    }
    y += 2
    let yr = y
    avec(5, {
        if p.relances > 0 {
            bouton(L("RELANCER (" + String(p.relances) + (p.relances > 1 ? " GRATUITES)" : " GRATUITE)"), "REROLL (" + String(p.relances) + " FREE)"), x + 8, yr, w - 16, 16, "sombre", { p.relances -= 1; tirerOffres() })
        } else { texte(ctx, L("PLUS DE RELANCE", "NO REROLL LEFT"), Double(LW) / 2, yr + 4, "#6b6798", 1, "c", nil) }
    }, t0)
}

func dessinerPause() {
    let p = G.partie!
    voile(Math.min(0.82, G.sceneT * 5))
    let w = Double(min(LW - 20, 130)), x = Math.floor((Double(LW) - w) / 2)
    var y = Double(ST + 40)
    let y0 = y
    avec(0, { texte(ctx, L("PAUSE", "PAUSED"), Double(LW) / 2, y0 + flotte(2, 1.5), "#f2eefc", 2, "c", "#07050c", "#3b3358") }, G.sceneT, "y", -1)
    y += 26
    let y1 = y, y2 = y + 30, y3 = y + 56
    avec(1, { bouton(L("REPRENDRE", "RESUME"), x, y1, w, 22, "or", { G.scene = "jeu" }, 1, true) })
    avec(2, { bouton(L("RÉGLAGES", "SETTINGS"), x, y2, w, 20, "sombre", { ouvrirReglages("pause") }) })
    avec(3, { bouton(p.tuto ? L("PASSER LE TUTO", "SKIP TUTORIAL") : L("ABANDONNER", "GIVE UP"), x, y3, w, 20, "sombre", { if p.tuto { finTuto() } else { terminer(false) } }) })
    y += 90
    let ids = p.donsOrdre, y4 = y
    avec(4, {
        texte(ctx, !ids.isEmpty ? L("TES DONS", "YOUR SKILLS") : L("AUCUN DON POUR L'INSTANT", "NO SKILLS YET"), Double(LW) / 2, y4, "#b9b2d6", 1, "c")
        let par = max(1, (LW - 10) / 30)
        for (i, id) in ids.enumerated() {
            let cx = Math.floor(Double(LW - min(ids.count, par) * 30) / 2) + Double((i % par) * 30), cy = y4 + 12 + Double((i / par) * 32)
            panneau(cx, cy, 28, 28, "#3b3358", "#07050c")
            let ic = SPicones[id] ?? sp("")
            ctx.drawImage(ic.n, Math.round(cx + 14 - Double(ic.w) / 2), Math.round(cy + 14 - Double(ic.h) / 2) + flotte(3, 1, Double(i)))
            if (p.dons[id] ?? 0) > 1 { mini(ctx, String(p.dons[id]!), cx + 25, cy + 22, "#ffd27a") }
        }
    })
}

// ------------------------------------------------------------------ réglages
func ouvrirReglages(_ retour: String) { G.retourReglages = retour; G.scene = "reglages"; inp.actif = false }
func dessinerReglages() {
    if G.retourReglages == "accueil" { ctx.drawImage(accueilCnv, 0, 0) }
    voile(Math.min(0.85, 0.5 + G.sceneT * 3))
    let w = Double(min(LW - 20, 130)), x = Math.floor((Double(LW) - w) / 2), wd = Math.floor((w - 4) / 2), lw = Double(LW)
    var y = Math.max(Double(ST + 20), Math.floor(Double(LH) * 0.13))
    let y0 = y
    avec(0, { texte(ctx, L("RÉGLAGES", "SETTINGS"), lw / 2, y0 + flotte(2, 1.5), "#f2eefc", 2, "c", "#07050c", "#3b3358") }, G.sceneT, "y", -1)
    y += 30
    let ys = y
    avec(1, {
        texte(ctx, L("SON", "SOUND"), lw / 2, ys, "#b9b2d6", 1, "c")
        bouton(L("OUI", "ON"), x, ys + 11, wd, 20, SFX.actif ? "or" : "sombre", { if !SFX.actif { basculerSon() } })
        bouton(L("NON", "OFF"), x + w - wd, ys + 11, wd, 20, SFX.actif ? "sombre" : "or", { if SFX.actif { basculerSon() } })
    })
    y += 40
    let ym = y
    avec(2, {
        texte(ctx, L("MUSIQUE", "MUSIC"), lw / 2, ym, "#b9b2d6", 1, "c")
        bouton(L("OUI", "ON"), x, ym + 11, wd, 20, MUSIQUE.actif ? "or" : "sombre", { if !MUSIQUE.actif { basculerMusique() } })
        bouton(L("NON", "OFF"), x + w - wd, ym + 11, wd, 20, MUSIQUE.actif ? "sombre" : "or", { if MUSIQUE.actif { basculerMusique() } })
    })
    y += 40
    let yv = y, vib = sauve.vibrations
    avec(3, {
        texte(ctx, L("VIBRATIONS", "HAPTICS"), lw / 2, yv, "#b9b2d6", 1, "c")
        bouton(L("OUI", "ON"), x, yv + 11, wd, 20, vib ? "or" : "sombre", { sauve.vibrations = true; sauver(); vibrer("choix") })
        bouton(L("NON", "OFF"), x + w - wd, yv + 11, wd, 20, vib ? "sombre" : "or", { sauve.vibrations = false; sauver() })
    })
    y += 40
    let yl = y
    avec(4, {
        texte(ctx, L("LANGUE", "LANGUAGE"), lw / 2, yl, "#b9b2d6", 1, "c")
        bouton("FRANÇAIS", x, yl + 11, wd, 20, LANG == "fr" ? "or" : "sombre", { if LANG != "fr" { basculerLangue() } })
        bouton("ENGLISH", x + w - wd, yl + 11, wd, 20, LANG == "en" ? "or" : "sombre", { if LANG != "en" { basculerLangue() } })
    })
    y += 40
    let yg = y
    avec(5, {
        texte(ctx, L("BOUTON DE LUNE", "MOON BUTTON"), lw / 2, yg, "#b9b2d6", 1, "c")
        bouton(L("À GAUCHE", "LEFT"), x, yg + 11, wd, 20, sauve.gaucher ? "or" : "sombre", { sauve.gaucher = true; sauver() })
        bouton(L("À DROITE", "RIGHT"), x + w - wd, yg + 11, wd, 20, sauve.gaucher ? "sombre" : "or", { sauve.gaucher = false; sauver() })
    })
    y += 46
    let yr = y
    avec(6, { bouton(L("RETOUR", "BACK"), x + 10, yr, w - 20, 20, "sombre", { G.scene = G.retourReglages }) })
}

// ------------------------------------------------------------------ victoire : le jour se lève
func dessinerVictoire() {
    guard let f = G.fin else { return }
    let t = G.sceneT, lw = Double(LW), lh = Double(LH)
    ctx.drawImage(accueilCnv, 0, 0)
    ctx.globalAlpha = Math.min(1, t / 3); ctx.drawImage(aubeCnv, 0, 0); ctx.globalAlpha = 1
    // pétales de lumière qui montent
    for i in 0..<22 {
        let v = Double(6 + (i % 5) * 3), yb = lh * 0.62 - (Double(i * 41) + t * v).truncatingRemainder(dividingBy: lh * 0.62)
        let xb = ((Double(i) * 29.3).truncatingRemainder(dividingBy: lw) + Math.sin(t + Double(i)) * 6 + lw).truncatingRemainder(dividingBy: lw)
        ctx.globalAlpha = Math.min(1, t / 2) * (0.4 + 0.3 * Math.sin(t * 2 + Double(i)))
        ctx.fillStyle = i % 3 != 0 ? "#fff0b8" : "#ffb1a3"
        ctx.fillRect(Math.round(xb), Math.round(yb), 1, 1)
    }
    ctx.globalAlpha = 1
    let sol = Math.floor(lh * 0.6) + 6
    avec(2, {
        let saut = Math.abs(Math.sin(t * 3)) * -4
        ombre(lw / 2, sol - 2, 30)
        ctx.drawImage(sp("heros3").n, Math.round(lw / 2 - 21), Math.round(sol - 52 + saut))
    }, t - 0.6)
    var y = Double(ST + 26)
    let yv = y
    avec(0, { texte(ctx, L("VICTOIRE !", "VICTORY!"), lw / 2, yv + flotte(2, 2), "#ffe08a", 3, "c", "#07050c", "#8e1b2a") }, t - 0.4, "y", -1)
    y += 30
    let yj = y
    avec(1, { texte(ctx, L("LE JOUR SE LÈVE. ENFIN !", "DAWN BREAKS. FINALLY!"), lw / 2, yj, "#fff6e0", 1, "c") }, t - 0.4)
    y += 16
    let yo = y
    y = sol + 10
    let lignes = [L("NIVEAU ", "LEVEL ") + String(f.niveau), L("ENNEMIS VAINCUS : ", "ENEMIES SLAIN: ") + String(f.tues), L("ÂMES GAGNÉES : ", "SOULS EARNED: ") + String(f.ames) + (f.bonus != 0 ? " +" + String(f.bonus) : "")]
    for (i, l) in lignes.enumerated() { let yl = y; avec(i + 3, { texte(ctx, l, lw / 2, yl, "#f2eefc", 1, "c") }, t - 1); y += 11 }
    avec(6, {
        let msg = couper(L("OSCAR : TROIS SIÈCLES SANS SOLEIL. J'AI OUBLIÉ MA CRÈME.", "OSCAR: THREE CENTURIES WITHOUT SUN. I FORGOT MY SUNSCREEN."), LW - 20)
        for (k, l) in msg.enumerated() { texte(ctx, l, lw / 2, yo + Double(k * 9), "#ffd27a", 1, "c") }
    }, t - 1.4)
    let w = Double(min(LW - 20, 130)), x = Math.floor((lw - w) / 2)
    let yb2 = Double(LH - SB - 28), yb1 = yb2 - 32
    avec(7, { bouton(L("REJOUER", "PLAY AGAIN"), x, yb1, w, 24, "or", { nouvellePartie(ModePartie(ch: f.ch, noires: f.noires)) }, 1, true) }, t - 1.6)
    avec(8, { bouton(L("CARTE", "MAP"), x, yb2, w, 20, "sombre", ouvrirCarte) }, t - 1.6)
}

func basculerSon() {
    sauve.son = !SFX.actif; sauver()
    SFX.regler(sauve.son)
}
func basculerMusique() {
    sauve.musique = !MUSIQUE.actif; sauver()
    MUSIQUE.regler(sauve.musique)
}

func dessinerToast() {
    guard let k = G.toast else { return }
    let w = Double(largeurTexte(k.txt) + 16), x = Math.floor((Double(LW) - w) / 2), y = Double(LH - SB - 34)
    ctx.globalAlpha = Math.min(1, k.t * 3)
    panneau(x, y, w, 16, "#e3b44c", "#14101f")
    texte(ctx, k.txt, Double(LW) / 2, y + 5, "#ffe08a", 1, "c", nil)
    ctx.globalAlpha = 1
}

func dessiner() {
    G.ui = []
    ctx.globalAlpha = 1
    ctx.fillStyle = "#07050c"; ctx.fillRect(0, 0, Double(LW), Double(LH))
    let sc = G.scene
    if sc == "accueil" { dessinerAccueil() }
    else if sc == "carte" { dessinerCarte() }
    else if sc == "dialogue" && G.dialogue != nil { dessinerDialogue() }
    else if sc == "reglages" && G.retourReglages == "accueil" { dessinerReglages() }
    else if sc == "talents" { dessinerTalents() }
    else if sc == "armes" { dessinerArmurerie() }
    else if sc == "bestiaire" { dessinerBestiaire() }
    else if sc == "serments" { dessinerSerments() }
    else if sc == "preparation" { dessinerPreparation() }
    else if sc == "fin" && G.fin != nil && G.fin!.victoire && G.fin!.ch == CHAPITRES.count - 1 && !G.fin!.quotidien { dessinerVictoire() }
    else if G.partie != nil {
        dessinerMonde()
        dessinerHud()
        dessinerBanniere()
        dessinerTuto()
        dessinerJoystick()
        dessinerBoutonLune()
        if G.voile > 0 { voile(G.voile) }      // passage de porte : sous les menus, sinon une pause à ce moment-là restait noire
        if sc == "don" { G.ui = []; dessinerDon() }
        else if sc == "pause" { G.ui = []; dessinerPause() }
        else if sc == "fin" { G.ui = []; dessinerFin() }
        else if sc == "reglages" { G.ui = []; dessinerReglages() }
        else if sc == "sanctuaire" { G.ui = []; dessinerSanctuaire() }
        else if sc == "boutique" { G.ui = []; dessinerBoutique() }
        else if sc == "pacte" { G.ui = []; dessinerPacte() }
    }
    dessinerToast()
}

// ------------------------------------------------------------------ entrées (appelées par l'hôte, en coordonnées logiques)
func toucherUi(_ x: Double, _ y: Double) -> Bool {
    if G.aFaire != nil { return true }
    for b in G.ui.reversed() where x >= b.x && x <= b.x + b.w && y >= b.y && y <= b.y + b.h {
        if let cle = b.cle { G.appui = (cle, G.t); G.aFaire = (G.t + 0.11, b.fn); SFX.jouer("ui") }
        else { b.fn() }
        return true
    }
    return false
}
/// doigt posé. x, y : position dans l'écran, de 0 à 1
public func toucherDebut(_ x01: Double, _ y01: Double, id: Int = 0) {
    let x = x01 * Double(LW), y = y01 * Double(LH)
    if toucherUi(x, y) { return }
    if G.scene == "jeu" && !inp.actif {
        inp.actif = true; inp.id = id
        inp.ox = x; inp.x = x; inp.oy = y; inp.y = y
    }
}
public func toucherDeplace(_ x01: Double, _ y01: Double, id: Int = 0) {
    if !inp.actif || id != inp.id { return }
    inp.x = x01 * Double(LW); inp.y = y01 * Double(LH)
}
public func toucherFin(id: Int = 0) { if id == inp.id { inp.actif = false } }

/// clavier (outil de test) : codes du navigateur (« ArrowLeft », « Escape », « Digit1 »…)
public func touche(_ code: String, _ appuyee: Bool) {
    inp.touches[code] = appuyee
    if !appuyee { return }
    if code == "Escape" && G.scene == "jeu" { G.scene = "pause"; return }
    if code == "Escape" && G.scene == "pause" { G.scene = "jeu"; return }
    if code == "Escape" && G.scene == "reglages" { G.scene = G.retourReglages; return }
    if code == "Escape" && ["talents", "carte", "armes", "bestiaire", "serments"].contains(G.scene) { G.scene = "accueil"; return }
    if code == "Escape" && G.scene == "preparation" { G.scene = "carte"; return }
    if code == "Escape" && (G.scene == "boutique" || G.scene == "pacte") { G.scene = "jeu"; return }
    if (code == "KeyE" || code == "Space") && G.scene == "jeu" { declencherPouvoir(); return }
    if (code == "Enter" || code == "Space") && G.scene == "accueil" { if sauve.tuto == true { ouvrirCarte() } else { lancerTuto() } }
    else if (code == "Enter" || code == "Space") && G.scene == "carte" { let i = dernierMonde(); ouvrirPreparation(i) }
    else if (code == "Enter" || code == "Space") && G.scene == "preparation" { lancerMonde(G.choixMonde, G.choixNoires) }
    if (code == "Enter" || code == "Space") && G.scene == "dialogue" { avancerDialogue() }
    if G.scene == "don", let i = ["Digit1", "Digit2", "Digit3"].firstIndex(of: code), i < G.offres.count { choisirDon(G.offres[i]) }
}

/// l'app passe en arrière-plan
public func miseEnArrierePlan() {
    if G.scene == "jeu" { G.scene = "pause" }
    inp.actif = false; inp.touches = [:]
}
/// l'app revient au premier plan
public func retourPremierPlan() { SFX.reveil() }

// ------------------------------------------------------------------ boucle
/// une image : avance le jeu de dt secondes (au plus 1/30 s) et dessine. Renvoie l'image logique (LW × LH).
@discardableResult
public func image(_ dt0: Double) -> Toile {
    let dt = Math.min(0.033, Math.max(0, dt0))
    G.t += dt
    if G.scene != G.scenePrec { G.scenePrec = G.scene; G.sceneT = 0 }
    G.sceneT += dt; G.oscarT += dt
    if let a = G.aFaire, G.t >= a.t { G.aFaire = nil; a.fn() }
    majMinuteries()
    if G.scene == "jeu" {
        // arrêt sur image (gros coups) puis ralenti (mort d'un boss)
        if G.arret > 0 { G.arret -= dt }
        else if G.ralenti > 0 { G.ralenti -= dt; maj(dt * 0.35) }
        else { maj(dt) }
    }
    MUSIQUE.maj()
    if G.scene == "dialogue" && G.dialogue != nil { G.dialogue!.t += dt }
    if G.toast != nil { G.toast!.t -= dt; if G.toast!.t <= 0 { G.toast = nil } }
    dessiner()
    return ctx
}
