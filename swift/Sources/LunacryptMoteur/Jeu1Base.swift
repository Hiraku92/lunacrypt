import Foundation

// jeu.js, 1re partie : état global, mise à l'échelle, talents, dons, parties, salles, ennemis, collisions.
// Lunacrypt : roguelite en salles, vue de dessus. On bouge au pouce, on attaque seul quand on s'arrête.

public let ctx = Toile(160, 340)        // image logique du jeu (le « tampon » du JS)
let decorCnv = Toile(160, 340)
let accueilCnv = Toile(160, 340)
let aubeCnv = Toile(160, 340)
let noirCnv = Toile(80, 170)
var noirImg: [UInt8] = [], noirV: [Float]? = nil
public internal(set) var LW = 160, LH = 340, ST = 0, SB = 0
var OX = 0.0, OY = 0.0

var sauve = Sauvegarde()
func sauver() { if let d = try? JSONEncoder().encode(sauve) { hote?.ecrireSauvegarde(d) } }

var LANG = "fr"
func L(_ fr: String, _ en: String) -> String { LANG == "en" ? en : fr }
func basculerLangue() {
    LANG = LANG == "fr" ? "en" : "fr"
    sauve.langue = LANG; sauver()
}

var G = EtatJeu()
let inp = Entree()

/// démarrage du moteur : lit la sauvegarde (comme le haut de jeu.js)
public func demarrerMoteur() {
    if let d = hote?.lireSauvegarde(), let s = try? JSONDecoder().decode(Sauvegarde.self, from: d) { sauve = s }
    SFX.actif = sauve.son
    MUSIQUE.actif = sauve.musique
    // progression par monde (l'ancienne sauvegarde par chapitre ouvre les mondes déjà battus)
    if sauve.mondes == nil {
        var m = [MondeSauve(), MondeSauve(), MondeSauve()]
        if sauve.meilleur >= 6 { m[0].fini = true; m[0].vu = true }
        if sauve.meilleur >= 12 { m[1].fini = true; m[1].vu = true }
        sauve.mondes = m
    }
    while sauve.mondes!.count < CHAPITRES.count { sauve.mondes!.append(MondeSauve()) }
    // langue : celle du téléphone au premier lancement (français sinon anglais), puis le choix du joueur
    LANG = sauve.langue ?? ((hote?.langueSysteme ?? "fr").lowercased().hasPrefix("fr") ? "fr" : "en")
    // le tutoriel est proposé une fois aux nouveaux joueurs (pas à ceux qui ont déjà joué)
    if sauve.tuto == nil { sauve.tuto = sauve.parties > 0 }
    chargerSprites()
}

// ------------------------------------------------------------------ mise à l'échelle
/// cw, ch : taille de l'écran en pixels réels ; st, sb : marges de l'encoche et de la barre d'accueil (en points) ; dpr : pixels par point
public internal(set) var SC = 1
public func redimensionner(cw: Int, ch: Int, st: Double, sb: Double, dpr: Double) {
    if cw < 50 || ch < 50 { return }
    let besoin = Double(HUDH + MURH + 240 + 12)
    var s = max(1, cw / 154)
    while s > 1 && (Double(ch) - (st + sb) * dpr) / Double(s) < besoin { s -= 1 }
    SC = s
    LW = cw / s; LH = ch / s
    ST = Int(Math.ceil(st * dpr / Double(s))); SB = Int(Math.ceil(sb * dpr / Double(s)))
    ctx.redimensionner(LW, LH)
    decorCnv.redimensionner(LW, LH)
    accueilCnv.redimensionner(LW, LH)
    aubeCnv.redimensionner(LW, LH)
    OX = Math.floor(Double(LW - ARW) / 2)
    if G.scene == "accueil" || G.grille == nil {
        AH = max(24, min(32, (LH - ST - SB - HUDH - MURH - 8) / TUILE))
        ARH = AH * TUILE
    }
    let reste = LH - ST - SB - (HUDH + MURH + ARH + 8)
    OY = Double(ST + HUDH + MURH) + Math.max(0, Math.floor(Double(reste) * 0.3))
    let gw = (LW + 1) / 2, gh = (LH + 1) / 2
    noirCnv.redimensionner(gw, gh)
    noirImg = [UInt8](repeating: 0, count: gw * gh * 4)
    for i in 0..<(gw * gh) { noirImg[i * 4] = 2; noirImg[i * 4 + 1] = 3; noirImg[i * 4 + 2] = 2 }
    noirV = [Float](repeating: 1, count: gw * gh)
    construireAccueil(accueilCnv, Double(LW), Double(LH))
    construireAccueil(aubeCnv, Double(LW), Double(LH), true)
    if let g = G.grille, let p = G.partie { G.lumieres = construireDecor(decorCnv, p.ch, g, G.graine, OX, OY, Double(LW), Double(LH)) }
}

