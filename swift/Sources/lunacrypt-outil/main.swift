import Foundation
@testable import LunacryptMoteur

// Outil de test du moteur sous Windows (ou Linux, macOS) :
//   lunacrypt-outil images <dossier>     captures PNG de scènes clés
//   lunacrypt-outil bot <monde> <n> [talents]   parties complètes jouées par le joueur automatique
//   lunacrypt-outil duel <monde> <n> <dons> [talents]   boss de la salle 50 avec un héros équipé
//   lunacrypt-outil sons <dossier>       un fichier WAV par bruitage
//   lunacrypt-outil hasard               valeurs de hash32 / aleaSeme à comparer au navigateur

// ------------------------------------------------------------------ hôte de test (sauvegarde en mémoire)
final class HoteTest: Hote {
    var donnees: Data? = nil
    func lireSauvegarde() -> Data? { donnees }
    func ecrireSauvegarde(_ d: Data) { donnees = d }
    var langueSysteme: String { "fr-FR" }
    var messages: [[String: Any]] = []
    func natif(_ msg: [String: Any]) { messages.append(msg) }
    func partager(_ texte: String) { print("PARTAGE :\n" + texte) }
    var estApp: Bool { true }
}
let hoteTest = HoteTest()
hote = hoteTest

// ------------------------------------------------------------------ PNG sans compression (blocs « stored »)
func crc32(_ d: [UInt8]) -> UInt32 {
    var table = [UInt32](repeating: 0, count: 256)
    for n in 0..<256 { var c = UInt32(n); for _ in 0..<8 { c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1 }; table[n] = c }
    var c: UInt32 = 0xFFFFFFFF
    for b in d { c = table[Int((c ^ UInt32(b)) & 0xFF)] ^ (c >> 8) }
    return c ^ 0xFFFFFFFF
}
func ecrirePNG(_ t: Toile, _ chemin: String, echelle: Int = 3) {
    let w = t.width * echelle, h = t.height * echelle
    var brut: [UInt8] = []
    brut.reserveCapacity((w * 4 + 1) * h)
    for y in 0..<h {
        brut.append(0)
        for x in 0..<w {
            let (r, g, b, a) = t.pixel(x / echelle, y / echelle)
            // fond opaque : ce qui est transparent devient le noir du jeu
            let k = Double(a) / 255
            brut.append(UInt8(Double(r) * k + 7 * (1 - k))); brut.append(UInt8(Double(g) * k + 5 * (1 - k))); brut.append(UInt8(Double(b) * k + 12 * (1 - k))); brut.append(255)
        }
    }
    var z: [UInt8] = [0x78, 0x01]
    var i = 0
    while i < brut.count {
        let n = min(65535, brut.count - i), fin: UInt8 = i + n >= brut.count ? 1 : 0
        z.append(fin); z.append(UInt8(n & 0xFF)); z.append(UInt8(n >> 8)); z.append(UInt8(~n & 0xFF)); z.append(UInt8((~n >> 8) & 0xFF))
        z.append(contentsOf: brut[i..<(i + n)])
        i += n
    }
    var a1: UInt32 = 1, a2: UInt32 = 0
    for b in brut { a1 = (a1 + UInt32(b)) % 65521; a2 = (a2 + a1) % 65521 }
    let adler = (a2 << 16) | a1
    z += [UInt8(adler >> 24), UInt8((adler >> 16) & 0xFF), UInt8((adler >> 8) & 0xFF), UInt8(adler & 0xFF)]
    func morceau(_ type: String, _ data: [UInt8]) -> [UInt8] {
        let n = UInt32(data.count)
        let td = Array(type.utf8) + data
        let c = crc32(td)
        return [UInt8(n >> 24), UInt8((n >> 16) & 0xFF), UInt8((n >> 8) & 0xFF), UInt8(n & 0xFF)] + td + [UInt8(c >> 24), UInt8((c >> 16) & 0xFF), UInt8((c >> 8) & 0xFF), UInt8(c & 0xFF)]
    }
    let ihdr: [UInt8] = [UInt8(w >> 24), UInt8((w >> 16) & 0xFF), UInt8((w >> 8) & 0xFF), UInt8(w & 0xFF), UInt8(h >> 24), UInt8((h >> 16) & 0xFF), UInt8((h >> 8) & 0xFF), UInt8(h & 0xFF), 8, 6, 0, 0, 0]
    var png: [UInt8] = [137, 80, 78, 71, 13, 10, 26, 10]
    png += morceau("IHDR", ihdr) + morceau("IDAT", z) + morceau("IEND", [])
    FileManager.default.createFile(atPath: chemin, contents: Data(png))
}

