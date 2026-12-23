import Foundation

// Portage de jeu/js/contenu.js.
// Contenu : salles générées, carte du monde, dialogues d'Oscar, sanctuaires et Nuit du jour.
// (hash32 est dans Hasard.swift, natif dans Plateforme.swift.)

let NIVEAUX = 50       // salles par monde
let NUIT_SALLES = 20   // salles de la Nuit du jour

// ------------------------------------------------------------------ salles générées
// Obstacles symétriques ; la porte, l'entrée et toutes les cases libres restent accessibles.
func connexe(_ g: [[Character]]) -> Bool {
    let H = g.count, W = g[0].count
    if g[H - 2][7] != "." || g[0][7] != "." { return false }
    var vu = Array(repeating: Array(repeating: false, count: W), count: H)
    var file: [(Int, Int)] = [(7, H - 2)]
    vu[H - 2][7] = true
    var n = 0
    while let (x, y) = file.popLast() {
        n += 1
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let nx = x + dx, ny = y + dy
            if nx < 0 || ny < 0 || nx >= W || ny >= H || vu[ny][nx] || g[ny][nx] != "." { continue }
            vu[ny][nx] = true; file.append((nx, ny))
        }
    }
    var libres = 0
    for l in g { for c in l where c == "." { libres += 1 } }
    return n == libres
}

/// Une même graine donne toujours la même salle.
func genererPlan(_ r: () -> Double) -> [(Int, Int, Int, Int, Character)] {
    if r() < 0.18 { return PLANS[Int(Math.floor(r() * Double(PLANS.count)))] }
    let H = AH, yMin = 3, yMax = H - 5
    func ent(_ a: Int, _ b: Int) -> Int { a + Int(Math.floor(r() * Double(b - a + 1))) }
    for _ in 0..<14 {
        var plan: [(Int, Int, Int, Int, Character)] = []
        func sym(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ t: Character) {
            plan.append((x, y, w, h, t)); let mx = AW - x - w; if mx != x { plan.append((mx, y, w, h, t)) }
        }
        let motif = ent(0, 10)
        if motif == 0 {            // piliers
            var k = ent(2, 4)
            while k > 0 { let s = r() < 0.35 ? 2 : 1; sym(ent(1, 5), ent(yMin, yMax - s), s, s, "#"); k -= 1 }
        } else if motif == 1 {     // murets
            let n = ent(2, 3)
            for k in 0..<n {
                sym(ent(0, 1), yMin + 1 + Int(Math.floor((Double(k) + 0.3 + r() * 0.4) * Double(yMax - yMin - 2) / Double(n))), ent(3, 5), 1, "#")
            }
        } else if motif == 2 {     // fosses
            var k = ent(1, 3)
            while k > 0 { let w = ent(2, 3), h = ent(2, 3); sym(ent(1, 4), ent(yMin, yMax - h), w, h, "o"); k -= 1 }
        } else if motif == 3 {     // croix au centre
            let cy = Int(Math.floor(Double(H) / 2))
            plan.append((5, cy, 5, 1, "#")); plan.append((7, cy - 2, 1, 5, "#"))
            sym(1, yMin + 1, 2, 1, "#"); sym(1, yMax - 1, 2, 1, "#")
        } else if motif == 4 {     // allée de colonnes
            var y = yMin + 1
            while y < yMax { sym(3, y, 1, 1, "#"); y += ent(3, 4) }
        } else if motif == 5 {     // fosse centrale
            let cy = Int(Math.floor(Double(H) / 2)) - 1
            plan.append((6, cy, 3, ent(2, 3), "o"))
            sym(2, ent(yMin, cy - 3), 2, 1, "#"); sym(2, ent(cy + 4, yMax - 1), 1, 2, "#")
        } else if motif == 7 {     // escaliers en diagonale
            let y0 = ent(yMin, yMin + 3), pas = ent(3, 4)
            for k in 0..<4 { sym(1 + k, y0 + k * pas, 2, 1, k == 3 && r() < 0.5 ? "o" : "#") }
        } else if motif == 8 {     // couloir en S (murs qui se répondent)
            let a = ent(yMin + 1, yMin + 3), b = Int(Math.floor(Double(H) / 2)), c = ent(yMax - 4, yMax - 2)
            plan.append((0, a, 8, 1, "#")); plan.append((AW - 8, b, 8, 1, "#")); plan.append((0, c, 8, 1, "#"))
            if r() < 0.5 { plan.append((AW - 3, a + 2, 1, 2, "#")); plan.append((2, b + 2, 1, 2, "#")) }
        } else if motif == 9 {     // îlots semés
            var k = ent(5, 8)
            while k > 0 { plan.append((ent(1, AW - 3), ent(yMin, yMax - 1), ent(1, 2), 1, r() < 0.25 ? "o" : "#")); k -= 1 }
        } else if motif == 10 {    // anneau ouvert aux quatre coins
            let c = Int(Math.floor(Double(H) / 2)), d = ent(3, 4)
            plan.append((5, c - d, 5, 1, "#")); plan.append((5, c + d, 5, 1, "#")); sym(3, c - 1, 1, 3, "#")
        } else {                   // arène presque vide
            sym(ent(1, 3), Int(Math.floor(Double(H) * 0.35)), 1, 1, "#"); sym(ent(1, 3), Int(Math.floor(Double(H) * 0.7)), 1, 1, "#")
        }
        if connexe(creerGrille(plan)) { return plan }
    }
    return PLANS[Int(Math.floor(r() * Double(PLANS.count)))]
}