// ------------------------------------------------------------------ talents (achetés avec les âmes, gardés pour toujours)
struct Talent { let id, icone, nom, nomEn: String; let max, base: Int; let fr: (Int) -> String; let en: (Int) -> String }
let TALENTS: [Talent] = [
    Talent(id: "vigueur", icone: "vitalite", nom: "VIGUEUR", nomEn: "VIGOR", max: 8, base: 40, fr: { "+\($0 * 8) % DE VIE MAXIMALE" }, en: { "+\($0 * 8) % MAX LIFE" }),
    Talent(id: "tranchant", icone: "force", nom: "TRANCHANT", nomEn: "SHARPNESS", max: 8, base: 50, fr: { "+\($0 * 6) % DE DÉGÂTS" }, en: { "+\($0 * 6) % DAMAGE" }),
    Talent(id: "agilite", icone: "cadence", nom: "AGILITÉ", nomEn: "AGILITY", max: 5, base: 50, fr: { "+\($0 * 5) % DE VITESSE D'ATTAQUE" }, en: { "+\($0 * 5) % ATTACK SPEED" }),
    Talent(id: "armure", icone: "armure", nom: "ARMURE", nomEn: "ARMOR", max: 5, base: 45, fr: { "-\($0 * 4) % DE DÉGÂTS SUBIS" }, en: { "-\($0 * 4) % DAMAGE TAKEN" }),
    Talent(id: "recolte", icone: "recolte", nom: "RÉCOLTE", nomEn: "HARVEST", max: 5, base: 60, fr: { "+\($0 * 10) % D'ÂMES GARDÉES" }, en: { "+\($0 * 10) % SOULS KEPT" }),
    Talent(id: "chance", icone: "chance", nom: "CHANCE", nomEn: "LUCK", max: 5, base: 70, fr: { "DONS RARES ET ÉPIQUES +\($0 * 12) %" }, en: { "RARE AND EPIC SKILLS +\($0 * 12) %" }),
    Talent(id: "lune", icone: "lune", nom: "SÉLÉNITE", nomEn: "SELENITE", max: 5, base: 60, fr: { "JAUGE DE LUNE +\($0 * 10) %" }, en: { "MOON GAUGE +\($0 * 10) %" }),
    Talent(id: "sangfroid", icone: "sangfroid", nom: "SURSAUT", nomEn: "RESOLVE", max: 3, base: 110, fr: { "SOUS 30 % DE VIE : -\($0 * 10) % DE DÉGÂTS SUBIS" }, en: { "BELOW 30 % LIFE: -\($0 * 10) % DAMAGE TAKEN" }),
    Talent(id: "relance", icone: "relance", nom: "FORTUNE", nomEn: "FORTUNE", max: 3, base: 120, fr: { "+\($0) RELANCE" + ($0 > 1 ? "S" : "") + " DE DONS" }, en: { "+\($0) SKILL REROLL" + ($0 > 1 ? "S" : "") }),
    Talent(id: "premier", icone: "premier", nom: "GRIMOIRE", nomEn: "GRIMOIRE", max: 1, base: 250, fr: { _ in "UN DON DÈS LE DÉPART" }, en: { _ in "A SKILL RIGHT AT THE START" }),
]
func nivTalent(_ id: String) -> Int { sauve.talents[id] ?? 0 }
/// chaque niveau coûte de plus en plus cher : 1, 3, 6, 10… fois le prix de base
func coutTalent(_ t: Talent) -> Int { let n = nivTalent(t.id); return t.base * (n + 1) * (n + 2) / 2 }
func talentAchetable() -> Bool { TALENTS.contains { nivTalent($0.id) < $0.max && sauve.ames >= coutTalent($0) } }
func acheterTalent(_ t: Talent) {
    let n = nivTalent(t.id)
    if n >= t.max { return }
    let c = coutTalent(t)
    if sauve.ames < c { G.refus = Marque(id: t.id, t: G.t); return }
    sauve.ames -= c
    sauve.talents[t.id] = n + 1; sauver()
    G.achat = Marque(id: t.id, t: G.t)
    SFX.jouer(n + 1 >= t.max ? "niveau" : "choix")
}

