import CFenetre
import Foundation
import LunacryptMoteur

private var modulesVus: [String] = []
private func arrondi(_ v: Double, _ decimales: Int = 2) -> String { String(format: "%.\(decimales)f", v) }

/// Démonstration automatique (GitHub Actions) : joue chaque scène de `demo`, envoie de vrais messages de souris et de clavier,
/// capture ce que Windows affiche et mesure la vitesse. Résultats dans le dossier donné : captures BMP et journal.txt.
final class Essai {
    private let dossier: String
    private var lignes: [String] = []
    private let verrou = NSLock()
    private var fautes = 0, numero = 0
    private var images = 0, temps = 0.0, pire = 0.0, totalImages = 0, totalTemps = 0.0, totalDuree = 0.0

    init(_ dossier: String) { self.dossier = dossier }

    private func noter(_ s: String) {
        verrou.lock(); lignes.append(s); verrou.unlock()
    }
    private func verifier(_ nom: String, _ ok: Bool) {
        noter((ok ? "ok      " : "ÉCHEC   ") + nom)
        if !ok { fautes += 1 }
    }

    /// fait tourner la vraie boucle du jeu pendant `secondes`
    private func avancer(_ secondes: Double) {
        let debut = cf_temps()
        while cf_temps() - debut < secondes {
            let dt = cf_attendre_image()
            let t = cf_temps()
            lireEvenements()
            commandes.lireManette(dt)
            jouerImage(dt)
            let d = cf_temps() - t
            images += 1; temps += d; pire = max(pire, d)
        }
        totalDuree += cf_temps() - debut
    }
    private func capturer(_ nom: String, ecran: Bool = false) {
        numero += 1
        let couleurs = cf_capturer(dossier + "\\" + (numero < 10 ? "0" : "") + "\(numero)-\(nom)" + ".bmp", ecran ? 1 : 0)
        noter("\(nom) : \(images) images, \(arrondi(temps / Double(max(1, images)) * 1000)) ms par image en moyenne, "
              + "\(arrondi(pire * 1000)) ms au pire, \(couleurs) couleurs, mémoire \(arrondi(cf_memoire(), 0)) Mo")
        // un écran lisible a toujours quelques textes ou traits clairs
        let clairs = pixelsClairs()
        if couleurs < 16 || clairs < 150 { verifier("écran « \(nom) » lisible (\(clairs) pixels clairs)", false) }
        totalImages += images; totalTemps += temps
        images = 0; temps = 0; pire = 0
    }
    private func pixelsClairs() -> Int {
        let p = image(0).pixels
        return stride(from: 0, to: p.count, by: 4).reduce(0) { $0 + (Int(p[$1]) + Int(p[$1 + 1]) + Int(p[$1 + 2]) > 420 ? 1 : 0) }
    }
    private func appuyer(_ code: Int32, _ secondes: Double = 0.1) {
        cf_simuler_touche(code, 1); avancer(secondes)
        cf_simuler_touche(code, 0); avancer(0.1)
    }

    func jouer() -> Int32 {
        musiques.journal = { [weak self] s in self?.noter(s) }
        noter("image \(LW) × \(LH), agrandie \(cf_echelle()) fois, langue \(hotePC.langueSysteme)")

        for etape in DEMO_ETAPES {
            demo(etape)
            avancer(2.5)
            capturer(etape)
            if etape == "monde1" { commandesEnJeu() }
        }
        menus()

        // plein écran et retour
        let avant = cf_echelle()
        demo("monde1"); avancer(1)
        appuyer(0x7A /* F11 */); avancer(1)
        capturer("plein-ecran", ecran: true)
        verifier("plein écran : image au moins aussi grande", cf_echelle() >= avant)
        appuyer(0x7A); avancer(0.5)
        capturer("retour-fenetre", ecran: true)
        verifier("retour en fenêtre", cf_echelle() == avant)

        // sauvegarde, musiques, son
        hotePC.finirEcritures(); musiques.finir()
        let relue = hotePC.lireSauvegarde().flatMap { try? JSONSerialization.jsonObject(with: $0) } != nil
        verifier("sauvegarde écrite et relue", relue)
        var son = CFEtatSon()
        cf_son_etat(&son)
        noter("son : \(son.ouvert != 0 ? "carte son ouverte" : "aucune carte son") (code \(son.erreur)), \(son.blocs) tampons calculés, "
              + "\(son.manques) coupures, crête \(arrondi(son.crete)), latence \(arrondi(son.latenceMs, 0)) ms")
        verifier("le moteur sonore produit du son", son.blocs > 0 && son.crete > 0.01)
        noter("manettes branchées : \(commandes.manettes)")

        noter("TOTAL : \(totalImages) images en \(arrondi(totalDuree, 1)) s, soit \(arrondi(Double(totalImages) / max(0.001, totalDuree), 1)) images/s ; "
              + "\(arrondi(totalTemps / Double(max(1, totalImages)) * 1000)) ms de calcul par image")
        cf_modules { if let c = $0 { modulesVus.append(String(cString: c)) } }
        noter("DLL hors de Windows :"); modulesVus.sorted().forEach { noter("  " + $0) }
        noter(fautes == 0 ? "RÉUSSI" : "\(fautes) ÉCHEC(S)")
        let texte = lignes.joined(separator: "\r\n") + "\r\n"
        try? texte.write(toFile: dossier + "\\journal.txt", atomically: true, encoding: .utf8)
        return fautes == 0 ? 0 : 2
    }

    /// souris et clavier pendant le combat, par de vrais messages de Windows
    private func commandesEnJeu() {
        cf_simuler_doigt(CF_DOIGT_BAS, 0.5, 0.75); avancer(0.1)
        cf_simuler_doigt(CF_DOIGT_BOUGE, 0.62, 0.70); avancer(0.5)
        capturer("joystick-souris")
        cf_simuler_doigt(CF_DOIGT_HAUT, 0.62, 0.70); avancer(0.1)
        appuyer(0x25 /* gauche */, 0.5)
        if sceneEnCours == "jeu" {
            appuyer(0x1B /* Échap */)
            verifier("Échap met en pause", sceneEnCours == "pause")
            avancer(0.6)
            appuyer(0x1B)
            verifier("Échap reprend", sceneEnCours == "jeu")
        } else { noter("combat interrompu par l'écran « \(sceneEnCours) » : essai d'Échap passé") }
    }

    /// navigation au clavier dans les menus
    private func menus() {
        demo("accueil"); avancer(1.5)
        appuyer(0x28 /* bas */); appuyer(0x28); avancer(0.3)
        capturer("cadre-accueil")
        demo("monde1"); avancer(1)
        appuyer(0x1B /* Échap */); avancer(1)
        appuyer(0x26 /* haut */); avancer(0.3)
        capturer("cadre-pause")
        appuyer(0x0D /* Entrée */); avancer(0.4)
        verifier("Entrée valide « Reprendre »", sceneEnCours == "jeu")
        appuyer(0x1B); avancer(0.8)
        appuyer(0x28); appuyer(0x0D); avancer(0.5)
        verifier("bas puis Entrée ouvre les réglages", sceneEnCours == "reglages")
        capturer("cadre-reglages")
        appuyer(0x1B); appuyer(0x1B)
    }
}
