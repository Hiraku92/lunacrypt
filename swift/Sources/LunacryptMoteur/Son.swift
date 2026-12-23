import Foundation

// Effets sonores synthétisés (port de son.js) : aucun fichier, réverbération de cathédrale, légère variation à chaque son.
//
// Le JS construit un graphe Web Audio à chaque son. Ici, un petit moteur PCM maison reproduit ce graphe :
//   voix (oscillateur ou bruit filtré) × enveloppe → bus « sec » + envoi vers la réverbération
//   réverbération : highpass 180 Hz → lowpass 3000 Hz → réseau de retards (FDN) calibré sur la convolution du JS → × 0,42
//   (sec + réverbération) × gain de sortie 0,6 → lowpass 8500 Hz → compresseur (−16 dB, 4:1, 3 ms, 250 ms)
//   + musique (musique.js), mixée après le compresseur comme en JS où elle va directement à la destination.
//
// Fils : le fil du jeu appelle SFX.jouer / MUSIQUE.maj ; le fil audio de l'hôte appelle remplirAudio.
// Les deux ne partagent qu'une file protégée par un NSLock (le fil audio ne fait que « try » : jamais bloqué).
// Le fil audio n'alloue rien : voix pré-allouées, tampons de travail réutilisés.

fileprivate let DEUX_PI = 2.0 * Double.pi
fileprivate let TAILLE_BLOC = 128          // comme le « render quantum » de Web Audio
fileprivate let MAX_VOIX = 384
fileprivate let MAX_ATTENTE = 2048
fileprivate let NB_VOIX_MUSIQUE = 4

// MARK: - Petits outils

/// hasard propre au son (xorshift64*) : ne dérange pas Math.random du jeu (parties rejouées identiques, son ou pas)
struct HasardSon {
    var etat: UInt64
    mutating func suivant() -> Double {
        etat ^= etat >> 12; etat ^= etat << 25; etat ^= etat >> 27
        return Double((etat &* 2685821657736338717) >> 11) / 9007199254740992.0
    }
}

/// facteur α / sin(w0) des filtres Web Audio : Q en dB pour lowpass/highpass, Q linéaire pour bandpass
fileprivate func facteurQ(_ type: Int, _ q: Double) -> Double {
    type == 2 ? 1 / (2 * Swift.max(q, 0.0001)) : 1 / (2 * Foundation.pow(10, q / 20))
}

/// type de filtre JS → entier (0 lowpass, 1 highpass, 2 bandpass)
fileprivate func typeFiltre(_ s: String) -> Int {
    switch s { case "lowpass": return 0; case "highpass": return 1; default: return 2 }
}

/// forme d'onde JS → entier (0 sine, 1 triangle, 2 square, 3 sawtooth)
fileprivate func typeOnde(_ s: String) -> Int {
    switch s { case "triangle": return 1; case "square": return 2; case "sawtooth": return 3; default: return 0 }
}

/// Filtre biquad, formules du « Audio EQ Cookbook » (RBJ) telles que les applique BiquadFilterNode
struct BiquadSon {
    var b0 = 1.0, b1 = 0.0, b2 = 0.0, a1 = 0.0, a2 = 0.0
    var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0

    /// type : 0 lowpass, 1 highpass, 2 bandpass ; qf = facteurQ(type, Q)
    mutating func regler(_ type: Int, _ f: Double, _ qf: Double, _ fs: Double) {
        let fc = Swift.min(Swift.max(f, 1), fs * 0.499)
        let w0 = DEUX_PI * fc / fs
        let cw = Foundation.cos(w0)
        let alpha = Foundation.sin(w0) * qf
        let a0 = 1 + alpha
        let nb0: Double, nb1: Double, nb2: Double
        switch type {
        case 0: nb0 = (1 - cw) / 2; nb1 = 1 - cw; nb2 = nb0
        case 1: nb0 = (1 + cw) / 2; nb1 = -(1 + cw); nb2 = nb0
        default: nb0 = alpha; nb1 = 0; nb2 = -alpha
        }
        b0 = nb0 / a0; b1 = nb1 / a0; b2 = nb2 / a0
        a1 = -2 * cw / a0; a2 = (1 - alpha) / a0
    }
    @inline(__always) mutating func traiter(_ x: Double) -> Double {
        let y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2 = x1; x1 = x; y2 = y1; y1 = y
        return y
    }
    mutating func vider() { x1 = 0; x2 = 0; y1 = 0; y2 = 0 }
}

/// correction des sauts de la scie et du carré (oscillateurs « à bande limitée » comme ceux de Web Audio)
@inline(__always) fileprivate func polyBLEP(_ t: Double, _ dt: Double) -> Double {
    if t < dt { let x = t / dt; return x + x - x * x - 1 }
    if t > 1 - dt { let x = (t - 1) / dt; return x * x + x + x + 1 }
    return 0
}

/// une période d'onde, phase 0…1, mêmes conventions que Web Audio (toutes partent de 0 en montant, sauf le carré à +1)
@inline(__always) fileprivate func echantillonOnde(_ forme: Int, _ ph: Double, _ dt: Double) -> Double {
    switch forme {
    case 0:
        return Foundation.sin(DEUX_PI * ph)
    case 1:
        let x = ph + 0.25
        return 1 - 4 * Swift.abs(x - x.rounded(.down) - 0.5)
    case 2:
        var p2 = ph + 0.5; if p2 >= 1 { p2 -= 1 }
        return (ph < 0.5 ? 1.0 : -1.0) + polyBLEP(ph, dt) - polyBLEP(p2, dt)
    default:
        var p2 = ph + 0.5; if p2 >= 1 { p2 -= 1 }
        return 2 * p2 - 1 - polyBLEP(p2, dt)
    }
}

// MARK: - Voix (un oscillateur ou un bruit filtré, avec son enveloppe : l'équivalent d'un ton() ou d'un souffle() du JS)

struct VoixSon {
    var bruit = false
    var forme = 0
    var base = 0.0          // temps audio au moment de jouer() (ctx.currentTime)
    var t = 0.0             // début relatif à base (inclut les 4 ms du JS)
    var debut = 0           // échantillon absolu de départ (fixé à l'admission par le fil audio)
    var n = 0               // échantillons déjà joués
    var nFin = 0            // arrêt (o.stop / durée du souffle)
    // fréquence : oscillateur, ou coupure du filtre ; rampe exponentielle (multiplication à chaque échantillon)
    var f = 440.0, fPas = 1.0, nRampeF = 0
    var phase = 0.0
    var lfoProf = 0.0, lfoPas = 0.0, lfoPhase = 0.0
    // gain : 0,0001 → pic (attaque a) → 0,0001 (durée d), rampes exponentielles comme enveloppe()
    var g = 0.0001, gPas1 = 1.0, nA = 0, gPas2 = 1.0, nAD = 0
    var envoi = 0.0
    // filtre du bruit
    var ftype = 0, qf = 0.5
    var filtre = BiquadSon()
    var bruitPos = 0
}

// MARK: - Réverbération « grande nef de pierre »

