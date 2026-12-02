import Foundation

// Les objets du JS (champs libres) deviennent des classes aux champs déclarés. Mêmes noms qu'en JS.

final class Stats {
    var degats = 0.0, cadence = 0.0, degatsBase = 0.0, cadenceBase = 0.0
    var multi = 1, eventail = 0, arriere = 0, rebond = 0, percant = false
    var crit = 0.0, vol = 0.0, orbes = 0, armure = 1.0
    var feu = 0.0, givre = 0.0, foudre = 0.0, poison = 0, explosion = 0, division = false, chercheuse = false
    var concentration = 0.0, rage = 0.0, pluie = 0
    var familiers = 0, oscar = false, mobile = false, esquive = 0.0, bouclier = 0, epines = 0.0
}

final class Heros {
    var x = 0.0, y = 0.0, r = 4.0, pv = 0.0, pvMax = 0.0, vit = 82.0, cd = 0.3, face = 1.0, inv = 0.0, marche = 0.0, bouge = false
    var bouclierT = 0.0, immobile = 0.0, pluieT = 2.0, mobileCd = 0.0
    let s = Stats()
}

final class Partie {
    var ch = 0, salle = 0, total = 50, quotidien = false, tuto = false, graine = 0.0
    var niveau = 1, xp = 0, ames = 0, tues = 0, relances = 1, dons: [String: Int] = [:], donsOrdre: [String] = [], enAttente = 0, tirages = 0
    var recolte = 0.0
}

final class Ennemi {
    var type = "", x = 0.0, y = 0.0, r = 5.0, pv = 0.0, pvMax = 0.0, vit = 0.0, contact = 0.0, xp = 0, vol = false
    var t = 0.0, mode = "marche", apparition = 0.0, flash = 0.0, face = 1.0, alpha = 1.0, anim = 0.0, orbCd = 0.0
    var boss = false, champion = false, elite = false, echelle = 1.0, mort = false
    // états
    var feu = 0.0, feuDps = 0.0, gel = 0.0, poison = 0.0, poisonT = 0.0, dotAcc = 0.0, dotN = 0.0
    // IA
    var cycle = 0, cible: (x: Double, y: Double) = (0, 0), tirT = 0.0, n = 0, emT = 0.0, spA = 0.0, ang = 0.0
    var vx = 0.0, vy = 0.0, cap: Double? = nil, croix = false, lance = false, tirs = 0, tp = false, anneauT = 0.0
    var sens = 0.0
    // comte
    var phase = 1, intangible = false, ailes = false, rit = false, dash = 0, gouttes = 0.0, tr = 0.0
    var hx = 0.0, hy = 0.0, hvx = 0.0, hvy = 0.0, dest: (x: Double, y: Double) = (0, 0)
    var traces: [(x: Double, y: Double, t: Double)] = []
}

final class Tir {   // dague du héros (et os d'Oscar, mini-dagues)
    var x = 0.0, y = 0.0, vx = 0.0, vy = 0.0, a = 0.0, deg = 0.0, crit = false
    var rebond = 0, percant = false, touches: [ObjectIdentifier] = [], vie = 2.2, sorte = "dague", enfant = false, rot = 0.0
    func touche(_ e: Ennemi) -> Bool { touches.contains(ObjectIdentifier(e)) }
}

final class TirE {  // tir ennemi
    var x = 0.0, y = 0.0, vx = 0.0, vy = 0.0, r = 2.5, sorte = "orbe", deg = 0.0, rot = 0.0, vie = 6.0
    var retard = 0.0, va = 0.0, vv = 0.0, guide = 0.0
}

struct Part { var x, y, vx, vy, t: Double; var col: String; var g: Double }
struct Nombre { var x, y, t: Double; var txt: String; var col: String; var mot = false }
final class Ame { var x = 0.0, y = 0.0, vx = 0.0, vy = 0.0, t = 0.0, v = 0.0, pris = false }
struct Coeur { var x, y, t: Double }
struct Chute { var x, y, t: Double; var fait = false }
struct Eclair { var x1, y1, x2, y2, t: Double }
struct Explosion { var x, y, t: Double }
final class Allie { var oscar = false, x = 0.0, y = 0.0, cd = 0.0, anim = 0.0 }
struct Piege { var x, y, t, r: Double; var fait = false }
struct FxBat { var x, y, vx, vy, t, a: Double }