// ------------------------------------------------------------------ joueur automatique (outils/bot.js)
func cheminVersPorte() -> (Int, Int) {
    let h = G.heros!
    let sx = max(0, min(AW - 1, Int(h.x / Double(TUILE)))), sy = max(0, min(AH - 1, Int(h.y / Double(TUILE))))
    var vu = Set<Int>([sy * AW + sx]), file = [(sx, sy)], prec: [Int: Int] = [:], q = 0
    while q < file.count {
        let (x, y) = file[q]; q += 1
        if x == 7 && y == 0 {
            var k = 7, pas: [Int] = []
            while k != sy * AW + sx { pas.insert(k, at: 0); k = prec[k]! }
            let p = pas.first ?? 7
            return (p % AW, p / AW)
        }
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let nx = x + dx, ny = y + dy, kk = ny * AW + nx
            if nx < 0 || ny < 0 || nx >= AW || ny >= AH || vu.contains(kk) || caseGrille(nx, ny) != "." { continue }
            vu.insert(kk); prec[kk] = y * AW + x; file.append((nx, ny))
        }
    }
    return (7, 0)
}
/// joue jusqu'à la fin de la partie (ou `secondes` de jeu). Renvoie un résumé.
func bot(_ secondes: Double, choix: (([Don]) -> Don)? = nil, esquive: Bool = true) -> String {
    let h = G.heros!
    var i = 0, pas = 0
    let dt = 1.0 / 60
    while Double(i) < 60 * secondes && G.scene != "fin" && G.partie != nil {
        i += 1
        if G.scene == "don" { let d = choix?(G.offres) ?? G.offres[Int(Math.floor(Math.random() * Double(G.offres.count)))]; choisirDon(d); continue }
        if G.scene == "sanctuaire" { choisirSanctuaire(OFFRES_SANCTUAIRE[1]); continue }
        if G.scene == "dialogue" { finDialogue(); continue }
        if G.scene == "pause" { G.scene = "jeu" }
        if G.scene != "jeu" { _ = image(dt); continue }
        if G.nettoyee && G.ames.isEmpty {
            let (tx, ty) = cheminVersPorte()
            var cx = Double(tx * TUILE + 5), cy = Double(ty * TUILE + 5)
            if h.y < Double(TUILE) && Math.abs(h.x - 75) < 3 { cx = 75; cy = -20 }
            inp.actif = true; inp.ox = 0; inp.oy = 0; inp.x = cx - h.x; inp.y = cy - h.y
        } else if esquive {
            // bouge 0,6 s toutes les 2 s, de côté, comme un joueur
            pas = (pas + 1) % 120
            if pas < 36 { inp.actif = true; inp.ox = 0; inp.oy = 0; inp.x = Math.sin(Double(i) / 97) > 0 ? 10 : -10; inp.y = h.y < Double(ARH) - 40 ? 4 : -4 }
            else { inp.actif = false }
        } else { inp.actif = false }
        G.t += dt
        if G.scene != G.scenePrec { G.scenePrec = G.scene; G.sceneT = 0 }
        G.sceneT += dt
        majMinuteries()
        maj(dt)
    }
    inp.actif = false
    let p = G.partie
    if let f = G.fin { return (f.victoire ? "GAGNÉ" : "perdu salle \(f.salle + 1)") + " niv\(f.niveau) \(Int(Double(i) / 60))s" }
    return "en cours salle \((p?.salle ?? 0) + 1) \(Int(Double(i) / 60))s"
}

// ------------------------------------------------------------------ commandes
func preparer(_ talents: [String: Int] = [:]) {
    hoteTest.donnees = nil
    demarrerMoteur()
    redimensionner(cw: 1170, ch: 2532, st: 59, sb: 34, dpr: 3)   // iPhone de 390 × 844 points
    sauve.talents = talents
    sauve.tuto = true
}
func avancer(_ s: Double) { var t = 0.0; while t < s { _ = image(1.0 / 60); t += 1.0 / 60 } }
func talentsDe(_ s: String?) -> [String: Int] {
    guard let s = s else { return [:] }
    var t: [String: Int] = [:]
    for p in s.split(separator: ",") { let kv = p.split(separator: "="); if kv.count == 2 { t[String(kv[0])] = Int(kv[1]) } }
    return t
}

let args = CommandLine.arguments
let commande = args.count > 1 ? args[1] : "aide"
Math.semer(12345)

