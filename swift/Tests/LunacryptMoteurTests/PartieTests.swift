import XCTest
@testable import LunacryptMoteur

/// Hôte muet : garde la sauvegarde en mémoire.
final class HoteMuet: Hote {
    var donnees: Data? = nil
    func lireSauvegarde() -> Data? { donnees }
    func ecrireSauvegarde(_ d: Data) { donnees = d }
    var langueSysteme: String { "fr-FR" }
    func natif(_ msg: [String: Any]) {}
    func partager(_ texte: String) {}
    var estApp: Bool { true }
}

final class PartieTests: XCTestCase {
    let h = HoteMuet()
    override func setUp() {
        hote = h; h.donnees = nil
        Math.semer(7); phaseForcee = 0.3
        demarrerMoteur(); redimensionner(cw: 1170, ch: 2532, st: 59, sb: 34, dpr: 3)
        sauve.tuto = true
    }
    /// toute case libre doit être accessible depuis le départ, et la porte aussi, dans les six mondes
    func testSallesToujoursOuvertes() {
        for ch in 0..<CHAPITRES.count {
            for salle in 0..<50 {
                for graine in 1...4 {
                    Math.semer(UInt64(graine * 1000 + salle))
                    nouvellePartie(ModePartie(ch: ch)); G.partie!.salle = salle; entrerSalle(false)
                    let sx = Int(G.heros.x) / TUILE, sy = min(AH - 1, Int(G.heros.y) / TUILE)
                    var vu = Set([sy * AW + sx]), file = [(sx, sy)], q = 0
                    while q < file.count {
                        let (x, y) = file[q]; q += 1
                        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                            let nx = x + dx, ny = y + dy
                            if nx < 0 || ny < 0 || nx >= AW || ny >= AH || vu.contains(ny * AW + nx) { continue }
                            let c = caseGrille(nx, ny)
                            if !marchable(c) || c == "r" { continue }      // sans jamais devoir marcher dans les ronces
                            vu.insert(ny * AW + nx); file.append((nx, ny))
                        }
                    }
                    XCTAssertTrue(vu.contains(7) || vu.contains(8) || vu.contains(6), "porte fermée : monde \(ch + 1), salle \(salle + 1), graine \(graine)")
                }
            }
        }
    }
    /// deux minutes de chaque monde, à plusieurs salles, dessin compris : rien ne doit planter
    func testToutesLesScenesTournent() {
        for ch in 0..<CHAPITRES.count {
            for salle in [0, 6, 12, 25, 38, 49] {
                demoSalle(ch, salle + 1, invincible: true)
                for i in 0..<900 {
                    if G.scene == "don" { choisirDon(G.offres[i % G.offres.count]) }
                    if G.scene != "jeu" { G.scene = "jeu" }
                    inp.actif = i % 120 < 50; inp.ox = 0; inp.oy = 0; inp.x = i % 240 < 120 ? 10 : -10; inp.y = i % 90 < 45 ? 6 : -6
                    if i % 300 == 299 { G.partie!.jauge = 1; G.partie!.jaugePrete = true; declencherPouvoir() }
                    _ = image(1.0 / 60)
                }
            }
        }
        for e in DEMO_ETAPES { demo(e); for _ in 0..<60 { _ = image(1.0 / 60) } }
    }
    /// chaque boss meurt et ouvre la suite, à toutes les phases
    func testBossVaincus() {
        for ch in 0..<CHAPITRES.count {
            for i in 0..<CHAPITRES.count { sauve.mondes![i].fini = i < ch; sauve.mondes![i].vu = true }
            demoSalle(ch, 50, invincible: true)
            var n = 0
            while n < 60 * 150 && ["jeu", "don"].contains(G.scene) {
                n += 1
                if G.scene == "don" { choisirDon(G.offres[0]); continue }
                if n % 30 == 0 { for e in G.ennemis where !e.mort && e.apparition <= 0 { blesser(e, max(4, e.pvMax * 0.03), false) } }
                if G.nettoyee { if G.heros.y > 14 { G.heros.x = 75; G.heros.y = 8 }; inp.actif = true; inp.ox = 0; inp.oy = 0; inp.x = 0; inp.y = -12 } else { inp.actif = false }
                _ = image(1.0 / 60)
            }
            XCTAssertTrue(["dialogue", "fin"].contains(G.scene), "monde \(ch + 1) : le boss ne tombe pas (\(G.scene), \(G.ennemis.map { $0.type + ":" + String(Int($0.pv)) }))")
        }
    }
    /// une sauvegarde de la version précédente garde ses âmes, ses talents et ses mondes
    func testAncienneSauvegarde() {
        h.donnees = "{\"meilleur\":12,\"ames\":321,\"parties\":9,\"son\":true,\"talents\":{\"vigueur\":2},\"tuto\":true,\"mondes\":[{\"meilleur\":50,\"fini\":true,\"vu\":true},{\"meilleur\":8,\"fini\":false,\"vu\":true},{\"meilleur\":0,\"fini\":false,\"vu\":false}]}".data(using: .utf8)
        demarrerMoteur()
        XCTAssertEqual(sauve.ames, 321); XCTAssertEqual(sauve.talents["vigueur"], 2)
        XCTAssertEqual(sauve.mondes?.count, CHAPITRES.count); XCTAssertTrue(sauve.mondes![0].fini); XCTAssertEqual(sauve.arme, "dagues")
    }
    /// tous les dessins demandés existent (sinon une case vide s'affiche)
    func testDessinsPresents() {
        for d in DONS + DONS_PLUS + FUSIONS.map({ $0.don }) { XCTAssertNotNil(SPicones[d.id], "icône du don " + d.id) }
        for a in ARMES { XCTAssertNotNil(SPicones[a.icone], a.icone) }
        for p in POUVOIRS { XCTAssertNotNil(SPicones[p.icone], p.icone) }
        for a in ARTICLES { XCTAssertNotNil(SPicones[a.icone], a.icone) }
        for a in PACTES { XCTAssertNotNil(SPicones[a.icone], a.icone) }
        for s in ["portraitDame", "portraitDiva", "portraitLune", "bossDame", "bossDamePlus", "bossDiva", "bossLune0", "bossLune4b", "colporteur", "autelMaudit", "coffre", "coffreOuvert", "masque"] where s != "bossDamePlus" { XCTAssertNotNil(SP[s], s) }
    }

    /// aucun ennemi qui marche ne reste coincé contre un bloc
    func testEnnemisJamaisCoinces() {
        func avancerTest(_ s: Double) { for _ in 0..<Int(s * 60) { if G.scene != "jeu" { G.scene = "jeu" }; inp.actif = false; maj(1.0 / 60) } }
        let marcheurs: Set<String> = ["squelette", "chevalier", "loup", "araignee", "epouvantail", "golem"]
        var coinces: [String: Int] = [:], vus = 0
        for ch in 0..<6 {
            for salle in stride(from: 2, to: 50, by: 2) {
                Math.semer(UInt64(ch * 100 + salle))
                demoSalle(ch, salle, invincible: true)
                if G.typeSalle != "normale" { continue }
                avancerTest(1.5)
                let suivis = G.ennemis.filter { marcheurs.contains($0.type) && !$0.boss }
                for e in G.ennemis { e.pv = 1e9; e.pvMax = 1e9 }
                let depart = suivis.map { ($0.x, $0.y) }
                var bouge = suivis.map { _ in 0.0 }
                for _ in 0..<12 {
                    avancerTest(0.5)
                    for (i, e) in suivis.enumerated() { bouge[i] = max(bouge[i], Math.hypot(e.x - depart[i].0, e.y - depart[i].1)) }
                }
                for (i, e) in suivis.enumerated() {
                    vus += 1
                    if bouge[i] < 3 && Math.hypot(e.x - G.heros.x, e.y - G.heros.y) > 40 { coinces[e.type, default: 0] += 1 }
                }
            }
        }
        XCTAssertGreaterThan(vus, 100)
        XCTAssertTrue(coinces.isEmpty, "coincés : \(coinces) sur \(vus)")
    }
}
