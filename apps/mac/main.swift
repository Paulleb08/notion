// Carnet pour macOS : une fenêtre qui affiche la page du carnet (Resources/index.html).
import Cocoa
import WebKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    let web = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())

    func applicationDidFinishLaunching(_ notification: Notification) {
        let url = Bundle.main.url(forResource: "index", withExtension: "html")!
        let html = try! String(contentsOf: url, encoding: .utf8)
        // Origine https fixe : le jeton reste mémorisé et l'API GitHub accepte les requêtes.
        web.loadHTMLString(html, baseURL: URL(string: "https://carnet.local/"))

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 780),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable],
                          backing: .buffered, defer: false)
        window.title = "Carnet"
        window.minSize = NSSize(width: 420, height: 480)
        window.contentView = web
        window.center()
        window.setFrameAutosaveName("Carnet")
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    // Quand on revient sur l'app, on recharge les notes ajoutées depuis le téléphone.
    func applicationDidBecomeActive(_ notification: Notification) {
        web.evaluateJavaScript("window.dispatchEvent(new Event('focus'))")
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

// Menus : sans menu Édition, ⌘C / ⌘V ne marchent pas dans les champs (coller le jeton).
func menus() -> NSMenu {
    let barre = NSMenu()
    let app = NSMenu()
    app.addItem(withTitle: "Masquer Carnet", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
    app.addItem(withTitle: "Quitter Carnet", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    let edition = NSMenu(title: "Édition")
    for (titre, action, touche) in [("Annuler", "undo:", "z"), ("Rétablir", "redo:", "Z"), ("Couper", "cut:", "x"),
                                    ("Copier", "copy:", "c"), ("Coller", "paste:", "v"), ("Tout sélectionner", "selectAll:", "a")] {
        edition.addItem(withTitle: titre, action: Selector(action), keyEquivalent: touche)
    }
    let fenetre = NSMenu(title: "Fenêtre")
    fenetre.addItem(withTitle: "Placer dans le Dock", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m")
    fenetre.addItem(withTitle: "Fermer", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
    for sous in [app, edition, fenetre] {
        let item = NSMenuItem()
        item.submenu = sous
        barre.addItem(item)
    }
    return barre
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.setActivationPolicy(.regular)
application.mainMenu = menus()
application.run()