// ------------------------------------------------------------------ dialogues (Oscar a toujours le dernier mot)
let DIALOGUES: [String: [(String, String, String)]] = [
    "debut0": [
        ("oscar", "ON Y EST : LE CLAIR DE LUNE. CINQUANTE SALLES, DES SQUELETTES, DES CHAUVES-SOURIS. LE PARADIS.", "HERE WE ARE: MOONLIGHT. FIFTY ROOMS, SKELETONS, BATS. PARADISE."),
        ("heros", "...", "..."),
        ("oscar", "BON, J'EXAGÈRE. LE PARADIS A MOINS DE DENTS.", "FINE, I EXAGGERATE. PARADISE HAS FEWER TEETH."),
        ("oscar", "AU BOUT, LA NYCTALE. ELLE DORT LE JOUR. MANQUE DE CHANCE, ICI IL FAIT TOUJOURS NUIT.", "AT THE END, THE NYCTALE. SHE SLEEPS BY DAY. BAD LUCK: IT'S ALWAYS NIGHT HERE."),
    ],
    "fin0": [
        ("nyctale", "IIIIIIH ! MES OREILLES ! MA NUIT !", "EEEEEEK! MY EARS! MY NIGHT!"),
        ("oscar", "ELLE VA S'EN REMETTRE. ENFIN, NON. MAIS C'EST GENTIL DE LE PENSER.", "SHE'LL GET OVER IT. WELL, NO. BUT IT'S NICE TO THINK SO."),
        ("heros", "...", "..."),
        ("oscar", "PROCHAINE ÉTAPE : LA CATHÉDRALE ÉCARLATE. ESSUIE TES BOTTES, C'EST DU TAPIS D'ÉPOQUE.", "NEXT STOP: THE SCARLET CATHEDRAL. WIPE YOUR BOOTS, THE CARPET IS ANTIQUE."),
    ],
    "debut1": [
        ("oscar", "LA CATHÉDRALE ÉCARLATE. ICI, MÊME LES FANTÔMES CHANTENT FAUX.", "THE SCARLET CATHEDRAL. EVEN THE GHOSTS SING OFF-KEY HERE."),
        ("oscar", "LES CHEVALIERS FONCENT DÈS QU'ILS TE VOIENT. COMME MON ANCIEN PROPRIÉTAIRE.", "THE KNIGHTS CHARGE AS SOON AS THEY SEE YOU. LIKE MY OLD LANDLORD."),
        ("heros", "...", "..."),
        ("oscar", "OUI, J'AI EU UN PROPRIÉTAIRE. LONGUE HISTOIRE. ELLE FINIT MAL, SURTOUT POUR MOI.", "YES, I HAD A LANDLORD. LONG STORY. IT ENDS BADLY, MOSTLY FOR ME."),
        ("oscar", "AU FOND DE LA NEF DORT LE COMTE UTAREFSON. UN CONSEIL : NE LIS JAMAIS SON NOM À L'ENVERS. IL DÉTESTE ÇA.", "AT THE END OF THE NAVE SLEEPS COUNT UTAREFSON. TIP: NEVER READ HIS NAME BACKWARDS. HE HATES THAT."),
        ("heros", "...", "..."),
        ("oscar", "TU L'AS FAIT, HEIN ? BRAVO. MAINTENANT IL EST RÉVEILLÉ.", "YOU DID IT, DIDN'T YOU? GREAT. NOW HE'S AWAKE."),
    ],
    "fin1": [
        ("comte", "IMPOSSIBLE... JE SUIS... ÉTERNEL...", "IMPOSSIBLE... I AM... ETERNAL..."),
        ("oscar", "ÉTERNEL, C'EST LONG. SURTOUT VERS LA FIN.", "ETERNITY IS LONG. ESPECIALLY TOWARDS THE END."),
        ("heros", "...", "..."),
        ("oscar", "ET IL A LAISSÉ SA CAPE. NON, ON NE LA PREND PAS. ELLE SENT LE CAVEAU.", "AND HE LEFT HIS CAPE. NO, WE'RE NOT TAKING IT. IT SMELLS LIKE A CRYPT."),
        ("oscar", "PROCHAIN ARRÊT : LES CATACOMBES. C'EST CHEZ MOI. PARDON D'AVANCE POUR LA FAMILLE.", "NEXT STOP: THE CATACOMBS. THAT'S MY PLACE. SORRY IN ADVANCE ABOUT THE FAMILY."),
    ],
    "debut2": [
        ("oscar", "BIENVENUE CHEZ MOI ! FAIS PAS ATTENTION AU DÉSORDRE, CE SONT MES COUSINS.", "WELCOME HOME! IGNORE THE MESS, THOSE ARE MY COUSINS."),
        ("heros", "...", "..."),
        ("oscar", "OUI, ILS VONT ESSAYER DE TE MANGER. ON EST UNE FAMILLE TRÈS ACCUEILLANTE.", "YES, THEY'LL TRY TO EAT YOU. WE'RE A VERY WELCOMING FAMILY."),
        ("oscar", "IL FAIT NOIR. RESTE PRÈS DE LA LUMIÈRE, ET SURTOUT, NE MARCHE PAS SUR TONTON.", "IT'S DARK. STAY NEAR THE LIGHT, AND WHATEVER YOU DO, DON'T STEP ON UNCLE."),
    ],
    "fin2": [
        ("roi", "MÊME MORT... J'ÉTAIS ROI...", "EVEN DEAD... I WAS KING..."),
        ("oscar", "ET MOI, MÊME MORT, JE RESTE DRÔLE. CHACUN SON TALENT.", "AND EVEN DEAD, I'M STILL FUNNY. TO EACH THEIR OWN."),
        ("heros", "...", "..."),
        ("oscar", "REGARDE ! LE JOUR SE LÈVE ! ON A... ATTENDS. IL SE RECOUCHE.", "LOOK! THE SUN IS COMING UP! WE DID... WAIT. IT'S GOING BACK DOWN."),
        ("heros", "...", "..."),
        ("oscar", "LE SOLEIL A VU TA TÊTE ET IL A FAIT DEMI-TOUR. OU ALORS QUELQU'UN LE RETIENT, LÀ-HAUT.", "THE SUN SAW YOUR FACE AND TURNED AROUND. OR SOMEONE UP THERE IS HOLDING IT BACK."),
        ("oscar", "ON MONTE. PAR LE JARDIN. MÉFIE-TOI DES FLEURS, ELLES ONT FAIM.", "WE'RE GOING UP. THROUGH THE GARDEN. WATCH THE FLOWERS, THEY'RE HUNGRY."),
    ],
    "debut3": [
        ("oscar", "LE JARDIN DES RONCES. AVANT, IL Y AVAIT UN BANC ET DES PIGEONS.", "THE GARDEN OF THORNS. IT USED TO HAVE A BENCH AND PIGEONS."),
        ("heros", "...", "..."),
        ("oscar", "ILS ONT MANGÉ LES PIGEONS. ET LE BANC.", "THEY ATE THE PIGEONS. AND THE BENCH."),
        ("oscar", "LES ÉPOUVANTAILS N'AVANCENT QUE QUAND TU T'ARRÊTES. TU VAS DEVOIR TE DÉCIDER, POUR UNE FOIS.", "THE SCARECROWS ONLY MOVE WHEN YOU STOP. YOU'LL HAVE TO MAKE UP YOUR MIND, FOR ONCE."),
    ],
    "fin3": [
        ("dame", "MES ROSES... QUI VA ARROSER... MES ROSES...", "MY ROSES... WHO WILL WATER... MY ROSES..."),
        ("oscar", "PERSONNE, MADAME. C'EST TOUT L'INTÉRÊT.", "NO ONE, MA'AM. THAT'S THE WHOLE POINT."),
        ("heros", "...", "..."),
        ("oscar", "NE ME REGARDE PAS COMME ÇA. J'AI UN PÉTALE COINCÉ DANS L'ORBITE, C'EST TOUT.", "DON'T LOOK AT ME LIKE THAT. I'VE GOT A PETAL STUCK IN MY EYE SOCKET, THAT'S ALL."),
    ],
    "debut4": [
        ("oscar", "L'OPÉRA ENGLOUTI. ON M'Y A INVITÉ UNE FOIS. EN ACCESSOIRE.", "THE DROWNED OPERA. I WAS INVITED ONCE. AS A PROP."),
        ("oscar", "JE JOUAIS LE CRÂNE DANS HAMLET. LE MEILLEUR RÔLE DE LA PIÈCE. AUCUNE RÉPLIQUE.", "I PLAYED THE SKULL IN HAMLET. BEST PART IN THE PLAY. NO LINES."),
        ("heros", "...", "..."),
        ("oscar", "VOILÀ. EXACTEMENT COMME TOI.", "THERE YOU GO. JUST LIKE YOU."),
        ("oscar", "L'EAU TE RALENTIT, ET LA DIVA CHANTE FORT. RESTE AU SEC, ET BOUCHE-TOI LES OREILLES.", "WATER SLOWS YOU DOWN, AND THE DIVA IS LOUD. STAY DRY AND COVER YOUR EARS."),
    ],
    "fin4": [
        ("diva", "UN... DERNIER... RAPPEL...", "ONE... LAST... ENCORE..."),
        ("oscar", "NON.", "NO."),
        ("heros", "...", "..."),
        ("oscar", "QUOI ? QUATRE HEURES QU'ELLE CHANTE. J'AI ÉTÉ POLI TROIS SIÈCLES, ÇA SUFFIT.", "WHAT? FOUR HOURS OF SINGING. I'VE BEEN POLITE FOR THREE CENTURIES, THAT'S ENOUGH."),
        ("oscar", "BON. IL NE RESTE QU'UN ÉTAGE. ET JE CROIS QU'IL NOUS REGARDE.", "RIGHT. ONLY ONE FLOOR LEFT. AND I THINK IT'S WATCHING US."),
    ],
    "debut5": [
        ("oscar", "LA CRYPTE DE LA LUNE. TU TE DEMANDAIS QUI EMPÊCHE LE JOUR DE SE LEVER ?", "THE MOON CRYPT. EVER WONDER WHO KEEPS THE SUN FROM RISING?"),
        ("heros", "...", "..."),
        ("oscar", "ELLE. LÀ. LA GROSSE. NE LUI DIS PAS QUE J'AI DIT GROSSE.", "HER. RIGHT THERE. THE BIG ONE. DON'T TELL HER I SAID BIG."),
        ("oscar", "ELLE CHANGE DE VISAGE CINQ FOIS. APPRENDS-LES, IL Y AURA CONTRÔLE.", "SHE CHANGES FACES FIVE TIMES. LEARN THEM, THERE WILL BE A TEST."),
    ],
    "fin5": [
        ("lune", "SANS MOI... IL FERA JOUR... TOUS LES JOURS...", "WITHOUT ME... THERE WILL BE DAY... EVERY DAY..."),
        ("heros", "...", "..."),
        ("oscar", "C'EST UN PEU LE PRINCIPE, OUI.", "THAT'S SORT OF THE IDEA, YES."),
        ("lune", "JE REVIENDRAI. CE SOIR, VERS VINGT HEURES.", "I WILL RETURN. TONIGHT, AROUND EIGHT."),
        ("oscar", "ELLE EST PONCTUELLE. ON A LA JOURNÉE. TU SAIS JOUER AUX OSSELETS ?", "SHE'S PUNCTUAL. WE'VE GOT THE DAY. CAN YOU PLAY KNUCKLEBONES?"),
    ],
]

