import Network
import SafariServices
import SwiftUI

/// The photo setup has the person copy, so that iOS asks about paste.
///
/// iOS asks only when an app reads something copied in another app, and only once it has asked is Paste from Other Apps on
/// the app's page in Settings. A copy this app makes itself never makes it ask, not even the share sheet's Copy (tested on the
/// iPhone 17, 5 Dec 2026: no question, no row). A copy made in Apple's Safari view does, although the view is shown inside this
/// app: iOS counts it as Safari's ("YummyOrange would like to paste from Safari"), and the row is in Settings straight away,
/// with the app never closed. So the photo is a small page on yummyorange.com (copy-photo), with one Copy button under it, in
/// the Safari view over the app. If the website can't load (no internet), the same page comes from this app itself (127.0.0.1,
/// served on the iPhone), so setup never stops there. The view closes once the photo is copied.
final class PhotoToCopy: NSObject, SFSafariViewControllerDelegate {
    static let shared = PhotoToCopy()

    /// A sunset, drawn: the same one the app's demos show, 4:3.
    static let photo: UIImage = {
        let size = CGSize(width: 1200, height: 900), f = UIGraphicsImageRendererFormat(); f.scale = 1; f.opaque = true
        return UIGraphicsImageRenderer(size: size, format: f).image { c in
            let cg = c.cgContext
            let sky = [UIColor(red: 0.55, green: 0.5, blue: 0.82, alpha: 1).cgColor, UIColor(red: 0.96, green: 0.66, blue: 0.62, alpha: 1).cgColor,
                       UIColor(red: 1, green: 0.86, blue: 0.62, alpha: 1).cgColor] as CFArray
            cg.drawLinearGradient(CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: sky, locations: [0, 0.5, 1])!, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
            UIColor(white: 1, alpha: 0.75).setFill(); cg.fillEllipse(in: CGRect(x: 688, y: 260, width: 272, height: 272))
            func hill(_ apex: CGPoint, _ width: CGFloat, _ color: UIColor) {
                color.setFill(); let p = UIBezierPath()
                p.move(to: apex); p.addLine(to: CGPoint(x: apex.x + width / 2, y: size.height)); p.addLine(to: CGPoint(x: apex.x - width / 2, y: size.height)); p.close(); p.fill()
            }
            hill(CGPoint(x: 280, y: 404), 1200, UIColor(red: 0.45, green: 0.36, blue: 0.6, alpha: 1))
            hill(CGPoint(x: 968, y: 516), 1360, UIColor(red: 0.36, green: 0.29, blue: 0.5, alpha: 1))
        }
    }()
    private static let png = photo.pngData() ?? Data()
    /// The page on the website. Tests only (launch argument -photoPage <address>): another address, to see the built-in page step in.
    private static var website: URL { URL(string: UserDefaults.standard.string(forKey: "photoPage") ?? "https://yummyorange.com/copy-photo")! }

    private var listener: NWListener?
    private var port: UInt16?
    private var watch: Timer?
    private weak var shown: SFSafariViewController?
    private var done: (Bool) -> Void = { _ in }
    /// The clipboard's change number when the photo came up, whether the sheet is up, and whether it's the proof copy.
    private var from = 0, up = false, check = false

    /// Starts serving the built-in page, if it isn't already. Setup calls it ahead, so it's there if the website can't load.
    func prepare() {
        guard listener == nil else { return }
        let p = NWParameters.tcp; p.requiredInterfaceType = .loopback; p.acceptLocalOnly = true
        guard let l = try? NWListener(using: p, on: .any) else { return sync.say("copy a photo: no page, the listener didn't start") }
        l.stateUpdateHandler = { [weak self] s in
            guard let self else { return }
            switch s {
            case .ready: self.port = l.port?.rawValue
            // iOS takes the port away now and then (the app away for a while): the next tap starts it again.
            case .failed, .cancelled: self.listener = nil; self.port = nil
            default: break
            }
        }
        l.newConnectionHandler = { [weak self] c in self?.serve(c) }
        listener = l; l.start(queue: .main)
    }

