import Foundation

// Écrans de la grande mise à jour : accueil, talents, armurerie, bestiaire, serments, préparation d'une partie, fin de partie.

func dernierMonde() -> Int { (0..<CHAPITRES.count).last { mondeDebloque($0) } ?? 0 }
func ouvrirEcran(_ s: String, _ page: Int = 0) { G.page = page; G.fiche = nil; G.scene = s; inp.actif = false }

// ------------------------------------------------------------------ morceaux communs
/// petit bouton carré avec un dessin (engrenage, point d'interrogation)
func boutonIcone(_ cle: String, _ x: Double, _ y0: Double, _ dessin: (Double, Double) -> Void, _ fn: @escaping () -> Void) {
    let bas = appuye(cle), y = y0 + (bas ? 1 : 0)
    panneau(x, y, 18, 16, bas ? "#ffffff" : "#3b3358", bas ? "#231a36" : "#14101f")
    dessin(x + 9, y + 8)
    G.ui.append(ZoneUi(x: x - 6, y: y0 - 6, w: 30, h: 28, fn: fn, cle: cle))
}
func engrenage(_ x: Double, _ y: Double) {
    ctx.fillStyle = "#f2eefc"
    ctx.fillRect(x - 1, y - 5, 2, 10); ctx.fillRect(x - 5, y - 1, 10, 2)
    for (dx, dy) in [(-4.0, -4.0), (3, -4), (-4, 3), (3, 3)] { ctx.fillRect(x + dx, y + dy, 1, 1) }
    ctx.fillRect(x - 3, y - 3, 6, 6)
    ctx.fillStyle = "#14101f"; ctx.fillRect(x - 1, y - 1, 2, 2)
}
/// en-tête des écrans : retour, titre, et la réserve d'âmes si on peut acheter
func enTete(_ titre: String, _ ames: Bool, _ retour: @escaping () -> Void) {
    ctx.drawImage(accueilCnv, 0, 0)
    voile(Math.min(0.86, 0.5 + G.sceneT * 3))
    let st = Double(ST), mx = Double(LW) / 2
    avec(0, {
        let sc = largeurTexte(titre, 2) <= LW - 60 ? 2 : 1
        texte(ctx, titre, mx + 6, st + (sc == 2 ? 6 : 9) + flotte(2, 1), "#e3b44c", sc, "c", "#07050c", "#5a0f1a")
    }, G.sceneT, "y", -1)
    boutonRetour(retour)
    if !ames { return }
    var saut = 0.0
    if let a = G.achat, G.t - a.t < 0.3 { saut = -Math.round(Math.sin((G.t - a.t) / 0.3 * Math.PI) * 2) }
    let ws = Double(largeurTexte(String(sauve.ames)))
    texte(ctx, String(sauve.ames), mx + 6, st + 27 + saut, "#bfe0ff", 1, "c")
    ctx.drawImage(sp("ame").n, Math.round(mx - ws / 2 - 2), st + 29 + saut)
}
func onglets(_ noms: [String], _ x: Double, _ y: Double, _ w: Double) {
    let wo = Math.floor((w - Double(noms.count - 1) * 3) / Double(noms.count))
    for (i, n) in noms.enumerated() {
        let xo = x + Double(i) * (wo + 3), actif = G.page == i, cle = "onglet" + String(i), bas = appuye(cle)
        panneau(xo, y, wo, 15, bas ? "#ffffff" : (actif ? "#e3b44c" : "#3b3358"), actif ? "#3a2414" : "#14101f")
        texte(ctx, n, xo + wo / 2, y + 4, actif ? "#ffe08a" : "#8a84ac", 1, "c")
        if !actif { G.ui.append(ZoneUi(x: xo, y: y - 3, w: wo, h: 21, fn: { G.page = i; G.fiche = nil }, cle: cle)) }
    }
}
/// prix en âmes, aligné à droite
private func prixAmes(_ cout: Int, _ xd: Double, _ y: Double, _ ok: Bool, _ refuse: Bool) {
    let dx = refuse ? Math.round(Math.sin((G.t - G.refus!.t) * 40) * 2) : 0
    texte(ctx, String(cout), xd + dx, y, refuse ? "#ff5a5a" : (ok ? "#bfe0ff" : "#6b6798"), 1, "d")
    ctx.drawImage(sp("ame").n, xd - 5 - Double(largeurTexte(String(cout))) + dx, y + 2)
}
private func refusDe(_ id: String) -> Bool { G.refus != nil && G.refus!.id == id && G.t - G.refus!.t < 0.5 }
private func achatDe(_ id: String) -> Bool { G.achat != nil && G.achat!.id == id && G.t - G.achat!.t < 0.4 }