struct Orateur { let nom: String; let col: String; let sp: Sprite }

func orateur(_ qui: String) -> Orateur {
    switch qui {
    case "oscar": return Orateur(nom: "OSCAR", col: "#ffd27a", sp: sp("crane3"))
    case "heros": return Orateur(nom: L("TOI", "YOU"), col: "#7fb4ff", sp: sp("heros"))
    case "nyctale": return Orateur(nom: nomBoss(0), col: "#ff6a5a", sp: sp("portraitNyctale"))
    case "gardien": return Orateur(nom: nomBoss(1), col: "#ff6a5a", sp: sp("chevalier"))
    case "comte": spritesComte(); return Orateur(nom: nomBoss(1), col: "#ff6a5a", sp: sp("portraitComte"))
    case "dame": return Orateur(nom: nomBoss(3), col: "#ff7fb2", sp: sp("portraitDame"))
    case "diva": return Orateur(nom: nomBoss(4), col: "#58e0d0", sp: sp("portraitDiva"))
    case "lune": return Orateur(nom: nomBoss(5), col: "#c0a8ff", sp: sp("portraitLune"))
    default: return Orateur(nom: nomBoss(2), col: "#ff6a5a", sp: sp("portraitRoi"))
    }
}

func lancerDialogue(_ cle: String, _ fond: String, _ ensuite: @escaping () -> Void) {
    let D = Dialogue()
    D.lignes = DIALOGUES[cle] ?? []; D.i = 0; D.t = 0; D.fond = fond; D.ensuite = ensuite
    G.dialogue = D
    G.scene = "dialogue"
    inp.actif = false
}
/// longueur d'une chaîne comme String.length en JS (unités UTF-16)
@inline(__always) private func longueurJS(_ s: String) -> Int { s.utf16.count }