// ------------------------------------------------------------------ dons
struct Rarete { let nom, nomEn, col: String; let poids: Double }
let RARETES = [Rarete(nom: "COMMUN", nomEn: "COMMON", col: "#b9b2d6", poids: 6), Rarete(nom: "RARE", nomEn: "RARE", col: "#7fb4ff", poids: 3), Rarete(nom: "ÉPIQUE", nomEn: "EPIC", col: "#e06aff", poids: 1.4), Rarete(nom: "FUSION", nomEn: "FUSION", col: "#ffd27a", poids: 0)]
struct Don {
    let id, nomEn, descEn, nom, desc: String
    let rare, max: Int
    let f: (Heros) -> Void
    var cond: ((Heros) -> Bool)? = nil
}
let DONS: [Don] = DONS_BASE + DONS_PLUS
let DONS_BASE: [Don] = [
    Don(id: "double", nomEn: "MULTISHOT", descEn: "ONE MORE SHOT PER ATTACK, EACH A BIT WEAKER.", nom: "DOUBLE LAME", desc: "UN TIR DE PLUS PAR ATTAQUE, CHACUN UN PEU MOINS FORT.", rare: 1, max: 3, f: { $0.s.multi += 1 }),
    Don(id: "eventail", nomEn: "FAN", descEn: "TWO HALF-STRENGTH SHOTS, DIAGONALLY.", nom: "ÉVENTAIL", desc: "DEUX TIRS À MOITIÉ FORCE, EN DIAGONALE.", rare: 1, max: 2, f: { $0.s.eventail += 1 }),
    Don(id: "arriere", nomEn: "REAR SHOT", descEn: "A SHOT ALSO FLIES BEHIND YOU.", nom: "TIR ARRIÈRE", desc: "UN TIR PART AUSSI DANS TON DOS.", rare: 0, max: 1, f: { $0.s.arriere = 1 }),
    Don(id: "ricochet", nomEn: "RICOCHET", descEn: "YOUR SHOTS BOUNCE OFF WALLS TWICE.", nom: "RICOCHET", desc: "TES TIRS REBONDISSENT DEUX FOIS SUR LES MURS.", rare: 1, max: 2, f: { $0.s.rebond += 2 }, cond: { $0.arme == "dagues" || $0.arme == "arbalete" }),
    Don(id: "percant", nomEn: "PIERCING", descEn: "YOUR SHOTS GO THROUGH ENEMIES.", nom: "PERÇANTE", desc: "TES TIRS TRAVERSENT LES ENNEMIS.", rare: 2, max: 1, f: { $0.s.percant = true }, cond: { $0.arme == "dagues" || $0.arme == "orbe" }),
    Don(id: "soif", nomEn: "BLOODTHIRST", descEn: "EACH ENEMY SLAIN HEALS 2 % OF YOUR LIFE.", nom: "SOIF DE SANG", desc: "CHAQUE ENNEMI VAINCU TE REND 2 % DE VIE.", rare: 1, max: 2, f: { $0.s.vol += 0.02 }),
    Don(id: "orbites", nomEn: "ORBITING BLADES", descEn: "TWO BLADES CIRCLE YOU AND BLOCK SHOTS.", nom: "LAMES ORBITALES", desc: "DEUX LAMES TOURNENT AUTOUR DE TOI ET BLOQUENT LES TIRS.", rare: 2, max: 2, f: { $0.s.orbes += 2 }),
    Don(id: "cadence", nomEn: "ATTACK SPEED", descEn: "BASE ATTACK SPEED +15 %.", nom: "CADENCE", desc: "VITESSE D'ATTAQUE DE BASE +15 %.", rare: 0, max: 4, f: { $0.s.cadence += $0.s.cadenceBase * 0.15 }),
    Don(id: "force", nomEn: "STRENGTH", descEn: "BASE DAMAGE +20 %.", nom: "FORCE", desc: "DÉGÂTS DE BASE +20 %.", rare: 0, max: 5, f: { $0.s.degats += $0.s.degatsBase * 0.2 }),
    Don(id: "critique", nomEn: "CRITICAL HIT", descEn: "+12 % CHANCE TO DEAL DOUBLE DAMAGE.", nom: "COUP CRITIQUE", desc: "+12 % DE CHANCES DE FAIRE DOUBLE DÉGÂTS.", rare: 1, max: 3, f: { $0.s.crit += 0.12 }),
    Don(id: "vitalite", nomEn: "VITALITY", descEn: "MAX LIFE +20 %, AND YOU GET IT BACK.", nom: "VITALITÉ", desc: "VIE MAXIMALE +20 %, ET TU LA RÉCUPÈRES.", rare: 0, max: 4, f: { h in let g = Math.round(h.pvMax * 0.2); h.pvMax += g; h.pv += g }),
    Don(id: "soin", nomEn: "HEAL", descEn: "YOU RECOVER 40 % OF YOUR LIFE.", nom: "SOIN", desc: "TU RÉCUPÈRES 40 % DE TA VIE.", rare: 0, max: 99, f: { h in h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * 0.4)) }, cond: { $0.pv < $0.pvMax * 0.8 }),
    // éléments
    Don(id: "feu", nomEn: "BURNING BLADE", descEn: "YOUR SHOTS SET ENEMIES ON FIRE FOR 2 S.", nom: "LAME ARDENTE", desc: "TES TIRS ENFLAMMENT LES ENNEMIS PENDANT 2 S.", rare: 1, max: 2, f: { $0.s.feu += 0.2 }),
    Don(id: "givre", nomEn: "FROST BLADE", descEn: "YOUR SHOTS SLOW ENEMIES DOWN.", nom: "LAME DE GIVRE", desc: "TES TIRS RALENTISSENT LES ENNEMIS.", rare: 1, max: 2, f: { h in h.s.givre = h.s.givre != 0 ? 0.55 : 0.35 }),
    Don(id: "foudre", nomEn: "LIGHTNING", descEn: "20 % CHANCE THAT LIGHTNING STRIKES TWO MORE ENEMIES.", nom: "FOUDRE", desc: "20 % DE CHANCES QU'UN ÉCLAIR FRAPPE DEUX AUTRES ENNEMIS.", rare: 2, max: 2, f: { $0.s.foudre += 0.2 }),
    Don(id: "poison", nomEn: "VENOM", descEn: "EACH HIT POISONS. POISON STACKS UP.", nom: "VENIN", desc: "CHAQUE TOUCHE EMPOISONNE. LE POISON S'ACCUMULE.", rare: 1, max: 2, f: { $0.s.poison += 1 }),
    Don(id: "explosion", nomEn: "BLAST", descEn: "SLAIN ENEMIES EXPLODE AND HURT THOSE NEARBY.", nom: "DÉFLAGRATION", desc: "LES ENNEMIS VAINCUS EXPLOSENT ET BLESSENT LEURS VOISINS.", rare: 1, max: 2, f: { $0.s.explosion += 1 }),
    // dagues
    Don(id: "division", nomEn: "SPLIT", descEn: "A SHOT THAT HITS SPLITS IN TWO.", nom: "DIVISION", desc: "UN TIR QUI TOUCHE SE DIVISE EN DEUX.", rare: 2, max: 1, f: { $0.s.division = true }),
    Don(id: "chercheuse", nomEn: "HOMING", descEn: "YOUR SHOTS CURVE TOWARD ENEMIES.", nom: "TÊTE CHERCHEUSE", desc: "TES TIRS SE TOURNENT VERS LES ENNEMIS.", rare: 1, max: 1, f: { $0.s.chercheuse = true }, cond: { $0.arme == "dagues" || $0.arme == "arbalete" }),
    Don(id: "lourde", nomEn: "HEAVY BLADES", descEn: "+30 % BASE DAMAGE, BUT 10 % SLOWER.", nom: "LAMES LOURDES", desc: "+30 % DE DÉGÂTS DE BASE, MAIS 10 % MOINS VITE.", rare: 0, max: 2, f: { h in h.s.degats += h.s.degatsBase * 0.3; h.s.cadence -= h.s.cadenceBase * 0.1 }),
    Don(id: "concentration", nomEn: "FOCUS", descEn: "STANDING STILL, YOUR DAMAGE RISES UP TO +40 %.", nom: "CONCENTRATION", desc: "À L'ARRÊT, TES DÉGÂTS MONTENT JUSQU'À +40 %.", rare: 1, max: 2, f: { $0.s.concentration += 0.4 }),
    Don(id: "rage", nomEn: "RAGE", descEn: "BELOW HALF LIFE: +30 % DAMAGE.", nom: "RAGE", desc: "SOUS LA MOITIÉ DE TA VIE : +30 % DE DÉGÂTS.", rare: 1, max: 2, f: { $0.s.rage += 0.3 }),
    Don(id: "pluie", nomEn: "BLADE RAIN", descEn: "EVERY 4 S, THREE BLADES FALL ON YOUR ENEMIES.", nom: "PLUIE DE LAMES", desc: "TOUTES LES 4 S, TROIS LAMES TOMBENT SUR TES ENNEMIS.", rare: 2, max: 2, f: { $0.s.pluie += 1 }),
    // compagnons
    Don(id: "familier", nomEn: "FAMILIAR", descEn: "A BAT FOLLOWS YOU AND SHOOTS, EVEN WHILE YOU MOVE.", nom: "FAMILIER", desc: "UNE CHAUVE-SOURIS TE SUIT ET TIRE, MÊME QUAND TU BOUGES.", rare: 2, max: 2, f: { $0.s.familiers += 1 }),
    Don(id: "oscar", nomEn: "OSCAR JOINS IN", descEn: "OSCAR THROWS BONES THAT PIERCE ENEMIES.", nom: "OSCAR S'EN MÊLE", desc: "OSCAR LANCE DES OS QUI TRAVERSENT LES ENNEMIS.", rare: 2, max: 1, f: { $0.s.oscar = true }),
    // mouvement et défense
    Don(id: "mobile", nomEn: "WEAPON MASTER", descEn: "YOU ALSO ATTACK WHILE MOVING, AT HALF SPEED.", nom: "MAÎTRE D'ARMES", desc: "TU ATTAQUES AUSSI EN BOUGEANT, À MOITIÉ VITESSE.", rare: 2, max: 1, f: { $0.s.mobile = true }),
    Don(id: "vitesse", nomEn: "SWIFT FEET", descEn: "YOU MOVE 12 % FASTER.", nom: "PAS DE LOUP", desc: "TU TE DÉPLACES 12 % PLUS VITE.", rare: 0, max: 3, f: { $0.vit *= 1.12 }),
    Don(id: "esquive", nomEn: "DODGE", descEn: "+10 % CHANCE TO AVOID A HIT.", nom: "ESQUIVE", desc: "+10 % DE CHANCES D'ÉVITER UN COUP.", rare: 0, max: 3, f: { $0.s.esquive += 0.1 }),
    Don(id: "bouclier", nomEn: "BLOOD SHIELD", descEn: "A SHIELD BLOCKS ONE HIT. IT COMES BACK AFTER 8 S.", nom: "BOUCLIER DE SANG", desc: "UN BOUCLIER ARRÊTE UN COUP. IL REVIENT APRÈS 8 S.", rare: 1, max: 2, f: { h in h.s.bouclier += 1; h.bouclierT = 0 }),
    Don(id: "epines", nomEn: "THORNS", descEn: "WHOEVER TOUCHES YOU TAKES DOUBLE YOUR DAMAGE.", nom: "ÉPINES", desc: "QUI TE TOUCHE SUBIT LE DOUBLE DE TES DÉGÂTS.", rare: 0, max: 2, f: { $0.s.epines += 2 }),
]