// ------------------------------------------------------------------ accueil
let MOTS_OSCAR: [(String, String)] = [
    ("ENCORE TOI ? JE DORMAIS. DEPUIS 1712.", "YOU AGAIN? I WAS ASLEEP. SINCE 1712."),
    ("TU APPUIES SUR UN CRÂNE. RÉFLÉCHIS À TA VIE.", "YOU ARE POKING A SKULL. THINK ABOUT YOUR LIFE."),
    ("JE N'AI PAS DE VENTRE, MAIS J'AI FAIM. EXPLIQUE-MOI.", "NO STOMACH, YET I'M HUNGRY. EXPLAIN THAT."),
    ("SI TU MEURS, JE GARDE TES BOTTES.", "IF YOU DIE, I'M KEEPING YOUR BOOTS."),
    ("UN JOUR, J'AI EU DES CHEVEUX. C'ÉTAIT PIRE.", "I HAD HAIR ONCE. IT WAS WORSE."),
    ("LA PORTE EST EN BAS. ENFIN, LE BOUTON.", "THE DOOR IS DOWN THERE. WELL, THE BUTTON."),
    ("JE TE CONSEILLERAIS BIEN, MAIS TU N'ÉCOUTES PAS.", "I'D GIVE YOU ADVICE, BUT YOU DON'T LISTEN."),
    ("ARRÊTE, ÇA CHATOUILLE. NON, C'EST FAUX. JE N'AI PLUS DE NERFS.", "STOP, THAT TICKLES. NO IT DOESN'T. I HAVE NO NERVES."),
    ("TU SAIS QUE CE JEU SE JOUE AVEC LES MONSTRES ?", "YOU KNOW THE GAME IS ABOUT THE MONSTERS, RIGHT?"),
    ("BRAVO. DIX FOIS. IL Y A UN PRIX POUR ÇA. SI, VRAIMENT.", "WELL DONE. TEN TIMES. THERE'S A PRIZE. NO, REALLY."),
    ("LAISSE-MOI DORMIR.", "LET ME SLEEP."),
]
func derangerOscar() {
    compter("oscar")
    G.oscarN = min(MOTS_OSCAR.count - 1, max(0, compte("oscar") <= 10 ? compte("oscar") - 1 : Int(Math.floor(Math.random() * Double(MOTS_OSCAR.count)))))
    G.oscarT = 0
    _ = verifierSerments(); sauver()
    SFX.jouer("os")
}
func armeAchetable() -> Bool {
    ARMES.contains { !sauve.armes.contains($0.id) && sauve.ames >= $0.prix } || POUVOIRS.contains { !sauve.pouvoirs.contains($0.id) && sauve.ames >= $0.prix }
}