func avancerDialogue() {
    guard let D = G.dialogue else { return }
    let l = D.lignes[D.i], msg = L(l.1, l.2)
    if D.t * 45 < Double(longueurJS(msg)) { D.t = 99; return } // d'abord, afficher toute la phrase
    D.i += 1; D.t = 0; SFX.jouer("ui")
    if D.i >= D.lignes.count { finDialogue() }
}
func finDialogue() {
    guard let D = G.dialogue else { return }
    G.dialogue = nil
    D.ensuite()
}
func dessinerDialogue() {
    guard let D = G.dialogue else { return }
    if D.fond == "carte" { dessinerCarte() } else { dessinerMonde(); dessinerHud() }
    G.ui = []
    voile(Math.min(0.55, G.sceneT * 3))
    let l = D.lignes[Swift.min(D.i, D.lignes.count - 1)], o = orateur(l.0), msg = L(l.1, l.2)
    let wi = Swift.min(LW - 10, 156)
    let w = Double(wi), x = Math.floor(Double(LW - wi) / 2)
    let lignes = couper(msg, wi - 48)
    let h = Math.max(44, Double(18 + lignes.count * 9 + 6))
    let y = Math.floor(Double(LH) * 0.56)
    G.ui.append(ZoneUi(x: 0, y: 0, w: Double(LW), h: Double(LH), fn: avancerDialogue))
    let parle = D.t * 45 < Double(longueurJS(msg))
    avec(0, {
        panneau(x, y, w, h, o.col, "#14101f")
        panneau(x + 4, y + 5, 36, 34, "#3b3358", "#07050c")
        let saut = parle && l.0 != "heros" ? Double(Int(Math.floor(G.t * 14)) % 2) : 0
        ctx.save(); ctx.beginPath(); ctx.rect(x + 5, y + 6, 34, 32); ctx.clip()
        ctx.drawImage(o.sp.n, Math.round(x + 22 - Double(o.sp.w) / 2), Math.round(y + 22 - Double(o.sp.h) / 2) + saut)
        ctx.restore()
        texte(ctx, o.nom, x + 45, y + 5, o.col, 1)
        var reste = Int(Math.floor(D.t * 45))
        for (k, t) in lignes.enumerated() {
            if reste > 0 { texte(ctx, String(t.prefix(reste)), x + 45, y + 16 + Double(k) * 9, "#f2eefc", 1, "g", nil) }
            reste -= longueurJS(t) + 1
        }
        if !parle && Int(Math.floor(G.t * 3)) % 2 != 0 {
            ctx.fillStyle = o.col
            ctx.fillRect(x + w - 10, y + h - 7, 5, 1); ctx.fillRect(x + w - 9, y + h - 6, 3, 1); ctx.fillRect(x + w - 8, y + h - 5, 1, 1)
        }
    })
    bouton(L("PASSER", "SKIP"), Double(LW - 52), Double(ST + 6), 46, 14, "sombre", finDialogue)
}