func nomDon(_ d: Don) -> String { L(d.nom, d.nomEn) }
func descDon(_ d: Don) -> String { L(d.desc, d.descEn) }

/// poids d'un don : la chance favorise les rares et les épiques
func poidsDon(_ d: Don, _ p: Partie) -> Double { RARETES[d.rare].poids * (d.rare > 0 ? 1 + p.chance : 1) }
func tirerOffres() {
    let p = G.partie!, h = G.heros!
    p.tirages += 1
    let r = aleaSeme(hash32(p.graine + 7777 + Double(p.tirages) * 131))
    var dispo = DONS.filter { (p.dons[$0.id] ?? 0) < $0.max && ($0.cond == nil || $0.cond!(h)) && ($0.rare >= G.donRare) }
    var choix: [Don] = []
    // une fusion prête a de bonnes chances de se montrer
    let fus = fusionsPossibles(p)
    if !fus.isEmpty && r() < 0.62 { choix.append(fus[Int(Math.floor(r() * Double(fus.count)))].don) }
    while choix.count < 3 && !dispo.isEmpty {
        let tot = dispo.reduce(0.0) { $0 + poidsDon($1, p) }
        var x = r() * tot, i = 0
        while i < dispo.count { x -= poidsDon(dispo[i], p); if x <= 0 { break }; i += 1 }
        choix.append(dispo.remove(at: min(i, dispo.count - 1)))
    }
    if choix.count < 3 && !choix.contains(where: { $0.id == "soin" }) { choix.append(DONS.first { $0.id == "soin" }!) }
    G.offres = choix
    G.offresT = G.t
}

// ------------------------------------------------------------------ partie et salles
func nomChap(_ i: Int) -> String { L(CHAPITRES[i].nom, CHAPITRES[i].nomEn) }
func nomBoss(_ i: Int) -> String { L(CHAPITRES[i].nomBoss, CHAPITRES[i].nomBossEn) }

struct ModePartie { var tuto = false; var quotidien = false; var ch = 0; var graine: Double? = nil; var noires = 0 }