switch commande {
case "images":
    let dossier = args.count > 2 ? args[2] : "captures"
    try? FileManager.default.createDirectory(atPath: dossier, withIntermediateDirectories: true)
    func capture(_ nom: String) { ecrirePNG(ctx, dossier + "/" + nom + ".png"); print("capture " + nom) }
    preparer()
    avancer(1.5); capture("01-accueil")
    G.retourReglages = "accueil"; G.scene = "reglages"; avancer(1); capture("02-reglages")
    G.scene = "talents"; sauve.ames = 500; avancer(1); capture("03-talents")
    ouvrirCarte(); avancer(1.2); capture("04-carte")
    nouvellePartie(ModePartie(ch: 0)); avancer(3.5); capture("05-monde1-salle1")
    ouvrirDon(); avancer(1); capture("06-dons")
    G.scene = "pause"; avancer(1); capture("07-pause")
    for ch in 0..<3 {
        nouvellePartie(ModePartie(ch: ch)); G.partie!.salle = 23; entrerSalle(false); avancer(3); capture("08-monde\(ch + 1)-salle24")
        G.partie!.salle = 49; entrerSalle(false); avancer(4); capture("09-monde\(ch + 1)-boss")
    }
    nouvellePartie(ModePartie(ch: 1)); G.partie!.salle = 49; entrerSalle(false); avancer(3)
    if let b = G.ennemis.first(where: { $0.type == "comte" }) { b.pv = b.pvMax * 0.49; avancer(1.2); capture("10-comte-transformation"); avancer(5); capture("11-comte-phase2") }
    nouvellePartie(ModePartie(ch: 0)); G.partie!.salle = 4; entrerSalle(false); avancer(2); capture("12-sanctuaire")
    lancerDialogue("debut1", "carte", {}); avancer(2); capture("13-dialogue")
    terminer(false); avancer(1.5); capture("14-fin")
    lancerTuto(); avancer(2); capture("15-tutoriel")
case "bot":
    let ch = args.count > 2 ? Int(args[2]) ?? 0 : 0, n = args.count > 3 ? Int(args[3]) ?? 3 : 3
    preparer(talentsDe(args.count > 4 ? args[4] : nil))
    for k in 0..<n {
        Math.semer(UInt64(1000 + k))
        nouvellePartie(ModePartie(ch: ch)); G.scene = "jeu"
        print("partie \(k + 1) : " + bot(1500))
    }
case "duel":
    let ch = args.count > 2 ? Int(args[2]) ?? 0 : 0, n = args.count > 3 ? Int(args[3]) ?? 5 : 5, ndons = args.count > 4 ? Int(args[4]) ?? 15 : 15
    preparer(talentsDe(args.count > 5 ? args[5] : nil))
    var gagnes = 0
    for k in 0..<n {
        Math.semer(UInt64(2000 + k))
        nouvellePartie(ModePartie(ch: ch))
        for _ in 0..<ndons { tirerOffres(); G.partie!.enAttente = 1; choisirDon(G.offres[Int(Math.floor(Math.random() * Double(G.offres.count)))]) }
        G.partie!.niveau = ndons + 1; G.partie!.salle = 49; entrerSalle(false); G.scene = "jeu"
        let r = bot(400)
        if r.hasPrefix("GAGNÉ") { gagnes += 1 }
        let b = G.ennemis.first { $0.boss }
        print("duel \(k + 1) : " + r + (b != nil ? " boss \(Int(100 * b!.pv / b!.pvMax)) %" : ""))
    }
    print("gagnés : \(gagnes)/\(n)")
case "sons":
    let dossier = args.count > 2 ? args[2] : "sons"
    try? FileManager.default.createDirectory(atPath: dossier, withIntermediateDirectories: true)
    for nom in ["lancer", "touche", "crit", "ame", "niveau", "choix", "ui", "porte", "salle", "blesse", "tirE", "os", "charge", "apparition", "boss", "bossMort", "soin", "mortJoueur", "foudre", "explosion", "bouclier", "esquive", "victoire", "rire", "nuee", "sang", "transfo", "mortSquelette", "mortChauve", "mortFantome", "mortChevalier", "orbite"] {
        let pcm = rendreHorsLigne(nom, secondes: 4)
        ecrireWAV(pcm, frequence: 44100, chemin: dossier + "/" + nom + ".wav")
        let pic = pcm.map { Swift.abs($0) }.max() ?? 0
        print(nom + String(format: " : pic %.2f", pic))
    }
case "salles":
    // mêmes salles qu'en JS (AH = 24) : une ligne par (graine, salle)
    for g in [1.0, 777, 123456789, 1999999999] {
        for sl in [0, 3, 10, 20, 48] {
            let r = aleaSeme(hash32(g + Double(sl + 1) * 7919))
            let grille = creerGrille(genererPlan(r)).map { String($0) }.joined(separator: "/")
            print(grille + "|" + String(Int(Math.floor(r() * 1e9))))
        }
    }
case "hasard":
    for n: Double in [0.0, 1, 12345, 2654435761 * 20000 + 97, 1e9 + 7777 + 131] { print("hash32(\(n)) = \(Int(hash32(n)))") }
    let r = aleaSeme(hash32(42))
    print("aleaSeme(hash32(42)) : " + (0..<5).map { _ in String(format: "%.10f", r()) }.joined(separator: " "))
default:
    print("commandes : images <dossier> | bot <monde> <n> [talents] | duel <monde> <n> <dons> [talents] | sons <dossier> | hasard")
}