// ------------------------------------------------------------------ carte du monde
func mondeDebloque(_ i: Int) -> Bool {
    if i == 0 { return true }
    guard let m = sauve.mondes, i - 1 >= 0, i - 1 < m.count else { return false }
    return m[i - 1].fini
}
func ouvrirCarte() { G.scene = "carte"; G.grille = nil; G.partie = nil; inp.actif = false }
func lancerMonde(_ i: Int, _ noires: Int = 0) {
    let partir = { nouvellePartie(ModePartie(ch: i, noires: noires)) }
    if !sauve.mondes![i].vu { sauve.mondes![i].vu = true; sauver(); lancerDialogue("debut" + String(i), "carte", partir) }
    else { partir() }
}
func positionsCarte() -> [(x: Double, y: Double)] {
    let haut = Double(ST + 30), bas = Double(LH - SB - 64), n = CHAPITRES.count, pas = (bas - haut) / Double(n)
    return (0..<n).map { i in (x: i % 2 == 0 ? 33 : 21, y: Math.round(bas - pas * (Double(i) + 0.5))) }
}
func embleme(_ i: Int, _ x: Double, _ y: Double) {
    if i == 0 {
        disquePix(ctx, x, y, 9, "#d8473f"); disquePix(ctx, x - 1, y - 1, 7.5, "#e8584a")
        disquePix(ctx, x - 3, y - 2, 1.8, "#b83a36"); disquePix(ctx, x + 3, y + 2, 1.5, "#b83a36")
    } else if i == 1 { rosace(ctx, x, y, 10) }
    else if i == 2 { ctx.drawImage(spT("crane3"), x - 7, y - 6) }
    else if i == 3 {
        // une rose et ses deux feuilles
        disquePix(ctx, x - 5, y + 5, 3, "#4d8a4c"); disquePix(ctx, x + 6, y + 5, 3, "#4d8a4c")
        disquePix(ctx, x, y - 1, 7, "#c22c70"); disquePix(ctx, x - 1, y - 2, 5, "#ff5fa2")
        ctx.fillStyle = "#741446"; ctx.fillRect(x - 3, y - 3, 5, 1); ctx.fillRect(x + 1, y - 3, 1, 4); ctx.fillRect(x - 2, y, 4, 1); ctx.fillRect(x - 2, y - 1, 1, 1)
        ctx.fillStyle = "#ffc0dc"; ctx.fillRect(x - 3, y - 6, 3, 1)
    } else if i == 4 { let s = sp("masque"); ctx.drawImage(s.n, Math.round(x - Double(s.w) / 2), Math.round(y - Double(s.h) / 2)) }
    else { dessinerLune(ctx, x, y, 9, phaseLune(), "#f4eed2", "#d8cfa8", "#c9bf95", "#2a2650") }
}
func cadenas(_ x: Double, _ y: Double) {
    ctx.fillStyle = "#b9b2d6"
    ctx.fillRect(x - 3, y - 7, 1, 5); ctx.fillRect(x + 3, y - 7, 1, 5); ctx.fillRect(x - 2, y - 8, 5, 1)
    ctx.fillStyle = "#e3b44c"; ctx.fillRect(x - 5, y - 2, 11, 8)
    ctx.fillStyle = "#8a5a2a"; ctx.fillRect(x - 5, y + 5, 11, 1); ctx.fillRect(x, y + 1, 1, 3)
}
func boutonRetour(_ fn: @escaping () -> Void) {
    let bas = appuye("retour"), b = bas ? 1.0 : 0.0, st = Double(ST)
    panneau(4, st + 4 + b, 18, 16, bas ? "#ffffff" : "#3b3358", "#14101f")
    ctx.fillStyle = "#f2eefc"
    for k in 0..<4 { let kd = Double(k); ctx.fillRect(9 + kd, st + 12 - kd + b, 1, 1 + kd * 2) }
    ctx.fillRect(13, st + 11 + b, 5, 2)
    G.ui.append(ZoneUi(x: 0, y: 0, w: 28, h: st + 26, fn: fn, cle: "retour"))
}
func dessinerCarte() {
    ctx.drawImage(accueilCnv, 0, 0)
    voile(0.62)
    boutonRetour({ G.scene = "accueil" })
    avec(0, { texte(ctx, L("LA TOUR DE LUNACRYPT", "THE TOWER OF LUNACRYPT"), Double(LW) / 2 + 8, Double(ST + 9), "#e3b44c", 1, "c") }, G.sceneT, "y", -1)
    let P = positionsCarte(), dernier = dernierMonde()
    // chemin en pointillés
    for i in 0..<(P.count - 1) {
        let a = P[i], b = P[i + 1], ouvert = mondeDebloque(i + 1)
        ctx.fillStyle = ouvert ? "#e3b44c" : "#4a4670"
        let n = Int(Math.floor(Math.hypot(b.x - a.x, b.y - a.y) / 4))
        if n > 1 { for k in 1..<n { let t = Double(k) / Double(n); ctx.fillRect(Math.round(a.x + (b.x - a.x) * t), Math.round(a.y + (b.y - a.y) * t), 2, 2) } }
    }
    for (i, p) in P.enumerated() {
        let ok = mondeDebloque(i), m = sauve.mondes?[i] ?? MondeSauve(), C = CHAPITRES[i]
        let cle = "monde" + String(i), bas = appuye(cle)
        var refus = false
        if let rf = G.refus { refus = rf.id == cle && G.t - rf.t < 0.4 }
        let y = p.y + (bas ? 1 : 0) + (ok ? flotte(2, 1, Double(i) * 1.7) : 0)
        let x = p.x + (refus ? Math.round(Math.sin(G.t * 50) * 2) : 0)
        avec(i + 1, {
            if i == dernier && !m.fini { poserDisque(x, y, 17 + Double(flotte(4, 1)), "#ffe08a", 0.25) }
            poserDisque(x, y, 15, ok ? C.accent : "#3b3358", 1); poserDisque(x, y, 14, "#07050c", 1); poserDisque(x, y, 13, ok ? C.mur.clair : "#141018", 1)
            if ok { embleme(i, x, y) } else { cadenas(x, y) }
            texte(ctx, nomChap(i), p.x + 20, y - 8, ok ? "#f2eefc" : "#6b6798", 1)
            let etat = !ok ? L("VERROUILLÉ", "LOCKED") : (m.fini ? L("LIBÉRÉ", "CLEARED") : (m.meilleur != 0 ? L("RECORD ", "BEST ") + String(m.meilleur) + "/" + String(NIVEAUX) : L("NOUVEAU", "NEW")))
            texte(ctx, etat, p.x + 20, y + 2, m.fini ? "#e3b44c" : (ok ? "#7fb4ff" : "#4a4670"), 1, "g", nil)
            // lunes noires déjà battues dans ce monde
            let xl = p.x + 26 + Double(largeurTexte(etat))
            if m.noires > 1 { for k in 0..<min(5, m.noires - 1) { poserDisque(xl + Double(k * 8), y + 5, 3, "#c0a8ff", 1); poserDisque(xl + Double(k * 8), y + 5, 2, "#0a0612", 1) } }
        }, G.sceneT, "x", i % 2 != 0 ? 1 : -1)
        G.ui.append(ZoneUi(x: 0, y: p.y - 17, w: Double(LW), h: 34, fn: { if ok { ouvrirPreparation(i) } else { G.refus = Marque(id: cle, t: G.t) } }, cle: cle))
    }
    // le héros attend au dernier étage ouvert
    let ph = P[dernier]
    avec(4, { ctx.drawImage((Int(Math.floor(G.t * 2)) % 2 != 0 ? sp("heros") : sp("heros2")).f, Double(LW - 21), ph.y - 1 + flotte(3, 1)) })
    dessinerCarteNuit()
}