func nouvellePartie(_ mode: ModePartie = ModePartie()) {
    let tuto = mode.tuto, quotidien = mode.quotidien, ch = mode.ch
    let p = Partie()
    p.ch = ch; p.salle = 0; p.total = tuto ? 1 : (quotidien ? NUIT_SALLES : NIVEAUX); p.quotidien = quotidien; p.tuto = tuto
    p.graine = mode.graine ?? Math.floor(Math.random() * 2e9)
    G.partie = p
    G.tuto = tuto ? Tuto() : nil
    // talents achetés (ni dans le tutoriel, ni dans la Nuit du jour, pour que tout le monde soit à égalité)
    let nt = { (id: String) -> Double in tuto || quotidien ? 0 : Double(nivTalent(id)) }
    let pv = Math.round(150 * (1 + 0.08 * nt("vigueur")))
    p.relances += Int(nt("relance"))
    p.recolte = 0.1 * nt("recolte")
    p.chance = 0.12 * nt("chance")
    p.noires = tuto || quotidien ? 0 : mode.noires
    let h = Heros()
    // même arme et même pouvoir pour tous dans la Nuit du jour
    let jour = quotidien ? nuitDuJour().jour : 0
    h.arme = tuto ? "dagues" : (quotidien ? ARMES[jour / 6 % ARMES.count].id : (sauve.armes.contains(sauve.arme) ? sauve.arme : "dagues"))
    p.pouvoir = tuto ? "croissant" : (quotidien ? POUVOIRS[jour / 3 % POUVOIRS.count].id : (sauve.pouvoirs.contains(sauve.pouvoir) ? sauve.pouvoir : "croissant"))
    p.arme = h.arme
    h.x = Double(ARW) / 2; h.y = Double(ARH) - 18; h.pv = pv; h.pvMax = pv
    h.s.degats = 14 * (1 + 0.06 * nt("tranchant")); h.s.cadence = 1.6 * (1 + 0.05 * nt("agilite"))
    h.s.crit = 0.05; h.s.armure = 1 - 0.04 * nt("armure")
    h.s.degatsBase = h.s.degats; h.s.cadenceBase = h.s.cadence
    if !tuto { appliquerLune(p, h) }
    G.heros = h
    G.croissantT = 0; G.eclipseT = 0; G.rousseT = 0; G.mareeT = 0; G.flashL = 0; G.arret = 0; G.ralenti = 0; G.eauT = 0; G.nuitT = 0; G.donRare = 0
    attaquant = ""
    G.allies = []
    if !tuto { sauve.parties += 1; sauver() }
    G.scene = "jeu"
    G.voile = 1
    G.donDepart = false
    entrerSalle(true)
    if nt("premier") > 0 { p.enAttente = 1; G.donDepart = true; G.voile = 0; ouvrirDon() }
}

func typeSalle(_ p: Partie) -> String {
    if p.tuto { return "normale" }
    let n = p.salle + 1
    if n == p.total { return "boss" }
    if n % 10 == 0 { return "champion" }
    if n % 10 == 5 { return "sanctuaire" }
    // une rencontre toutes les dix salles (colporteur ou autel maudit), une épreuve à trois vagues à partir de la 13e
    if n % 10 == 7 { return hash32(p.graine + Double(n) * 31).truncatingRemainder(dividingBy: 100) < 58 ? "colporteur" : "pacte" }
    if n % 10 == 3 && n > 10 { return "epreuve" }
    return "normale"
}
/// numéro de salle ramené à un monde de 50 (la Nuit du jour en a 20)
func niveauEq() -> Int { let p = G.partie!; return Int(Math.round(Double((p.salle + 1) * NIVEAUX) / Double(p.total))) }
func difficulte() -> Double {
    let p = G.partie!
    if p.tuto { return 0 }
    return Math.max(0, Double(niveauEq() - 1) / Double(NIVEAUX - 1)) * (p.quotidien ? 0.75 : 1)
}
func typesDispo() -> [String] {
    let C = CHAPITRES[G.partie!.ch], n = niveauEq()
    var l: [String] = []
    for (des, types) in C.vagues where n >= des { for t in types where !l.contains(t) { l.append(t) } }
    return l
}
func championsSalle() -> [String] {
    let C = CHAPITRES[G.partie!.ch], k = max(0, min(3, niveauEq() / 10 - 1))
    return k == 3 ? [C.champions[3], C.champions[0]] : [C.champions[k]]
}
func rngSalle() -> () -> Double { let p = G.partie!; return aleaSeme(hash32(p.graine + Double(p.salle + 1) * 7919)) }
func autelY() -> Double { Math.round(Double(ARH) / 2) }

func entrerSalle(_ debut: Bool) {
    let p = G.partie!
    G.typeSalle = typeSalle(p)
    G.boss = G.typeSalle == "boss" || G.typeSalle == "champion"
    let r = rngSalle()
    let calme = ["sanctuaire", "colporteur", "pacte"].contains(G.typeSalle)
    let plan = p.tuto || calme ? [] : (G.boss ? PLAN_BOSS : genererPlan(r))
    G.grille = p.tuto || calme ? creerGrille(plan) : habillerGrille(creerGrille(plan), p.ch, G.boss, r)
    G.graine = Math.floor(r() * 1e9)
    G.salleRng = r
    G.lumieres = construireDecor(decorCnv, p.ch, G.grille!, G.graine, OX, OY, Double(LW), Double(LH))
    G.ennemis = []; G.tirs = []; G.tirsE = []; G.ames = []; G.parts = []; G.nombres = []; G.coeurs = []
    G.chutes = []; G.eclairs = []; G.explosions = []; G.pieges = []; G.fxBats = []; G.teinte = 0; G.flashR = 0
    G.zones = []; G.ondes = []; G.rayons = []; G.frappes = []; G.vagues = 0; G.vagueT = 0; G.special = nil
    G.eauT = 0; G.nuitT = 0; G.ralenti = 0; G.arret = 0
    G.nettoyee = false; G.apparus = false; G.porteT = 0; G.versSuivante = false; G.sanctuaire = nil
    G.attente = debut ? 1.8 : (G.boss ? 1.4 : 0.6)
    let h = G.heros!
    h.x = Double(ARW) / 2; h.y = Double(ARH) - 18; h.cd = 0.4; h.inv = 0; h.pluieT = 2; h.lent = 0; h.course = 0; h.sansTouche = true
    for a in G.allies { a.x = h.x; a.y = h.y - 12 }
    inp.actif = false
    if p.tuto { G.attente = 1e9; return }   // le tutoriel fait apparaître ses ennemis lui-même
    if G.typeSalle == "sanctuaire" {
        G.apparus = true; G.nettoyee = true; G.porteT = 0
        G.sanctuaire = Sanctuaire(pris: false, phrase: Int(Math.floor(r() * 4)))
        G.banniere = Banniere(t: 2.2, l1: { L("SANCTUAIRE", "SANCTUARY") }, l2: { L("UN PEU DE REPOS", "A MOMENT OF REST") })
    } else if G.typeSalle == "colporteur" || G.typeSalle == "pacte" {
        entrerRencontre(r)
    } else if G.typeSalle == "epreuve" {
        G.vagues = 2
        G.banniere = Banniere(t: 2.4, l1: { L("ÉPREUVE", "TRIAL") }, l2: { L("TROIS VAGUES, UN COFFRE", "THREE WAVES, ONE CHEST") })
    } else if debut {
        G.banniere = Banniere(t: 2.6, l1: { p.quotidien ? L("LA NUIT DU JOUR", "NIGHT OF THE DAY") : L("MONDE ", "WORLD ") + String(p.ch + 1) }, l2: { nomChap(p.ch) })
    } else if G.typeSalle == "boss" {
        G.banniere = Banniere(t: 2.4, l1: { L("SALLE DU BOSS", "BOSS ROOM") }, l2: { nomBoss(p.ch) })
    } else if G.typeSalle == "champion" {
        let l = championsSalle()
        G.banniere = Banniere(t: 2.4, l1: { l.count > 1 ? L("DEUX CHAMPIONS", "TWO CHAMPIONS") : "CHAMPION" }, l2: { nomChampion(l[0]) })
    }
    if p.quotidien {
        if sauve.nuit != nil && p.salle + 1 > sauve.nuit!.salle { sauve.nuit!.salle = p.salle + 1; sauver() }
    } else if p.salle + 1 > sauve.mondes![p.ch].meilleur { sauve.mondes![p.ch].meilleur = p.salle + 1; sauver() }
}

