import Foundation

// Musique des mondes (port de musique.js) : fichiers « musique/mondeN.mp4 » déjà préparés pour boucler sans coupure.
// Le décodage AAC est fait par l'hôte iOS (AVFoundation), qui donne le PCM par chargerMusique().
// Ici : choix de la piste selon l'écran, fondus, volume plus bas hors combat, boucle exacte (mixage dans MoteurAudio).
//
// L'hôte peut tout précharger au démarrage (MUSIQUE.pistes) ou ne charger que ce qui est demandé (MUSIQUE.aCharger()).

public final class Musique {
    /// monde -> fichier (les mondes sans musique restent silencieux)
    public var pistes: [Int: String] = [0: "monde1", 1: "monde2", 2: "monde3", 3: "monde4", 4: "monde5", 5: "monde6"]
    /// menus et combats de boss (si le fichier manque : silence dans les menus, musique du monde contre le boss)
    public var pisteMenus = "accueil", pisteBoss = "boss"
    public var actif = true
    public var volume = 0.42

    // tampons décodés (l'hôte peut les donner depuis un autre fil)
    let verrouTampons = NSLock()
    var tampons: [String: TamponMusique] = [:]
    var absentes: Set<String> = []
    var demandes: [String] = []
    var enCours: Set<String> = []

    // état côté jeu (this.source / this.gain / this.actuelle du JS)
    var actuelle: String? = nil
    var aSource = false
    var aGain = false
    var dernierNiveau = -1.0
    weak var moteurVu: MoteurAudio? = nil

    init() {}

    // ---- chargement

    /// note qu'une piste est voulue (charger() du JS) ; l'hôte la récupère par aCharger()
    func charger(_ nom: String) {
        verrouTampons.lock(); defer { verrouTampons.unlock() }
        if tampons[nom] != nil || absentes.contains(nom) || enCours.contains(nom) || demandes.contains(nom) { return }
        demandes.append(nom)
    }

    /// pistes à décoder puis à donner par chargerMusique() (ou à signaler par absente() si le fichier manque)
    public func aCharger() -> [String] {
        verrouTampons.lock(); defer { verrouTampons.unlock() }
        let r = demandes
        demandes.removeAll()
        for n in r { enCours.insert(n) }
        return r
    }

    /// le fichier n'a pas pu être lu ou décodé : ce monde reste silencieux (tampons[nom] = 'absent' du JS)
    public func absente(_ nom: String) {
        verrouTampons.lock(); defer { verrouTampons.unlock() }
        absentes.insert(nom)
        enCours.remove(nom)
    }

    func tampon(_ nom: String) -> TamponMusique? {
        verrouTampons.lock(); defer { verrouTampons.unlock() }
        return tampons[nom]
    }

    func ranger(_ nom: String, _ t: TamponMusique) {
        verrouTampons.lock(); defer { verrouTampons.unlock() }
        tampons[nom] = t
        enCours.remove(nom)
        absentes.remove(nom)
        if let i = demandes.firstIndex(of: nom) { demandes.remove(at: i) }
    }

    /// le moteur a changé de fréquence d'échantillonnage : ce qui était chargé sera redemandé à l'hôte
    func adapter(_ frequence: Double) {
        verrouTampons.lock(); defer { verrouTampons.unlock() }
        for (nom, t) in tampons where t.frequence != frequence { tampons[nom] = nil }
    }

    /// une piste pèse 25 à 30 Mo : on ne garde que celles de l'endroit où l'on est.
    /// Les autres restent tenues quelques secondes, le temps du fondu, pour être libérées ici et jamais dans le fil audio.
    var aLiberer: [(t: TamponMusique, quand: Double)] = []
    func faireLeMenage(_ garder: [String]) {
        aLiberer.removeAll { $0.quand < G.t }
        verrouTampons.lock(); defer { verrouTampons.unlock() }
        for (nom, t) in tampons where !garder.contains(nom) { aLiberer.append((t, G.t + 4)); tampons[nom] = nil }
    }

    // ---- lecture