func dessinerAccueil() {
    ctx.drawImage(accueilCnv, 0, 0)
    let t0 = G.sceneT, lw = Double(LW), lh = Double(LH), st = Double(ST)
    // braises qui tombent doucement
    for i in 0..<18 {
        let vy = Double(5 + (i % 4) * 3), yb = (Double(i * 53) + G.t * vy).truncatingRemainder(dividingBy: lh * 0.62)
        let xb = ((Double(i) * 37.7).truncatingRemainder(dividingBy: lw) + Math.sin(G.t * 0.8 + Double(i)) * 5 + lw).truncatingRemainder(dividingBy: lw)
        ctx.globalAlpha = 0.35 + 0.3 * Math.sin(G.t * 2 + Double(i))
        ctx.fillStyle = i % 3 != 0 ? "#ff8a7a" : "#ffd27a"
        ctx.fillRect(Math.round(xb), Math.round(yb), 1, 1)
    }
    ctx.globalAlpha = 1
    // chauves-souris qui passent devant la lune
    for i in 0..<3 {
        let v = Double(12 + i * 6), xc = (G.t * v + Double(i * 70)).truncatingRemainder(dividingBy: lw + 40) - 20
        let yc = Double(ST + 64 + i * 24) + Math.sin(G.t * 2.3 + Double(i * 2)) * 6
        let s = Int(Math.floor(G.t * 8 + Double(i))) % 2 != 0 ? sp("chauveNuit2") : sp("chauveNuit")
        ctx.drawImage(s.n, Math.round(xc), Math.round(yc))
    }
    avec(0, {
        boutonIcone("aide", 5, st + 3, { x, y in texte(ctx, "?", x - 2, y - 3, "#f2eefc", 1) }, lancerTuto)
        boutonIcone("reglages", lw - 23, st + 3, { x, y in engrenage(x, y) }, { ouvrirReglages("accueil") })
    }, t0, "y", -1)
    // titre : lettres qui ondulent
    let titre = "LUNACRYPT", sc = 3, e = entree(0, t0)
    // espacement resserré si l'écran est étroit (9 lettres en gros)
    let ecart = largeurTexte(titre, sc) > LW - 8 ? 1 : sc
    let larg = titre.reduce(-ecart) { $0 + glyphe($1).w * sc + ecart }
    var cx = Math.round(lw / 2 - Double(larg) / 2)
    ctx.save(); ctx.globalAlpha = e.a; ctx.translate(0, -e.d)
    for (i, ch) in titre.enumerated() {
        texte(ctx, String(ch), cx, st + 28 + flotte(2.2, 2, Double(i) * 0.55), "#f2eefc", sc, "g", "#07050c", "#8e1b2a")
        cx += Double(glyphe(ch).w * sc + ecart)
    }
    ctx.restore()
    // la lune de ce soir, la vraie : elle change un peu la partie
    let ph = PHASES[indexLune(phaseLune())]
    avec(1, {
        texte(ctx, L("CE SOIR : ", "TONIGHT: ") + L(ph.nom, ph.nomEn), lw / 2, st + 57, "#ffd9a8", 1, "c")
        texte(ctx, L(ph.effet, ph.effetEn), lw / 2, st + 66, "#ff9f90", 1, "c")
    }, t0)
    let sol = Math.floor(lh * 0.6) + 6
    avec(2, {
        let saut = Math.sin(G.t * 2) * 2
        ombre(lw / 2, sol - 2, saut < 0 ? 26 : 30)
        ctx.drawImage(sp("heros3").n, Math.round(lw / 2 - 21), Math.round(sol - 52 + saut))
        let ox = lw / 2 + 32, oy = sol - 24 + flotte(2.4, 2)
        ombre(ox + 1, sol - 2, 14)
        let parle = G.oscarN >= 0 && G.oscarT < 1.4
        ctx.drawImage(sp("crane3").n, Math.round(ox - 7), Math.round(oy + (parle ? Double(Int(Math.floor(G.t * 14)) % 2) : 0)))
    }, t0)
    G.ui.append(ZoneUi(x: lw / 2 + 18, y: sol - 36, w: 34, h: 36, fn: derangerOscar, cle: nil))
    if G.oscarN >= 0 && G.oscarT < 4.5 {
        let m = MOTS_OSCAR[G.oscarN], wi = 118, l = couper(L(m.0, m.1), wi - 10), hb = Double(l.count * 9 + 8)
        let xb = lw - Double(wi) - 6, yb = sol - 62 - hb
        ctx.save(); ctx.globalAlpha = Math.min(1, Math.min(G.oscarT * 8, (4.5 - G.oscarT) * 3))
        panneau(xb, yb, Double(wi), hb, "#e3b44c", "#14101f")
        ctx.fillStyle = "#e3b44c"
        for k in 0..<7 { ctx.fillRect(Math.floor(lw / 2) + 30 + Double(k) * 0.5, yb + hb + Double(k * 3), Double(7 - k), 3) }
        for (k, t) in l.enumerated() { texte(ctx, t, xb + 5, yb + 5 + Double(k * 9), "#f2eefc", 1, "g", nil) }
        ctx.restore()
    }
    let w = Double(min(LW - 20, 134)), x = Math.floor((lw - w) / 2)
    var y = sol + 12
    let ouvert = dernierMonde(), mo = sauve.mondes![ouvert]
    let meilleur = sauve.parties == 0 ? L("AUCUNE PARTIE POUR L'INSTANT", "NO RUN YET") : nomChap(ouvert) + " · " + (mo.fini ? L("LIBÉRÉ", "CLEARED") : String(mo.meilleur) + "/" + String(NIVEAUX))
    let ym = y
    avec(3, { texte(ctx, meilleur, lw / 2, ym, "#7fb4ff", 1, "c") }, t0)
    y += 11
    let ya = y
    avec(4, { texte(ctx, L("ÂMES : ", "SOULS: ") + String(sauve.ames), lw / 2, ya, "#b9b2d6", 1, "c") }, t0)
    y = Math.max(y + 12, Double(LH - SB - 84))
    let yj = y + flotte(3, 1), y1 = y + 35, y2 = y + 57
    avec(5, { bouton(L("JOUER", "PLAY"), x, yj, w, 28, "or", { SFX.jouer("choix"); if sauve.tuto == true { ouvrirCarte() } else { lancerTuto() } }, 2, true) }, t0)
    let wd = Math.floor((w - 4) / 2)
    avec(6, {
        bouton("TALENTS", x, y1, wd, 19, "sombre", { ouvrirEcran("talents") }, 1, talentAchetable())
        bouton(L("ARMES", "WEAPONS"), x + w - wd, y1, wd, 19, "sombre", { G.retourArmes = "accueil"; ouvrirEcran("armes") }, 1, armeAchetable())
    }, t0)
    avec(7, {
        bouton(L("BESTIAIRE", "BESTIARY"), x, y2, wd, 19, "sombre", { ouvrirEcran("bestiaire") })
        bouton(L("SERMENTS", "OATHS"), x + w - wd, y2, wd, 19, "sombre", { _ = verifierSerments(); sauve.nouveautes = 0; sauver(); ouvrirEcran("serments") }, 1, sauve.nouveautes > 0)
    }, t0)
}

