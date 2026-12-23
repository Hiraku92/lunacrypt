import Foundation

// Rencontres : le colporteur (on paie avec les âmes de la partie), l'autel maudit (un pacte : un avantage contre un prix),
// l'épreuve en trois vagues et son coffre. Puis les compteurs et les serments (défis gardés pour toujours).

// ------------------------------------------------------------------ colporteur
struct Article { let id, icone, nom, nomEn, desc, descEn: String; let prix: Double; let f: (Heros, Partie) -> Void }
let ARTICLES: [Article] = [
    Article(id: "fiole", icone: "fiole", nom: "FIOLE", nomEn: "VIAL", desc: "TU RÉCUPÈRES 40 % DE TA VIE.", descEn: "YOU RECOVER 40 % OF YOUR LIFE.", prix: 38,
            f: { h, _ in h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * 0.4)); SFX.jouer("soin") }),
    Article(id: "don", icone: "premier", nom: "UN DON", nomEn: "A SKILL", desc: "TROIS CARTES, TU EN GARDES UNE.", descEn: "THREE CARDS, YOU KEEP ONE.", prix: 85,
            f: { _, p in p.enAttente += 1; ouvrirDon() }),
    Article(id: "vie", icone: "vitalite", nom: "CŒUR EN BOCAL", nomEn: "HEART IN A JAR", desc: "VIE MAXIMALE +10 %.", descEn: "MAX LIFE +10 %.", prix: 62,
            f: { h, _ in let g = Math.round(h.pvMax * 0.1); h.pvMax += g; h.pv += g; SFX.jouer("choix") }),
    Article(id: "lune", icone: "lune", nom: "LUNE DE POCHE", nomEn: "POCKET MOON", desc: "JAUGE DE LUNE PLEINE, ET +20 % POUR LA SUITE.", descEn: "FULL MOON GAUGE, AND +20 % FROM NOW ON.", prix: 45,
            f: { h, p in h.s.maree += 0.2; p.jauge = 1; p.jaugePrete = true; SFX.jouer("lunePrete") }),
    Article(id: "des", icone: "relance", nom: "DÉS PIPÉS", nomEn: "LOADED DICE", desc: "+2 RELANCES DE DONS.", descEn: "+2 SKILL REROLLS.", prix: 30,
            f: { _, p in p.relances += 2; SFX.jouer("choix") }),
]
/// les prix suivent la progression de la partie (et donc les âmes en poche)
func prixArticle(_ a: Article) -> Int { Int(Math.round(a.prix * (1 + Double(niveauEq()) / 22))) }
let PHRASES_COLPORTEUR: [(String, String)] = [
    ("TOUT EST D'OCCASION. SURTOUT LES CŒURS.", "EVERYTHING IS SECOND-HAND. ESPECIALLY THE HEARTS."),
    ("JE PRENDS LES ÂMES. PAS LES CHÈQUES.", "I TAKE SOULS. NO CHECKS."),
    ("SATISFAIT OU MORT. PERSONNE NE S'EST JAMAIS PLAINT.", "SATISFIED OR DEAD. NO ONE HAS EVER COMPLAINED."),
    ("LE CRÂNE QUI PARLE, IL EST À VENDRE ?", "THE TALKING SKULL, IS IT FOR SALE?"),
]

// ------------------------------------------------------------------ pactes
struct Pacte { let id, icone, nom, nomEn, bien, bienEn, prix, prixEn: String; let f: (Heros, Partie) -> Void }
let PACTES: [Pacte] = [
    Pacte(id: "sang", icone: "vampire", nom: "PACTE DE SANG", nomEn: "BLOOD PACT", bien: "UN DON ÉPIQUE", bienEn: "AN EPIC SKILL", prix: "-20 % DE VIE MAXIMALE", prixEn: "-20 % MAX LIFE",
          f: { h, p in h.pvMax = Math.round(h.pvMax * 0.8); h.pv = Math.min(h.pv, h.pvMax); G.donRare = 2; p.enAttente += 1; ouvrirDon() }),
    Pacte(id: "nuit", icone: "nuit", nom: "PACTE DE NUIT", nomEn: "NIGHT PACT", bien: "+30 % DE DÉGÂTS", bienEn: "+30 % DAMAGE", prix: "TOUTES LES SALLES SONT NOIRES", prixEn: "EVERY ROOM GOES DARK", f: { _, _ in SFX.jouer("pacte") }),
    Pacte(id: "hate", icone: "hate", nom: "PACTE DE HÂTE", nomEn: "HASTE PACT", bien: "+25 % DE CADENCE", bienEn: "+25 % ATTACK SPEED", prix: "ENNEMIS 12 % PLUS RAPIDES", prixEn: "ENEMIES 12 % FASTER", f: { _, _ in SFX.jouer("pacte") }),
    Pacte(id: "verre", icone: "miroir", nom: "PACTE DE VERRE", nomEn: "GLASS PACT", bien: "+25 % DE COUPS CRITIQUES", bienEn: "+25 % CRITICAL HITS", prix: "+25 % DE DÉGÂTS SUBIS", prixEn: "+25 % DAMAGE TAKEN",
          f: { h, _ in h.s.crit += 0.25; h.s.armure *= 1.25; SFX.jouer("pacte") }),
]
let PHRASES_PACTE: [(String, String)] = [
    ("LIS LES PETITES LIGNES. AH NON, C'EST DU SANG.", "READ THE FINE PRINT. OH WAIT, THAT'S BLOOD."),
    ("J'AI SIGNÉ UN PACTE UNE FOIS. REGARDE CE QU'IL RESTE.", "I SIGNED A PACT ONCE. LOOK WHAT'S LEFT."),
    ("ILS SONT TRÈS HONNÊTES. ILS ÉCRIVENT LE PRIX DESSOUS.", "THEY'RE VERY HONEST. THE PRICE IS WRITTEN BELOW."),
]