/// Le JS convolue avec 2,8 s de bruit décroissant en (1−t)^3,4, normalisé par le ConvolverNode.
/// Ici : 4 passe-tout de diffusion + réseau de 8 retards (matrice de Hadamard), sans amortissement des aigus
/// (la réponse du JS est un bruit blanc), décroissance réglée pour suivre celle du JS entre −20 et −40 dB.
/// Le niveau est calibré à la création pour donner la même énergie que la convolution normalisée de Web Audio.
final class ReverbSon {
    static let rt60 = 3.3
    let fs: Double
    var hp = BiquadSon(), lp = BiquadSon()
    let apG = 0.6
    let apOff: UnsafeMutablePointer<Int>, apLen: UnsafeMutablePointer<Int>, apIdx: UnsafeMutablePointer<Int>
    let apBuf: UnsafeMutablePointer<Float>
    let apTotal: Int
    let lOff: UnsafeMutablePointer<Int>, lLen: UnsafeMutablePointer<Int>, lIdx: UnsafeMutablePointer<Int>
    let lGain: UnsafeMutablePointer<Double>
    let lBuf: UnsafeMutablePointer<Float>
    let lTotal: Int
    let y: UnsafeMutablePointer<Double>        // 8 valeurs de travail
    let signes: UnsafeMutablePointer<Double>   // 0…7 entrée, 8…15 sortie gauche, 16…23 sortie droite
    var echelleG = 1.0, echelleD = 1.0

    init(fs: Double) {
        self.fs = fs
        let apMs: [Double] = [4.771, 3.595, 12.73, 9.307]
        let lMs: [Double] = [17.1, 22.3, 26.9, 31.7, 36.1, 41.3, 46.7, 53.9]
        // (variables locales d'abord : une classe ne peut pas se servir d'elle-même avant d'être entièrement initialisée)
        let ao = UnsafeMutablePointer<Int>.allocate(capacity: 4)
        let al = UnsafeMutablePointer<Int>.allocate(capacity: 4)
        let ai = UnsafeMutablePointer<Int>.allocate(capacity: 4)
        var total = 0
        for i in 0..<4 {
            let l = Swift.max(1, Int((apMs[i] * 0.001 * fs).rounded()))
            ao[i] = total; al[i] = l; ai[i] = 0; total += l
        }
        let ab = UnsafeMutablePointer<Float>.allocate(capacity: total)
        ab.initialize(repeating: 0, count: total)
        apOff = ao; apLen = al; apIdx = ai; apBuf = ab; apTotal = total
        let lo = UnsafeMutablePointer<Int>.allocate(capacity: 8)
        let ll = UnsafeMutablePointer<Int>.allocate(capacity: 8)
        let li = UnsafeMutablePointer<Int>.allocate(capacity: 8)
        let lg = UnsafeMutablePointer<Double>.allocate(capacity: 8)
        total = 0
        for i in 0..<8 {
            let l = Swift.max(1, Int((lMs[i] * 0.001 * fs).rounded()))
            lo[i] = total; ll[i] = l; li[i] = 0; total += l
            lg[i] = Foundation.pow(10, -3 * Double(l) / (fs * ReverbSon.rt60))
        }
        let lb = UnsafeMutablePointer<Float>.allocate(capacity: total)
        lb.initialize(repeating: 0, count: total)
        lOff = lo; lLen = ll; lIdx = li; lGain = lg; lBuf = lb; lTotal = total
        let yy = UnsafeMutablePointer<Double>.allocate(capacity: 8)
        yy.initialize(repeating: 0, count: 8)
        y = yy
        let sg = UnsafeMutablePointer<Double>.allocate(capacity: 24)
        let s: [Double] = [1, -1, 1, 1, -1, 1, -1, -1,
                           1, -1, 1, -1, 1, -1, 1, -1,
                           1, 1, -1, -1, 1, 1, -1, -1]
        for i in 0..<24 { sg[i] = s[i] }
        signes = sg
        hp.regler(1, 180, facteurQ(1, 1), fs)    // Q par défaut de Web Audio : 1
        lp.regler(0, 3000, facteurQ(0, 1), fs)
        calibrer()
    }

    deinit {
        apOff.deallocate(); apLen.deallocate(); apIdx.deallocate(); apBuf.deallocate()
        lOff.deallocate(); lLen.deallocate(); lIdx.deallocate(); lGain.deallocate(); lBuf.deallocate()
        y.deallocate(); signes.deallocate()
    }

    func vider() {
        for i in 0..<apTotal { apBuf[i] = 0 }
        for i in 0..<lTotal { lBuf[i] = 0 }
        for i in 0..<4 { apIdx[i] = 0 }
        for i in 0..<8 { lIdx[i] = 0 }
        hp.vider(); lp.vider()
    }

    /// diffusion + réseau de retards, sans filtres ni mise à l'échelle
    @inline(__always) func noyau(_ x: Double) -> (Double, Double) {
        var v = x
        for i in 0..<4 {
            let p = apBuf + apOff[i]
            let k = apIdx[i]
            let d = Double(p[k])
            let w = v + apG * d
            v = d - apG * w
            p[k] = Float(w)
            apIdx[i] = k + 1 == apLen[i] ? 0 : k + 1
        }
        var sg = 0.0, sd = 0.0
        for i in 0..<8 {
            let lu = Double(lBuf[lOff[i] + lIdx[i]])
            sg += signes[8 + i] * lu
            sd += signes[16 + i] * lu
            y[i] = lu * lGain[i]
        }
        // matrice de Hadamard 8×8 (transformée rapide), normalisée
        var h = 1
        while h < 8 {
            var i = 0
            while i < 8 {
                for j in i..<(i + h) {
                    let a = y[j], b = y[j + h]
                    y[j] = a + b; y[j + h] = a - b
                }
                i += 2 * h
            }
            h *= 2
        }
        let norme = 0.35355339059327373   // 1/√8
        for i in 0..<8 {
            let k = lIdx[i]
            lBuf[lOff[i] + k] = Float(y[i] * norme + v * signes[i])
            lIdx[i] = k + 1 == lLen[i] ? 0 : k + 1
        }
        return (sg, sd)
    }

    /// une entrée mono (le bus d'envoi), une sortie stéréo (avant le gain de retour 0,42)
    @inline(__always) func traiter(_ x: Double) -> (Double, Double) {
        let filtre = lp.traiter(hp.traiter(x))
        let (g, d) = noyau(filtre)
        return (g * echelleG, d * echelleD)
    }

    /// Énergie d'une réponse du ConvolverNode normalisé (Reverb.cpp de WebKit/Chromium) :
    /// échelle = 10^(−58/20) × 44100/fs / rms(IR) ⇒ énergie par canal = (10^(−58/20) × 44100/fs)² × longueur.
    static var calibrations: [Double: (Double, Double)] = [:]   // par fréquence (créé hors du fil audio)

    func calibrer() {
        if let c = ReverbSon.calibrations[fs] { echelleG = c.0; echelleD = c.1; return }
        defer { ReverbSon.calibrations[fs] = (echelleG, echelleD) }
        vider()
        var eg = 0.0, ed = 0.0
        let n = Int(fs * 7)
        for k in 0..<n {
            let (g, d) = noyau(k == 0 ? 1 : 0)
            eg += g * g; ed += d * d
        }
        let c = 0.0012589254117941673 * 44100 / fs
        let cible = c * c * (fs * 2.8).rounded(.down)
        echelleG = eg > 0 ? (cible / eg).squareRoot() : 0
        echelleD = ed > 0 ? (cible / ed).squareRoot() : 0
        vider()
    }
}