// ------------------------------------------------------------------ talents
private let PAGES_TALENTS: [[String]] = [["vigueur", "tranchant", "agilite", "armure", "sangfroid"], ["recolte", "chance", "lune", "relance", "premier"]]
func dessinerTalents() {
    enTete("TALENTS", true, { G.scene = "accueil" })
    let w = Double(min(LW - 10, 152)), x = Math.floor((Double(LW) - w) / 2), hc = 42.0
    var y = Double(ST + 42)
    onglets([L("COMBAT", "COMBAT"), L("DESTIN", "FATE")], x, y, w)
    y += 21
    let page = max(0, min(1, G.page))
    for (i, id) in PAGES_TALENTS[page].enumerated() {
        guard let t = TALENTS.first(where: { $0.id == id }) else { continue }
        let n = nivTalent(t.id), cout = coutTalent(t), max = n >= t.max, ok = !max && sauve.ames >= cout
        let cle = "talent" + id, bas = appuye(cle), yy = y + (bas ? 1 : 0), brille = achatDe(id), refuse = refusDe(id)
        avec(i + 1, {
            let bord = brille || bas ? "#ffffff" : (max ? "#e3b44c" : (ok ? "#7fb4ff" : "#3b3358"))
            panneau(x, yy, w, hc, bord, brille ? "#3a2a14" : (bas ? "#231a36" : "#14101f"))
            ctx.fillStyle = "#07050c"; ctx.fillRect(x + 4, yy + 7, 28, 28)
            let ic = SPicones[t.icone] ?? sp("")
            ctx.drawImage(ic.n, Math.round(x + 18 - Double(ic.w) / 2), Math.round(yy + 21 - Double(ic.h) / 2) + (brille ? -1 : 0))
            texte(ctx, L(t.nom, t.nomEn), x + 36, yy + 5, "#ffffff", 1)
            if max { texte(ctx, "MAX", x + w - 5, yy + 5, "#e3b44c", 1, "d") } else { prixAmes(cout, x + w - 5, yy + 5, ok, refuse) }
            // un petit carré par niveau
            for k in 0..<t.max { ctx.fillStyle = k < n ? "#e3b44c" : "#3b3358"; ctx.fillRect(x + 36 + Double(k * 6), yy + 15, 4, 3) }
            let effet = L(t.fr(min(t.max, n + 1)), t.en(min(t.max, n + 1)))
            for (k, l) in couper(effet, Int(w) - 41).prefix(2).enumerated() { texte(ctx, l, x + 36, yy + 21 + Double(k * 9), max ? "#b9b2d6" : "#c9c3e0", 1, "g", nil) }
        }, G.sceneT, "x", i % 2 != 0 ? -1 : 1)
        G.ui.append(ZoneUi(x: x, y: y, w: w, h: hc, fn: { acheterTalent(t) }, cle: cle))
        y += hc + 4
    }
}

// ------------------------------------------------------------------ armurerie : armes et pouvoirs de lune
private func acheterOuEquiper(_ id: String, _ prix: Int, _ possedes: WritableKeyPath<Sauvegarde, [String]>, _ choisi: WritableKeyPath<Sauvegarde, String>) {
    if sauve[keyPath: possedes].contains(id) { sauve[keyPath: choisi] = id; sauver(); SFX.jouer("choix"); return }
    if sauve.ames < prix { G.refus = Marque(id: id, t: G.t); return }
    sauve.ames -= prix
    sauve[keyPath: possedes].append(id); sauve[keyPath: choisi] = id; sauver()
    G.achat = Marque(id: id, t: G.t); SFX.jouer("niveau")
}
func dessinerArmurerie() {
    enTete(L("ARMURERIE", "ARMORY"), true, { G.scene = G.retourArmes })
    let w = Double(min(LW - 10, 152)), x = Math.floor((Double(LW) - w) / 2), hc = 56.0
    var y = Double(ST + 42)
    onglets([L("ARMES", "WEAPONS"), L("POUVOIRS", "POWERS")], x, y, w)
    y += 21
    let armes = G.page == 0
    let liste: [(id: String, nom: String, desc: String, icone: String, prix: Int)] = armes
        ? ARMES.map { ($0.id, L($0.nom, $0.nomEn), L($0.desc, $0.descEn), $0.icone, $0.prix) }
        : POUVOIRS.map { ($0.id, L($0.nom, $0.nomEn), L($0.desc, $0.descEn), $0.icone, $0.prix) }
    for (i, a) in liste.enumerated() {
        let aMoi = (armes ? sauve.armes : sauve.pouvoirs).contains(a.id), pris = (armes ? sauve.arme : sauve.pouvoir) == a.id, ok = !aMoi && sauve.ames >= a.prix
        let cle = "arme" + a.id, bas = appuye(cle), yy = y + (bas ? 1 : 0), brille = achatDe(a.id)
        avec(i + 1, {
            panneau(x, yy, w, hc, brille || bas ? "#ffffff" : (pris ? "#e3b44c" : (ok ? "#7fb4ff" : "#3b3358")), brille ? "#3a2a14" : (pris ? "#241a10" : "#14101f"))
            ctx.fillStyle = "#07050c"; ctx.fillRect(x + 4, yy + 5, 30, 30)
            let ic = SPicones[a.icone] ?? sp("")
            ctx.save(); ctx.globalAlpha *= aMoi || ok ? 1 : 0.55
            ctx.drawImage(ic.n, Math.round(x + 19 - Double(ic.w) / 2), Math.round(yy + 20 - Double(ic.h) / 2) + (pris ? flotte(3, 1.5) : 0)); ctx.restore()
            texte(ctx, a.nom, x + 38, yy + 4, "#ffffff", 1)
            for (k, l) in couper(a.desc, Int(w) - 42).prefix(4).enumerated() { texte(ctx, l, x + 38, yy + 14 + Double(k * 9), "#c9c3e0", 1, "g", nil) }
            if pris { texte(ctx, L(armes ? "EN MAIN" : "CHOISI", "ON"), x + w - 5, yy + 4, "#ffe08a", 1, "d") }
            else if aMoi { texte(ctx, L("À TOI", "OWNED"), x + w - 5, yy + 4, "#8a84ac", 1, "d", nil) }
            else { prixAmes(a.prix, x + w - 5, yy + 4, ok, refusDe(a.id)) }
        }, G.sceneT, "x", i % 2 != 0 ? -1 : 1)
        G.ui.append(ZoneUi(x: x, y: y, w: w, h: hc, fn: { if armes { acheterOuEquiper(a.id, a.prix, \.armes, \.arme) } else { acheterOuEquiper(a.id, a.prix, \.pouvoirs, \.pouvoir) } }, cle: cle))
        y += hc + 4
    }
}