// ------------------------------------------------------------------ la Nuit du jour : la même partie pour tout le monde, une fois par jour
struct NuitDuJour { let date: String; let jour: Int; let graine: Double; let ch: Int; let libelle: String }

/// jours depuis le 1er janvier 1970 d'une date civile (= Date.UTC(a, m - 1, j) / 864e5 en JS)
private func joursDepuisEpoque(_ a0: Int, _ m: Int, _ j: Int) -> Int {
    let a = m <= 2 ? a0 - 1 : a0
    let ere = (a >= 0 ? a : a - 399) / 400
    let ae = a - ere * 400
    let jda = (153 * (m + (m > 2 ? -3 : 9)) + 2) / 5 + j - 1
    let jde = ae * 365 + ae / 4 - ae / 100 + jda
    return ere * 146097 + jde - 719468
}

func nuitDuJour() -> NuitDuJour {
    // date du jour en heure locale, comme new Date() en JS
    let c = Calendar(identifier: .gregorian).dateComponents(in: TimeZone.current, from: Date())
    let an = c.year ?? 1970, mois = c.month ?? 1, jj = c.day ?? 1
    let dd = jj < 10 ? "0" + String(jj) : String(jj), mm = mois < 10 ? "0" + String(mois) : String(mois)
    let jour = joursDepuisEpoque(an, mois, jj)
    return NuitDuJour(date: String(an) + "-" + mm + "-" + dd, jour: jour, graine: hash32(Double(jour) * 2654435761 + 97), ch: jour % CHAPITRES.count, libelle: dd + "/" + mm)
}
func nuitFaite() -> Bool { let n = nuitDuJour(); return sauve.nuit != nil && sauve.nuit!.date == n.date }
func lancerNuit() {
    let n = nuitDuJour()
    if nuitFaite() { return }
    sauve.nuit = NuitSauve(date: n.date, libelle: n.libelle, ch: n.ch, salle: 1, niveau: 1, tues: 0, victoire: false); sauver()
    nouvellePartie(ModePartie(quotidien: true, ch: n.ch, graine: n.graine))
}
func texteNuit() -> String {
    let s = sauve.nuit!
    var barre = ""
    for i in 1...NUIT_SALLES { barre += i < s.salle ? "🟪" : (i == s.salle ? (s.victoire ? "🌅" : "💀") : "⬛") }
    return "LUNACRYPT · " + L("NUIT DU ", "NIGHT OF ") + s.libelle + "\n" + nomChap(s.ch) + "\n" + barre + "\n" +
        L("Salle ", "Room ") + String(s.salle) + "/" + String(NUIT_SALLES) + " · " + L("niveau ", "level ") + String(s.niveau) + " · " + String(s.tues) + L(" ennemis", " enemies")
}
func toast(_ txt: String) { G.toast = Toast(txt: txt, t: 2.2) }

