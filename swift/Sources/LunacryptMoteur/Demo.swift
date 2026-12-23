import Foundation

// Démonstration pour les tests automatiques (simulateur d'iPhone sur GitHub) : chaque étape installe une scène,
// l'app la laisse vivre quelques secondes, puis le script prend une capture d'écran.
public let DEMO_ETAPES = ["accueil", "carte", "preparation", "armurerie", "bestiaire", "serments", "talents", "monde1", "dons", "monde2-comte", "monde3-boss",
                          "monde4", "monde4-boss", "monde5", "monde5-boss", "monde6", "monde6-boss", "monde6-boss-fin", "colporteur", "pacte", "sanctuaire", "dialogue", "fin", "reglages"]

/// une sauvegarde bien avancée, pour montrer tous les écrans
func sauvegardeDemo() {
    sauve.tuto = true; sauve.ames = 1240; sauve.parties = 37
    for i in 0..<CHAPITRES.count { sauve.mondes![i].vu = true; sauve.mondes![i].fini = i < 5; sauve.mondes![i].meilleur = i < 5 ? 50 : 23; sauve.mondes![i].noires = [3, 2, 1, 1, 1, 0][i] }
    sauve.armes = ["dagues", "arbalete", "faux"]; sauve.pouvoirs = ["croissant", "eclipse"]
    for (i, f) in BESTIAIRE.enumerated() where f.id != "lune" && f.id != "golem" { sauve.vus[f.id] = 400 / (i + 1) + 3 }
    sauve.talents = ["vigueur": 4, "tranchant": 3, "agilite": 2, "armure": 1]
    sauve.serments = ["s1", "s2", "s3"]; sauve.compteurs = ["fusions": 3, "elites": 21, "pouvoirs": 34]
}
/// place le héros dans une salle précise ; invincible = pour laisser vivre un boss
public func demoSalle(_ ch: Int, _ salle: Int, invincible: Bool = false, dons: [String] = []) {
    nouvellePartie(ModePartie(ch: ch))
    G.scene = "jeu"; G.partie!.enAttente = 0
    for id in dons { if let d = donDe(id) { d.f(G.heros); G.partie!.dons[id] = 1; G.partie!.donsOrdre.append(id) } }
    G.partie!.salle = salle - 1; entrerSalle(false)
    G.voile = 0
    if invincible { G.heros.pvMax = 1e6; G.heros.pv = 1e6 }
}
func demoRencontre(_ type: String) {
    demoSalle(1, 7)
    G.partie!.ames = 260
    G.typeSalle = type
    entrerRencontre(aleaSeme(5))
}

public func demo(_ etape: String) {
    sauvegardeDemo()
    switch etape {
    case "carte": ouvrirCarte()
    case "preparation": ouvrirCarte(); G.choixNoires = 1; ouvrirPreparation(1)
    case "armurerie": G.partie = nil; ouvrirEcran("armes", 1)
    case "bestiaire": G.partie = nil; ouvrirEcran("bestiaire"); G.fiche = "dame"
    case "serments": G.partie = nil; ouvrirEcran("serments")
    case "talents": G.partie = nil; ouvrirEcran("talents")
    case "monde1": demoSalle(0, 8, invincible: true)
    case "dons":
        demoSalle(0, 8, dons: ["feu", "givre", "explosion"])
        G.offres = [donDe("brasier")!, donDe("foudre")!, donDe("reflet")!]; G.offresT = G.t; G.scene = "don"
    case "monde2-comte": demoSalle(1, 50, invincible: true)
    case "monde3-boss": demoSalle(2, 50, invincible: true)
    case "monde4": demoSalle(3, 24, invincible: true, dons: ["orbites", "sillage"])
    case "monde4-boss": demoSalle(3, 50, invincible: true)
    case "monde5": demoSalle(4, 24, invincible: true, dons: ["reflet", "eventail"])
    case "monde5-boss": demoSalle(4, 50, invincible: true)
    case "monde6": demoSalle(5, 36, invincible: true, dons: ["double", "feu"])
    case "monde6-boss": demoSalle(5, 50, invincible: true)
    case "monde6-boss-fin": if let b = G.ennemis.first(where: { $0.type == "lune" }) { b.pv = b.pvMax * 0.19; b.phase = 4 }
    case "colporteur": demoRencontre("colporteur"); G.scene = "boutique"
    case "pacte": demoRencontre("pacte"); G.scene = "pacte"
    case "sanctuaire": demoSalle(0, 5)
    case "dialogue": lancerDialogue("debut5", "carte", {})
    case "fin": demoSalle(3, 31); G.partie!.tueur = "epouvantail"; G.partie!.ames = 212; G.partie!.tues = 184; G.partie!.niveau = 14; terminer(false)
    case "reglages": G.partie = nil; G.retourReglages = "accueil"; G.scene = "reglages"
    default: G.partie = nil; G.scene = "accueil"
    }
}