// ------------------------------------------------------------------ bestiaire
private func dansCase(_ s: Sprite, _ x: Double, _ y: Double, _ c: Double, _ connu: Bool) {
    ctx.save(); ctx.beginPath(); ctx.rect(x, y, c, c); ctx.clip()
    let px = Math.round(x + c / 2 - Double(s.w) / 2), py = Math.round(y + c / 2 - Double(s.h) / 2)
    if connu { ctx.drawImage(s.n, px, py) } else { ctx.globalAlpha *= 0.13; ctx.drawImage(s.bn, px, py) }
    ctx.restore()
}
private func portraitBestiaire(_ id: String) -> Sprite {
    let p = ["nyctale": "portraitNyctale", "comte": "portraitComte", "roi": "portraitRoi", "dame": "portraitDame", "diva": "portraitDiva", "lune": "portraitLune"][id]
    if id == "comte" { spritesComte() }
    if let p = p, let s = SP[p] { return s }
    return spriteBestiaire(id)
}
func dessinerBestiaire() {
    enTete(L("BESTIAIRE", "BESTIARY"), false, { G.scene = "accueil" })
    let col = 5, c = 29.0, w = Double(col) * (c + 1) - 1, x = Math.floor((Double(LW) - w) / 2)
    let y0 = Double(ST + 40)
    let connus = BESTIAIRE.filter { sauve.vus[$0.id] != nil }.count
    texte(ctx, String(connus) + "/" + String(BESTIAIRE.count) + L(" RENCONTRÉS", " MET"), Double(LW) / 2 + 6, Double(ST + 27), "#b9b2d6", 1, "c")
    if G.fiche == nil { G.fiche = BESTIAIRE.first { sauve.vus[$0.id] != nil }?.id ?? BESTIAIRE[0].id }
    avec(1, {
        for (i, f) in BESTIAIRE.enumerated() {
            let xc = x + Double(i % col) * (c + 1), yc = y0 + Double(i / col) * (c + 1), choisi = G.fiche == f.id
            ctx.fillStyle = choisi ? "#e3b44c" : "#2a2440"; ctx.fillRect(xc, yc, c, c)
            ctx.fillStyle = choisi ? "#2a1c10" : "#0d0a16"; ctx.fillRect(xc + 1, yc + 1, c - 2, c - 2)
            dansCase(portraitBestiaire(f.id), xc + 1, yc + 1, c - 2, sauve.vus[f.id] != nil)
            G.ui.append(ZoneUi(x: xc, y: yc, w: c + 1, h: c + 1, fn: { G.fiche = f.id; SFX.jouer("ui") }, cle: nil))
        }
    }, G.sceneT)
    guard let f = BESTIAIRE.first(where: { $0.id == G.fiche }) else { return }
    let vaincus = sauve.vus[f.id], connu = vaincus != nil
    let yf = y0 + Double((BESTIAIRE.count + col - 1) / col) * (c + 1) + 5, wf = Double(min(LW - 10, 156)), xf = Math.floor((Double(LW) - wf) / 2)
    let lignes = couper(connu ? L(f.mot, f.motEn) : L("JE NE L'AI PAS ENCORE VU. ENFIN, SI. MAIS JE NE DIRAI RIEN.", "I HAVEN'T SEEN IT YET. WELL, I HAVE. BUT I WON'T TELL."), Int(wf) - 50)
    let hf = Math.max(48, Double(27 + lignes.count * 9))
    avec(2, {
        panneau(xf, yf, wf, hf, "#e3b44c", "#14101f")
        ctx.fillStyle = "#07050c"; ctx.fillRect(xf + 4, yf + 5, 36, 36)
        dansCase(portraitBestiaire(f.id), xf + 5, yf + 6, 34, connu)
        texte(ctx, connu ? L(f.nom, f.nomEn) : "???", xf + 45, yf + 4, "#ffd27a", 1)
        texte(ctx, connu ? L("VAINCUS : ", "SLAIN: ") + String(vaincus!) : L("PAS ENCORE CROISÉ", "NOT MET YET"), xf + 45, yf + 13, "#8a84ac", 1, "g", nil)
        for (k, l) in lignes.enumerated() { texte(ctx, l, xf + 45, yf + 23 + Double(k * 9), "#f2eefc", 1, "g", nil) }
    })
}

