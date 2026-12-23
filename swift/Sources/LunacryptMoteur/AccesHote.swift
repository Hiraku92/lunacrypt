import Foundation

// Accès publics de plus pour les hôtes à clavier et à manette (version Windows) :
// où en est le jeu, ce qui se touche à l'écran, un joystick sans doigt. Aucune règle du jeu ici.

/// écran en cours (« accueil », « carte », « jeu », « pause », « don »…)
public var sceneEnCours: String { G.scene }

/// secondes écoulées depuis l'arrivée sur cet écran
public var tempsDeScene: Double { G.scene == G.scenePrec ? G.sceneT : 0 }

public struct ZoneTouchable {
    public let x, y, w, h: Double   // en pixels de l'image logique (LW × LH)
    public var cx: Double { x + w / 2 }
    public var cy: Double { y + h / 2 }
    public func contient(_ px: Double, _ py: Double) -> Bool { px >= x && px <= x + w && py >= y && py <= y + h }
}

/// boutons de la dernière image, dans l'ordre du dessin (en cas de recouvrement, le dernier reçoit le toucher)
public func zonesTouchables() -> [ZoneTouchable] { G.ui.map { ZoneTouchable(x: $0.x, y: $0.y, w: $0.w, h: $0.h) } }

private let ID_STICK = 0x57 /* « doigt » réservé au stick */, LOIN = -1000.0   // hors de l'image : le joystick dessiné ne se voit pas

/// stick d'une manette : dx, dy de −1 à 1 ; (0, 0) = lâché. Un doigt déjà posé reste prioritaire.
public func joystick(_ dx: Double, _ dy: Double) {
    if G.scene != "jeu" || (dx == 0 && dy == 0) {
        if inp.id == ID_STICK { inp.actif = false }
        return
    }
    if inp.actif && inp.id != ID_STICK { return }
    inp.actif = true; inp.id = ID_STICK
    inp.ox = LOIN; inp.oy = LOIN
    inp.x = LOIN + dx * 15; inp.y = LOIN + dy * 15
}

/// petit message en bas de l'écran
public func annoncer(_ fr: String, _ en: String) { toast(L(fr, en)) }