func entrerRencontre(_ r: () -> Double) {
    let p = G.partie!
    G.apparus = true; G.nettoyee = true; G.porteT = 0
    var s = Special(type: G.typeSalle, x: Double(ARW) / 2, y: autelY(), phrase: Int(Math.floor(r() * 12)))
    if s.type == "pacte" {
        var l = PACTES.filter { !p.pactes.contains($0.id) }.map { $0.id }
        while l.count > 2 { l.remove(at: Int(Math.floor(r() * Double(l.count)))) }
        s.pactes = l
        G.banniere = Banniere(t: 2.2, l1: { L("AUTEL MAUDIT", "CURSED ALTAR") }, l2: { L("RIEN N'OBLIGE À SIGNER", "NO ONE FORCES YOU") })
    } else {
        G.banniere = Banniere(t: 2.2, l1: { L("LE COLPORTEUR", "THE PEDDLER") }, l2: { L("PRIX D'AMI", "FRIENDLY PRICES") })
    }
    G.special = s
}

/// salle vidée : la porte s'ouvre ; l'épreuve laisse un coffre
func salleNettoyee() {
    let p = G.partie!
    G.nettoyee = true; G.porteT = 0
    G.zones.removeAll { !$0.ami }; G.ondes = []; G.rayons = []; G.frappes = []; G.eauT = Math.min(G.eauT, 0.6); G.nuitT = 0
    plusTard(0.25) { SFX.jouer("porte") }
    if p.tuto { return }
    if G.typeSalle == "boss" && G.heros.sansTouche { compter("bossParfait") }
    if G.typeSalle == "epreuve" {
        // le coffre se pose sur la case sûre la plus proche du centre
        let cx = Double(ARW) / 2, cy = autelY()
        var best = (x: cx, y: cy), bd = 1e9
        for ty in 2..<(AH - 3) { for tx in 0..<AW where sure(caseGrille(tx, ty)) {
            let x = Double(tx * TUILE + 5), y = Double(ty * TUILE + 5), d = Math.hypot(x - cx, y - cy)
            if d < bd { bd = d; best = (x, y) }
        } }
        G.special = Special(type: "coffre", x: best.x, y: best.y)
        etincelles(best.x, best.y - 4, "#ffe08a", 24, 60); SFX.jouer("coffre")
    }
}

/// le héros touche-t-il l'objet de la salle ? Renvoie true si un écran s'ouvre.
func majSpecial() -> Bool {
    guard var s = G.special else { return false }
    let h = G.heros!, d = Math.hypot(h.x - s.x, h.y - s.y)
    if d > 28 && !s.loin { s.loin = true; G.special = s }
    if s.pris || !s.loin || d > 15 { return false }
    s.loin = false
    if s.type == "coffre" {
        s.pris = true; G.special = s
        SFX.jouer("coffre"); etincelles(s.x, s.y - 8, "#ffe08a", 26, 80)
        h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * 0.15))
        G.nombres.append(Nombre(x: h.x, y: h.y - 24, t: 0.9, txt: "+" + chaine(Math.round(h.pvMax * 0.15)), col: "#7dff9a"))
        compter("coffres")
        G.donRare = 1; G.partie!.enAttente += 1; inp.actif = false
        plusTard(0.5) { if G.scene == "jeu" && G.partie != nil && G.partie!.enAttente > 0 { ouvrirDon() } }
        return false
    }
    G.special = s
    G.scene = s.type == "pacte" ? "pacte" : "boutique"
    inp.actif = false; SFX.jouer(s.type == "pacte" ? "pacte" : "choix")
    return true
}

