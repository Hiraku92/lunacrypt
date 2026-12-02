import Foundation

// Démonstration pour les tests automatiques (simulateur d'iPhone sur GitHub) : chaque étape installe une scène,
// l'app la laisse vivre quelques secondes, puis le script prend une capture d'écran.
public let DEMO_ETAPES = ["accueil", "carte", "monde1", "dons", "pause", "monde2-comte", "comte-phase2", "monde3-boss", "sanctuaire", "dialogue", "fin", "reglages"]

public func demo(_ etape: String) {
    sauve.tuto = true
    switch etape {
    case "accueil": G.scene = "accueil"
    case "carte": ouvrirCarte()
    case "monde1": nouvellePartie(ModePartie(ch: 0))
    case "dons": nouvellePartie(ModePartie(ch: 0)); G.voile = 0; ouvrirDon()
    case "pause": nouvellePartie(ModePartie(ch: 0)); G.partie!.salle = 23; entrerSalle(false); G.scene = "pause"
    case "monde2-comte": nouvellePartie(ModePartie(ch: 1)); G.partie!.salle = 49; entrerSalle(false); G.heros.pv = 1e6; G.heros.pvMax = 1e6
    case "comte-phase2":
        if let b = G.ennemis.first(where: { $0.type == "comte" }) { b.pv = b.pvMax * 0.49 }
    case "monde3-boss": nouvellePartie(ModePartie(ch: 2)); G.partie!.salle = 49; entrerSalle(false); G.heros.pv = 1e6; G.heros.pvMax = 1e6
    case "sanctuaire": nouvellePartie(ModePartie(ch: 0)); G.partie!.salle = 4; entrerSalle(false)
    case "dialogue": lancerDialogue("debut1", "carte", {})
    case "fin": nouvellePartie(ModePartie(ch: 0)); terminer(false)
    case "reglages": G.retourReglages = "accueil"; G.scene = "reglages"
    default: break
    }
}
