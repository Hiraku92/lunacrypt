import CFenetre
import Foundation
import LunacryptMoteur

// Lunacrypt pour Windows : le moteur Swift dessine une image de 160 pixels de large ; cette couche s'occupe de la fenêtre,
// des commandes, du son et des fichiers. Options : --plein-ecran, --essai <dossier> (démonstration et captures).

let arguments = Array(CommandLine.arguments.dropFirst())
let dossierEssai: String? = arguments.firstIndex(of: "--essai").map { $0 + 1 < arguments.count ? arguments[$0 + 1] : "essai" }

if dossierEssai == nil && cf_instance_unique() == 0 { exit(0) }

let hotePC = HotePC(dossier: dossierEssai ?? (ProcessInfo.processInfo.environment["APPDATA"] ?? dossierProgramme) + "\\Lunacrypt")
cf_journal_plantage(hotePC.dossier + "\\plantage.txt")
hote = hotePC
demarrerMoteur()

if dossierEssai != nil { cf_essai() }
let hauteur = cf_ouvrir("Lunacrypt", 160, 312, 346, arguments.contains("--plein-ecran") ? 1 : 0)
if hauteur == 0 {
    if dossierEssai == nil { cf_message("Lunacrypt", "Impossible d'ouvrir la fenêtre du jeu.") }
    exit(1)
}
// Une seule taille d'image pour toute la partie : agrandir la fenêtre ne change que la taille des pixels.
redimensionner(cw: 160, ch: Int(hauteur), st: 0, sb: 0, dpr: 1)

let FREQUENCE = 44100.0
demarrerAudio(frequence: FREQUENCE)
cf_son_demarrer({ sortie, images in if let s = sortie { remplirAudio(s, images: Int(images)) } }, Int32(FREQUENCE))

let commandes = Commandes(), musiques = Musiques()
var ouverte = true, auFond = false
var dormirA = Double.infinity   // en arrière-plan : heure où le jeu, mis en pause, cesse de tourner

/// messages de Windows en attente
func lireEvenements() {
    var e = CFEvenement()
    while cf_evenement(&e) != 0 {
        switch e.type {
        case CF_FERMER: ouverte = false
        case CF_FOCUS_PERDU:
            miseEnArrierePlan(); SFX.suspendre(); cf_son_pause(1)
            commandes.toutLacher()
            auFond = true
            dormirA = cf_temps() + 1.2                 // le temps que l'écran de pause s'installe
        case CF_FOCUS_RENDU:
            cf_son_pause(0); retourPremierPlan()
            auFond = false
            dormirA = .infinity
        default: commandes.traiter(e)
        }
    }
}

/// calcule et affiche une image
func jouerImage(_ dt: Double) {
    let t = image(dt)
    musiques.chargerDemandees()
    commandes.dessinerCadre(t)
    t.pixels.withUnsafeBufferPointer { cf_afficher($0.baseAddress, Int32(t.width), Int32(t.height)) }
}

func boucle() {
    while ouverte {
        if cf_temps() > dormirA { cf_attendre_message(500); lireEvenements(); continue }
        let dt = cf_attendre_image()
        lireEvenements()
        if !auFond { commandes.lireManette(dt) }
        jouerImage(dt)
    }
}

var code: Int32 = 0
if let d = dossierEssai { code = Essai(d).jouer() } else { boucle() }

cf_son_arreter()
hotePC.finirEcritures()
cf_fermer()
exit(code)