    /// The photo, in Apple's Safari view over the app. `check`: the proof copy after Settings (the page says what it's for).
    /// `done(true)` once it's copied (the view has closed by then), `done(false)` if it's closed with nothing copied.
    func show(check: Bool = false, _ done: @escaping (Bool) -> Void) {
        guard shown == nil, watch == nil else { return }
        prepare()   // the built-in page, ready in case the website can't load
        self.done = done; self.check = check; from = UIPasteboard.general.changeCount; up = false
        present(Self.website)
        // Copied: the clipboard's change number moves (looking at it asks nothing). Closed: Close, or swiped down.
        watch = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in self?.tick() }
    }
    private func tick() {
        if UIPasteboard.general.changeCount != from {
            stop(); sync.say("copy a photo: copied")
            guard let v = shown, v.presentingViewController != nil else { return done(true) }
            v.dismiss(animated: true) { DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { self.done(true) } }
        } else if up, shown?.presentingViewController == nil {
            stop(); sync.say("copy a photo: closed, nothing copied"); done(false)
        }
    }
    private func stop() { watch?.invalidate(); watch = nil }
    private func present(_ base: URL) {
        var top = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController
        while let p = top?.presentedViewController { top = p }
        guard let top else { stop(); return done(false) }
        let url = check ? URL(string: base.absoluteString + "?check")! : base
        let c = SFSafariViewController.Configuration(); c.entersReaderIfAvailable = false
        let v = SFSafariViewController(url: url, configuration: c)
        v.delegate = self; v.dismissButtonStyle = .close; v.preferredControlTintColor = UIColor(named: "BrandText")
        v.modalPresentationStyle = .pageSheet
        shown = v
        top.present(v, animated: true) { [weak self] in self?.up = true }
        sync.say("copy a photo: shown (\(url.host ?? "?")\(check ? ", the proof" : ""))")
    }
    /// The website didn't load (no internet): the same page from this app instead.
    func safariViewController(_ c: SFSafariViewController, didCompleteInitialLoad ok: Bool) {
        guard !ok else { return }
        sync.say("copy a photo: the page didn't load (\(c === shown ? "shown" : "gone"))")
        guard c === shown, watch != nil, let page, c.presentingViewController != nil else { return }
        up = false
        c.dismiss(animated: true) { [weak self] in self?.present(page) }
    }

    private var page: URL? { port.map { URL(string: "http://127.0.0.1:\($0)/")! } }

    /// One request, one answer: the page, its photo, or a word from the page about how it copied (for the log).
    private func serve(_ c: NWConnection) {
        c.start(queue: .main)
        c.receive(minimumIncompleteLength: 1, maximumLength: 16_384) { data, _, _, _ in
            guard let data, let line = String(decoding: data, as: UTF8.self).split(separator: "\r\n").first else { return c.cancel() }
            let path = line.split(separator: " ").dropFirst().first.map(String.init) ?? "/"
            let route = String(path.prefix { $0 != "?" }), query = path.contains("?") ? String(path.drop { $0 != "?" }.dropFirst()) : ""
            var status = "200 OK", type = "text/plain", body = Data()
            switch route {
            case "/": type = "text/html; charset=utf-8"; body = Data(Self.html.utf8)
            case "/photo.png": type = "image/png"; body = Self.png
            case "/said": sync.say("copy a photo: the page copied \(query.removingPercentEncoding ?? "")")
            default: status = "404 Not Found"
            }
            var out = Data("HTTP/1.1 \(status)\r\nContent-Type: \(type)\r\nContent-Length: \(body.count)\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n".utf8)
            out.append(body)
            c.send(content: out, contentContext: .finalMessage, isComplete: true, completion: .contentProcessed { _ in c.cancel() })
        }
    }

    /// The page, as on the website (Website/public/copy-photo.html): the photo and one Copy button, in the app's own look;
    /// light and dark, and the person's text size. `?check`: the proof copy after Settings.
    /// Copy puts the photo itself on the clipboard; where Safari can't, a word (iOS asks about that just the same).
    private static let html = """
    <!doctype html>
    <html lang="en"><head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
    <meta name="color-scheme" content="light dark">
    <title>Copy this photo</title>
    <style>
    :root { color-scheme: light dark; --bg: #fff; --text: #1d1d1f; --soft: #6e6e73; }
    @media (prefers-color-scheme: dark) { :root { --bg: #000; --text: #f5f5f7; --soft: #a1a1a6; } }
    * { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
    html { font: -apple-system-body; }
    body { margin: 0; min-height: 100vh; background: var(--bg); color: var(--text); display: flex; align-items: center; justify-content: center; text-align: center;
           padding: max(24px, env(safe-area-inset-top)) max(24px, env(safe-area-inset-right)) max(24px, env(safe-area-inset-bottom)) max(24px, env(safe-area-inset-left)); }
    main { width: 100%; max-width: 420px; }
    img { display: block; width: 100%; aspect-ratio: 4 / 3; border-radius: 22px; box-shadow: 0 0 0 0.5px rgba(0, 0, 0, .12), 0 6px 24px rgba(0, 0, 0, .1); }
    button { margin-top: 28px; width: 100%; min-height: 52px; border: 0; border-radius: 26px; background: #C92E7C; color: #fff; font: inherit; font-weight: 600;
             transition: transform .1s ease-out; }
    button:active { transform: scale(.97); }
    p { margin: 14px 8px 0; color: var(--soft); font-size: .88em; }
    @media (prefers-reduced-motion: reduce) { button { transition: none; } button:active { transform: none; opacity: .85; } }
    </style></head>
    <body><main>
    <img src="/photo.png" alt="A sunset">
    <button id="copy" type="button">Copy</button>
    <p id="note">iPhone will ask about paste next. Tap Allow Paste.</p>
    </main>
    <script>
    const button = document.getElementById('copy'), note = document.getElementById('note');
    const said = how => fetch('/said?' + how).catch(() => {});
    if (location.search.includes('check')) note.textContent = 'If iPhone doesn’t ask about paste, it’s allowed.';
    button.addEventListener('click', async () => {
      try {
        await navigator.clipboard.write([new ClipboardItem({ 'image/png': fetch('/photo.png').then(r => r.blob()) })]);
        said('the photo');
      } catch (e) {
        try { await navigator.clipboard.writeText('Sunset'); said('a word, ' + e.name); }
        catch (e2) { said('nothing, ' + e2.name); note.textContent = 'Touch and hold the photo, then tap Copy.'; }
      }
    });
    </script>
    </body></html>
    """
}

/// The photo on setup's screen: the one the Copy Photo sheet shows.
struct PhotoArt: View {
    var body: some View {
        Image(uiImage: PhotoToCopy.photo).resizable().aspectRatio(4 / 3, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color(.separator), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
            .padding(.horizontal, 40)
            .accessibilityLabel("A sunset photo")
    }
}
