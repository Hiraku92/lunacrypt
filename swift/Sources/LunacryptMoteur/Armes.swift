import Foundation

// Armes (une par partie, achetées avec les âmes), nouveaux dons et fusions.

struct Arme {
    let id, nom, nomEn, desc, descEn, icone: String
    let prix: Int
    let k, cadence, v, vie, rayon, portee: Double
    var perce = false, traverse = false, guide = false
}
let ARMES: [Arme] = [
    Arme(id: "dagues", nom: "DAGUES", nomEn: "DAGGERS", desc: "RAPIDES ET SÛRES. ELLES S'ACCORDENT AVEC TOUS LES DONS.", descEn: "FAST AND RELIABLE. THEY WORK WITH EVERY SKILL.", icone: "armeDagues", prix: 0,
         k: 1.1, cadence: 1, v: 175, vie: 2.2, rayon: 3, portee: 1e9),
    Arme(id: "arbalete", nom: "ARBALÈTE", nomEn: "CROSSBOW", desc: "LENTE MAIS TERRIBLE : UN CARREAU TRAVERSE TOUTE LA FILE.", descEn: "SLOW BUT DEADLY: ONE BOLT GOES THROUGH THE WHOLE LINE.", icone: "armeArbalete", prix: 300,
         k: 2.25, cadence: 0.5, v: 270, vie: 1.6, rayon: 3.5, portee: 1e9, perce: true),
    Arme(id: "faux", nom: "FAUX", nomEn: "SCYTHE", desc: "COURTE PORTÉE, LARGE COUP. ELLE FAUCHE AUSSI LES TIRS.", descEn: "SHORT RANGE, WIDE SWING. IT ALSO CUTS SHOTS DOWN.", icone: "armeFaux", prix: 450,
         k: 1.55, cadence: 0.95, v: 210, vie: 0.27, rayon: 11, portee: 62, perce: true),
    Arme(id: "orbe", nom: "ORBE LUNAIRE", nomEn: "MOON ORB", desc: "SUIT SA PROIE ET PASSE À TRAVERS LES BLOCS.", descEn: "FOLLOWS ITS PREY AND FLIES THROUGH BLOCKS.", icone: "armeOrbe", prix: 600,
         k: 0.95, cadence: 0.92, v: 112, vie: 2.6, rayon: 5, portee: 1e9, traverse: true, guide: true),
]
func armeDe(_ id: String) -> Arme { ARMES.first { $0.id == id } ?? ARMES[0] }

/// un tir de l'arme en main
func tirArme(_ x: Double, _ y: Double, _ a: Double, _ k: Double) {
    let h = G.heros!, A = armeDe(h.arme)
    lancer(x, y, a, OptTir(k: k * A.k, v: A.v, rebond: A.traverse || A.id == "faux" ? 0 : nil, percant: h.s.percant || A.perce, vie: A.vie, sorte: A.id))
    let t = G.tirs[G.tirs.count - 1]
    t.rayon = A.rayon; t.traverse = A.traverse; t.guide = A.guide || h.s.chercheuse
    t.boom = h.s.boomerang && A.id != "faux"
}
/// anneau de tirs autour du héros (tourbillon, miroir)
func tirAnneau(_ n: Int, _ k: Double) {
    let h = G.heros!, d = Math.random() * 6.28
    for i in 0..<n { tirArme(h.x, h.y - 5, d + Double(i) * 2 * Math.PI / Double(n), k) }
}

private func avecTir(_ h: Heros) -> Bool { h.arme == "dagues" || h.arme == "arbalete" }

