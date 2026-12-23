import CFenetre
import Foundation
import LunacryptMoteur

/// Charge les musiques demandées par le moteur, en arrière-plan : fichiers « musique/<nom>.wav » à côté du programme.
final class Musiques {
    private let decodage = DispatchQueue(label: "lunacrypt.musique", qos: .utility)
    private let dossier = dossierProgramme + "\\musique\\"
    /// une ligne par piste chargée ou absente (essais) ; appelé depuis le fil de décodage
    var journal: ((String) -> Void)?

    func chargerDemandees() {
        for nom in MUSIQUE.aCharger() {
            decodage.async { [dossier, journal] in
                let t = cf_temps()
                guard let d = FileManager.default.contents(atPath: dossier + nom + ".wav"), let s = decoderWav(d) else {
                    MUSIQUE.absente(nom)
                    journal?("musique \(nom) : absente ou illisible")
                    return
                }
                chargerMusique(nom, echantillons: s.echantillons, frequence: s.frequence)
                if let journal = journal {
                    let ms = Int((cf_temps() - t) * 1000), crete = s.echantillons.reduce(Float(0)) { max($0, abs($1)) }
                    journal("musique \(nom) : \(s.echantillons.count / 2) images à \(Int(s.frequence)) Hz, prête en \(ms) ms, crête \(crete)")
                }
            }
        }
    }
    func finir() { decodage.sync {} }
}

/// WAV en IMA ADPCM (4 bits par échantillon) ou PCM 16 bits, mono ou stéréo -> stéréo entrelacée. nil si le fichier est invalide.
func decoderWav(_ d: Data) -> (echantillons: [Float], frequence: Double)? {
    d.withUnsafeBytes { (o: UnsafeRawBufferPointer) in
        func u16(_ i: Int) -> Int { Int(o[i]) | Int(o[i + 1]) << 8 }
        func u32(_ i: Int) -> Int { u16(i) | u16(i + 2) << 16 }
        func nom(_ i: Int, _ s: StaticString) -> Bool { (0..<4).allSatisfy { o[i + $0] == s.utf8Start[$0] } }
        guard o.count > 12, nom(0, "RIFF"), nom(8, "WAVE") else { return nil }
        var format = 0, canaux = 0, frequence = 0, bloc = 0, total: Int? = nil, debut = 0, fin = 0
        var i = 12
        while i + 8 <= o.count {
            let n = u32(i + 4), corps = i + 8
            if nom(i, "data") { debut = corps; fin = min(o.count, corps + n); break }
            guard corps + n <= o.count else { return nil }
            if nom(i, "fmt "), n >= 16 { format = u16(corps); canaux = u16(corps + 2); frequence = u32(corps + 4); bloc = u16(corps + 12) }
            if nom(i, "fact"), n >= 4 { total = u32(corps) }   // nombre exact d'images : la boucle reste parfaite
            i = corps + n + (n & 1)
        }
        guard debut > 0, frequence > 0, canaux == 1 || canaux == 2 else { return nil }

        if format == 1 {
            let images = (fin - debut) / (2 * canaux)
            let s = [Float](unsafeUninitializedCapacity: images * 2) { b, n in
                for k in 0..<images {
                    for c in 0..<2 {
                        let v = Int16(truncatingIfNeeded: u16(debut + (k * canaux + min(c, canaux - 1)) * 2))
                        b[2 * k + c] = Float(v) / 32768
                    }
                }
                n = images * 2
            }
            return (s, Double(frequence))
        }

        guard format == 0x11, bloc > 4 * canaux, bloc % (4 * canaux) == 0 else { return nil }
        let parBloc = (bloc - 4 * canaux) * 2 / canaux + 1, blocs = (fin - debut) / bloc
        let images = min(blocs * parBloc, total ?? .max)
        guard images > 0 else { return nil }
        let s = [Float](unsafeUninitializedCapacity: images * 2) { b, n in
            b.initialize(repeating: 0)
            for q in 0..<blocs {
                let base = debut + q * bloc
                for c in 0..<canaux {
                    // en-tête : premier échantillon et position dans la table des pas, puis groupes de 4 octets par canal
                    var valeur = Int(Int16(truncatingIfNeeded: u16(base + 4 * c))), pas = min(88, Int(o[base + 4 * c + 2]))
                    var k = q * parBloc
                    func ecrire() {
                        if k < images {
                            b[2 * k + c] = Float(valeur) / 32768
                            if canaux == 1 { b[2 * k + 1] = b[2 * k] }
                        }
                        k += 1
                    }
                    ecrire()
                    for m in 0..<(parBloc - 1) {
                        let octet = o[base + 4 * canaux + (m / 8) * 4 * canaux + 4 * c + (m % 8) / 2]
                        let code = Int(m & 1 == 0 ? octet & 15 : octet >> 4)
                        let p = PAS_IMA[pas]
                        var ecart = p >> 3
                        if code & 1 != 0 { ecart += p >> 2 }
                        if code & 2 != 0 { ecart += p >> 1 }
                        if code & 4 != 0 { ecart += p }
                        valeur = max(-32768, min(32767, code & 8 != 0 ? valeur - ecart : valeur + ecart))
                        pas = max(0, min(88, pas + (code & 4 != 0 ? ((code & 3) + 1) * 2 : -1)))
                        ecrire()
                    }
                }
            }
            n = images * 2
        }
        return (s, Double(frequence))
    }
}

private let PAS_IMA: [Int] = [
    7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31, 34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118,
    130, 143, 157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658, 724, 796, 876, 963, 1060,
    1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024, 3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132,
    7845, 8630, 9493, 10442, 11487, 12635, 13899, 15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767,
]