// MARK: - Compresseur (DynamicsCompressorNode : seuil −16 dB, genou 30 dB, ratio 4, attaque 3 ms, relâche 250 ms)

struct CompresseurSon {
    let seuil = -16.0, genou = 30.0, ratio = 4.0
    var coefA: Double, coefR: Double
    var gr = 0.0            // réduction lissée (dB, ≤ 0)
    var rattrapage = 0.0    // gain de rattrapage automatique de Web Audio (dB)
    var gainRepos = 1.0

    init(fs: Double) {
        coefA = Foundation.exp(-1 / (0.003 * fs))
        coefR = Foundation.exp(-1 / (0.25 * fs))
        // Web Audio : rattrapage = (1 / gain à 0 dBFS)^0,6
        rattrapage = -0.6 * reduction(0)
        gainRepos = Foundation.pow(10, rattrapage / 20)
    }

    /// réduction statique (dB) pour un niveau x (dB) : genou doux qui commence au seuil, comme Web Audio
    func reduction(_ x: Double) -> Double {
        if x <= seuil { return 0 }
        if x < seuil + genou {
            let e = x - seuil
            return (1 / ratio - 1) * e * e / (2 * genou)
        }
        let y = seuil + genou * (1 + 1 / ratio) / 2 + (x - seuil - genou) / ratio
        return y - x
    }

    @inline(__always) mutating func gain(_ niveau: Double) -> Double {
        var cible = 0.0
        if niveau > 0.15848931924611134 {   // −16 dB
            cible = reduction(20 * Foundation.log10(niveau))
        }
        if cible == 0 && gr > -0.00001 { gr = 0; return gainRepos }
        let c = cible < gr ? coefA : coefR
        gr = cible + (gr - cible) * c
        return Foundation.pow(10, (gr + rattrapage) / 20)
    }
}

// MARK: - Musique côté fil audio

/// musique décodée (stéréo entrelacée, à la fréquence du moteur), en lecture seule une fois créée
final class TamponMusique {
    /// 16 bits par échantillon : moitié moins de mémoire qu'en flottants, sans différence audible
    let donnees: UnsafeMutablePointer<Int16>
    let images: Int
    let frequence: Double
    @inline(__always) static func bits(_ x: Float) -> Int16 { Int16(Swift.max(-32767, Swift.min(32767, x * 32767))) }
    init(images: Int, frequence: Double) {
        self.images = Swift.max(1, images)
        self.frequence = frequence
        donnees = .allocate(capacity: self.images * 2)
        donnees.initialize(repeating: 0, count: self.images * 2)
    }
    deinit { donnees.deallocate() }

    /// rééchantillonnage linéaire qui garde une boucle exacte (la fin se raccorde au début)
    static func depuis(_ src: UnsafePointer<Float>, images n: Int, de: Double, vers: Double) -> TamponMusique {
        if de == vers || n < 2 {
            let t = TamponMusique(images: n, frequence: vers)
            for i in 0..<(n * 2) { t.donnees[i] = bits(src[i]) }
            return t
        }
        let m = Swift.max(1, Int((Double(n) * vers / de).rounded()))
        let t = TamponMusique(images: m, frequence: vers)
        let pas = Double(n) / Double(m)
        for k in 0..<m {
            let pos = Double(k) * pas
            let i = Int(pos)
            let fr = Float(pos - Double(i))
            let i2 = i + 1 >= n ? 0 : i + 1
            t.donnees[2 * k] = bits(src[2 * i] + (src[2 * i2] - src[2 * i]) * fr)
            t.donnees[2 * k + 1] = bits(src[2 * i + 1] + (src[2 * i2 + 1] - src[2 * i + 1]) * fr)
        }
        return t
    }
}

enum TypeCommandeMusique { case demarrer, niveau, arreter, couper, sortie, sortieImmediate }

struct CommandeMusique {
    var type: TypeCommandeMusique
    var tampon: TamponMusique? = nil
    var valeur = 0.0
    var volume = 0.0
}

struct VoixMusique {
    var tampon: TamponMusique? = nil
    var pos = 0
    var mode = 0                 // 0 libre, 1 jouée (fondu d'entrée puis niveau lissé), 2 fondu de sortie
    var env = 1.0, envPas = 1.0  // fondu d'entrée exponentiel 0,0001 → volume en 1,5 s
    var niveau = 0.0, niveauCible = 0.0
    var g = 0.0, gPas = 1.0, restant = 0
}

// MARK: - Moteur audio

fileprivate func allouerBloc() -> UnsafeMutablePointer<Double> {
    let p = UnsafeMutablePointer<Double>.allocate(capacity: TAILLE_BLOC)
    p.initialize(repeating: 0, count: TAILLE_BLOC)
    return p
}

final class MoteurAudio {
    let fs: Double
    let verrou = NSLock()

    // partagé entre les fils (protégé par le verrou)
    var attente: [VoixSon] = []
    var commandes: [CommandeMusique] = []
    var cibleSortiePartagee: Double
    var tempsPublie = 0.0
    var remiseAZero = false

    // fil audio seulement
    let voix: UnsafeMutablePointer<VoixSon>
    var nbVoix = 0
    let bruit: UnsafeMutablePointer<Float>
    let bruitLong: Int
    let sec: UnsafeMutablePointer<Double>, envoiBus: UnsafeMutablePointer<Double>
    let musG: UnsafeMutablePointer<Double>, musD: UnsafeMutablePointer<Double>
    var echantillon = 0
    let rev: ReverbSon
    var gainSortie: Double, cibleSortie: Double
    let coefSortie: Double        // setTargetAtTime(…, 0,03)
    var douxG = BiquadSon(), douxD = BiquadSon()
    var comp: CompresseurSon
    var musique: [VoixMusique]
    var courante = -1
    var gainMus = 1.0, cibleMus = 1.0
    let coefMus: Double           // setTargetAtTime(…, 0,1)
    let coefNiveau: Double        // 1 − exp : setTargetAtTime(…, 0,25)
    var alt = 1e-20               // anti-dénormaux (±1e-20, inaudible)