// ------------------------------------------------------------------ pont vers l'app iPhone (vibrations, Game Center)
// chaque son important a sa vibration
let VIBRATIONS: [String: String] = ["blesse": "moyen", "bouclier": "leger", "boss": "fort", "bossMort": "succes", "mortJoueur": "echec", "victoire": "succes", "transfo": "fort", "choix": "leger", "niveau": "leger", "sang": "leger", "rire": "moyen",
    "pouvoir": "fort", "lunePrete": "succes", "luneBoss": "fort", "transfoBoss": "fort", "coffre": "succes", "achat": "leger", "pacte": "moyen", "serment": "succes", "souffle": "fort", "poing": "moyen"]
func vibrer(_ nom: String) {
    guard let t = VIBRATIONS[nom], sauve.vibrations != false else { return }
    natif(["action": "vibrer", "type": t])   // pas de navigator.vibrate hors de l'app
}
// Nuit du jour : salle atteinte d'abord, ennemis vaincus pour départager
func scoreNuit(_ s: NuitSauve) -> Int { (s.victoire ? NUIT_SALLES + 1 : s.salle) * 1000 + Swift.min(999, s.tues) }
func classementDispo() -> Bool { gameCenterPret }
func ouvrirClassement() { natif(["action": "classement"]) }
func partagerNuit() {
    if sauve.nuit == nil { return }
    let t = texteNuit()
    if let h = hote, h.estApp { h.partager(t); return }
    // ni feuille de partage ni presse-papiers hors de l'app
    toast(L("PARTAGE IMPOSSIBLE", "CANNOT SHARE"))
}
func dessinerCarteNuit() {
    let wi = Swift.min(LW - 16, 150)
    let w = Double(wi), x = Math.floor(Double(LW - wi) / 2), h = 46.0, y = Double(LH - SB) - h - 12
    let n = nuitDuJour(), fait = nuitFaite(), s = sauve.nuit
    let bas = appuye("nuit"), yy = y + (bas ? 1 : 0)
    avec(5, {
        var bord = fait ? "#3b3358" : "#e3b44c"
        if !fait && Math.sin(G.t * 3) > 0.6 { bord = "#ffe08a" }
        panneau(x, yy, w, h, bas ? "#ffffff" : bord, "#14101f")
        disquePix(ctx, x + 15, yy + 15, 9, "#e9e2c8"); disquePix(ctx, x + 19, yy + 12, 8, "#14101f")
        texte(ctx, L("LA NUIT DU JOUR", "NIGHT OF THE DAY"), x + 29, yy + 5, "#e3b44c", 1)
        texte(ctx, nomChap(n.ch), x + 29, yy + 14, "#b9b2d6", 1, "g", nil)
        if fait, let s = s {
            texte(ctx, L("SALLE ", "ROOM ") + String(s.salle) + "/" + String(NUIT_SALLES) + (s.victoire ? " · " + L("GAGNÉ", "WON") : ""), x + 29, yy + 23, "#7fb4ff", 1, "g", nil)
            if classementDispo() { bouton(L("CLASSEMENT", "RANKING"), x + 4, yy + h - 17, 70, 14, "sombre", ouvrirClassement) }
            else { texte(ctx, L("REVIENS DEMAIN", "BACK TOMORROW"), x + 6, yy + h - 11, "#6b6798", 1, "g", nil) }
            bouton(L("PARTAGER", "SHARE"), x + w - 62, yy + h - 17, 58, 14, "or", partagerNuit)
        } else {
            texte(ctx, n.libelle + " · " + String(NUIT_SALLES) + L(" SALLES", " ROOMS"), x + 29, yy + 23, "#f2eefc", 1, "g", nil)
            texte(ctx, L("UN SEUL ESSAI", "ONE TRY ONLY"), x + 6, yy + h - 11, "#6b6798", 1, "g", nil)
            texte(ctx, L("JOUER", "PLAY"), x + w - 6, yy + h - 11, "#ffe08a", 1, "d")
        }
    })
    if !fait { G.ui.append(ZoneUi(x: x, y: y, w: w, h: h, fn: lancerNuit, cle: "nuit")) }
}

