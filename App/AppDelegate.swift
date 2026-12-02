import UIKit
import WebKit
import GameKit

// Lunacrypt : le jeu (dossier « jeu », HTML5) affiché en plein écran dans une vue web, sans connexion.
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

final class JeuViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler, GKGameCenterControllerDelegate {
    static let fond = UIColor(red: 7 / 255, green: 5 / 255, blue: 12 / 255, alpha: 1)
    // classement de la Nuit du jour (à créer dans App Store Connect, classement quotidien, score le plus haut en tête)
    static let classementNuit = "lunacrypt.nuit"
    private var web: WKWebView!
    private var gameCenterPret = false
    private let vibreLeger = UIImpactFeedbackGenerator(style: .light)
    private let vibreMoyen = UIImpactFeedbackGenerator(style: .medium)
    private let vibreFort = UIImpactFeedbackGenerator(style: .heavy)
    private let vibreFin = UINotificationFeedbackGenerator()

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    override func loadView() {
        let conf = WKWebViewConfiguration()
        conf.allowsInlineMediaPlayback = true
        conf.mediaTypesRequiringUserActionForPlayback = []
        conf.websiteDataStore = .default()
        // la musique est lue depuis les fichiers du jeu (fetch / XMLHttpRequest sur file://)
        conf.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        // le jeu demande la feuille de partage d'iOS (résultat de la Nuit du jour)
        conf.userContentController.add(self, name: "partager")
        // vibrations et Game Center demandés par le jeu
        conf.userContentController.add(self, name: "natif")
        web = WKWebView(frame: .zero, configuration: conf)
        web.isOpaque = false
        web.backgroundColor = Self.fond
        web.scrollView.backgroundColor = Self.fond
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsLinkPreview = false
        web.navigationDelegate = self
        view = web
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let page = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "jeu") else { return }
        web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        connecterGameCenter()
        NotificationCenter.default.addObserver(self, selector: #selector(revenu),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    // l'app revient au premier plan : le jeu relance le son et la musique
    @objc private func revenu() {
        web?.evaluateJavaScript("window.reveilAudio && window.reveilAudio();", completionHandler: nil)
    }

    // Game Center : ne marche qu'avec une app signée par un compte développeur (TestFlight, App Store).
    // En sideload, la connexion échoue sans rien afficher et le jeu cache le bouton du classement.
    private func connecterGameCenter() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] ecran, _ in
            guard let self = self else { return }
            if let ecran = ecran { self.present(ecran, animated: true); return }
            self.gameCenterPret = GKLocalPlayer.local.isAuthenticated
            self.envoyerEtatGameCenter()
        }
    }

    private func envoyerEtatGameCenter() {
        web?.evaluateJavaScript("window.gameCenterPret=\(gameCenterPret ? "true" : "false");", completionHandler: nil)
    }

    private func envoyerScore(_ valeur: Int) {
        guard gameCenterPret else { return }
        GKLeaderboard.submitScore(valeur, context: 0, player: GKLocalPlayer.local,
                                  leaderboardIDs: [Self.classementNuit]) { _ in }
    }

    private func montrerClassement() {
        guard gameCenterPret else { return }
        let ecran = GKGameCenterViewController(leaderboardID: Self.classementNuit, playerScope: .global, timeScope: .today)
        ecran.gameCenterDelegate = self
        present(ecran, animated: true)
    }

    func gameCenterViewControllerDidFinish(_ gameCenterViewController: GKGameCenterViewController) {
        gameCenterViewController.dismiss(animated: true)
    }

    private func vibrer(_ type: String) {
        switch type {
        case "leger": vibreLeger.impactOccurred()
        case "moyen": vibreMoyen.impactOccurred()
        case "fort": vibreFort.impactOccurred()
        case "succes": vibreFin.notificationOccurred(.success)
        case "echec": vibreFin.notificationOccurred(.error)
        default: break
        }
    }

    // Zones masquées (encoche, Dynamic Island, barre d'accueil) : on les donne au jeu nous-mêmes,
    // car la vue web ne les signale pas toujours (ou trop tard) dans env(safe-area-inset-*).
    private func envoyerZoneSure() {
        guard web != nil else { return }
        let marges = view.window?.safeAreaInsets ?? view.safeAreaInsets
        let js = "window.zoneSure={top:\(marges.top),bottom:\(marges.bottom)};window.majZoneSure&&window.majZoneSure();"
        web.evaluateJavaScript(js, completionHandler: nil)
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        envoyerZoneSure()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        envoyerZoneSure()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        envoyerZoneSure()
        envoyerEtatGameCenter()
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "natif", let d = message.body as? [String: Any], let action = d["action"] as? String {
            switch action {
            case "vibrer": vibrer(d["type"] as? String ?? "")
            case "score": if let v = d["valeur"] as? NSNumber { envoyerScore(v.intValue) }
            case "classement": montrerClassement()
            default: break
            }
            return
        }
        guard message.name == "partager", let texte = message.body as? String else { return }
        let feuille = UIActivityViewController(activityItems: [texte], applicationActivities: nil)
        feuille.popoverPresentationController?.sourceView = view
        present(feuille, animated: true)
    }

    // Si le moteur web s'arrête (mémoire), on recharge le jeu au lieu d'afficher un écran noir.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()
    }
}