    init(frequence: Double, gainSortie g0: Double) {
        fs = frequence
        cibleSortiePartagee = g0
        gainSortie = g0; cibleSortie = g0
        coefSortie = Foundation.exp(-1 / (0.03 * frequence))
        coefMus = Foundation.exp(-1 / (0.1 * frequence))
        coefNiveau = 1 - Foundation.exp(-1 / (0.25 * frequence))
        let vx = UnsafeMutablePointer<VoixSon>.allocate(capacity: MAX_VOIX)
        vx.initialize(repeating: VoixSon(), count: MAX_VOIX)
        voix = vx
        // bruit blanc d'une seconde, comme le tampon du JS
        let bl = Swift.max(1, Int(frequence))
        let br = UnsafeMutablePointer<Float>.allocate(capacity: bl)
        var h = HasardSon(etat: 0x5DEECE66D ^ 0x9E3779B97F4A7C15)
        for i in 0..<bl { br[i] = Float(h.suivant() * 2 - 1) }
        bruitLong = bl; bruit = br
        sec = allouerBloc(); envoiBus = allouerBloc(); musG = allouerBloc(); musD = allouerBloc()
        rev = ReverbSon(fs: frequence)
        comp = CompresseurSon(fs: frequence)
        musique = [VoixMusique](repeating: VoixMusique(), count: NB_VOIX_MUSIQUE)
        douxG.regler(0, 8500, facteurQ(0, 1), frequence)
        douxD.regler(0, 8500, facteurQ(0, 1), frequence)
        attente.reserveCapacity(MAX_ATTENTE)
        commandes.reserveCapacity(64)
    }

    deinit {
        voix.deinitialize(count: MAX_VOIX); voix.deallocate()
        bruit.deallocate(); sec.deallocate(); envoiBus.deallocate(); musG.deallocate(); musD.deallocate()
    }

    // ---- côté fil du jeu

    /// ctx.currentTime : début du prochain tampon que le fil audio produira
    func tempsCourant() -> Double {
        verrou.lock(); defer { verrou.unlock() }
        return tempsPublie
    }
    func envoyer(_ lot: [VoixSon], base: Double) {
        verrou.lock(); defer { verrou.unlock() }
        for var v in lot {
            if attente.count >= MAX_ATTENTE { break }
            v.base = base
            attente.append(v)
        }
    }
    func commander(_ c: CommandeMusique) {
        verrou.lock(); defer { verrou.unlock() }
        if commandes.count < 256 { commandes.append(c) }
    }
    func reglerSortie(_ cible: Double) {
        verrou.lock(); defer { verrou.unlock() }
        cibleSortiePartagee = cible
    }
    func demanderRemiseAZero() {
        verrou.lock(); defer { verrou.unlock() }
        remiseAZero = true
        attente.removeAll(keepingCapacity: true)
    }

    // ---- côté fil audio

    private func remettreAZero() {
        nbVoix = 0
        rev.vider()
        douxG.vider(); douxD.vider()
        comp.gr = 0
        for k in 0..<NB_VOIX_MUSIQUE { musique[k] = VoixMusique() }
        courante = -1
    }

    private func appliquer(_ c: CommandeMusique) {
        switch c.type {
        case .demarrer:
            guard let t = c.tampon else { return }
            var k = -1
            for i in 0..<NB_VOIX_MUSIQUE where musique[i].mode == 0 { k = i; break }
            if k < 0 {   // plus de place : on prend le fondu de sortie le plus avancé
                var gmin = Double.infinity
                for i in 0..<NB_VOIX_MUSIQUE where i != courante && musique[i].g < gmin { gmin = musique[i].g; k = i }
                if k < 0 { k = 0 }
            }
            var m = VoixMusique()
            m.tampon = t; m.pos = 0; m.mode = 1
            let vol = Swift.max(c.volume, 0.0002)
            m.env = 0.0001 / vol
            m.envPas = Foundation.pow(vol / 0.0001, 1 / (1.5 * fs))
            m.niveau = c.valeur; m.niveauCible = c.valeur
            musique[k] = m
            courante = k
        case .niveau:
            if courante >= 0 { musique[courante].niveauCible = c.valeur }
        case .arreter:
            if courante >= 0 {
                let d = Swift.max(0.05, c.valeur)
                let g = Swift.max(0.0001, musique[courante].env * musique[courante].niveau)
                musique[courante].mode = 2
                musique[courante].g = g
                musique[courante].gPas = Foundation.pow(0.0001 / g, 1 / (d * fs))
                musique[courante].restant = Int(((d + 0.05) * fs).rounded())
                courante = -1
            }
        case .couper:
            if courante >= 0 { musique[courante] = VoixMusique(); courante = -1 }
        case .sortie:
            cibleMus = c.valeur
        case .sortieImmediate:
            cibleMus = c.valeur; gainMus = c.valeur
        }
    }

    /// produit `images` images stéréo entrelacées
    func rendre(_ sortie: UnsafeMutablePointer<Float>, images: Int) {
        if verrou.try() {
            if remiseAZero { remettreAZero(); remiseAZero = false }
            let tBloc = Double(echantillon) / fs
            for v in attente {
                if nbVoix >= MAX_VOIX { break }
                var w = v
                let base = Swift.max(w.base, tBloc)   // demandé pendant le tampon précédent : décalé d'un bloc
                w.debut = Int(((base + w.t) * fs).rounded())
                voix[nbVoix] = w
                nbVoix += 1
            }
            attente.removeAll(keepingCapacity: true)
            for c in commandes { appliquer(c) }
            commandes.removeAll(keepingCapacity: true)
            cibleSortie = cibleSortiePartagee
            tempsPublie = Double(echantillon + images) / fs
            verrou.unlock()
        }
        var fait = 0
        while fait < images {
            let nb = Swift.min(TAILLE_BLOC, images - fait)
            rendreBloc(sortie + fait * 2, nb)
            fait += nb
        }
    }