func dessinerSpecial() {
    guard let s = G.special else { return }
    let x = OX + s.x, y = OY + s.y
    if s.type == "colporteur" {
        let im = Int(Math.floor(G.t * 2)) % 2 != 0 ? (SP["colporteur2"] ?? sp("colporteur")) : sp("colporteur")
        poserDisque(x, y - 4, 22, "#ffb347", 0.1 + 0.03 * Math.sin(G.t * 5))
        ombre(x, y + 4, 16)
        ctx.drawImage(im.n, Math.round(x - Double(im.w) / 2), Math.round(y + 6 - Double(im.h)))
    } else if s.type == "pacte" {
        let im = sp("autelMaudit")
        poserDisque(x, y - 4, 24, "#c23040", (s.pris ? 0.04 : 0.12) + 0.04 * Math.sin(G.t * 4))
        ombre(x, y + 4, 22)
        ctx.drawImage(im.n, Math.round(x - Double(im.w) / 2), Math.round(y + 6 - Double(im.h)))
        if !s.pris && Math.random() < 0.2 { G.parts.append(Part(x: s.x + (Math.random() - 0.5) * 18, y: s.y - 10, vx: 0, vy: -16, t: 0.7, col: "#ff5a6a", g: 0)) }
    } else {
        let im = sp(s.pris ? "coffreOuvert" : "coffre")
        if !s.pris { poserDisque(x, y - 2, 18, "#ffe08a", 0.16 + 0.08 * Math.sin(G.t * 5)) }
        ombre(x, y + 4, 15)
        ctx.drawImage(im.n, Math.round(x - Double(im.w) / 2), Math.round(y + 6 - Double(im.h)) + (s.pris ? 0 : flotte(4, 1)))
    }
}

// ------------------------------------------------------------------ écrans des rencontres
/// tête d'un écran de rencontre : titre, puis quelqu'un qui parle ; renvoie la hauteur suivante
private func teteRencontre(_ titre: String, _ col: String, _ ombreT: String, _ y0: Double, _ x: Double, _ wi: Int, _ s: Sprite, _ phrase: String, _ colP: String) -> Double {
    avec(0, { texte(ctx, titre, Double(LW) / 2, y0 + flotte(2, 1.5), col, largeurTexte(titre, 2) <= LW - 8 ? 2 : 1, "c", "#07050c", ombreT) }, G.sceneT, "y", -1)
    let lp = couper(phrase, wi - 26), yo = y0 + 24
    avec(1, {
        ctx.drawImage(s.n, Math.round(x + 9 - Double(s.w) / 2), Math.round(yo + 6 - Double(s.h) / 2) + flotte(3, 1))
        for (k, l) in lp.enumerated() { texte(ctx, l, x + 23, yo + Double(k) * 9, colP, 1, "g", nil) }
    })
    return yo + Double(max(2, lp.count) * 9 + 8)
}
func dessinerBoutique() {
    guard let s = G.special, let p = G.partie else { return }
    voile(Math.min(0.82, G.sceneT * 4))
    let wi = Swift.min(LW - 18, 146), w = Double(wi), x = Math.floor((Double(LW) - w) / 2), hc = 30.0
    let ph = PHRASES_COLPORTEUR[s.phrase % PHRASES_COLPORTEUR.count]
    let total = 24 + 26 + 14 + Double(ARTICLES.count) * (hc + 4) + 24
    var y = teteRencontre(L("COLPORTEUR", "PEDDLER"), "#ffb347", "#5a2a0f", Math.max(Double(ST + 34), Math.round((Double(LH) - total) / 2)), x, wi, sp("colporteur"), L(ph.0, ph.1), "#ffd27a")
    let ya = y
    avec(1, {
        let t = L("TES ÂMES : ", "YOUR SOULS: ") + String(p.ames)
        texte(ctx, t, Double(LW) / 2, ya, "#bfe0ff", 1, "c")
    })
    y += 13
    for (i, a) in ARTICLES.enumerated() {
        let prix = prixArticle(a), achete = s.achetes.contains(a.id), ok = !achete && p.ames >= prix
        let cle = "article" + String(i), bas = appuye(cle), yy = y + (bas ? 1 : 0)
        let refuse = G.refus != nil && G.refus!.id == cle && G.t - G.refus!.t < 0.5
        avec(i + 2, {
            panneau(x, yy, w, hc, bas ? "#ffffff" : (ok ? "#ffb347" : "#3b3358"), bas ? "#2a1f14" : "#14101f")
            ctx.fillStyle = "#07050c"; ctx.fillRect(x + 3, yy + 3, 24, 24)
            let ic = SPicones[a.icone] ?? sp("")
            ctx.save(); ctx.globalAlpha *= achete ? 0.35 : 1
            ctx.drawImage(ic.n, Math.round(x + 15 - Double(ic.w) / 2), Math.round(yy + 15 - Double(ic.h) / 2)); ctx.restore()
            texte(ctx, L(a.nom, a.nomEn), x + 31, yy + 3, achete ? "#6b6798" : "#ffffff", 1)
            if achete { texte(ctx, L("VENDU", "SOLD"), x + w - 5, yy + 3, "#6b6798", 1, "d") }
            else {
                let dx = refuse ? Math.round(Math.sin((G.t - G.refus!.t) * 40) * 2) : 0
                texte(ctx, String(prix), x + w - 5 + dx, yy + 3, refuse ? "#ff5a5a" : (ok ? "#bfe0ff" : "#6b6798"), 1, "d")
                ctx.drawImage(sp("ame").n, x + w - 10 - Double(largeurTexte(String(prix))) + dx, yy + 5)
            }
            for (k, l) in couper(L(a.desc, a.descEn), wi - 36).prefix(2).enumerated() { texte(ctx, l, x + 31, yy + 12 + Double(k) * 8, achete ? "#4a4670" : "#c9c3e0", 1, "g", nil) }
        }, G.sceneT, "x", i % 2 != 0 ? -1 : 1)
        G.ui.append(ZoneUi(x: x, y: y, w: w, h: hc, fn: { acheterArticle(a, cle) }, cle: cle))
        y += hc + 4
    }
    let yb = y + 3
    avec(ARTICLES.count + 2, { bouton(L("MERCI, AU REVOIR", "THANKS, GOODBYE"), x + 10, yb, w - 20, 20, "sombre", { G.scene = "jeu" }) })
}
func acheterArticle(_ a: Article, _ cle: String) {
    guard let p = G.partie, G.special != nil, !G.special!.achetes.contains(a.id) else { return }
    let prix = prixArticle(a)
    if p.ames < prix { G.refus = Marque(id: cle, t: G.t); return }
    p.ames -= prix
    G.special!.achetes.insert(a.id); G.special!.loin = false
    compter("achats"); SFX.jouer("achat")
    a.f(G.heros, p)
}

