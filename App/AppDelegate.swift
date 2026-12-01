import UIKit
import WebKit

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

final class JeuViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    static let fond = UIColor(red: 7 / 255, green: 5 / 255, blue: 12 / 255, alpha: 1)
    private var web: WKWebView!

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
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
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