let DONS_PLUS: [Don] = [
    Don(id: "sillage", nomEn: "MOONLIT TRAIL", descEn: "MOVING LEAVES MOONFIRE THAT BURNS ENEMIES.", nom: "SILLAGE", desc: "EN BOUGEANT, TU LAISSES UN FEU DE LUNE QUI BRÛLE LES ENNEMIS.", rare: 1, max: 2, f: { $0.s.sillage += 1 }),
    Don(id: "elan", nomEn: "MOMENTUM", descEn: "AFTER A RUN, YOUR NEXT ATTACK HITS 80 % HARDER.", nom: "ÉLAN", desc: "APRÈS UNE COURSE, TA PROCHAINE ATTAQUE FAIT +80 % DE DÉGÂTS.", rare: 0, max: 2, f: { $0.s.elan += 0.8 }),
    Don(id: "reflet", nomEn: "REFLECTION", descEn: "YOUR MIRROR IMAGE ATTACKS TOO, AT 40 % STRENGTH.", nom: "REFLET", desc: "TON REFLET, EN FACE, ATTAQUE AUSSI, À 40 % DE TA FORCE.", rare: 2, max: 2, f: { $0.s.reflet += 1 }),
    Don(id: "boomerang", nomEn: "BOOMERANG", descEn: "YOUR SHOTS COME BACK AND HIT AGAIN ON THE WAY.", nom: "BOOMERANG", desc: "TES TIRS REVIENNENT VERS TOI ET TOUCHENT AU RETOUR.", rare: 2, max: 1, f: { $0.s.boomerang = true }, cond: { $0.arme != "faux" }),
    Don(id: "aimant", nomEn: "SOUL MAGNET", descEn: "SOULS FLY TO YOU AT ONCE AND HEAL YOU A LITTLE.", nom: "AIMANT", desc: "LES ÂMES VIENNENT TOUT DE SUITE ET TE SOIGNENT UN PEU.", rare: 0, max: 1, f: { $0.s.aimant = 1 }),
    Don(id: "mareeHaute", nomEn: "HIGH TIDE", descEn: "THE MOON GAUGE FILLS 40 % FASTER.", nom: "MARÉE HAUTE", desc: "LA JAUGE DE LUNE SE REMPLIT 40 % PLUS VITE.", rare: 0, max: 2, f: { $0.s.maree += 0.4 }),
    Don(id: "souffle", nomEn: "SECOND WIND", descEn: "ONCE, INSTEAD OF FALLING, YOU STAND UP AT 40 % LIFE.", nom: "SECOND SOUFFLE", desc: "UNE FOIS, AU LIEU DE TOMBER, TU TE RELÈVES AVEC 40 % DE VIE.", rare: 2, max: 1, f: { $0.s.souffle = 1 }),
    Don(id: "bourreau", nomEn: "EXECUTIONER", descEn: "+45 % DAMAGE TO ENEMIES BELOW 35 % LIFE.", nom: "BOURREAU", desc: "+45 % DE DÉGÂTS SUR LES ENNEMIS SOUS 35 % DE VIE.", rare: 0, max: 2, f: { $0.s.bourreau += 0.45 }),
    Don(id: "geants", nomEn: "GIANT SLAYER", descEn: "+22 % DAMAGE TO ELITES, CHAMPIONS AND BOSSES.", nom: "TUEUR DE GÉANTS", desc: "+22 % DE DÉGÂTS SUR ÉLITES, CHAMPIONS ET BOSS.", rare: 1, max: 2, f: { $0.s.geants += 0.22 }),
    Don(id: "premierSang", nomEn: "FIRST BLOOD", descEn: "+50 % DAMAGE TO UNHURT ENEMIES.", nom: "PREMIER SANG", desc: "+50 % DE DÉGÂTS SUR UN ENNEMI INDEMNE.", rare: 0, max: 2, f: { $0.s.premierSang += 0.5 }),
    Don(id: "avarice", nomEn: "GREED", descEn: "+30 % SOULS, AND +2 % DAMAGE PER 100 SOULS HELD.", nom: "AVARICE", desc: "+30 % D'ÂMES, ET +2 % DE DÉGÂTS PAR 100 ÂMES EN POCHE.", rare: 1, max: 1, f: { $0.s.avarice += 0.3 }),
    Don(id: "miroir", nomEn: "BROKEN MIRROR", descEn: "WHEN HIT, YOU THROW EIGHT BLADES ALL AROUND.", nom: "MIROIR BRISÉ", desc: "QUAND TU ES TOUCHÉ, HUIT LAMES PARTENT TOUT AUTOUR.", rare: 0, max: 2, f: { $0.s.miroir += 1 }),
    Don(id: "froid", nomEn: "COLD BLOOD", descEn: "+22 % DAMAGE UNTIL YOU GET HIT IN THE ROOM.", nom: "SANG-FROID", desc: "+22 % DE DÉGÂTS TANT QUE TU N'ES PAS TOUCHÉ DANS LA SALLE.", rare: 1, max: 2, f: { $0.s.froid += 0.22 }),
    Don(id: "tourbillon", nomEn: "WHIRLWIND", descEn: "EVERY 5TH ATTACK ALSO STRIKES IN 8 DIRECTIONS.", nom: "TOURBILLON", desc: "TOUTES LES 5 ATTAQUES, TU FRAPPES AUSSI DANS 8 DIRECTIONS.", rare: 1, max: 2, f: { $0.s.tourbillon += 1 }),
]

