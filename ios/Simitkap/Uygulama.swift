import AVFoundation
import GameKit
import UIKit
import WebKit

@main
final class Uygulama: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // telefon sessizdeyken ses cikmaz, calan muzik de kesilmez
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.rootViewController = OyunEkrani()
        w.makeKeyAndVisible()
        window = w
        return true
    }
}

/// Oyun dosyasini uygulamanin icinden verir; internetten sayfa yuklenmez.
final class Dosyalar: NSObject, WKURLSchemeHandler {
    func webView(_ v: WKWebView, start is: WKURLSchemeTask) {
        guard let u = `is`.request.url,
              let yer = Bundle.main.url(forResource: u.lastPathComponent, withExtension: nil, subdirectory: "oyun")
                ?? Bundle.main.url(forResource: u.lastPathComponent, withExtension: nil, subdirectory: "assets"),
              var veri = try? Data(contentsOf: yer) else {
            `is`.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        var tur = "font/ttf"
        if yer.pathExtension == "html" {
            tur = "text/html; charset=utf-8"
            // iPhone'da oyun centigin altina kadar uzansin
            if let m = String(data: veri, encoding: .utf8) {
                veri = Data(m.replacingOccurrences(of: "width=device-width", with: "viewport-fit=cover,width=device-width").utf8)
            }
        }
        let y = HTTPURLResponse(url: u, statusCode: 200, httpVersion: "HTTP/1.1",
                                headerFields: ["Content-Type": tur, "Content-Length": "\(veri.count)"])!
        `is`.didReceive(y)
        `is`.didReceive(veri)
        `is`.didFinish()
    }

    func webView(_ v: WKWebView, stop is: WKURLSchemeTask) {}
}

final class OyunEkrani: UIViewController, WKScriptMessageHandler, GKGameCenterControllerDelegate {
    // App Store Connect'te ayni adlarla acilacak listeler
    private let listeler = ["simitkap.haftalik", "simitkap.aylik"]
    private let agir = UIImpactFeedbackGenerator(style: .heavy)
    private let hafif = UIImpactFeedbackGenerator(style: .light)
    private let deneme = ProcessInfo.processInfo.arguments.contains("-deneme")
    private var web: WKWebView!

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .bottom }

    override func viewDidLoad() {
        super.viewDidLoad()
        UIApplication.shared.isIdleTimerDisabled = true
        let a = WKWebViewConfiguration()
        a.setURLSchemeHandler(Dosyalar(), forURLScheme: "oyun")
        a.mediaTypesRequiringUserActionForPlayback = []
        a.allowsInlineMediaPlayback = true
        let dil = String((Locale.preferredLanguages.first ?? "en").prefix(2))
        a.userContentController.addUserScript(WKUserScript(source: "window.DIL='\(dil)'", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        a.userContentController.add(self, name: "kopru")
        web = WKWebView(frame: view.bounds, configuration: a)
        web.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.isScrollEnabled = false
        web.isOpaque = false
        web.backgroundColor = UIColor(named: "Sari")
        view.backgroundColor = UIColor(named: "Sari")
        view.addSubview(web)
        web.load(URLRequest(url: URL(string: "oyun://simitkap/index.html")!))
        if !deneme { gameCenter() }
    }

    private func gameCenter() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] ekran, _ in
            if let ekran = ekran { self?.present(ekran, animated: true); return }
            let acik = GKLocalPlayer.local.isAuthenticated
            self?.web.evaluateJavaScript("window.GC=\(acik)")
        }
    }

    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        guard let g = m.body as? [String: Any], let t = g["t"] as? String else { return }
        switch t {
        case "titre":
            (g["v"] as? String == "agir" ? agir : hafif).impactOccurred()
        case "skor":
            guard GKLocalPlayer.local.isAuthenticated, let puan = g["v"] as? Int, puan > 0 else { return }
            GKLeaderboard.submitScore(puan, context: 0, player: GKLocalPlayer.local, leaderboardIDs: listeler) { _ in }
        case "sira":
            let e = GKGameCenterViewController(state: .leaderboards)
            e.gameCenterDelegate = self
            present(e, animated: true)
        case "gunluk":
            guard deneme, let y = g["v"] as? String else { return }
            print("SIMITKAP \(y)")
            fflush(stdout)
            if y.hasPrefix("hazir") { kendiKendineOyna() }
        default: break
        }
    }

    func gameCenterViewControllerDidFinish(_ e: GKGameCenterViewController) { e.dismiss(animated: true) }

    /// Yalniz buluttaki otomatik denemede calisir (-deneme ile acilinca).
    private func kendiKendineOyna() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.web.evaluateJavaScript("document.getElementById('play').click();setTimeout(()=>document.getElementById('c').dispatchEvent(new PointerEvent('pointerdown',{bubbles:true,cancelable:true})),800)")
        }
    }
}