// ------------------------------------------------------------------ serments
func dessinerSerments() {
    enTete(L("SERMENTS", "OATHS"), false, { G.scene = "accueil" })
    let par = 5, pages = (SERMENTS.count + par - 1) / par, page = max(0, min(pages - 1, G.page))
    let w = Double(min(LW - 10, 154)), x = Math.floor((Double(LW) - w) / 2), hc = 44.0
    texte(ctx, String(sauve.serments.count) + "/" + String(SERMENTS.count) + L(" TENUS", " KEPT"), Double(LW) / 2 + 6, Double(ST + 27), "#b9b2d6", 1, "c")
    var y = Double(ST + 40)
    // les serments déjà tenus passent à la fin
    let ordre = SERMENTS.filter { !sauve.serments.contains($0.id) } + SERMENTS.filter { sauve.serments.contains($0.id) }
    for (i, s) in ordre.dropFirst(page * par).prefix(par).enumerated() {
        let tenu = sauve.serments.contains(s.id), n = min(s.but, s.ou()), yy = y
        avec(i + 1, {
            panneau(x, yy, w, hc, tenu ? "#e3b44c" : "#3b3358", tenu ? "#241a10" : "#14101f")
            let ic = SPicones["serment"] ?? sp("")
            ctx.save(); ctx.globalAlpha *= tenu ? 1 : 0.35; ctx.drawImage(ic.n, Math.round(x + 17 - Double(ic.w) / 2), Math.round(yy + 17 - Double(ic.h) / 2)); ctx.restore()
            texte(ctx, L(s.nom, s.nomEn), x + 33, yy + 4, tenu ? "#ffe08a" : "#ffffff", 1)
            for (k, l) in couper(L(s.desc, s.descEn), Int(w) - 38).prefix(2).enumerated() { texte(ctx, l, x + 33, yy + 14 + Double(k * 9), "#c9c3e0", 1, "g", nil) }
            if tenu { texte(ctx, L("TENU", "KEPT"), x + 33, yy + 33, "#e3b44c", 1, "g", nil) }
            else {
                ctx.fillStyle = "#07050c"; ctx.fillRect(x + 33, yy + 35, 52, 5)
                ctx.fillStyle = "#7fb4ff"; ctx.fillRect(x + 34, yy + 36, Math.round(50 * Double(n) / Double(s.but)), 3)
                texte(ctx, String(n) + "/" + String(s.but), x + 88, yy + 33, "#8a84ac", 1, "g", nil)
            }
            texte(ctx, "+" + String(s.prix), x + 17, yy + 33, tenu ? "#8a7a5a" : "#bfe0ff", 1, "c", nil)
        }, G.sceneT, "x", i % 2 != 0 ? -1 : 1)
        y += hc + 3
    }
    let yb = Double(ST + 40) + Double(par) * (hc + 3) + 3
    if page > 0 { bouton("<", x, yb, 40, 18, "sombre", { G.page = page - 1 }) }
    if page < pages - 1 { bouton(">", x + w - 40, yb, 40, 18, "sombre", { G.page = page + 1 }) }
    texte(ctx, String(page + 1) + "/" + String(pages), Double(LW) / 2, yb + 6, "#b9b2d6", 1, "c")
}