    /// le moteur tourne-t-il ? (un moteur neuf repart de zéro, comme « this.sortie.context !== c » du JS)
    func prete() -> Bool {
        guard let m = SFX.moteur, SFX.enMarche else { return false }
        if m !== moteurVu {
            moteurVu = m
            aSource = false; aGain = false; actuelle = nil; dernierNiveau = -1
            m.commander(CommandeMusique(type: .sortieImmediate, valeur: actif ? 1 : 0))
        }
        return true
    }

    /// appelé à chaque image : choisit la piste voulue selon l'écran, avec fondus
    public func maj() {
        if !prete() { return }
        let sc = G.scene
        var voulue: String? = nil
        if let p = G.partie, !p.tuto {
            switch sc {
            case "jeu", "don", "pause", "sanctuaire", "reglages", "dialogue", "boutique", "pacte":
                voulue = pistes[Int(p.ch)]
                // la musique du boss se charge pendant le monde, et joue de l'entrée du boss à sa chute
                if p.salle + 1 >= p.total - 3 { charger(pisteBoss) }
                if G.typeSalle == "boss" && !G.nettoyee && tampon(pisteBoss) != nil { voulue = pisteBoss }
            default:
                break
            }
        } else if G.partie == nil && !["jeu", "don", "pause", "fin"].contains(sc) { voulue = pisteMenus }
        if let v = voulue { charger(v) }
        faireLeMenage([voulue, actuelle, G.partie.flatMap { pistes[Int($0.ch)] }, G.partie != nil ? pisteBoss : nil].compactMap { $0 })
        if voulue != actuelle {
            if let v = voulue, tampon(v) == nil { if aSource { arreter(0.8) }; return }
            arreter(actuelle != nil ? 1.2 : 0)
            if let v = voulue { demarrer(v) }
        }
        // plus bas en pause, au choix d'un don et dans les dialogues
        if aGain {
            let k = sc == "jeu" ? 1.0 : (actuelle == pisteMenus ? 0.75 : 0.45)
            let niveau = volume * k
            if niveau != dernierNiveau {
                dernierNiveau = niveau
                SFX.moteur?.commander(CommandeMusique(type: .niveau, valeur: niveau))
            }
        }
    }

    func demarrer(_ nom: String) {
        guard let m = SFX.moteur, let t = tampon(nom) else { return }
        // fondu d'entrée exponentiel 0,0001 → volume en 1,5 s ; le niveau d'écran suit (dernierNiveau remis à zéro)
        m.commander(CommandeMusique(type: .demarrer, tampon: t, valeur: volume, volume: volume))
        aSource = true; aGain = true; actuelle = nom
        dernierNiveau = -1
    }

    func arreter(_ duree: Double) {
        if aSource { SFX.moteur?.commander(CommandeMusique(type: .arreter, valeur: Swift.max(0.05, duree))) }
        aSource = false; aGain = false; actuelle = nil
    }

    /// coupe net la piste en cours ; la prochaine maj() la relance en fondu (retour au premier plan, son recréé)
    public func relancer() {
        if aSource { SFX.moteur?.commander(CommandeMusique(type: .couper)) }
        aSource = false; aGain = false; actuelle = nil
    }

    public func regler(_ actif: Bool) {
        self.actif = actif
        SFX.moteur?.commander(CommandeMusique(type: .sortie, valeur: actif ? 1 : 0))
    }
}

public let MUSIQUE = Musique()

/// L'hôte donne une piste décodée : stéréo entrelacée (L, R, L, R…), rééchantillonnée si besoin
/// vers la fréquence du moteur. Peut être appelée depuis n'importe quel fil (le gros calcul se fait hors verrou).
public func chargerMusique(_ nom: String, echantillons: [Float], frequence: Double) {
    let images = echantillons.count / 2
    if images < 2 { MUSIQUE.absente(nom); return }
    let cible = SFX.moteur?.fs ?? frequence
    let t = echantillons.withUnsafeBufferPointer { p in
        TamponMusique.depuis(p.baseAddress!, images: images, de: frequence, vers: cible)
    }
    MUSIQUE.ranger(nom, t)
}