    private func rendreBloc(_ o: UnsafeMutablePointer<Float>, _ nb: Int) {
        for j in 0..<nb { sec[j] = 0; envoiBus[j] = 0; musG[j] = 0; musD[j] = 0 }
        let blocDebut = echantillon

        // 1. voix des bruitages
        var i = 0
        while i < nbVoix {
            var v = voix[i]
            let j0 = v.debut - blocDebut
            if j0 >= nb { i += 1; continue }    // pas encore commencée
            var fini = false
            var j = Swift.max(0, j0)
            while j < nb {
                if v.n >= v.nFin { fini = true; break }
                var s: Double
                if v.bruit {
                    if v.n & 31 == 0 && (v.n == 0 || v.n < v.nRampeF + 32) { v.filtre.regler(v.ftype, v.f, v.qf, fs) }
                    s = v.filtre.traiter(Double(bruit[v.bruitPos + v.n]))
                } else {
                    var fe = v.f
                    if v.lfoProf != 0 {
                        fe += v.lfoProf * Foundation.sin(DEUX_PI * v.lfoPhase)
                        v.lfoPhase += v.lfoPas
                        if v.lfoPhase >= 1 { v.lfoPhase -= 1 }
                    }
                    let dt = Swift.min(Swift.max(fe / fs, 0), 0.49)
                    s = echantillonOnde(v.forme, v.phase, dt)
                    v.phase += dt
                    if v.phase >= 1 { v.phase -= 1 }
                }
                s *= v.g
                sec[j] += s
                envoiBus[j] += s * v.envoi
                // enveloppe et rampe de fréquence
                if v.n < v.nA { v.g *= v.gPas1 } else if v.n < v.nAD { v.g *= v.gPas2 } else { v.g = 0.0001 }
                if v.n < v.nRampeF { v.f *= v.fPas }
                v.n += 1
                j += 1
            }
            if fini || v.n >= v.nFin {
                nbVoix -= 1
                voix[i] = voix[nbVoix]   // on retire sans décaler : la dernière prend sa place
            } else {
                voix[i] = v
                i += 1
            }
        }

        // 2. musique (boucle exacte, fondus)
        for k in 0..<NB_VOIX_MUSIQUE {
            if musique[k].mode == 0 { continue }
            guard let tp = musique[k].tampon else { musique[k].mode = 0; continue }
            var m = musique[k]
            let p = tp.donnees, n = tp.images
            for j in 0..<nb {
                let gg: Double
                if m.mode == 1 {
                    gg = m.env * m.niveau
                    if m.env < 1 { m.env = Swift.min(1, m.env * m.envPas) }
                    m.niveau += (m.niveauCible - m.niveau) * coefNiveau
                } else {
                    gg = m.g
                    m.g = Swift.max(m.g * m.gPas, 0.0001)
                    m.restant -= 1
                    if m.restant <= 0 { m.mode = 0; break }
                }
                musG[j] += Double(p[2 * m.pos]) * gg / 32767
                musD[j] += Double(p[2 * m.pos + 1]) * gg / 32767
                m.pos += 1
                if m.pos >= n { m.pos = 0 }
            }
            if m.mode == 0 { m.tampon = nil }
            musique[k] = m
        }

        // 3. réverbération, sortie, lowpass 8500 Hz, compresseur, puis musique
        for j in 0..<nb {
            alt = -alt
            let (rg, rd) = rev.traiter(envoiBus[j] + alt)
            gainSortie = cibleSortie + (gainSortie - cibleSortie) * coefSortie
            let d = sec[j]
            var l = (d + rg * 0.42) * gainSortie + alt
            var r = (d + rd * 0.42) * gainSortie + alt
            l = douxG.traiter(l)
            r = douxD.traiter(r)
            let gc = comp.gain(Swift.max(Swift.abs(l), Swift.abs(r)))
            gainMus = cibleMus + (gainMus - cibleMus) * coefMus
            l = l * gc + musG[j] * gainMus
            r = r * gc + musD[j] * gainMus
            o[2 * j] = Float(Swift.min(1, Swift.max(-1, l)))
            o[2 * j + 1] = Float(Swift.min(1, Swift.max(-1, r)))
        }
        echantillon += nb
    }
}

// MARK: - SFX (même rôle que l'objet SFX du JS)

public final class EffetsSonores {
    public var actif = true
    var dernier: [String: Double] = [:]
    var combo = 0
    var comboT = 0.0
    var moteur: MoteurAudio? = nil
    /// équivalent de ctx.state === 'running' : l'hôte fait tourner son moteur audio
    var enMarche = false
    // construction des voix d'un son (fil du jeu)
    var lot: [VoixSon] = []
    var fsLot = 44100.0
    var bruitLongLot = 44100
    var hasard = HasardSon(etat: 0x2545F4914F6CDD1D)

    init() { lot.reserveCapacity(64) }

    /// SFX.init() du JS (« init » est réservé en Swift) : rien à créer ici, l'hôte a appelé demarrerAudio
    public func initialiser() {
        if moteur != nil { enMarche = true }
    }

    /// retour au premier plan : l'hôte a relancé son moteur audio ; la musique repart en fondu
    public func reveil() {
        if moteur != nil { enMarche = true }
        MUSIQUE.relancer()
    }

    /// passage en arrière-plan / interruption : plus de nouveaux sons jusqu'au réveil
    public func suspendre() {
        enMarche = false
    }

    /// le son ne repart pas : on vide tout (voix, réverbération, musique) ; la musique repartira en fondu
    public func recreer() {
        moteur?.demanderRemiseAZero()
        MUSIQUE.relancer()
    }

    public func regler(_ actif: Bool) {
        self.actif = actif
        moteur?.reglerSortie(actif ? 0.6 : 0)
    }

    public func jouer(_ nom: String, _ force: Double = 1) {
        vibrer(nom)
        guard let m = moteur, actif, enMarche else { return }
        let now = ProcessInfo.processInfo.systemUptime * 1000   // performance.now()
        let ecart: Double
        switch nom {
        case "lancer": ecart = 55
        case "touche": ecart = 40
        case "ame": ecart = 30
        case "tirE": ecart = 70
        case "os": ecart = 70
        case "orbite": ecart = 60
        case "apparition": ecart = 60
        case "foudre": ecart = 90
        case "explosion": ecart = 70
        case "esquive": ecart = 80
        case "arbalete", "orbeTir": ecart = 90
        case "faux", "bulles", "eau", "ronce", "racines", "vise", "poing", "soinEnnemi": ecart = 120
        case "onde", "note", "spore", "toile", "corbeau", "loup", "lameLune", "rayon", "danse": ecart = 140
        default: ecart = 0
        }
        if ecart > 0, let d = dernier[nom], now - d < ecart { return }
        dernier[nom] = now
        let base = m.tempsCourant()
        lot.removeAll(keepingCapacity: true)
        fsLot = m.fs; bruitLongLot = m.bruitLong
        composer(nom, force, now)
        if !lot.isEmpty { m.envoyer(lot, base: base) }
    }

    // ---- briques (mêmes paramètres que le JS ; t est relatif à ctx.currentTime)

    private func alea() -> Double { hasard.suivant() }

    /// enveloppe() du JS : 0,0001 → pic en a, puis → 0,0001 en d (rampes exponentielles)
    private func enveloppe(_ w: inout VoixSon, _ a: Double, _ pic0: Double, _ d: Double) {
        let pic = Swift.max(pic0, 0.0002)
        let nA = Swift.max(1, Int((a * fsLot).rounded()))
        let nD = Swift.max(1, Int((d * fsLot).rounded()))
        w.g = 0.0001
        w.nA = nA
        w.gPas1 = Foundation.pow(pic / 0.0001, 1 / Double(nA))
        w.nAD = nA + nD
        w.gPas2 = Foundation.pow(0.0001 / pic, 1 / Double(nD))
    }

    private func ton(_ type: String, _ f0: Double, _ f1: Double?, _ t: Double, _ dur: Double, _ vol: Double,
                     _ envoi: Double = 0.2, _ a: Double = 0.004, lfo: Double = 0, profondeur: Double = 0) {
        var w = VoixSon()
        w.bruit = false
        w.forme = typeOnde(type)
        w.t = t
        w.f = f0
        if let f1 = f1, f1 != f0, f1 > 0, f0 > 0 {
            let nR = Swift.max(1, Int(((a + dur) * fsLot).rounded()))
            w.nRampeF = nR
            w.fPas = Foundation.pow(f1 / f0, 1 / Double(nR))
        }
        enveloppe(&w, a, vol, dur)
        w.envoi = envoi
        w.nFin = Int(((a + dur + 0.05) * fsLot).rounded())
        if profondeur != 0 { w.lfoProf = profondeur; w.lfoPas = lfo / fsLot }
        lot.append(w)
    }