func dessinerPacte() {
    guard let s = G.special else { return }
    voile(Math.min(0.85, G.sceneT * 4))
    let wi = Swift.min(LW - 18, 146), w = Double(wi), x = Math.floor((Double(LW) - w) / 2), hc = 50.0
    let ph = PHRASES_PACTE[s.phrase % PHRASES_PACTE.count], liste = PACTES.filter { s.pactes.contains($0.id) }
    let total = 24 + 26 + Double(liste.count) * (hc + 6) + 26
    var y = teteRencontre(L("AUTEL MAUDIT", "CURSED ALTAR"), "#ff5a6a", "#3a0810", Math.max(Double(ST + 34), Math.round((Double(LH) - total) / 2)), x, wi, sp("crane3"), L(ph.0, ph.1), "#ffd27a")
    for (i, a) in liste.enumerated() {
        let cle = "pacte" + String(i), bas = appuye(cle), yy = y + (bas ? 1 : 0)
        avec(i + 2, {
            panneau(x, yy, w, hc, bas ? "#ffffff" : "#c23040", bas ? "#3a1018" : "#180a12")
            ctx.fillStyle = "#07050c"; ctx.fillRect(x + 4, yy + 11, 28, 28)
            let ic = SPicones[a.icone] ?? sp("")
            ctx.drawImage(ic.n, Math.round(x + 18 - Double(ic.w) / 2), Math.round(yy + 25 - Double(ic.h) / 2) + flotte(3, 1, Double(i)))
            texte(ctx, L(a.nom, a.nomEn), x + 36, yy + 4, "#ffffff", 1)
            var yl = yy + 15
            for l in couper("+ " + L(a.bien, a.bienEn).replacingOccurrences(of: "+", with: ""), wi - 42) { texte(ctx, l, x + 36, yl, "#7dff9a", 1, "g", nil); yl += 8 }
            yl += 1
            for l in couper(L(a.prix, a.prixEn), wi - 42) { texte(ctx, l, x + 36, yl, "#ff8a7a", 1, "g", nil); yl += 8 }
        }, G.sceneT, "x", i % 2 != 0 ? -1 : 1)
        G.ui.append(ZoneUi(x: x, y: y, w: w, h: hc, fn: { signerPacte(a) }, cle: cle))
        y += hc + 6
    }
    let yb = y + 3
    avec(5, { bouton(L("NE RIEN SIGNER", "SIGN NOTHING"), x + 10, yb, w - 20, 20, "sombre", { G.scene = "jeu" }) })
}
func signerPacte(_ a: Pacte) {
    guard let p = G.partie, G.special != nil else { return }
    p.pactes.insert(a.id); G.special!.pris = true; compter("pactes")
    G.scene = "jeu"; G.flashR = 0.4; G.secousse = 0.25
    a.f(G.heros, p)
}

