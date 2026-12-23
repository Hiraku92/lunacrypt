import CFenetre
import Foundation
import LunacryptMoteur

/// Ce que Windows fournit au moteur : sauvegarde, langue, presse-papiers.
final class HotePC: Hote {
    let dossier: String
    private var chemin: String { dossier + "\\sauvegarde.json" }
    /// les écritures se font hors du fil du jeu (vider le disque peut prendre plusieurs images), dans l'ordre
    private let ecriture = DispatchQueue(label: "lunacrypt.sauvegarde")

    init(dossier: String) {
        self.dossier = dossier
        try? FileManager.default.createDirectory(atPath: dossier, withIntermediateDirectories: true)
    }

    func lireSauvegarde() -> Data? { FileManager.default.contents(atPath: chemin) }

    func ecrireSauvegarde(_ d: Data) {
        let chemin = self.chemin
        ecriture.async { d.withUnsafeBytes { _ = cf_ecrire_fichier(chemin, $0.baseAddress, $0.count) } }
    }
    /// attend la fin des écritures (avant de quitter)
    func finirEcritures() { ecriture.sync {} }

    var langueSysteme: String {
        var tampon = [CChar](repeating: 0, count: 100)
        cf_langue(&tampon, Int32(tampon.count))
        return String(cString: tampon)
    }

    var estApp: Bool { true }
    func natif(_ msg: [String: Any]) {}   // ni vibrations ni classement sur PC
    func partager(_ texte: String) {
        if cf_presse_papiers(texte) != 0 { annoncer("COPIÉ !", "COPIED!") } else { annoncer("COPIE IMPOSSIBLE", "CANNOT COPY") }
    }
}

/// dossier de Lunacrypt.exe
let dossierProgramme: String = {
    var tampon = [CChar](repeating: 0, count: 4096)
    cf_dossier_programme(&tampon, Int32(tampon.count))
    return String(cString: tampon)
}()