// ------------------------------------------------------------------ sanctuaires (toutes les dix salles, en milieu de dizaine)
let PHRASES_SANCTUAIRE: [(String, String)] = [
    ("UNE PAUSE ? MOI, JE SUIS EN PAUSE DEPUIS TROIS SIÈCLES.", "A BREAK? I'VE BEEN ON A BREAK FOR THREE CENTURIES."),
    ("SERS-TOI. C'EST GRATUIT. ENFIN, C'EST VOLÉ.", "HELP YOURSELF. IT'S FREE. WELL, IT'S STOLEN."),
    ("CET AUTEL EST BÉNI. OU MAUDIT. JE N'AI JAMAIS SU LIRE LES PANCARTES.", "THIS ALTAR IS BLESSED. OR CURSED. I NEVER COULD READ THE SIGNS."),
    ("SOUFFLE UN PEU. LES MONSTRES, EUX, NE SOUFFLENT JAMAIS.", "CATCH YOUR BREATH. THE MONSTERS NEVER DO."),
]
struct OffreSanctuaire { let id, nom, nomEn, desc, descEn: String; let f: (Heros) -> Void }
let OFFRES_SANCTUAIRE: [OffreSanctuaire] = [
    OffreSanctuaire(id: "soin", nom: "SOIN", nomEn: "HEAL", desc: "TU RÉCUPÈRES 50 % DE TA VIE.", descEn: "YOU RECOVER 50 % OF YOUR LIFE.",
                    f: { h in h.pv = Math.min(h.pvMax, h.pv + Math.round(h.pvMax * 0.5)); SFX.jouer("soin") }),
    OffreSanctuaire(id: "premier", nom: "UN DON", nomEn: "A SKILL", desc: "CHOISIS UN DON TOUT DE SUITE.", descEn: "PICK A SKILL RIGHT NOW.",
                    f: { _ in G.partie!.enAttente += 1; ouvrirDon() }),
    OffreSanctuaire(id: "vitalite", nom: "SANG NEUF", nomEn: "FRESH BLOOD", desc: "VIE MAXIMALE +12 %.", descEn: "MAX LIFE +12 %.",
                    f: { h in let g = Math.round(h.pvMax * 0.12); h.pvMax += g; h.pv += g; SFX.jouer("choix") }),
]
func choisirSanctuaire(_ o: OffreSanctuaire) {
    G.sanctuaire?.pris = true
    G.scene = "jeu"
    o.f(G.heros)
}
func dessinerSanctuaire() {
    voile(Math.min(0.8, G.sceneT * 4))
    let wi = Swift.min(LW - 28, 134)
    let w = Double(wi), x = Math.floor(Double(LW - wi) / 2)
    let phrase = PHRASES_SANCTUAIRE[(G.sanctuaire?.phrase ?? 0) % PHRASES_SANCTUAIRE.count]
    let lp = couper(L(phrase.0, phrase.1), wi - 26)
    let total = Double(30 + lp.count * 9 + 10 + OFFRES_SANCTUAIRE.count * 40)
    var y = Math.max(Double(ST + 30), Math.round((Double(LH) - total) / 2))
    let y0 = y
    avec(0, { texte(ctx, L("SANCTUAIRE", "SANCTUARY"), Double(LW) / 2, y0 + flotte(2, 1.5), "#7fffb0", 2, "c", "#07050c", "#1d3a2a") }, G.sceneT, "y", -1)
    y += 24
    let yo = y
    avec(1, {
        ctx.drawImage(spT("crane3"), x, yo + flotte(3, 1))
        for (k, l) in lp.enumerated() { texte(ctx, l, x + 20, yo + Double(k) * 9, "#ffd27a", 1, "g", nil) }
    })
    y += Double(lp.count * 9 + 10)
    for (i, o) in OFFRES_SANCTUAIRE.enumerated() {
        let cle = "sanct" + String(i), bas = appuye(cle), yy = y + (bas ? 1 : 0)
        avec(i + 2, {
            panneau(x, yy, w, 34, bas ? "#ffffff" : "#7fffb0", bas ? "#1a2a22" : "#14101f")
            ctx.fillStyle = "#07050c"; ctx.fillRect(x + 4, yy + 4, 26, 26)
            let ic = SPicones[o.id] ?? sp("")
            ctx.drawImage(ic.n, Math.round(x + 17 - Double(ic.w) / 2), Math.round(yy + 17 - Double(ic.h) / 2) + flotte(3, 1, Double(i)))
            texte(ctx, L(o.nom, o.nomEn), x + 35, yy + 5, "#ffffff", 1)
            for (k, l) in couper(L(o.desc, o.descEn), wi - 39).prefix(2).enumerated() { texte(ctx, l, x + 35, yy + 15 + Double(k) * 9, "#c9c3e0", 1, "g", nil) }
        }, G.sceneT, "x", i % 2 != 0 ? -1 : 1)
        G.ui.append(ZoneUi(x: x, y: y, w: w, h: 34, fn: { choisirSanctuaire(o) }, cle: cle))
        y += 40
    }
}
