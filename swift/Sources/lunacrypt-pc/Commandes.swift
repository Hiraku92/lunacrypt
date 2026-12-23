import CFenetre
import LunacryptMoteur

/// Souris, clavier et manette. En jeu, tout va droit au moteur. Dans les menus, les flèches ou le stick
/// déplacent un cadre doré de bouton en bouton ; Entrée, Espace ou A valident.
final class Commandes {
    private enum Direction { case haut, bas, gauche, droite }
    private static let directions: [String: Direction] = [
        "ArrowUp": .haut, "KeyW": .haut, "ArrowDown": .bas, "KeyS": .bas,
        "ArrowLeft": .gauche, "KeyA": .gauche, "ArrowRight": .droite, "KeyD": .droite,
    ]
    private static let boutons: [(UInt32, String)] = [
        (CF_HAUT, "ArrowUp"), (CF_BAS, "ArrowDown"), (CF_GAUCHE, "ArrowLeft"), (CF_DROITE, "ArrowRight"),
        (CF_A, "Space"), (CF_X, "Space"), (CF_RT, "Space"), (CF_B, "Escape"), (CF_START, "Escape"),
    ]

    private var auCadre = false                       // clavier ou manette en main : le cadre est visible dans les menus
    private var choix: (x: Double, y: Double)? = nil  // centre du bouton choisi, en pixels logiques
    private var scene = ""
    private var tenues: Set<String> = []              // touches que la manette tient enfoncées
    private var stickMenu: String? = nil              // direction du stick dans un menu
    private var repetition = 0.0
    private(set) var manettes = 0

    private var enMenu: Bool { sceneEnCours != "jeu" }

    // ------------------------------------------------------------------ événements de la fenêtre
    func traiter(_ e: CFEvenement) {
        switch e.type {
        case CF_TOUCHE_BAS: if let c = e.code { appuyer(String(cString: c)) }
        case CF_TOUCHE_HAUT: if let c = e.code { touche(String(cString: c), false) }
        case CF_DOIGT_BAS: auCadre = false; toucherDebut(e.x, e.y, id: 1)
        case CF_DOIGT_BOUGE: toucherDeplace(e.x, e.y, id: 1)
        case CF_DOIGT_HAUT: toucherFin(id: 1)
        case CF_SOURIS_BOUGE: auCadre = false
        default: break
        }
    }

    private func appuyer(_ code: String) {
        if enMenu {
            suivreScene()
            if let d = Self.directions[code] { deplacer(d) }
            if code == "Space" || code == "Enter" {
                if tempsDeScene < 0.4 && scene != "dialogue" { return }   // un menu surgi en plein combat n'est pas validé par mégarde
                if auCadre, let z = boutonChoisi() { valider(z); return }
            }
        }
        touche(code, true)
    }

    // ------------------------------------------------------------------ manette (à chaque image)
    func lireManette(_ dt: Double) {
        var m = CFManette()
        cf_manette(&m)
        manettes = Int(m.branchees)
        var voulues: Set<String> = []
        for (bit, code) in Self.boutons where m.boutons & bit != 0 { voulues.insert(code) }
        for code in tenues.subtracting(voulues) { touche(code, false) }
        for code in voulues.subtracting(tenues).sorted() { appuyer(code) }
        tenues = voulues

        joystick(m.x, m.y)
        // dans les menus, le stick donne une direction, répétée s'il reste poussé
        var d: String? = nil
        if enMenu && max(abs(m.x), abs(m.y)) > 0.5 {
            d = abs(m.x) > abs(m.y) ? (m.x < 0 ? "ArrowLeft" : "ArrowRight") : (m.y < 0 ? "ArrowUp" : "ArrowDown")
        }
        repetition -= dt
        if let d = d, d != stickMenu || repetition <= 0, let sens = Self.directions[d] {
            repetition = d == stickMenu ? 0.14 : 0.35
            suivreScene()
            deplacer(sens)
        }
        stickMenu = d
    }
    /// fenêtre en arrière-plan : plus rien n'est tenu
    func toutLacher() { tenues = []; stickMenu = nil; joystick(0, 0) }

    // ------------------------------------------------------------------ cadre de sélection
    /// les vrais boutons (une zone qui couvre l'écran sert à « toucher n'importe où »)
    private func boutonsDuMenu() -> [ZoneTouchable] { zonesTouchables().filter { $0.w * $0.h < Double(LW * LH) * 0.6 } }