// ------------------------------------------------------------------ préparation d'une partie
/// lunes noires permises : une de plus que la plus haute déjà battue, dans un monde libéré
func noiresPermises(_ i: Int) -> Int { let m = sauve.mondes![i]; return m.fini ? min(5, max(1, m.noires)) : 0 }
func ouvrirPreparation(_ i: Int) {
    // rien à choisir au début : on part tout de suite
    if sauve.armes.count < 2 && sauve.pouvoirs.count < 2 && !sauve.mondes![i].fini { lancerMonde(i); return }
    G.choixMonde = i; G.choixNoires = min(G.choixNoires, noiresPermises(i))
    ouvrirEcran("preparation")
}
private func rangee(_ cle0: String, _ liste: [(id: String, icone: String)], _ possedes: [String], _ choisi: String, _ y: Double, _ fn: @escaping (String) -> Void) {
    let c = 32.0, gap = 5.0, n = Double(liste.count), x0 = Math.floor((Double(LW) - n * c - (n - 1) * gap) / 2)
    for (i, a) in liste.enumerated() {
        let x = x0 + Double(i) * (c + gap), ok = possedes.contains(a.id), pris = ok && a.id == choisi, cle = cle0 + a.id, bas = appuye(cle), yy = y + (bas ? 1 : 0)
        panneau(x, yy, c, c, bas ? "#ffffff" : (pris ? "#ffe08a" : "#3b3358"), pris ? "#3a2414" : "#0d0a16")
        let ic = SPicones[a.icone] ?? sp("")
        ctx.save(); ctx.globalAlpha *= ok ? (pris ? 1 : 0.75) : 0.22
        ctx.drawImage(ic.n, Math.round(x + c / 2 - Double(ic.w) / 2), Math.round(yy + c / 2 - Double(ic.h) / 2) + (pris ? flotte(3, 1.5) : 0)); ctx.restore()
        if !ok { cadenas(x + c / 2, yy + c / 2 + 1) }
        G.ui.append(ZoneUi(x: x - 2, y: y, w: c + 4, h: c, fn: { fn(a.id) }, cle: cle))
    }
}
/// début du texte de la phase de lune : décalé à gauche si l'effet est long, pour ne jamais sortir de l'écran
func xTextePhase(_ ph: Phase) -> Double {
    let w = max(largeurTexte(L(ph.nom, ph.nomEn)), largeurTexte(L(ph.effet, ph.effetEn)))
    return Math.min(Double(LW) / 2 - 44, Double(LW - 5 - w))
}
func dessinerPreparation() {
    let i = G.choixMonde, m = sauve.mondes![i], lw = Double(LW), mx = lw / 2
    ctx.drawImage(accueilCnv, 0, 0)
    voile(Math.min(0.8, 0.5 + G.sceneT * 3))
    boutonRetour({ G.scene = "carte" })
    var y = Double(ST + 8)
    avec(0, {
        texte(ctx, L("MONDE ", "WORLD ") + String(i + 1), mx, y, CHAPITRES[i].accent, 1, "c")
        texte(ctx, nomChap(i), mx, y + 11, "#f2eefc", largeurTexte(nomChap(i), 2) <= LW - 8 ? 2 : 1, "c")
    }, G.sceneT, "y", -1)
    y += 32
    let ph = PHASES[indexLune(phaseLune())], yp = y, xp = xTextePhase(ph)
    avec(1, {
        dessinerLune(ctx, xp - 14, yp + 9, 9, phaseLune(), "#f4eed2", "#d8cfa8", "#c9bf95", "#1b1730")
        texte(ctx, L(ph.nom, ph.nomEn), xp, yp + 1, "#ffd9a8", 1)
        texte(ctx, L(ph.effet, ph.effetEn), xp, yp + 11, "#b9b2d6", 1, "g", nil)
    })
    y += 28
    let ya = y, A = armeDe(sauve.arme)
    avec(2, {
        texte(ctx, L("TON ARME", "YOUR WEAPON"), mx, ya, "#e3b44c", 1, "c")
        rangee("choixArme", ARMES.map { ($0.id, $0.icone) }, sauve.armes, sauve.arme, ya + 11) { id in
            if sauve.armes.contains(id) { sauve.arme = id; sauver() } else { G.retourArmes = "preparation"; ouvrirEcran("armes", 0) }
        }
        texte(ctx, L(A.nom, A.nomEn), mx, ya + 47, "#f2eefc", 1, "c")
    })
    y += 62
    let yo = y, P = pouvoirDe(sauve.pouvoir)
    avec(3, {
        texte(ctx, L("TON POUVOIR DE LUNE", "YOUR MOON POWER"), mx, yo, "#e3b44c", 1, "c")
        rangee("choixPouvoir", POUVOIRS.map { ($0.id, $0.icone) }, sauve.pouvoirs, sauve.pouvoir, yo + 11) { id in
            if sauve.pouvoirs.contains(id) { sauve.pouvoir = id; sauver() } else { G.retourArmes = "preparation"; ouvrirEcran("armes", 1) }
        }
        texte(ctx, L(P.nom, P.nomEn), mx, yo + 47, "#f2eefc", 1, "c")
    })
    y += 62
    let maxi = noiresPermises(i), yn = y
    if m.fini {
        avec(4, {
            texte(ctx, L("LUNES NOIRES", "BLACK MOONS"), mx, yn, "#c0a8ff", 1, "c")
            for k in 0..<5 {
                let x = mx + Double(k - 2) * 17, prise = k < G.choixNoires, ouverte = k < maxi
                poserDisque(x, yn + 18, 7, prise ? "#c0a8ff" : (ouverte ? "#5a5280" : "#2a2440"), 1)
                poserDisque(x, yn + 18, 6, prise ? "#0a0612" : "#14101f", 1)
                if prise { poserDisque(x - 2, yn + 16, 2, "#4a3a70", 0.8) } else if !ouverte { ctx.fillStyle = "#4a4670"; ctx.fillRect(x - 1, yn + 17, 2, 2) }
                if ouverte { G.ui.append(ZoneUi(x: x - 9, y: yn + 8, w: 17, h: 21, fn: { G.choixNoires = G.choixNoires == k + 1 ? k : k + 1; SFX.jouer("ui") }, cle: nil)) }
            }
            let t = G.choixNoires == 0 ? L("POUR UN MONDE PLUS DUR", "FOR A HARDER WORLD")
                : L("ENNEMIS +" + String(G.choixNoires * 20) + " %, ÂMES +" + String(G.choixNoires * 25) + " %", "FOES +" + String(G.choixNoires * 20) + " %, SOULS +" + String(G.choixNoires * 25) + " %")
            texte(ctx, t, mx, yn + 30, "#b9b2d6", 1, "c", nil)
        })
    }
    let w = Double(min(LW - 20, 134)), x = Math.floor((lw - w) / 2), yb = Double(LH - SB - 38)
    avec(5, { bouton(L("JOUER", "PLAY"), x, yb + flotte(3, 1), w, 28, "or", { SFX.jouer("choix"); lancerMonde(i, G.choixNoires) }, 2, true) })
}