func salleSuivante() {
    let p = G.partie!
    if p.tuto { finTuto(); return }
    if G.typeSalle == "boss" { victoireMonde(); return }
    p.salle += 1
    entrerSalle(false)
}

func victoireMonde() {
    let p = G.partie!
    G.voile = 0; G.versSuivante = false
    if p.quotidien { terminer(true); return }
    let premiere = !sauve.mondes![p.ch].fini
    sauve.mondes![p.ch].fini = true
    sauve.mondes![p.ch].noires = max(sauve.mondes![p.ch].noires, p.noires + 1)
    sauver()
    if premiere { lancerDialogue("fin" + String(p.ch), "monde", { terminer(true) }) } else { terminer(true) }
}

func terminer(_ victoire: Bool) {
    let p = G.partie!
    let bonus = Int(Math.round(Double(p.ames) * (p.recolte + 0.25 * Double(p.noires))))
    sauve.ames += p.ames + bonus
    let serments = verifierSerments(victoire)
    if p.quotidien && sauve.nuit != nil {
        sauve.nuit!.salle = p.salle + 1; sauve.nuit!.niveau = p.niveau; sauve.nuit!.tues = p.tues; sauve.nuit!.victoire = victoire
        _ = natif(["action": "score", "valeur": scoreNuit(sauve.nuit!)])
    }
    sauver()
    G.fin = Fin(victoire: victoire, ch: p.ch, salle: p.salle, total: p.total, quotidien: p.quotidien, niveau: p.niveau, tues: p.tues, ames: p.ames, bonus: bonus,
                nouveau: victoire && !p.quotidien && p.noires == 0 && p.ch < CHAPITRES.count - 1 && !sauve.mondes![p.ch + 1].vu ? p.ch + 1 : nil,
                tueur: victoire ? "" : p.tueur, noires: p.noires, lune: p.lune, serments: serments)
    G.scene = "fin"
    G.voile = 0; G.versSuivante = false   // sinon l'écran restait noir après le dernier boss
    SFX.jouer(victoire ? "victoire" : "mortJoueur")
}

// ------------------------------------------------------------------ ennemis
struct TypeEnnemi { let pv, r, vit, contact: Double; let xp: Int; let vol: Bool; var distance = false }
let TYPES: [String: TypeEnnemi] = TYPES_BASE.merging(TYPES_PLUS) { a, _ in a }
let TYPES_BASE: [String: TypeEnnemi] = [
    "squelette": TypeEnnemi(pv: 30, r: 5, vit: 14, contact: 10, xp: 4, vol: false),
    "chauve": TypeEnnemi(pv: 16, r: 5, vit: 30, contact: 8, xp: 3, vol: true),
    "fantome": TypeEnnemi(pv: 26, r: 5, vit: 12, contact: 7, xp: 5, vol: true, distance: true),
    "chevalier": TypeEnnemi(pv: 66, r: 6, vit: 11, contact: 12, xp: 7, vol: false),
    "archer": TypeEnnemi(pv: 22, r: 5, vit: 16, contact: 8, xp: 4, vol: false, distance: true),
    "gargouille": TypeEnnemi(pv: 45, r: 6, vit: 0, contact: 10, xp: 5, vol: false, distance: true),
    "crane": TypeEnnemi(pv: 22, r: 5, vit: 24, contact: 9, xp: 4, vol: true),
    "cranePetit": TypeEnnemi(pv: 8, r: 3, vit: 34, contact: 6, xp: 1, vol: true),
]
let NOMS_CHAMPIONS: [String: (String, String)] = [
    "squelette": ("SQUELETTE GÉANT", "GIANT SKELETON"), "chauve": ("CHAUVE-SOURIS GÉANTE", "GIANT BAT"), "fantome": ("GRAND SPECTRE", "GREAT SPECTER"),
    "chevalier": ("CHEVALIER NOIR", "BLACK KNIGHT"), "archer": ("MAÎTRE ARCHER", "MASTER ARCHER"), "gargouille": ("GARGOUILLE ANCIENNE", "ELDER GARGOYLE"),
    "crane": ("CRÂNE HURLANT", "SCREAMING SKULL"),
]
func nomChampion(_ t: String) -> String { let n = NOMS_CHAMPIONS[t] ?? NOMS_CHAMPIONS_PLUS[t] ?? ("CHAMPION", "CHAMPION"); return L(n.0, n.1) }
/// vie et dégâts des ennemis selon le monde : la pente s'adoucit, ce sont les ennemis eux-mêmes qui deviennent plus retors
let PV_MONDE: [Double] = [1, 1.2, 1.7, 1.95, 1.95, 2.25], DEG_MONDE: [Double] = [1, 1.0, 1.42, 1.44, 1.32, 1.52]
/// réglages d'ensemble, comparés par les mesures du joueur automatique (outil : variables REGLAGE_…)
struct Reglages { var pv = 1.3, deg = 1.7, degFin = 1.0, nb = 2.0, boss = 2.1 }
var REGLAGES = Reglages()
func multPv() -> Double { let p = G.partie!, d = difficulte(); return 1.1 * REGLAGES.pv * PV_MONDE[p.quotidien ? 1 : p.ch] * (1 + 3 * d + 1.6 * d * d) * (1 + 0.2 * Double(p.noires)) }
func degE(_ b: Double) -> Double { let p = G.partie!; return Math.round(b * 1.05 * REGLAGES.deg * DEG_MONDE[p.quotidien ? 1 : p.ch] * (1 + (1.6 + REGLAGES.degFin) * difficulte()) * (1 + 0.12 * Double(p.noires))) }
/// vitesse des ennemis : pleine lune, pacte de hâte, lunes noires
func vifE() -> Double { let p = G.partie!; return (p.lune == 4 ? 1.07 : 1) * (p.pactes.contains("hate") ? 1.12 : 1) * (1 + 0.03 * Double(p.noires)) }