    private func suivreScene() {
        if sceneEnCours != scene { scene = sceneEnCours; choix = nil }
    }
    private func plusGrand(_ zones: [ZoneTouchable]) -> ZoneTouchable? {
        var r: ZoneTouchable? = nil
        for z in zones where r == nil || z.w * z.h > r!.w * r!.h { r = z }
        return r
    }
    /// le bouton dont le centre est le plus proche du dernier choix (l'écran a pu bouger entre-temps)
    private func boutonChoisi() -> ZoneTouchable? {
        guard let c = choix else { return nil }
        return boutonsDuMenu().min { distance($0, c) < distance($1, c) }
    }
    private func distance(_ z: ZoneTouchable, _ c: (x: Double, y: Double)) -> Double { Math.hypot(z.cx - c.x, z.cy - c.y) }

    private func deplacer(_ d: Direction) {
        let zones = boutonsDuMenu()
        auCadre = true
        guard let ici = boutonChoisi() else { choix = plusGrand(zones).map { ($0.cx, $0.cy) }; return }
        var meilleur: ZoneTouchable? = nil, note = Double.infinity
        for z in zones {
            let dx = z.cx - ici.cx, dy = z.cy - ici.cy
            // écart de côté : 0 si les deux boutons sont l'un en face de l'autre
            let ex = max(0, max(z.x, ici.x) - min(z.x + z.w, ici.x + ici.w)), ey = max(0, max(z.y, ici.y) - min(z.y + z.h, ici.y + ici.h))
            let (avant, cote): (Double, Double)
            switch d {
            case .haut: (avant, cote) = (-dy, ex + abs(dx) * 0.05)
            case .bas: (avant, cote) = (dy, ex + abs(dx) * 0.05)
            case .gauche: (avant, cote) = (-dx, ey + abs(dy) * 0.05)
            case .droite: (avant, cote) = (dx, ey + abs(dy) * 0.05)
            }
            let n = avant + 3 * cote
            if avant > 3 && n < note { note = n; meilleur = z }
        }
        if let z = meilleur { choix = (z.cx, z.cy) }
    }

    /// touche le bouton en un point qu'aucun autre bouton ne recouvre
    private func valider(_ z: ZoneTouchable) {
        let zones = zonesTouchables()
        for (kx, ky) in [(0.5, 0.5), (0.15, 0.5), (0.85, 0.5), (0.5, 0.15), (0.5, 0.85), (0.1, 0.1)] {
            let x = z.x + z.w * kx, y = z.y + z.h * ky
            guard let dessus = zones.last(where: { $0.contient(x, y) }), dessus.x == z.x, dessus.y == z.y, dessus.w == z.w else { continue }
            toucherDebut(x / Double(LW), y / Double(LH), id: 2)
            toucherFin(id: 2)
            return
        }
    }

    /// dessine le cadre sur l'image du jeu (juste avant l'affichage)
    func dessinerCadre(_ t: Toile) {
        suivreScene()
        guard auCadre, enMenu, scene != "dialogue" || choix != nil else { return }
        // au clavier et à la manette, un bouton est choisi d'office, sauf là où Espace a déjà son rôle
        if choix == nil && scene != "accueil" && scene != "dialogue" && tempsDeScene > 0.3 { choix = plusGrand(boutonsDuMenu()).map { ($0.cx, $0.cy) } }
        guard let z = boutonChoisi() else { return }
        let ecart = 2 + (tempsDeScene * 1.6).truncatingRemainder(dividingBy: 1).rounded()   // le cadre respire
        let x0 = (z.x - ecart).rounded(), y0 = (z.y - ecart).rounded(), x1 = (z.x + z.w + ecart).rounded(), y1 = (z.y + z.h + ecart).rounded()
        t.save()
        t.globalAlpha = 1
        for (couleur, o) in [("#07050c", 1.0), ("#ffe08a", 0.0)] {   // ombre, puis or
            t.fillStyle = couleur
            for (x, sx) in [(x0, 1.0), (x1, -1.0)] {
                for (y, sy) in [(y0, 1.0), (y1, -1.0)] {
                    t.fillRect((sx > 0 ? x : x - 5) + o, (sy > 0 ? y : y - 1) + o, 5, 1)
                    t.fillRect((sx > 0 ? x : x - 1) + o, (sy > 0 ? y : y - 5) + o, 1, 5)
                }
            }
        }
        t.restore()
    }
}