// ------------------------------------------------------------------ fin de partie
func dessinerFin() {
    guard let f = G.fin else { return }
    voile(Math.min(0.88, G.sceneT * 3))
    var y = Double(ST + 40)
    let titre = f.victoire ? (f.quotidien ? L("NUIT TERMINÉE !", "NIGHT CLEARED!") : L("MONDE LIBÉRÉ !", "WORLD CLEARED!")) : L("TU ES TOMBÉ", "YOU FELL")
    let sct = largeurTexte(titre, 2) <= LW - 8 ? 2 : 1, yT = y
    avec(0, { texte(ctx, titre, Double(LW) / 2, yT + flotte(2, 2), f.victoire ? "#e3b44c" : "#ff5a5a", sct, "c", "#07050c", "#5a0f1a") }, G.sceneT, "y", -1)
    y += 24
    var lignes: [(String, String)] = []
    if f.victoire, let nv = f.nouveau { lignes += [(L("NOUVEAU MONDE OUVERT :", "NEW WORLD UNLOCKED:"), "#7fb4ff"), (nomChap(nv), "#ffd27a")] }
    else { lignes += [(f.quotidien ? L("NUIT DU JOUR", "NIGHT OF THE DAY") : nomChap(f.ch), "#b9b2d6"), (L("SALLE ", "ROOM ") + String(f.salle + 1) + "/" + String(f.total), "#f2eefc")] }
    if !f.victoire && !nomEnnemi(f.tueur).isEmpty { lignes.append((L("COUPABLE : ", "CULPRIT: ") + nomEnnemi(f.tueur), "#ff9f90")) }
    lignes += [(L("NIVEAU ", "LEVEL ") + String(f.niveau), "#f2eefc"), (L("ENNEMIS VAINCUS : ", "ENEMIES SLAIN: ") + String(f.tues), "#f2eefc"),
               (L("ÂMES GAGNÉES : ", "SOULS EARNED: ") + String(f.ames) + (f.bonus != 0 ? " +" + String(f.bonus) : ""), "#bfe0ff")]
    if f.noires > 0 { lignes.append((L("LUNES NOIRES : ", "BLACK MOONS: ") + String(f.noires), "#c0a8ff")) }
    for (i, lc) in lignes.enumerated() { let yl = y; avec(i + 1, { texte(ctx, lc.0, Double(LW) / 2, yl, lc.1, 1, "c") }); y += 12 }
    y += 4
    // serments tenus pendant la partie
    let w = Double(min(LW - 20, 134)), x = Math.floor((Double(LW) - w) / 2)
    for (i, id) in f.serments.prefix(3).enumerated() {
        guard let s = SERMENTS.first(where: { $0.id == id }) else { continue }
        let yl = y
        avec(i + 5, {
            panneau(x, yl, w, 21, "#e3b44c", "#241a10")
            texte(ctx, L("SERMENT TENU", "OATH KEPT"), x + 5, yl + 3, "#e3b44c", 1, "g", nil)
            texte(ctx, "+" + String(s.prix), x + w - 5, yl + 3, "#bfe0ff", 1, "d", nil)
            texte(ctx, L(s.nom, s.nomEn), x + 5, yl + 12, "#ffe08a", 1, "g", nil)
        }, G.sceneT, "x")
        y += 24
    }
    if f.serments.count > 3 { let yl = y; avec(8, { texte(ctx, L("ET ENCORE ", "AND ") + String(f.serments.count - 3) + L("", " MORE"), Double(LW) / 2, yl, "#e3b44c", 1, "c") }); y += 11 }
    // les boutons restent en bas, sous le pouce
    let yb1 = Math.max(y + 8, Double(LH - SB - 72)), yb2 = yb1 + 32
    if f.quotidien { avec(7, { bouton(L("PARTAGER", "SHARE"), x, yb1, w, 24, "or", partagerNuit, 1, true) }) }
    else { avec(7, { bouton(L("REJOUER", "PLAY AGAIN"), x, yb1, w, 24, "or", { nouvellePartie(ModePartie(ch: f.ch, noires: f.noires)) }, 1, true) }) }
    let wd = Math.floor((w - 4) / 2)
    avec(8, {
        bouton("TALENTS", x, yb2, wd, 20, "sombre", { G.partie = nil; G.grille = nil; ouvrirEcran("talents") }, 1, talentAchetable())
        bouton(L("CARTE", "MAP"), x + w - wd, yb2, wd, 20, "sombre", ouvrirCarte)
    })
}