    private func souffle(_ t: Double, _ dur: Double, _ vol: Double, _ ftype: String, _ f0: Double, _ f1: Double?,
                         _ q: Double = 1, _ envoi: Double = 0.15, _ a: Double = 0.002) {
        var w = VoixSon()
        w.bruit = true
        w.t = t
        w.ftype = typeFiltre(ftype)
        w.qf = facteurQ(w.ftype, q)
        w.f = f0
        if let f1 = f1, f1 > 0, f0 > 0 {
            let nR = Swift.max(1, Int(((a + dur) * fsLot).rounded()))
            w.nRampeF = nR
            w.fPas = Foundation.pow(f1 / f0, 1 / Double(nR))
        }
        enveloppe(&w, a, vol, dur)
        w.envoi = envoi
        // s.start(t, Math.random() * 0.6, dur + a + 0.05) : le tampon de bruit ne dure qu'une seconde et ne boucle pas
        w.bruitPos = Swift.min(bruitLongLot - 1, Int(alea() * 0.6 * fsLot))
        w.nFin = Swift.min(Int(((dur + a + 0.05) * fsLot).rounded()), bruitLongLot - w.bruitPos)
        lot.append(w)
    }

    static let partielsCloche: [(Double, Double)] = [(1, 1), (2, 0.32), (2.76, 0.16), (5.4, 0.05)]

    private func cloche(_ f: Double, _ t: Double, _ dur: Double, _ vol: Double, _ envoi: Double = 0.45,
                        _ partiels: [(Double, Double)] = EffetsSonores.partielsCloche) {
        for (m, v) in partiels { ton("sine", f * m, nil, t, dur / m.squareRoot(), vol * v, envoi, 0.003) }
    }