// ------------------------------------------------------------------ fusions : deux dons qui en forment un troisième
struct Fusion { let don: Don; let a, b: String }
private func fus(_ id: String, _ a: String, _ b: String, _ nom: String, _ nomEn: String, _ desc: String, _ descEn: String) -> Fusion {
    Fusion(don: Don(id: id, nomEn: nomEn, descEn: descEn, nom: nom, desc: desc, rare: 3, max: 1, f: { h in h.s.fusions.insert(id); if id == "forteresse" { h.bouclierT = 0 } }), a: a, b: b)
}
let FUSIONS: [Fusion] = [
    fus("brasier", "feu", "explosion", "BRASIER", "INFERNO", "CHAQUE EXPLOSION LAISSE UN BRASIER AU SOL.", "EVERY BLAST LEAVES A BLAZE ON THE GROUND."),
    fus("tempete", "givre", "foudre", "TEMPÊTE", "TEMPEST", "LES ÉCLAIRS FRAPPENT 4 ENNEMIS ET LES FIGENT.", "LIGHTNING STRIKES 4 ENEMIES AND FREEZES THEM."),
    fus("peste", "poison", "explosion", "PESTE", "PLAGUE", "UN ENNEMI EMPOISONNÉ QUI TOMBE CONTAMINE SES VOISINS.", "A POISONED ENEMY THAT FALLS INFECTS THOSE NEARBY."),
    fus("couronne", "orbites", "double", "COURONNE", "CROWN", "TES LAMES ORBITALES TIRENT AUSSI.", "YOUR ORBITING BLADES SHOOT TOO."),
    fus("meute", "familier", "oscar", "LA MEUTE", "THE PACK", "TES COMPAGNONS ATTAQUENT DEUX FOIS PLUS VITE.", "YOUR COMPANIONS ATTACK TWICE AS FAST."),
    fus("danse", "mobile", "vitesse", "DANSE DE LUNE", "MOON DANCE", "TU ATTAQUES EN BOUGEANT À PLEINE VITESSE.", "YOU ATTACK AT FULL SPEED WHILE MOVING."),
    fus("vampire", "soif", "critique", "VAMPIRE", "VAMPIRE", "CHAQUE COUP CRITIQUE TE REND 1 % DE VIE.", "EVERY CRITICAL HIT GIVES BACK 1 % LIFE."),
    fus("forteresse", "bouclier", "epines", "FORTERESSE", "FORTRESS", "QUAND LE BOUCLIER CÈDE, UNE ONDE BRISE TOUT AUTOUR.", "WHEN THE SHIELD BREAKS, A SHOCK WAVE SMASHES ALL AROUND."),
    fus("jugement", "pluie", "concentration", "JUGEMENT", "JUDGMENT", "LA PLUIE DE LAMES TOMBE DEUX FOIS PLUS SOUVENT.", "THE BLADE RAIN FALLS TWICE AS OFTEN."),
]
func fusionsPossibles(_ p: Partie) -> [Fusion] {
    FUSIONS.filter { p.dons[$0.don.id] == nil && (p.dons[$0.a] ?? 0) > 0 && (p.dons[$0.b] ?? 0) > 0 }
}
func donDe(_ id: String) -> Don? { DONS.first { $0.id == id } ?? FUSIONS.first { $0.don.id == id }?.don }
func fusion(_ id: String) -> Bool { G.heros.s.fusions.contains(id) }

/// ce que préparent les dons déjà pris : « BRASIER ? IL MANQUE LAME ARDENTE » (affiché sous la carte)
func amorceFusion(_ id: String, _ p: Partie) -> Fusion? {
    FUSIONS.first { ($0.a == id && (p.dons[$0.b] ?? 0) > 0 || $0.b == id && (p.dons[$0.a] ?? 0) > 0) && (p.dons[id] ?? 0) == 0 }
}

/// effets continus des nouveaux dons
func majDons2(_ dt: Double, _ combat: Bool) {
    let h = G.heros!
    if h.bouge { h.course = Math.min(2, h.course + dt) } else if h.course > 0 && h.immobile > 1.2 { h.course = 0 }
    if h.s.sillage > 0 && h.bouge && combat {
        h.sillageT -= dt
        if h.sillageT <= 0 { h.sillageT = 0.17; attaquant = ""; poserZone(h.x, h.y + 1, 7, 1.1 + 0.4 * Double(h.s.sillage), "feuLune", h.s.degats * 0.55 * Double(h.s.sillage), ami: true) }
    }
    if fusion("couronne") && combat && h.s.orbes > 0 {
        h.couronneT -= dt
        if h.couronneT <= 0 {
            h.couronneT = 1.3
            for i in 0..<h.s.orbes {
                let a = G.orbA + Double(i) * Math.PI * 2 / Double(h.s.orbes), ox = h.x + Math.cos(a) * 16, oy = h.y - 5 + Math.sin(a) * 16
                if let c = cibleProche() { lancer(ox, oy, Math.atan2(centreY(c) - oy, c.x - ox), OptTir(k: 0.45, v: 170, rebond: 0, percant: false, vie: 1.2, sorte: "mini", enfant: true)) }
            }
        }
    }
}
/// position du reflet : symétrique du héros dans la salle
func posReflet() -> (x: Double, y: Double) { (Double(ARW) - G.heros.x, G.heros.y) }

/// le bouclier de sang cède avec la fusion Forteresse
func ondeForteresse() {
    let h = G.heros!
    G.explosions.append(Explosion(x: h.x, y: h.y - 5, t: 0.3)); SFX.jouer("explosion"); G.secousse = Math.max(G.secousse, 0.25)
    for b in G.tirsE where Math.hypot(b.x - h.x, b.y - h.y) < 52 { b.vie = 0 }
    for z in G.ennemis where !z.mort && z.apparition <= 0 && Math.hypot(z.x - h.x, z.y - h.y) < 48 { blesser(z, h.s.degats * 3, false, nil) }
}
