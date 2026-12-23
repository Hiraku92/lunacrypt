import UIKit
import AVFoundation
import GameKit
import WebKit
import LunacryptMoteur

// Lunacrypt natif : le moteur Swift (paquet LunacryptMoteur) dessine une image 160 × 340 environ,
// affichée en pixels nets ; cette couche ne s'occupe que de l'écran, du toucher, du son et des services d'iOS.
@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let fenetre = UIWindow(frame: UIScreen.main.bounds)
        fenetre.backgroundColor = JeuViewController.fond
        fenetre.rootViewController = JeuViewController()
        fenetre.makeKeyAndVisible()
        window = fenetre
        return true
    }
}

final class JeuViewController: UIViewController, Hote, GKGameCenterControllerDelegate {
    static let fond = UIColor(red: 7 / 255, green: 5 / 255, blue: 12 / 255, alpha: 1)
    static let cleSauvegarde = "lunacrypt-v1"
    static let classementNuit = "lunacrypt.nuit"

    private let image = CALayer()
    private var lien: CADisplayLink?
    private var tPrec: CFTimeInterval = 0
    private let espace = CGColorSpaceCreateDeviceRGB()
    private let audio = AVAudioEngine()
    private var tampon = [Float](repeating: 0, count: 8192)
    private var enChargement: Set<String> = []
    private let vibreLeger = UIImpactFeedbackGenerator(style: .light)
    private let vibreMoyen = UIImpactFeedbackGenerator(style: .medium)
    private let vibreFort = UIImpactFeedbackGenerator(style: .heavy)
    private let vibreFin = UINotificationFeedbackGenerator()
    private var migration: WKWebView?
    // démonstration automatique (tests dans le simulateur) : -demo
    private let enDemo = ProcessInfo.processInfo.arguments.contains("-demo")
    private var demoEtape = -1

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Self.fond
        view.isMultipleTouchEnabled = false
        image.magnificationFilter = .nearest
        image.minificationFilter = .nearest
        image.contentsGravity = .resize
        view.layer.addSublayer(image)

        hote = self
        demarrerMoteur()
        if lireSauvegarde() == nil && !enDemo { migrerAncienneSauvegarde() }
        demarrerSon()
        connecterGameCenter()

        let l = CADisplayLink(target: self, selector: #selector(imageSuivante(_:)))
        l.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
        l.add(to: .main, forMode: .common)
        lien = l

        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(arrierePlan), name: UIApplication.willResignActiveNotification, object: nil)
        nc.addObserver(self, selector: #selector(premierPlan), name: UIApplication.didBecomeActiveNotification, object: nil)
        nc.addObserver(self, selector: #selector(interruptionAudio(_:)), name: AVAudioSession.interruptionNotification, object: nil)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let s = view.window?.screen.scale ?? UIScreen.main.scale
        let marges = view.window?.safeAreaInsets ?? view.safeAreaInsets
        redimensionner(cw: Int((view.bounds.width * s).rounded()), ch: Int((view.bounds.height * s).rounded()),
                       st: Double(marges.top), sb: Double(marges.bottom), dpr: Double(s))
        // l'image logique (LW × LH) agrandie SC fois, en pixels réels
        CATransaction.begin(); CATransaction.setDisableActions(true)
        image.frame = CGRect(x: 0, y: 0, width: CGFloat(LW * SC) / s, height: CGFloat(LH * SC) / s)
        CATransaction.commit()
    }

    // ------------------------------------------------------------------ une image
    @objc private func imageSuivante(_ l: CADisplayLink) {
        let dt = tPrec == 0 ? 1.0 / 60 : min(0.1, l.targetTimestamp - tPrec)
        tPrec = l.targetTimestamp
        if enDemo { avancerDemo(dt) }
        let t = LunacryptMoteur.image(dt)
        chargerMusiqueDemandee()
        afficher(t)
    }

    private func afficher(_ t: Toile) {
        let w = t.width, h = t.height
        let donnees = Data(t.pixels) as CFData
        guard let fournisseur = CGDataProvider(data: donnees),
              let cg = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4, space: espace,
                               bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: fournisseur,
                               decode: nil, shouldInterpolate: false, intent: .defaultIntent) else { return }
        CATransaction.begin(); CATransaction.setDisableActions(true)
        image.contents = cg
        CATransaction.commit()
    }

