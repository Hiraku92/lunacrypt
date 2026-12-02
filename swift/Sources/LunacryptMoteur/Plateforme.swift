import Foundation

// Ce que l'hôte (app iPhone, ou l'outil de test Windows) fournit au moteur.
public protocol Hote: AnyObject {
    func lireSauvegarde() -> Data?
    func ecrireSauvegarde(_ d: Data)
    /// langue du téléphone (« fr-FR », « en-US »…)
    var langueSysteme: String { get }
    /// vibrer (type : leger, moyen, fort, succes, echec), score (valeur), classement
    func natif(_ msg: [String: Any])
    /// feuille de partage du système (texte du résultat de la Nuit du jour)
    func partager(_ texte: String)
    /// l'hôte sait-il vibrer / partager ?
    var estApp: Bool { get }
}

public weak var hote: Hote?

/// état de Game Center, donné par l'hôte (window.gameCenterPret en JS)
public var gameCenterPret = false

/// pont vers l'app (contenu.js : natif)
@discardableResult
func natif(_ msg: [String: Any]) -> Bool {
    guard let h = hote, h.estApp else { return false }
    h.natif(msg)
    return true
}