func creerEnnemi(_ type: String, _ x: Double, _ y: Double) -> Ennemi {
    let T = TYPES[type]!, pv = Math.round(T.pv * multPv())
    let e = Ennemi()
    e.type = type; e.x = x; e.y = y; e.r = T.r; e.pv = pv; e.pvMax = pv; e.vit = T.vit; e.contact = T.contact; e.xp = T.xp; e.vol = T.vol
    e.t = Math.random() * 0.8; e.mode = "marche"; e.apparition = 0.7; e.anim = Math.random() * 6
    if type == "noye" { e.mode = "plonge"; e.plonge = true }
    return e
}
/// champion : version géante d'un ennemi, avec une barre de vie comme un boss
func creerChampion(_ type: String, _ x: Double, _ y: Double) -> Ennemi {
    let e = creerEnnemi(type, x, y), T = TYPES[type]!
    e.champion = true; e.boss = true; e.echelle = 2
    e.pv = Math.round(T.pv * 6 * multPv()); e.pvMax = e.pv
    e.r = Math.round(T.r * 1.7); e.vit = T.vit * 0.85; e.contact = Math.round(T.contact * 1.2); e.xp = 24; e.apparition = 1
    return e
}
/// élite : plus solide, entouré d'or, rapporte double
func rendreElite(_ e: Ennemi) { e.elite = true; e.pv = Math.round(e.pv * 2.2); e.pvMax = e.pv; e.contact = Math.round(e.contact * 1.3); e.xp *= 2 }

func creerBoss(_ type: String) -> Ennemi {
    if type == "comte" { return creerComte() }
    if BOSS_NOUVEAUX.contains(type) { return creerBoss2(type) }
    let base: Double = ["nyctale": 380, "gardien": 600, "roi": 640][type] ?? 600
    let pv = Math.round(base * multPv() * REGLAGES.boss)
    let e = Ennemi()
    e.type = type; e.boss = true; e.x = Double(ARW) / 2; e.y = 62; e.r = ["nyctale": 12, "gardien": 10, "roi": 12][type] ?? 10
    e.pv = pv; e.pvMax = pv; e.contact = 16; e.xp = 40; e.vol = type == "nyctale"; e.t = 0; e.mode = "intro"; e.cycle = 0; e.apparition = 1.2; e.anim = 0
    return e
}

func vueDegagee(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) -> Bool {
    let n = Int(Math.ceil(Math.hypot(x1 - x0, y1 - y0) / 4))
    if n < 2 { return true }
    for i in 1..<n where solideTir(x0 + (x1 - x0) * Double(i) / Double(n), y0 + (y1 - y0) * Double(i) / Double(n)) { return false }
    return true
}
func caseLibre(_ distMin: Double = 60, _ r: () -> Double = Math.random) -> (x: Double, y: Double) {
    let h = G.heros!, yMax = max(10, AH - 8)
    for _ in 0..<200 {
        let tx = 1 + Int(Math.floor(r() * Double(AW - 2))), ty = 1 + Int(Math.floor(r() * Double(yMax)))
        if !sure(G.grille![ty][tx]) { continue }
        let x = Double(tx * TUILE + 5), y = Double(ty * TUILE + 5)
        if Math.hypot(x - h.x, y - h.y) < distMin { continue }
        if G.ennemis.contains(where: { Math.hypot($0.x - x, $0.y - y) < 12 }) { continue }
        return (x, y)
    }
    return (Double(ARW) / 2, 40)
}