struct Banniere { var t: Double; var l1: () -> String; var l2: () -> String }
struct Toast { var txt: String; var t: Double }
struct Sanctuaire { var pris = false; var phrase = 0 }
struct ZoneUi { var x, y, w, h: Double; var fn: () -> Void; var cle: String? = nil }
struct Tuto { var etape = 0; var t = 0.0; var dist = 0.0 }
struct Marque { var id: String; var t: Double }

final class Dialogue {
    var lignes: [(String, String, String)] = []
    var i = 0, t = 0.0, fond = "", ensuite: () -> Void = {}
}

struct Fin {
    var victoire = false, ch = 0, salle = 0, total = 0, quotidien = false, niveau = 1, tues = 0, ames = 0, bonus = 0
    var nouveau: Int? = nil
}

final class EtatJeu {
    var scene = "accueil", scenePrec: String? = nil, sceneT = 0.0, aFaire: (t: Double, fn: () -> Void)? = nil
    var appui: (cle: String, t: Double)? = nil, offresT = 0.0, bump = 0.0, t = 0.0, ui: [ZoneUi] = []
    var partie: Partie? = nil, heros: Heros! = nil, grille: [[Character]]? = nil, lumieres: [Lumiere] = []
    var ennemis: [Ennemi] = [], tirs: [Tir] = [], tirsE: [TirE] = [], ames: [Ame] = [], parts: [Part] = [], nombres: [Nombre] = []
    var coeurs: [Coeur] = [], chutes: [Chute] = [], eclairs: [Eclair] = [], explosions: [Explosion] = [], allies: [Allie] = []
    var nettoyee = false, apparus = false, attente = 0.0, porteT = 0.0, voile = 1.0, versSuivante = false
    var secousse = 0.0, banniere: Banniere? = nil, offres: [Don] = [], orbA = 0.0, fin: Fin? = nil, boss = false
    var typeSalle = "normale", graine = 0.0, salleRng: (() -> Double)? = nil, sanctuaire: Sanctuaire? = nil
    var dialogue: Dialogue? = nil, tuto: Tuto? = nil, toast: Toast? = nil, retourReglages = "accueil"
    var donDepart = false, achat: Marque? = nil, refus: Marque? = nil
    var pieges: [Piege] = [], fxBats: [FxBat] = [], teinte = 0.0, flashR = 0.0
    var kSalle = "", tSalle = 0.0   // joueur automatique
}

final class Entree {   // toucher / clavier
    var actif = false, id = 0, ox = 0.0, oy = 0.0, x = 0.0, y = 0.0
    var touches: [String: Bool] = [:]
}

// ------------------------------------------------------------------ sauvegarde
struct MondeSauve: Codable { var meilleur = 0; var fini = false; var vu = false }
struct NuitSauve: Codable { var date = ""; var libelle = ""; var ch = 0; var salle = 1; var niveau = 1; var tues = 0; var victoire = false }

struct Sauvegarde: Codable {
    var meilleur = -1, ames = 0, parties = 0, son = true, musique = true, vibrations = true
    var langue: String? = nil, tuto: Bool? = nil, talents: [String: Int] = [:], mondes: [MondeSauve]? = nil, nuit: NuitSauve? = nil

    init() {}
    // tolère les anciennes sauvegardes (champs absents)
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        meilleur = (try? c.decode(Int.self, forKey: .meilleur)) ?? -1
        ames = (try? c.decode(Int.self, forKey: .ames)) ?? 0
        parties = (try? c.decode(Int.self, forKey: .parties)) ?? 0
        son = (try? c.decode(Bool.self, forKey: .son)) ?? true
        musique = (try? c.decode(Bool.self, forKey: .musique)) ?? true
        vibrations = (try? c.decode(Bool.self, forKey: .vibrations)) ?? true
        langue = try? c.decode(String.self, forKey: .langue)
        tuto = try? c.decode(Bool.self, forKey: .tuto)
        talents = (try? c.decode([String: Int].self, forKey: .talents)) ?? [:]
        mondes = try? c.decode([MondeSauve].self, forKey: .mondes)
        nuit = try? c.decode(NuitSauve.self, forKey: .nuit)
    }
}