// ------------------------------------------------------------------ compteurs et serments
func compter(_ k: String, _ n: Int = 1) { sauve.compteurs[k] = (sauve.compteurs[k] ?? 0) + n }
func compte(_ k: String) -> Int { sauve.compteurs[k] ?? 0 }
func totalVaincus() -> Int { sauve.vus.values.reduce(0, +) }

struct Serment { let id, nom, nomEn, desc, descEn: String; let prix, but: Int; let ou: () -> Int }
private func gagne(_ i: Int) -> Int { (sauve.mondes ?? []).count > i && sauve.mondes![i].fini ? 1 : 0 }
let SERMENTS: [Serment] = [
    Serment(id: "s1", nom: "PREMIERS PAS", nomEn: "FIRST STEPS", desc: "ATTEINDRE LA SALLE 10", descEn: "REACH ROOM 10", prix: 40, but: 10, ou: { (sauve.mondes ?? []).map { $0.meilleur }.max() ?? 0 }),
    Serment(id: "s2", nom: "FAIRE TAIRE LA NYCTALE", nomEn: "SILENCE THE NYCTALE", desc: "LIBÉRER LE MONDE 1", descEn: "CLEAR WORLD 1", prix: 100, but: 1, ou: { gagne(0) }),
    Serment(id: "s3", nom: "RECOUCHER LE COMTE", nomEn: "PUT THE COUNT TO BED", desc: "LIBÉRER LE MONDE 2", descEn: "CLEAR WORLD 2", prix: 150, but: 1, ou: { gagne(1) }),
    Serment(id: "s4", nom: "RÉUNION DE FAMILLE", nomEn: "FAMILY REUNION", desc: "LIBÉRER LE MONDE 3", descEn: "CLEAR WORLD 3", prix: 200, but: 1, ou: { gagne(2) }),
    Serment(id: "s5", nom: "JARDINAGE", nomEn: "GARDENING", desc: "LIBÉRER LE MONDE 4", descEn: "CLEAR WORLD 4", prix: 250, but: 1, ou: { gagne(3) }),
    Serment(id: "s6", nom: "BAISSER DE RIDEAU", nomEn: "CURTAIN CALL", desc: "LIBÉRER LE MONDE 5", descEn: "CLEAR WORLD 5", prix: 300, but: 1, ou: { gagne(4) }),
    Serment(id: "s7", nom: "FAIRE LE JOUR", nomEn: "BRING THE DAY", desc: "LIBÉRER LE MONDE 6", descEn: "CLEAR WORLD 6", prix: 500, but: 1, ou: { gagne(5) }),
    Serment(id: "s8", nom: "CHASSEUR", nomEn: "HUNTER", desc: "VAINCRE 500 ENNEMIS", descEn: "SLAY 500 ENEMIES", prix: 80, but: 500, ou: totalVaincus),
    Serment(id: "s9", nom: "FLÉAU DE LA NUIT", nomEn: "SCOURGE OF THE NIGHT", desc: "VAINCRE 5000 ENNEMIS", descEn: "SLAY 5000 ENEMIES", prix: 300, but: 5000, ou: totalVaincus),
    Serment(id: "s10", nom: "NATURALISTE", nomEn: "NATURALIST", desc: "REMPLIR 20 PAGES DU BESTIAIRE", descEn: "FILL 20 BESTIARY PAGES", prix: 150, but: 20, ou: { sauve.vus.count }),
    Serment(id: "s11", nom: "GRAINE D'ÉLITE", nomEn: "ELITE HUNTER", desc: "VAINCRE 50 ÉLITES", descEn: "SLAY 50 ELITES", prix: 120, but: 50, ou: { compte("elites") }),
    Serment(id: "s12", nom: "INTOUCHABLE", nomEn: "UNTOUCHABLE", desc: "VAINCRE UN BOSS SANS ÊTRE TOUCHÉ", descEn: "BEAT A BOSS WITHOUT BEING HIT", prix: 250, but: 1, ou: { compte("bossParfait") }),
    Serment(id: "s13", nom: "ALCHIMISTE", nomEn: "ALCHEMIST", desc: "FORMER 5 FUSIONS", descEn: "MAKE 5 FUSIONS", prix: 150, but: 5, ou: { compte("fusions") }),
    Serment(id: "s14", nom: "LUNATIQUE", nomEn: "LUNATIC", desc: "UTILISER 50 FOIS LE POUVOIR DE LUNE", descEn: "USE THE MOON POWER 50 TIMES", prix: 120, but: 50, ou: { compte("pouvoirs") }),
    Serment(id: "s15", nom: "BON CLIENT", nomEn: "GOOD CUSTOMER", desc: "ACHETER 15 OBJETS AU COLPORTEUR", descEn: "BUY 15 ITEMS FROM THE PEDDLER", prix: 120, but: 15, ou: { compte("achats") }),
    Serment(id: "s16", nom: "SANS LIRE", nomEn: "DIDN'T READ", desc: "SIGNER 5 PACTES", descEn: "SIGN 5 PACTS", prix: 120, but: 5, ou: { compte("pactes") }),
    Serment(id: "s17", nom: "TROIS VAGUES", nomEn: "THREE WAVES", desc: "OUVRIR 10 COFFRES D'ÉPREUVE", descEn: "OPEN 10 TRIAL CHESTS", prix: 120, but: 10, ou: { compte("coffres") }),
    Serment(id: "s18", nom: "MAÎTRE D'ARMES", nomEn: "WEAPON MASTER", desc: "LIBÉRER UN MONDE AVEC CHAQUE ARME", descEn: "CLEAR A WORLD WITH EVERY WEAPON", prix: 400, but: 4, ou: { ARMES.filter { compte("gagne-" + $0.id) > 0 }.count }),
    Serment(id: "s19", nom: "LUNE NOIRE", nomEn: "BLACK MOON", desc: "LIBÉRER UN MONDE AVEC 1 LUNE NOIRE", descEn: "CLEAR A WORLD WITH 1 BLACK MOON", prix: 200, but: 2, ou: { (sauve.mondes ?? []).map { $0.noires }.max() ?? 0 }),
    Serment(id: "s20", nom: "NUIT SANS FOND", nomEn: "ENDLESS NIGHT", desc: "LIBÉRER UN MONDE AVEC 5 LUNES NOIRES", descEn: "CLEAR A WORLD WITH 5 BLACK MOONS", prix: 800, but: 6, ou: { (sauve.mondes ?? []).map { $0.noires }.max() ?? 0 }),
    Serment(id: "s21", nom: "COUCHE-TARD", nomEn: "NIGHT OWL", desc: "TERMINER UNE NUIT DU JOUR", descEn: "FINISH A NIGHT OF THE DAY", prix: 200, but: 1, ou: { compte("nuits") }),
    Serment(id: "s22", nom: "LOUP-GAROU", nomEn: "WEREWOLF", desc: "JOUER UN SOIR DE PLEINE LUNE", descEn: "PLAY ON A FULL MOON", prix: 60, but: 1, ou: { compte("pleineLune") }),
    Serment(id: "s23", nom: "OBSTINÉ", nomEn: "STUBBORN", desc: "JOUER 50 PARTIES", descEn: "PLAY 50 RUNS", prix: 150, but: 50, ou: { sauve.parties }),
    Serment(id: "s24", nom: "LAISSE-MOI DORMIR", nomEn: "LET ME SLEEP", desc: "DÉRANGER OSCAR 10 FOIS À L'ACCUEIL", descEn: "BOTHER OSCAR 10 TIMES ON THE TITLE SCREEN", prix: 30, but: 10, ou: { compte("oscar") }),
]
/// fin de partie : compte ce qu'il faut, tient les serments remplis et verse leurs âmes ; renvoie les nouveaux
func verifierSerments(_ victoire: Bool? = nil) -> [String] {
    if let p = G.partie, let v = victoire, !p.tuto {
        if v { compter(p.quotidien ? "nuits" : "gagne-" + p.arme) }
        if p.lune == 4 { compter("pleineLune") }
    }
    var nouveaux: [String] = []
    for s in SERMENTS where !sauve.serments.contains(s.id) && s.ou() >= s.but {
        sauve.serments.append(s.id); sauve.ames += s.prix; nouveaux.append(s.id)
    }
    if !nouveaux.isEmpty { sauve.nouveautes += nouveaux.count; plusTard(1) { SFX.jouer("serment") } }
    return nouveaux
}