/// fait apparaître une vague d'ennemis ; part = fraction du nombre habituel
func peupler(_ r: () -> Double, _ part: Double) {
    let p = G.partie!, types = typesDispo(), dif = difficulte(), epreuve = G.typeSalle == "epreuve"
    var n = min(12, 3 + Int(Math.floor(dif * 6 + REGLAGES.nb)) + (p.ch != 0 ? 1 : 0)), liste = types, elite = 0.05 + dif * 0.2 + 0.04 * Double(p.noires)
    let volants = types.filter { TYPES[$0]!.vol }, tireurs = types.filter { TYPES[$0]!.distance }
    let lourds = types.filter { TYPES[$0]!.pv >= 40 }
    // chaque salle a son ambiance : mêlée, essaim volant, tireurs, quelques costauds, ou un seul type en bande
    let theme = Int(Math.floor(r() * 7))
    if theme == 3 && !volants.isEmpty { liste = volants; n += 2 }
    else if theme == 4 && !tireurs.isEmpty { liste = tireurs + Array(types.filter { !TYPES[$0]!.distance }.prefix(1)) }
    else if theme == 5 && !lourds.isEmpty && dif > 0.15 { liste = lourds; n = max(3, n - 2); elite += 0.2 }
    else if theme == 6 && dif > 0.1 { let t = types[Int(Math.floor(r() * Double(types.count)))]; if t != "acolyte" { liste = [t, t, t, types[0]] } }
    n = max(2, Int(Math.round(Double(n) * part * (epreuve ? 0.75 : (G.vagues > 0 ? 0.8 : 1)))))
    // pas plus de deux statues, ronceuses ou choristes, et un seul acolyte par vague : la salle doit rester lisible
    var comptes: [String: Int] = [:]
    let limites = ["gargouille": 2, "ronceuse": 3, "choriste": 2, "acolyte": 1, "oeil": 3, "golem": 2, "comete": 3, "corbeau": 4, "noye": 4]
    for _ in 0..<n {
        var type = liste[Int(Math.floor(r() * Double(liste.count)))]
        if let lim = limites[type], (comptes[type] ?? 0) >= lim { type = types.first { limites[$0] == nil } ?? types.first { (comptes[$0] ?? 0) < (limites[$0] ?? 99) } ?? type }
        comptes[type] = (comptes[type] ?? 0) + 1
        var c = caseLibre(60, r)
        // une statue ne doit pas être cachée derrière un bloc : on la veut visible depuis l'entrée
        var k = 0
        while (type == "gargouille" || type == "ronceuse") && k < 30 && !vueDegagee(c.x, c.y - 6, Double(ARW) / 2, Double(ARH) - 22) { c = caseLibre(60, r); k += 1 }
        let e = creerEnnemi(type, c.x, c.y)
        if dif > 0.2 && r() < elite { rendreElite(e); if dif > 0.35 { donnerAffixe(e, r) } }
        G.ennemis.append(e)
    }
    SFX.jouer("apparition")
}

func apparaitre() {
    let p = G.partie!, C = CHAPITRES[p.ch], r = G.salleRng ?? Math.random
    if G.typeSalle == "boss" {
        G.ennemis.append(creerBoss(C.boss))
        SFX.jouer("boss")
        G.secousse = 0.4
    } else if G.typeSalle == "champion" {
        let l = championsSalle(), types = typesDispo()
        // la dernière dizaine réunit deux champions, le second un peu moins solide
        for (i, type) in l.enumerated() { G.ennemis.append(creerChampion(type, l.count > 1 ? (i > 0 ? Double(ARW) * 0.72 : Double(ARW) * 0.28) : Double(ARW) / 2, 64)) }
        var i = Int(Math.floor(difficulte() * 4))
        while i > 0 { let c = caseLibre(60, r); G.ennemis.append(creerEnnemi(types[Int(Math.floor(r() * Double(types.count)))], c.x, c.y)); i -= 1 }
        SFX.jouer("boss")
        G.secousse = 0.3
    } else {
        let dif = difficulte()
        peupler(r, 1)
        // renforts : dans les salles avancées, une seconde vague arrive quand la première s'épuise
        if G.typeSalle == "normale" && dif > 0.22 && r() < 0.34 { G.vagues = 1 }
    }
    G.apparus = true
}

// ------------------------------------------------------------------ collisions
func caseGrille(_ tx: Int, _ ty: Int) -> Character? {
    guard let g = G.grille, ty >= 0, ty < g.count, tx >= 0, tx < g[ty].count else { return nil }
    return g[ty][tx]
}
func bloque(_ x: Double, _ y: Double, _ r: Double, _ vol: Bool, _ heros: Bool = false) -> Bool {
    let porte = heros && G.nettoyee && Math.abs(x - Double(ARW) / 2) < 7
    if x - r < 0 || x + r > Double(ARW) || y + r > Double(ARH) { return true }
    if y - r < 0 && !porte { return true }
    if vol { return false }
    // un ennemi large garde une emprise au sol d'une seule case : sinon, né contre un bloc, il ne pourrait plus jamais bouger
    let rr = (heros ? r : min(r, 4.9)) - 0.01
    for (cx, cy) in [(x - rr, y - rr), (x + rr, y - rr), (x - rr, y + rr), (x + rr, y + rr)] {
        let c = caseGrille(Int(Math.floor(cx / Double(TUILE))), Int(Math.floor(cy / Double(TUILE))))
        if c == "#" || c == "o" { return true }
    }
    return false
}
/// tuile sous les pieds du héros
func tuileHeros() -> Character? { let h = G.heros!; return caseGrille(Int(Math.floor(h.x / Double(TUILE))), Int(Math.floor(h.y / Double(TUILE)))) }
protocol Mobile: AnyObject { var x: Double { get set }; var y: Double { get set }; var r: Double { get } }
extension Ennemi: Mobile {}
extension Heros: Mobile {}
@discardableResult
func deplacer(_ e: Mobile, _ mx: Double, _ my: Double, _ vol: Bool, _ heros: Bool = false) -> Bool {
    var heurte = false
    if !bloque(e.x + mx, e.y, e.r, vol, heros) { e.x += mx } else { heurte = true }
    if !bloque(e.x, e.y + my, e.r, vol, heros) { e.y += my } else { heurte = true }
    return heurte
}
func solideTir(_ x: Double, _ y: Double) -> Bool {
    if x < 0 || x > Double(ARW) || y < -4 || y > Double(ARH) { return true }
    return caseGrille(Int(Math.floor(x / Double(TUILE))), Int(Math.floor(y / Double(TUILE)))) == "#"
}
func centreY(_ e: Ennemi) -> Double { if BOSS_NOUVEAUX.contains(e.type) { return centreBoss2(e) }; if e.type == "comte" { return e.y - 30 }; if e.type == "roi" { return e.y - 22 }; if e.type == "nyctale" { return e.y - 24 }; return e.y - (e.boss ? e.r : 4) - (e.vol ? 5 : 0) }