    /// le switch de jouer() du JS ; remplit `lot`
    func composer(_ nom: String, _ force: Double, _ now: Double) {
        let t = 0.004
        func v() -> Double { 1 + (alea() - 0.5) * 0.12 }
        switch nom {
        case "lancer":
            souffle(t, 0.075, 0.07, "bandpass", 3200 * v(), 1100, 1.4, 0.06)
            ton("triangle", 1700 * v(), 1000, t, 0.03, 0.018, 0.05)
        case "touche":
            ton("triangle", 250 * v(), 115, t, 0.08, 0.13 * force, 0.08)
            souffle(t, 0.03, 0.05 * force, "highpass", 3200, nil, 0.7, 0.04)
        case "orbite":
            ton("triangle", 520 * v(), 300, t, 0.05, 0.06, 0.15)
            ton("sine", 2093 * v(), nil, t, 0.12, 0.015, 0.4)
        case "crit":
            ton("triangle", 230 * v(), 100, t, 0.09, 0.15, 0.08)
            cloche(1568 * v(), t, 0.45, 0.045, 0.5)
        case "mortSquelette":
            for i in 0..<6 {
                let di = Double(i)
                let tt = t + di * (0.028 + alea() * 0.025)
                souffle(tt, 0.03, 0.09 * (1 - di * 0.13), "bandpass", 1900 + alea() * 1600, nil, 9, 0.25)
            }
            ton("sine", 150, 60, t, 0.13, 0.12, 0.1)
        case "mortChauve":
            ton("sine", 1750 * v(), 2700, t, 0.06, 0.04, 0.4)
            ton("sine", 2600 * v(), 1300, t + 0.06, 0.1, 0.035, 0.4)
            souffle(t, 0.12, 0.02, "bandpass", 1500, 600, 2, 0.3)
        case "mortFantome":
            // LFO à 7 Hz, ±18 Hz sur la fréquence de l'oscillateur
            ton("sine", 640 * v(), 260, t, 0.7, 0.05, 0.75, 0.04, lfo: 7, profondeur: 18)
            souffle(t, 0.6, 0.015, "bandpass", 900, 400, 3, 0.7, 0.05)
        case "mortChevalier":
            let p: [(Double, Double)] = [(330, 1), (831, 0.5), (1290, 0.32), (1960, 0.18)]
            for (f, vv) in p { ton("sine", f * v(), nil, t, 0.8, 0.055 * vv, 0.45) }
            souffle(t, 0.05, 0.07, "highpass", 2000, nil, 0.7, 0.2)
            ton("sine", 120, 50, t, 0.2, 0.12, 0.1)
        case "ame":
            let gamme: [Double] = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28]
            if now - comboT > 450 { combo = 0 }
            let f = 880 * Foundation.pow(2, gamme[Swift.min(combo, gamme.count - 1)] / 12)
            combo += 1; comboT = now
            ton("sine", f, nil, t, 0.2, 0.045, 0.35, 0.003)
            ton("triangle", f * 2, nil, t, 0.07, 0.01, 0.3, 0.003)
        case "niveau":
            let notes: [Double] = [523.25, 659.25, 783.99, 1046.5, 1318.5]
            for (i, f) in notes.enumerated() { cloche(f, t + Double(i) * 0.085, 1.5, 0.06, 0.55) }
            souffle(t, 0.9, 0.012, "highpass", 5000, nil, 0.7, 0.6, 0.3)
        case "choix":
            cloche(783.99, t, 0.9, 0.06, 0.5)
            cloche(1046.5, t + 0.09, 1.3, 0.07, 0.5)
        case "ui":
            ton("sine", 1250, 950, t, 0.04, 0.035, 0.08)
        case "porte":
            cloche(98, t, 2.8, 0.09, 0.55, [(1, 1), (2, 0.5), (2.4, 0.3), (3, 0.2), (4.5, 0.08)])
            souffle(t + 0.05, 0.9, 0.02, "bandpass", 500, 3500, 2, 0.6, 0.3)
        case "salle":
            souffle(t, 0.4, 0.045, "lowpass", 300, 2600, 0.7, 0.35, 0.14)
        case "blesse":
            ton("sine", 115, 45, t, 0.2, 0.28, 0.05)
            souffle(t, 0.09, 0.1, "lowpass", 1400, 300, 0.7, 0.05)
        case "tirE":
            ton("triangle", 560 * v(), 270, t, 0.1, 0.028, 0.25)
        case "os":
            souffle(t, 0.05, 0.05, "bandpass", 950 * v(), nil, 4, 0.12)
        case "charge":
            souffle(t, 0.28, 0.045, "lowpass", 400, 2600, 0.8, 0.15, 0.06)
        case "apparition":
            ton("sine", 220 * v(), 440, t, 0.45, 0.018, 0.6, 0.15)
        case "boss":
            cloche(73.4, t, 4.5, 0.15, 0.65, [(0.5, 0.6), (1, 1), (1.19, 0.5), (1.5, 0.4), (2, 0.3), (2.74, 0.15), (3.8, 0.06)])
            cloche(73.4, t + 1.6, 4, 0.11, 0.65, [(0.5, 0.6), (1, 1), (1.19, 0.5), (1.5, 0.4), (2, 0.3)])
        case "bossMort":
            cloche(65.4, t, 4.5, 0.15, 0.65, [(0.5, 0.6), (1, 1), (1.5, 0.4), (2, 0.3), (3, 0.12)])
            let notes: [Double] = [1318.5, 1046.5, 783.99, 659.25, 523.25]
            for (i, f) in notes.enumerated() { cloche(f, t + 0.4 + Double(i) * 0.1, 1.4, 0.045, 0.6) }
        case "soin":
            let notes: [Double] = [659.25, 880, 1174.66]
            for (i, f) in notes.enumerated() { ton("sine", f, nil, t + Double(i) * 0.07, 0.55, 0.045, 0.6, 0.02) }
        case "mortJoueur":
            let notes: [Double] = [392, 329.63, 261.63, 196]
            for (i, f) in notes.enumerated() { cloche(f, t + Double(i) * 0.24, 2, 0.075, 0.65) }
            ton("sine", 80, 40, t, 0.6, 0.2, 0.2)
        case "foudre":
            souffle(t, 0.14, 0.07, "highpass", 2600, nil, 0.7, 0.25)
            ton("square", 1500 * v(), 220, t, 0.09, 0.018, 0.25)
        case "explosion":
            souffle(t, 0.4, 0.11, "lowpass", 1000, 110, 0.8, 0.3, 0.004)
            ton("sine", 95 * v(), 38, t, 0.3, 0.16, 0.15)
        case "bouclier":
            cloche(660 * v(), t, 0.7, 0.06, 0.5)
            souffle(t, 0.12, 0.04, "bandpass", 2600, 900, 2, 0.3)
        case "esquive":
            souffle(t, 0.13, 0.05, "bandpass", 1600, 4200, 1.5, 0.15)
        case "rire":
            // rire grave du comte : « ha... ha... ha » qui descend, dans la réverbération
            let decal: [Double] = [0, 0.2, 0.42, 0.66]
            for (i, d) in decal.enumerated() {
                let di = Double(i)
                ton("sawtooth", 190 - di * 18, 140 - di * 15, t + d, 0.16, 0.05, 0.7, 0.02)
                souffle(t + d, 0.14, 0.05, "bandpass", 700 - di * 60, nil, 3, 0.6)
            }
            cloche(55, t, 3, 0.1, 0.7, [(1, 1), (2, 0.4), (3, 0.15)])
        case "nuee":
            for i in 0..<10 { souffle(t + Double(i) * 0.035, 0.05, 0.05, "bandpass", 1800 + alea() * 1600, nil, 2, 0.2) }
            ton("sine", 300, 900, t, 0.35, 0.03, 0.4)
        case "sang":
            souffle(t, 0.22, 0.12, "lowpass", 2600, 300, 1, 0.3)
            ton("square", 220 * v(), 60, t, 0.12, 0.05, 0.2)
        case "transfo":
            cloche(49, t, 5, 0.17, 0.8, [(0.5, 0.7), (1, 1), (1.19, 0.6), (1.5, 0.4), (2, 0.3)])
            souffle(t, 1.6, 0.08, "lowpass", 200, 3000, 1, 0.6, 0.6)
        // ---- grande mise à jour : armes et lune
        case "arbalete":
            ton("triangle", 180 * v(), 70, t, 0.07, 0.12, 0.08)
            souffle(t, 0.05, 0.09, "highpass", 2200, nil, 0.8, 0.08)
            souffle(t + 0.03, 0.16, 0.05, "bandpass", 1500 * v(), 500, 1.6, 0.12)
        case "faux":
            souffle(t, 0.19, 0.085, "bandpass", 700 * v(), 3400, 1.1, 0.12, 0.05)
            ton("sine", 1480 * v(), 1240, t + 0.05, 0.14, 0.014, 0.35)
        case "orbeTir":
            ton("sine", 740 * v(), 990, t, 0.16, 0.04, 0.45, 0.02)
            ton("triangle", 1480 * v(), 1980, t, 0.08, 0.01, 0.4, 0.01)
        case "lunePrete":
            for (i, f) in [659.25, 987.77, 1318.5].enumerated() { cloche(f, t + Double(i) * 0.07, 1.4, 0.055, 0.65) }
        case "pouvoir":
            souffle(t, 0.7, 0.1, "lowpass", 300, 5200, 0.8, 0.5, 0.16)
            ton("sine", 55, 110, t, 0.7, 0.2, 0.2, 0.05)
            for (i, f) in [392.0, 587.33, 783.99, 1174.66].enumerated() { cloche(f, t + 0.12 + Double(i) * 0.03, 2, 0.05, 0.7) }
        case "souffle":
            souffle(t, 1, 0.09, "lowpass", 200, 3800, 0.8, 0.6, 0.35)
            for (i, f) in [261.63, 392.0, 523.25, 783.99].enumerated() { cloche(f, t + 0.25 + Double(i) * 0.06, 2.2, 0.06, 0.65) }
        case "achat":
            for i in 0..<4 { ton("square", 1900 + Double(i) * 260 + alea() * 120, nil, t + Double(i) * 0.045, 0.05, 0.012, 0.3) }
            cloche(1174.66, t + 0.16, 0.9, 0.05, 0.5)
        case "coffre":
            souffle(t, 0.12, 0.07, "bandpass", 420, 260, 5, 0.2)
            for (i, f) in [523.25, 659.25, 783.99, 1046.5].enumerated() { cloche(f, t + 0.12 + Double(i) * 0.06, 1.3, 0.05, 0.55) }
        case "pacte":
            cloche(82.4, t, 3, 0.12, 0.7, [(1, 1), (1.19, 0.5), (1.5, 0.35), (2, 0.25)])
            souffle(t, 0.9, 0.035, "bandpass", 1400, 380, 3, 0.7, 0.2)
        case "serment":
            for (i, f) in [783.99, 987.77, 1174.66, 1567.98].enumerated() { cloche(f, t + Double(i) * 0.09, 1.8, 0.05, 0.6) }
        // ---- ennemis des nouveaux mondes
        case "loup":
            ton("sawtooth", 92 * v(), 70, t, 0.34, 0.045, 0.2, 0.05, lfo: 27, profondeur: 16)
            souffle(t, 0.3, 0.03, "bandpass", 420, 300, 2, 0.2, 0.06)
        case "mortLoup":
            ton("triangle", 520 * v(), 210, t, 0.3, 0.06, 0.45, 0.02)
            ton("sine", 140, 60, t, 0.16, 0.1, 0.1)
        case "corbeau":
            for i in 0..<2 { ton("sawtooth", 780 * v(), 520, t + Double(i) * 0.12, 0.09, 0.022, 0.35, 0.008, lfo: 62, profondeur: 90) }
            souffle(t, 0.2, 0.025, "bandpass", 1700, 1100, 2.5, 0.3)
        case "soinEnnemi":
            ton("sine", 440 * v(), 660, t, 0.32, 0.028, 0.6, 0.06)
        case "toile":
            souffle(t, 0.13, 0.05, "bandpass", 2600 * v(), 900, 3, 0.2, 0.01)
            ton("triangle", 900, 300, t, 0.1, 0.015, 0.2)
        case "racines":
            for i in 0..<5 { souffle(t + Double(i) * 0.05, 0.05, 0.05, "bandpass", 260 + alea() * 300, nil, 6, 0.15) }
            ton("sine", 70, 48, t, 0.4, 0.09, 0.1, 0.1)
        case "ronce":
            souffle(t, 0.09, 0.09, "bandpass", 1300 * v(), 3800, 2, 0.15)
            ton("triangle", 210 * v(), 90, t, 0.1, 0.09, 0.1)
        case "spore":
            souffle(t, 0.35, 0.05, "lowpass", 900 * v(), 260, 1, 0.3, 0.05)
            ton("sine", 210, 130, t, 0.2, 0.05, 0.2)
        case "note":
            let g: [Double] = [523.25, 622.25, 783.99, 932.33]
            let f = g[Swift.min(3, Int(alea() * 4))]
            ton("triangle", f, nil, t, 0.32, 0.03, 0.55, 0.006); ton("sine", f * 2, nil, t, 0.2, 0.012, 0.55, 0.006)
        case "danse":
            souffle(t, 0.42, 0.03, "bandpass", 900, 2600, 1.4, 0.4, 0.14)
            for i in 0..<3 { ton("sine", [987.77, 1174.66, 1479.98][i], nil, t + Double(i) * 0.06, 0.2, 0.014, 0.6) }
        case "onde":
            ton("sine", 330 * v(), 520, t, 0.5, 0.05, 0.7, 0.05, lfo: 6, profondeur: 12)
            souffle(t, 0.4, 0.03, "bandpass", 700, 2200, 2, 0.5, 0.06)
        case "bulles":
            for i in 0..<5 { let f = 380 + alea() * 420; ton("sine", f, f * 1.7, t + Double(i) * 0.055, 0.05, 0.03, 0.3) }
        case "eau":
            souffle(t, 0.32, 0.07, "lowpass", 2400, 380, 0.9, 0.35, 0.01)
            ton("sine", 260 * v(), 620, t + 0.03, 0.08, 0.035, 0.35)
        case "vise":
            ton("sine", 1320, 1760, t, 0.24, 0.02, 0.35, 0.06)
        case "rayon":
            ton("sawtooth", 210 * v(), 160, t, 0.5, 0.045, 0.35, 0.01, lfo: 34, profondeur: 24)
            souffle(t, 0.5, 0.05, "highpass", 2600, nil, 0.8, 0.3, 0.01)
        case "poing":
            ton("sine", 82, 34, t, 0.36, 0.26, 0.15)
            souffle(t, 0.2, 0.1, "lowpass", 900, 140, 0.8, 0.2)
        // ---- boss des nouveaux mondes
        case "dame":
            cloche(110, t, 3.4, 0.11, 0.7, [(1, 1), (1.19, 0.6), (1.5, 0.35), (2.4, 0.15)])
            for i in 0..<9 { souffle(t + Double(i) * 0.06, 0.05, 0.05, "bandpass", 300 + alea() * 900, nil, 6, 0.3) }
        case "diva":
            for (i, f) in [440.0, 554.37, 659.25, 880].enumerated() { ton("triangle", f, f * 1.01, t + Double(i) * 0.14, 0.6, 0.045, 0.85, 0.05, lfo: 5.6, profondeur: f * 0.012) }
        case "luneBoss":
            cloche(55, t, 5, 0.17, 0.8, [(0.5, 0.7), (1, 1), (1.33, 0.5), (1.5, 0.4), (2, 0.3)])
            ton("sine", 1318.5, 1244.5, t + 0.2, 1.6, 0.03, 0.9, 0.3, lfo: 4, profondeur: 14)
            souffle(t, 1.4, 0.06, "lowpass", 260, 2600, 1, 0.6, 0.5)
        case "lameLune":
            souffle(t, 0.22, 0.05, "bandpass", 1200 * v(), 4200, 1.6, 0.35, 0.03)
            ton("sine", 1760 * v(), 1320, t, 0.2, 0.014, 0.5)
        case "victoire":
            let notes: [Double] = [523.25, 659.25, 783.99, 1046.5, 783.99, 1046.5, 1318.5]
            for (i, f) in notes.enumerated() { cloche(f, t + Double(i) * 0.13, 1.8, 0.06, 0.55) }
        default:
            break
        }
    }
}