// ------------------------------------------------------------------ bestiaire : tout le monde y passe, avec l'avis d'Oscar
struct Fiche { let id, nom, nomEn, mot, motEn: String }
let BESTIAIRE: [Fiche] = [
    Fiche(id: "squelette", nom: "SQUELETTE", nomEn: "SKELETON", mot: "UN COUSIN. IL LANCE SES PROPRES OS. AUCUN SENS DE L'ÉCONOMIE.", motEn: "A COUSIN. HE THROWS HIS OWN BONES. NO SENSE OF THRIFT."),
    Fiche(id: "chauve", nom: "CHAUVE-SOURIS", nomEn: "BAT", mot: "ELLE FONCE TOUT DROIT. ELLE DIT QUE C'EST UN STYLE.", motEn: "FLIES STRAIGHT AT YOU. CALLS IT A STYLE."),
    Fiche(id: "loup", nom: "LOUP", nomEn: "WOLF", mot: "QUAND IL SE TASSE, ÉCARTE-TOI. ET CACHE-MOI, JE SUIS EN OS.", motEn: "WHEN HE CROUCHES, STEP ASIDE. AND HIDE ME, I'M MADE OF BONE."),
    Fiche(id: "archer", nom: "ARCHER", nomEn: "ARCHER", mot: "SANS YEUX, IL VISE MIEUX QUE TOI. VEXANT.", motEn: "NO EYES, AND STILL A BETTER SHOT THAN YOU. ANNOYING."),
    Fiche(id: "feufollet", nom: "FEU FOLLET", nomEn: "WISP", mot: "IL SÈME DES FLAMMES PARTOUT. MA GRAND-MÈRE AURAIT DIT : ET QUI VA NETTOYER ?", motEn: "LEAVES FIRE EVERYWHERE. GRANDMA WOULD SAY: AND WHO'S CLEANING THIS UP?"),
    Fiche(id: "nyctale", nom: "LA NYCTALE", nomEn: "THE NYCTALE", mot: "TRÈS BELLE VOIX. ENFIN, TRÈS FORTE.", motEn: "LOVELY VOICE. WELL, LOUD VOICE."),
    Fiche(id: "fantome", nom: "FANTÔME", nomEn: "GHOST", mot: "IL DISPARAÎT AU MILIEU DES CONVERSATIONS. MAL ÉLEVÉ.", motEn: "VANISHES MID-CONVERSATION. SO RUDE."),
    Fiche(id: "chevalier", nom: "CHEVALIER", nomEn: "KNIGHT", mot: "TROIS MILLE POMPES PAR JOUR, ZÉRO VIRAGE.", motEn: "THREE THOUSAND PUSH-UPS A DAY, CAN'T TURN A CORNER."),
    Fiche(id: "gargouille", nom: "GARGOUILLE", nomEn: "GARGOYLE", mot: "ELLE NE BOUGE JAMAIS. MON MODÈLE DANS LA VIE. ET APRÈS.", motEn: "NEVER MOVES. MY ROLE MODEL IN LIFE. AND AFTER."),
    Fiche(id: "acolyte", nom: "ACOLYTE", nomEn: "ACOLYTE", mot: "IL SOIGNE LES AUTRES. COMMENCE PAR LUI. C'EST CRUEL, MAIS C'EST PRATIQUE.", motEn: "HEALS THE OTHERS. START WITH HIM. CRUEL, BUT HANDY."),
    Fiche(id: "comte", nom: "COMTE UTAREFSON", nomEn: "COUNT UTAREFSON", mot: "NE LIS PAS SON NOM À L'ENVERS. JE TE VOIS.", motEn: "DON'T READ HIS NAME BACKWARDS. I SEE YOU."),
    Fiche(id: "crane", nom: "CRÂNE VOLANT", nomEn: "FLYING SKULL", mot: "ÇA, C'EST MON FRÈRE. IL A TOUJOURS EU LA TÊTE EN L'AIR.", motEn: "THAT ONE'S MY BROTHER. ALWAYS HAD HIS HEAD IN THE CLOUDS."),
    Fiche(id: "cranePetit", nom: "PETIT CRÂNE", nomEn: "LITTLE SKULL", mot: "MES NEVEUX. ILS MORDENT. C'EST L'ÂGE.", motEn: "MY NEPHEWS. THEY BITE. IT'S A PHASE."),
    Fiche(id: "araignee", nom: "ARAIGNÉE", nomEn: "SPIDER", mot: "SA TOILE COLLE AUX BOTTES. MOI, JE N'AI PAS DE BOTTES. J'AI GAGNÉ.", motEn: "HER WEB STICKS TO BOOTS. I HAVE NO BOOTS. I WIN."),
    Fiche(id: "roi", nom: "LE ROI DES OS", nomEn: "THE BONE KING", mot: "TONTON. À NOËL, IL DÉCOUPE LA DINDE AVEC SA COURONNE.", motEn: "UNCLE. AT CHRISTMAS HE CARVES THE TURKEY WITH HIS CROWN."),
    Fiche(id: "ronceuse", nom: "RONCEUSE", nomEn: "BRAMBLE", mot: "ELLE FRAPPE PAR EN DESSOUS. REGARDE OÙ TU METS LES PIEDS, POUR CHANGER.", motEn: "STRIKES FROM BELOW. WATCH YOUR STEP, FOR ONCE."),
    Fiche(id: "corbeau", nom: "CORBEAU", nomEn: "RAVEN", mot: "IL M'A PRIS POUR UN PERCHOIR. PENDANT DEUX ANS.", motEn: "HE USED ME AS A PERCH. FOR TWO YEARS."),
    Fiche(id: "epouvantail", nom: "ÉPOUVANTAIL", nomEn: "SCARECROW", mot: "IL NE COURT QUE QUAND TU T'ARRÊTES. DONC : NE T'ARRÊTE PAS LONGTEMPS.", motEn: "ONLY RUNS WHEN YOU STOP. SO: DON'T STOP FOR LONG."),
    Fiche(id: "spore", nom: "SPORE", nomEn: "SPORE", mot: "NE PAS CUEILLIR. NE PAS CUISINER. NE PAS RESPIRER.", motEn: "DO NOT PICK. DO NOT COOK. DO NOT BREATHE."),
    Fiche(id: "dame", nom: "LA DAME AUX RONCES", nomEn: "THE BRIAR LADY", mot: "ELLE PARLE À SES PLANTES. LE PROBLÈME, C'EST QU'ELLES OBÉISSENT.", motEn: "SHE TALKS TO HER PLANTS. TROUBLE IS, THEY OBEY."),
    Fiche(id: "masque", nom: "MASQUE", nomEn: "MASK", mot: "SES NOTES TE SUIVENT. COMME UNE CHANSON DE L'ÉTÉ.", motEn: "HIS NOTES FOLLOW YOU. LIKE A SUMMER HIT."),
    Fiche(id: "danseuse", nom: "DANSEUSE", nomEn: "DANCER", mot: "SUPERBE. NE T'APPROCHE PAS. SUPERBE QUAND MÊME.", motEn: "GORGEOUS. DON'T GO NEAR. STILL GORGEOUS."),
    Fiche(id: "choriste", nom: "CHORISTE", nomEn: "CHORISTER", mot: "SA VOIX S'ARRÊTE AUX BLOCS. COMME LES VOISINS, EN MOINS BIEN.", motEn: "HER VOICE STOPS AT WALLS. UNLIKE MY NEIGHBORS."),
    Fiche(id: "noye", nom: "NOYÉ", nomEn: "DROWNED", mot: "SOUS L'EAU, RIEN NE LE TOUCHE. PAS MÊME LE SAVON.", motEn: "UNDERWATER, NOTHING TOUCHES HIM. NOT EVEN SOAP."),
    Fiche(id: "diva", nom: "LA DIVA NOYÉE", nomEn: "THE DROWNED DIVA", mot: "ELLE A COULÉ L'OPÉRA AVEC UN CONTRE-UT. RESPECT.", motEn: "SHE SANK THE OPERA HOUSE WITH A HIGH C. RESPECT."),
    Fiche(id: "oeil", nom: "ŒIL", nomEn: "EYE", mot: "IL TE REGARDE. NON, TOI. NE CLIGNE PAS, IL ADORE ÇA.", motEn: "IT'S LOOKING AT YOU. YES, YOU. DON'T BLINK, IT LOVES THAT."),
    Fiche(id: "comete", nom: "COMÈTE", nomEn: "COMET", mot: "FAIS UN VŒU. LE MIEN, C'ÉTAIT QU'ELLE PASSE À CÔTÉ.", motEn: "MAKE A WISH. MINE WAS THAT IT WOULD MISS."),
    Fiche(id: "golem", nom: "GOLEM", nomEn: "GOLEM", mot: "CENT TONNES DE LUNE. IL A DU MAL AVEC LES ESCALIERS.", motEn: "A HUNDRED TONS OF MOON. NOT GREAT WITH STAIRS."),
    Fiche(id: "lune", nom: "LA LUNE", nomEn: "THE MOON", mot: "CINQ VISAGES, AUCUN DE SYMPATHIQUE AVANT LE CAFÉ.", motEn: "FIVE FACES, NONE FRIENDLY BEFORE COFFEE."),
]
let NOMS_BLESSURES: [String: (String, String)] = ["ronces": ("LES RONCES", "THE THORNS"), "gardien": ("LE GARDIEN", "THE WARDEN")]
func nomEnnemi(_ id: String) -> String {
    if let f = BESTIAIRE.first(where: { $0.id == id }) { return L(f.nom, f.nomEn) }
    if let n = NOMS_BLESSURES[id] { return L(n.0, n.1) }
    return ""
}
/// image du bestiaire
func spriteBestiaire(_ id: String) -> Sprite {
    switch id {
    case "squelette": return sp("squeletteA")
    case "chauve": return sp("chauveA")
    case "fantome": return sp("fantomeB")
    case "archer": return sp("archerA")
    case "crane": return sp("craneVol")
    case "cranePetit": return sp("craneVolP")
    case "nyctale": return sp("bossNyctale")
    case "roi": return sp("bossRoi")
    case "comte": spritesComte(); return sp("comte")
    case "dame": return sp("bossDame")
    case "diva": return sp("bossDiva")
    case "lune": return sp("bossLune0")
    default: return sp(id)
    }
}
