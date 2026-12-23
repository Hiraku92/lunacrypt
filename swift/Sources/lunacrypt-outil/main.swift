import Dispatch
import Foundation
@testable import LunacryptMoteur

// Outil de test du moteur sous Windows (ou Linux, macOS) :
//   lunacrypt-outil images <dossier>     captures PNG de scènes clés
//   lunacrypt-outil bot <monde> <n> <arme> <graine> [réflexe] [attention]   parties complètes jouées par le joueur automatique (une ligne JSON par partie)
//   lunacrypt-outil campagne <graine> [réflexe] [attention]   un joueur part de zéro, achète ses talents et finit les six mondes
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
// réglages à comparer : REGLAGE_PV=1.3 REGLAGE_DEG=1.5 …
func reglage(_ nom: String, _ defaut: Double) -> Double { Double(ProcessInfo.processInfo.environment["REGLAGE_" + nom] ?? "") ?? defaut }
REGLAGES = Reglages(pv: reglage("PV", REGLAGES.pv), deg: reglage("DEG", REGLAGES.deg), degFin: reglage("DEGFIN", REGLAGES.degFin), nb: reglage("NB", REGLAGES.nb), boss: reglage("BOSS", REGLAGES.boss))

switch commande {
case "images":
    let dossier = args.count > 2 ? args[2] : "captures"
    try? FileManager.default.createDirectory(atPath: dossier, withIntermediateDirectories: true)
    func capture(_ nom: String) { ecrirePNG(ctx, dossier + "/" + nom + ".png"); print("capture " + nom) }
    phaseForcee = 0.42
    preparer()
    avancer(1.5); capture("00-accueil-neuf")
    derangerOscar(); avancer(0.6); capture("00-oscar")
    let duree = ["accueil": 1.5, "monde2-comte": 5, "monde3-boss": 5, "monde4": 4, "monde5": 4, "monde6": 4, "monde4-boss": 6, "monde5-boss": 6, "monde6-boss": 6, "monde6-boss-fin": 5, "monde1": 4]
    for (i, e) in DEMO_ETAPES.enumerated() {
        demo(e); avancer(duree[e] ?? 1.3); capture(String(format: "%02d-", i + 1) + e)
    }
    // les boss des nouveaux mondes : plusieurs instants, avant et après la transformation
    for (ch, id) in [(3, "dame"), (4, "diva"), (5, "lune")] {
        demoSalle(ch, 50, invincible: true)
        for k in 1...4 { avancer(2.3); capture("30-" + id + "-\(k)") }
        if let b = G.ennemis.first(where: { $0.type == id }) { b.pv = b.pvMax * 0.49 }
        for k in 5...8 { avancer(2.3); capture("30-" + id + "-\(k)") }
    }
    // une salle de chaque rencontre et des nouveaux mondes, vues au calme
    for ch in 0..<CHAPITRES.count { for sl in [3, 13, 37] { demoSalle(ch, sl, invincible: true); avancer(2.2); capture("40-monde\(ch + 1)-salle\(sl)") } }
    demoRencontre("colporteur"); avancer(1.5); capture("50-salle-colporteur")
    demoRencontre("pacte"); avancer(1.5); capture("51-salle-pacte")
    demo("armurerie"); G.page = 0; avancer(1); capture("52-armes")
    demo("talents"); G.page = 1; avancer(1); capture("53-talents-destin")
    demo("serments"); G.page = 1; avancer(1); capture("54-serments-2")
    for id in ["loup", "lune", "masque"] { demo("bestiaire"); G.fiche = id; avancer(1); capture("55-bestiaire-" + id) }
    sauve.armes = ARMES.map { $0.id }
    for (i, a) in ARMES.enumerated() { sauve.arme = a.id; demoSalle(1, 12, invincible: true, dons: ["double"]); avancer(3.2); capture("60-arme\(i)-" + a.id) }
    sauve.arme = "dagues"; sauve.pouvoirs = POUVOIRS.map { $0.id }
    for (i, p) in POUVOIRS.enumerated() { sauve.pouvoir = p.id; demoSalle(2, 22, invincible: true); avancer(2); G.partie!.jauge = 1; G.partie!.jaugePrete = true; avancer(0.1); capture("61-jauge\(i)"); declencherPouvoir(); avancer(0.35); capture("61-pouvoir\(i)-" + p.id) }
    for l in ["debut3", "fin4", "fin5"] { G.partie = nil; lancerDialogue(l, "carte", {}); avancer(1.6); capture("62-dialogue-" + l) }
    LANG = "en"
    demo("preparation"); avancer(1); capture("70-en-preparation"); demo("armurerie"); avancer(1); capture("71-en-armurerie"); demo("serments"); avancer(1); capture("72-en-serments"); demo("accueil"); avancer(1.5); capture("73-en-accueil")
    // pleine lune : le texte d'effet le plus long
    phaseForcee = 0.5
    demo("preparation"); avancer(1); capture("74-en-pleine-lune")
    LANG = "fr"; demo("preparation"); avancer(1); capture("74-pleine-lune")
    demo("accueil"); avancer(1.5); capture("74-pleine-lune-accueil"); phaseForcee = 0.42
    demo("monde1"); avancer(1); G.voile = 1; G.scene = "pause"; avancer(0.6); capture("75-pause-porte")
    // écran d'iPhone SE : le plus petit
    redimensionner(cw: 750, ch: 1334, st: 20, sb: 0, dpr: 2)
    for e in ["accueil", "carte", "preparation", "armurerie", "bestiaire", "serments", "talents", "monde4-boss", "colporteur", "pacte", "fin"] { demo(e); avancer(1.4); capture("80-petit-" + e) }
case "bot":
    let ch = args.count > 2 ? Int(args[2]) ?? 0 : 0, n = args.count > 3 ? Int(args[3]) ?? 3 : 3, arme = args.count > 4 ? args[4] : "dagues", graine = args.count > 5 ? Int(args[5]) ?? 1000 : 1000
    var profil = Profil()
    if args.count > 6, let x = Int(args[6]) { profil.reflexe = x }
    if args.count > 7, let x = Double(args[7]) { profil.attention = x }
    for k in 0..<n {
        preparer(talentsMonde(ch)); sauve.son = false; sauve.musique = false
        Math.semer(UInt64(graine + k)); phaseForcee = Math.random()
        for i in 0..<CHAPITRES.count { sauve.mondes![i].vu = true; sauve.mondes![i].fini = i < ch }
        sauve.armes = ARMES.map { $0.id }; sauve.arme = arme; sauve.pouvoirs = POUVOIRS.map { $0.id }; sauve.pouvoir = sauve.pouvoirs[(graine / 400 + graine % 100 + k) % sauve.pouvoirs.count]
        nouvellePartie(ModePartie(ch: ch)); G.scene = "jeu"
        let r = jouerPartie(profil)
        print(json(r, ["variante": ProcessInfo.processInfo.environment["VARIANTE"] ?? "", "arme": arme, "pouvoir": sauve.pouvoir, "graine": graine + k]))
    }
case "campagne":
    let graine = args.count > 2 ? Int(args[2]) ?? 1 : 1
    var profil = Profil()
    if args.count > 3, let x = Int(args[3]) { profil.reflexe = x }
    if args.count > 4, let x = Double(args[4]) { profil.attention = x }
    preparer(); sauve.son = false; sauve.musique = false
    Math.semer(UInt64(graine))
    var essais = 0, heures = 0.0
    for ch in 0..<CHAPITRES.count {
        var n = 0, duree = 0.0
        while !sauve.mondes![ch].fini && n < 25 {
            n += 1; phaseForcee = Math.random()
            nouvellePartie(ModePartie(ch: ch)); if G.scene != "don" { G.scene = "jeu" }
            let r = jouerPartie(profil); duree += r.duree
            if r.bloque { print("BLOQUÉ monde \(ch + 1) salle \(r.salle)") }
            // il dépense ses âmes : le talent le moins cher d'abord
            while let t = TALENTS.filter({ nivTalent($0.id) < $0.max }).min(by: { coutTalent($0) < coutTalent($1) }), sauve.ames >= coutTalent(t) { sauve.ames -= coutTalent(t); sauve.talents[t.id] = nivTalent(t.id) + 1 }
        }
        essais += n; heures += duree / 3600
        print("{\"graine\":\(graine),\"monde\":\(ch + 1),\"essais\":\(n),\"minutes\":\(Int(duree / 60)),\"fini\":\(sauve.mondes![ch].fini),\"talents\":\(sauve.talents.values.reduce(0, +)),\"serments\":\(sauve.serments.count)}")
        if !sauve.mondes![ch].fini { break }
    }
    print("campagne \(graine) : \(essais) parties, " + String(format: "%.1f h", heures))
case "vitesse":
    // temps de calcul et de dessin d'une image, scène par scène (à 60 images par seconde, il y a 16,7 ms ; à 120, 8,3 ms)
    preparer()
    var lignes: [(Double, String)] = []
    for etape in DEMO_ETAPES {
        demo(etape); avancer(0.5)
        var temps: [Double] = []
        for i in 0..<300 {
            if G.scene == "jeu" { inp.x = Math.sin(Double(i) / 25); inp.y = Math.cos(Double(i) / 25) }
            let t = DispatchTime.now().uptimeNanoseconds
            _ = image(1.0 / 60)
            temps.append(Double(DispatchTime.now().uptimeNanoseconds - t) / 1e6)
        }
        temps.sort()
        lignes.append((temps[150], etape + String(repeating: " ", count: max(1, 18 - etape.count)) + "médiane \(Math.round(temps[150] * 100) / 100) ms, 99 % \(Math.round(temps[297] * 100) / 100) ms, pire \(Math.round(temps[299] * 100) / 100) ms"))
    }
    for l in lignes.sorted(by: { $0.0 > $1.0 }) { print(l.1) }
case "sons":
    let dossier = args.count > 2 ? args[2] : "sons"
    try? FileManager.default.createDirectory(atPath: dossier, withIntermediateDirectories: true)
    for nom in ["lancer", "touche", "crit", "ame", "niveau", "choix", "ui", "porte", "salle", "blesse", "tirE", "os", "charge", "apparition", "boss", "bossMort", "soin", "mortJoueur", "foudre", "explosion", "bouclier", "esquive", "victoire", "rire", "nuee", "sang", "transfo", "mortSquelette", "mortChauve", "mortFantome", "mortChevalier", "orbite", "arbalete", "faux", "orbeTir", "lunePrete", "pouvoir", "souffle", "achat", "coffre", "pacte", "serment", "loup", "mortLoup", "corbeau", "soinEnnemi", "toile", "racines", "ronce", "spore", "note", "danse", "onde", "bulles", "eau", "vise", "rayon", "poing", "dame", "diva", "luneBoss", "lameLune"] {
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
    print("commandes : images <dossier> | bot <monde> <n> <arme> <graine> [réflexe] [attention] | campagne <graine> | sons <dossier> | hasard")
}