    // ------------------------------------------------------------------ toucher (coordonnées de 0 à 1 sur l'image)
    private func position(_ t: UITouch) -> (Double, Double) {
        let p = t.location(in: view), f = image.frame
        return (Double((p.x - f.minX) / max(1, f.width)), Double((p.y - f.minY) / max(1, f.height)))
    }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first else { return }
        let (x, y) = position(t); toucherDebut(x, y, id: 1)
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let t = touches.first else { return }
        let (x, y) = position(t); toucherDeplace(x, y, id: 1)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { toucherFin(id: 1) }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { toucherFin(id: 1) }

    // ------------------------------------------------------------------ son : le moteur remplit les échantillons
    private func demarrerSon() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)   // se mélange à la musique en cours, suit le bouton silencieux
        try? AVAudioSession.sharedInstance().setActive(true)
        let frequence = audio.outputNode.outputFormat(forBus: 0).sampleRate > 0 ? audio.outputNode.outputFormat(forBus: 0).sampleRate : 48000
        demarrerAudio(frequence: frequence)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: frequence, channels: 2) else { return }
        let source = AVAudioSourceNode(format: format) { [unowned self] _, _, n, liste -> OSStatus in
            let images = Int(n)
            let abl = UnsafeMutableAudioBufferListPointer(liste)
            if images * 2 > self.tampon.count { return noErr }
            self.tampon.withUnsafeMutableBufferPointer { b in
                remplirAudio(b.baseAddress!, images: images)
                guard abl.count >= 2, let g = abl[0].mData?.assumingMemoryBound(to: Float.self),
                      let d = abl[1].mData?.assumingMemoryBound(to: Float.self) else { return }
                for i in 0..<images { g[i] = b[i * 2]; d[i] = b[i * 2 + 1] }
            }
            return noErr
        }
        audio.attach(source)
        audio.connect(source, to: audio.mainMixerNode, format: format)
        try? audio.start()
    }

    /// la musique est décodée par iOS (AAC), en arrière-plan, quand le moteur la demande
    private func chargerMusiqueDemandee() {
        for nom in MUSIQUE.aCharger() where !enChargement.contains(nom) {
            enChargement.insert(nom)
            DispatchQueue.global(qos: .userInitiated).async {
                guard let url = Bundle.main.url(forResource: nom, withExtension: "mp4", subdirectory: "musique")
                        ?? Bundle.main.url(forResource: nom, withExtension: "mp4"),
                      let f = try? AVAudioFile(forReading: url),
                      let buf = AVAudioPCMBuffer(pcmFormat: f.processingFormat, frameCapacity: AVAudioFrameCount(f.length)),
                      (try? f.read(into: buf)) != nil, let canaux = buf.floatChannelData else {
                    DispatchQueue.main.async { self.enChargement.remove(nom); MUSIQUE.absente(nom) }
                    return
                }
                let n = Int(buf.frameLength), nc = Int(buf.format.channelCount)
                var ech = [Float](repeating: 0, count: n * 2)
                for i in 0..<n { ech[i * 2] = canaux[0][i]; ech[i * 2 + 1] = canaux[nc > 1 ? 1 : 0][i] }
                let fq = buf.format.sampleRate
                chargerMusique(nom, echantillons: ech, frequence: fq)      // conversion ici, hors du fil d'affichage
                DispatchQueue.main.async { self.enChargement.remove(nom) }
            }
        }
    }

    @objc private func arrierePlan() { miseEnArrierePlan(); SFX.suspendre() }
    @objc private func premierPlan() {
        if !audio.isRunning { try? AVAudioSession.sharedInstance().setActive(true); try? audio.start() }
        retourPremierPlan()
        tPrec = 0
    }
    @objc private func interruptionAudio(_ n: Notification) {
        guard let v = n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt, AVAudioSession.InterruptionType(rawValue: v) == .ended else { return }
        try? AVAudioSession.sharedInstance().setActive(true); try? audio.start()
        retourPremierPlan()
    }

    // ------------------------------------------------------------------ Hote : ce que le moteur demande à iOS
    func lireSauvegarde() -> Data? { UserDefaults.standard.data(forKey: Self.cleSauvegarde) }
    func ecrireSauvegarde(_ d: Data) { if !enDemo { UserDefaults.standard.set(d, forKey: Self.cleSauvegarde) } }
    var langueSysteme: String { Locale.preferredLanguages.first ?? "fr" }
    var estApp: Bool { true }

    func natif(_ msg: [String: Any]) {
        switch msg["action"] as? String ?? "" {
        case "vibrer":
            switch msg["type"] as? String ?? "" {
            case "leger": vibreLeger.impactOccurred()
            case "moyen": vibreMoyen.impactOccurred()
            case "fort": vibreFort.impactOccurred()
            case "succes": vibreFin.notificationOccurred(.success)
            case "echec": vibreFin.notificationOccurred(.error)
            default: break
            }
        case "score":
            let v = (msg["valeur"] as? Int) ?? Int((msg["valeur"] as? Double) ?? 0)
            if GKLocalPlayer.local.isAuthenticated {
                GKLeaderboard.submitScore(v, context: 0, player: GKLocalPlayer.local, leaderboardIDs: [Self.classementNuit]) { _ in }
            }
        case "classement":
            guard GKLocalPlayer.local.isAuthenticated else { return }
            let ecran = GKGameCenterViewController(leaderboardID: Self.classementNuit, playerScope: .global, timeScope: .today)
            ecran.gameCenterDelegate = self
            present(ecran, animated: true)
        default: break
        }
    }

    func partager(_ texte: String) {
        let feuille = UIActivityViewController(activityItems: [texte], applicationActivities: nil)
        feuille.popoverPresentationController?.sourceView = view
        present(feuille, animated: true)
    }

    // Game Center : ne marche qu'avec une app signée par un compte développeur (TestFlight, App Store).
    private func connecterGameCenter() {
        if enDemo { return }
        GKLocalPlayer.local.authenticateHandler = { [weak self] ecran, _ in
            if let ecran = ecran { self?.present(ecran, animated: true); return }
            gameCenterPret = GKLocalPlayer.local.isAuthenticated
        }
    }
    func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) { gameCenterViewController.dismiss(animated: true) }

    // ------------------------------------------------------------------ reprise de la sauvegarde de la version web
    // L'ancienne app gardait la progression dans le stockage de sa vue web (localStorage, origine file://).
    private func migrerAncienneSauvegarde() {
        let w = WKWebView(frame: .zero)
        migration = w
        let html = "<!DOCTYPE html><html><body></body></html>"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("migration.html")
        try? html.write(to: url, atomically: true, encoding: .utf8)
        w.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            w.evaluateJavaScript("localStorage.getItem('lunacrypt-v1') || localStorage.getItem('sanglune-v1')") { r, _ in
                if let s = r as? String, let d = s.data(using: .utf8), self?.lireSauvegarde() == nil {
                    self?.ecrireSauvegarde(d)
                    demarrerMoteur()
                }
                self?.migration = nil
            }
        }
    }

    // ------------------------------------------------------------------ démonstration (simulateur)
    // Le script de test écrit le numéro d'étape voulu dans Documents/etape.txt ; l'app installe la scène
    // et répond dans Documents/pret.txt, puis le script prend la capture.
    private var demoLu = 0.0
    private func avancerDemo(_ dt: Double) {
        demoLu -= dt
        if demoLu > 0 { return }
        demoLu = 0.25
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        guard let txt = try? String(contentsOf: doc.appendingPathComponent("etape.txt"), encoding: .utf8),
              let n = Int(txt.trimmingCharacters(in: .whitespacesAndNewlines)), n != demoEtape, n >= 0, n < DEMO_ETAPES.count else { return }
        demoEtape = n
        demo(DEMO_ETAPES[n])
        print("DEMO " + DEMO_ETAPES[n])
        try? String(n).write(to: doc.appendingPathComponent("pret.txt"), atomically: true, encoding: .utf8)
    }
}