public let SFX = EffetsSonores()

// MARK: - API de l'hôte

/// À appeler avant de démarrer le moteur audio de l'hôte (et à chaque changement de fréquence d'échantillonnage).
/// Ne pas l'appeler pendant que le fil audio tourne si la fréquence change (le moteur est alors remplacé).
public func demarrerAudio(frequence: Double) {
    if let m = SFX.moteur, m.fs == frequence { SFX.enMarche = true; return }
    SFX.moteur = MoteurAudio(frequence: frequence, gainSortie: SFX.actif ? 0.6 : 0)
    SFX.enMarche = true
    MUSIQUE.adapter(frequence)
}

/// Appelée par le fil audio de l'hôte : `images` images stéréo entrelacées (2 × images flottants), entre −1 et 1.
/// Le temps audio (ctx.currentTime) avance avec les échantillons produits.
public func remplirAudio(_ sortie: UnsafeMutablePointer<Float>, images: Int) {
    guard let m = SFX.moteur else {
        for i in 0..<(images * 2) { sortie[i] = 0 }
        return
    }
    m.rendre(sortie, images: images)
}

/// Tests : joue un son seul dans un moteur neuf (sans vibration ni musique) et renvoie le PCM stéréo entrelacé.
public func rendreHorsLigne(_ nom: String, secondes: Double, frequence: Double = 44100) -> [Float] {
    let m = MoteurAudio(frequence: frequence, gainSortie: 0.6)
    let e = EffetsSonores()
    e.fsLot = frequence; e.bruitLongLot = m.bruitLong
    e.composer(nom, 1, 0)
    m.envoyer(e.lot, base: 0)
    let n = Swift.max(0, Int(secondes * frequence))
    var r = [Float](repeating: 0, count: n * 2)
    if n > 0 {
        r.withUnsafeMutableBufferPointer { p in m.rendre(p.baseAddress!, images: n) }
    }
    return r
}

/// Écrit un WAV 16 bits stéréo (échantillons entrelacés).
@discardableResult
public func ecrireWAV(_ echantillons: [Float], frequence: Double, chemin: String) -> Bool {
    let canaux = 2
    let n = echantillons.count
    let fs = UInt32(frequence.rounded())
    var d = Data(capacity: 44 + n * 2)
    func ajouter32(_ v: UInt32) { var x = v.littleEndian; withUnsafeBytes(of: &x) { d.append(contentsOf: $0) } }
    func ajouter16(_ v: UInt16) { var x = v.littleEndian; withUnsafeBytes(of: &x) { d.append(contentsOf: $0) } }
    d.append(contentsOf: Array("RIFF".utf8))
    ajouter32(UInt32(36 + n * 2))
    d.append(contentsOf: Array("WAVE".utf8))
    d.append(contentsOf: Array("fmt ".utf8))
    ajouter32(16)
    ajouter16(1)                              // PCM
    ajouter16(UInt16(canaux))
    ajouter32(fs)
    ajouter32(fs * UInt32(canaux * 2))
    ajouter16(UInt16(canaux * 2))
    ajouter16(16)
    d.append(contentsOf: Array("data".utf8))
    ajouter32(UInt32(n * 2))
    for e in echantillons {
        let v = Int16((Swift.min(1, Swift.max(-1, e)) * 32767).rounded())
        ajouter16(UInt16(bitPattern: v))
    }
    do { try d.write(to: URL(fileURLWithPath: chemin)); return true } catch { return false }
}
