import SwiftUI

enum Setup {
    static var done: Bool {
        get { UserDefaults.standard.bool(forKey: "setupDone") }
        set { UserDefaults.standard.set(newValue, forKey: "setupDone"); if newValue { page = 0; askedPaste = false } }
    }
    /// The screen setup was on. Switching Paste from Other Apps in Settings makes iOS quit the app, so the next open carries on
    /// from here instead of the first screen (before, that read as a crash and setup started over).
    static var page: Int {
        get { UserDefaults.standard.integer(forKey: "setupPage") }
        set { UserDefaults.standard.set(newValue, forKey: "setupPage") }
    }
    /// Settings › Allow Paste sent the person to the Settings app: the next open looks once whether paste is allowed now
    /// (iOS quits the app when that setting changes, so the usual check on coming back never runs).
    static var checkPaste: Bool {
        get { UserDefaults.standard.bool(forKey: "checkPaste") }
        set { UserDefaults.standard.set(newValue, forKey: "checkPaste") }
    }
    /// iOS has asked about paste once already: the screen says what's left in Settings.
    static var askedPaste: Bool {
        get { UserDefaults.standard.bool(forKey: "setupAskedPaste") }
        set { UserDefaults.standard.set(newValue, forKey: "setupAskedPaste") }
    }
    /// When Open Settings last sent the person to Settings to allow paste. Kept, since iOS may quit the app meanwhile.
    static var sentAt: Date? {
        get { UserDefaults.standard.object(forKey: "pasteSentAt") as? Date }
        set { UserDefaults.standard.set(newValue, forKey: "pasteSentAt") }
    }
    /// The Allow Paste screen has come up by itself after iOS asked about paste (or the person was on it already, or setup showed
    /// its One more step): once each time paste turns out not to be allowed, so iOS's question doesn't come back with every copy
    /// while nobody says where to stop it, and the screen doesn't come back again and again either.
    static var nudged: Bool {
        get { UserDefaults.standard.bool(forKey: "pasteNudged") }
        set { UserDefaults.standard.set(newValue, forKey: "pasteNudged") }
    }
    /// Off to this app's page in Settings, where Paste from Other Apps is.
    static func openSettings() { sentAt = Date(); checkPaste = true; LittleWindow.shared.holdForSettings(); UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) }
    /// Back from Settings (or opened again after iOS quit the app there): away long enough to have changed it, and recently.
    /// Asked once: the next return is an ordinary one.
    static func backFromSettings() -> Bool {
        defer { sentAt = nil }
        guard let t = sentAt else { return false }
        let away = Date().timeIntervalSince(t); return away >= 1.5 && away < 600
    }
}

/// First launch: four screens, one button each. The second one is where iOS asks about the local network and Bluetooth.
/// The third one can't be skipped: paste has to be allowed before the app goes on (the person's order, 5 Dec 2026).
struct SetupView: View {
    @ObservedObject var sync: Sync
    var finished: () -> Void
    @State private var page = min(Setup.page, 3)
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var calm
    /// iOS has asked about paste here (its Paste from Other Apps row is in Settings from then on). A tap on iOS's own
    /// Allow Paste is a yes for that one copy only, so it never turns this screen green. Kept, since iOS may close the app.
    @State private var askedHere = Setup.askedPaste
    /// Or iOS asked on its own (the person copied in another app meanwhile): its row is in Settings either way.
    private var askedOnce: Bool { askedHere || sync.pasteAsked }
    /// The photo was closed with nothing copied: the screen says again how.
    @State private var notYet = false
    /// Back from Settings: the photo is copied once more, as proof. iOS lets the copy it asked about through again silently
    /// after a tap on its Allow Paste, even with Settings left at Ask, so only a new copy can tell. No question: allowed.
    @State private var checking = false
    /// The proof found paste still not allowed (iOS asked again, or Deny): the screen says exactly what to do in Settings.
    @State private var stillNot = false
    /// Paste, in order: copy the photo (shown inside the app in Apple's Safari view, so iOS counts the copy as another app's
    /// and asks; only once it has asked is Paste from Other Apps on this app's page in Settings), then Allow there, then
    /// allowed. Nothing reads the clipboard before the person copies: on 5 Dec a copy that read as 0 B, with no question
    /// from iOS, sent setup straight to a Settings page with no Paste from Other Apps on it, and then it said "Paste allowed".
    private enum Paste { case copy, settings, check, again, allowed }
    private var paste: Paste {
        if sync.allowed { return .allowed }
        if !askedOnce { return .copy }
        if checking { return .check }
        return stillNot ? .again : .settings
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)
            Group {
                switch page {
                case 0: screen(Welcome(), "One clipboard", "Copy on your iPhone, paste on your Mac. And back.")
                case 1: screen(FindMac(), "Find your Mac", "Open YummyOrange on your Mac.\nThey find each other nearby.")
                case 2:
                    Group {
                        switch paste {
                        case .copy: screen(PhotoArt(), "Copy this photo", notYet ? Self.notYetText : Self.copyText)
                        case .settings: screen(PasteWalkthrough(steps: false).frame(width: 320), "One more step", Self.settingsText)
                        case .check: screen(PhotoArt(), "Copy it once more", notYet ? Self.notYetText : Self.checkText)
                        case .again: screen(PasteWalkthrough(steps: false).frame(width: 320), "Not allowed yet", Self.againText)
                        case .allowed: screen(PasteWalkthrough(steps: false, allowed: true).frame(width: 320), "Paste allowed", "Copies now go both ways by themselves.")
                        }
                    }
                    .transition(.opacity).id(paste)
                default: screen(WindowArt(), "Keep it open", "This little window keeps copies flowing in other apps. Slide it to the edge to tuck it away.")
                }
            }
            .transition(calm ? .opacity : .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)).combined(with: .opacity))
            .id(page)
            // Copy this photo, One more step, Copy it once more, Not allowed yet, Paste allowed: one screen changing as the person
            // goes, so a cross-fade, not a slide.
            .animation(calm ? .easeInOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 1), value: paste)
            .animation(calm ? .easeInOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 1), value: notYet)
            Spacer()
            HStack(spacing: 8) { ForEach(0..<4) { Circle().fill($0 == page ? Color("Brand") : Color(.tertiaryLabel)).frame(width: 7, height: 7) } }
                .accessibilityHidden(true).padding(.bottom, 22)
            Button(action: next) {
                Text(button).font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 52).background(Color("Brand"), in: Capsule())
            }
            .buttonStyle(Pressable()).padding(.horizontal, 24)
        }
        .padding(.bottom, 20)
        .background(Color(.systemBackground))
        .onChange(of: phase) { p in
            if p == .background { away = true }
            guard p == .active else { return }
            if away, page == 2 { returned() }
            away = false
        }
        // iOS asked (about the photo copied here, or on its own): what's left is in Settings.
        .onChange(of: sync.pasteAsked) { yes in if yes, page == 2, !sync.allowed { asked() } }
        // Allowed: if it ever turns out not to be, Allow Paste may come up by itself in the chat once more.
        .onChange(of: sync.allowed) { ok in
            guard ok else { return }
            Setup.nudged = false
            if page == 2 { UIAccessibility.post(notification: .layoutChanged, argument: "Paste allowed. Copies now go both ways by themselves.") }
        }
        .onAppear {
            if page >= 2, !sync.on { sync.on = true }
            guard page == 2 else { return }
            PhotoToCopy.shared.prepare()
            // Opened again on this screen after being in Settings: the proof copy, as on coming back.
            if askedOnce, !sync.allowed, Setup.sentAt != nil { Setup.sentAt = nil; checking = true }
        }
    }
    @State private var away = false
    private static let copyText = "Tap Copy Photo, then Copy. iPhone will ask about paste: tap Allow Paste."
    private static let notYetText = "Not copied yet. Tap Copy Photo, then Copy under the photo."
    private static let settingsText = "iPhone’s Allow Paste covers one copy only. In Settings, tap Paste from Other Apps, then Allow."
    private static let checkText = "To check that paste is allowed, tap Copy Photo, then Copy. If iPhone doesn’t ask, you’re all set."
    private static let againText = "iPhone still asks, so paste isn’t allowed. In Settings, open YummyOrange, tap Paste from Other Apps, then tap Allow. Setup can’t go on until you do."
    private var button: String {
        switch page { case 0, 1: "Continue"; case 2: paste == .copy || paste == .check ? "Copy Photo" : paste == .allowed ? "Continue" : "Open Settings"; default: "Start" }
    }
    private func next() {
        switch page {
        case 0: go(1)
        case 1: sync.on = true; PhotoToCopy.shared.prepare(); go(2)   // starts Bluetooth and the local network: iOS asks about both now
        case 2:
            switch paste {
            case .copy: copyPhoto()
            case .check: proofPhoto()
            // Apple gives apps no link to the row itself: this app's page in Settings, where the walkthrough shows the way.
            case .settings, .again: Setup.openSettings()
            case .allowed: go(3)
            }
        default:
            Setup.done = true; LittleWindow.shared.arm(true); finished()
        }
    }
    /// Back in the app on the paste screen from Settings: nothing is read (re-reading the copy iOS asked about tells nothing),
    /// the photo is copied once more instead.
    private func returned() {
        guard Setup.sentAt != nil else { return }
        Setup.sentAt = nil
        guard askedOnce, !sync.allowed else { return }
        notYet = false; checking = true
        UIAccessibility.post(notification: .layoutChanged, argument: "Copy it once more. \(Self.checkText)")
    }
    /// iOS has asked: its Paste from Other Apps row is in Settings now, and the screen says what's left there.
    private func asked() {
        guard !askedHere else { return }
        askedHere = true; Setup.askedPaste = true; Setup.nudged = true; notYet = false
        UIAccessibility.post(notification: .layoutChanged, argument: "One more step. \(Self.settingsText)")
    }
    /// The photo, over this screen, with one Copy button under it. Once it's copied there, reading it makes iOS ask (it counts
    /// as Safari's copy). The sync itself leaves a copy made while the app is in front alone, so it's read here, once.
    private func copyPhoto() {
        PhotoToCopy.shared.show { copied in
            guard page == 2, paste == .copy else { return }
            guard copied else {
                notYet = true
                return UIAccessibility.post(notification: .layoutChanged, argument: "Copy this photo. \(Self.notYetText)")
            }
            notYet = false
            sync.askPaste { r in
                switch r {
                case .asked: asked()
                case .empty: notYet = true
                case .allowed: break
                }
            }
        }
    }
    /// The proof copy: the photo once more, read once. No question from iOS: allowed (Paste allowed). iOS asked again (or
    /// Settings says Deny): Not allowed yet, back to Settings, and the proof again after that.
    private func proofPhoto() {
        PhotoToCopy.shared.show(check: true) { copied in
            guard page == 2, paste == .check else { return }
            guard copied else {
                notYet = true
                return UIAccessibility.post(notification: .layoutChanged, argument: "Copy it once more. \(Self.notYetText)")
            }
            notYet = false
            sync.checkPaste { ok in
                checking = false
                if ok { return Haptic.done() }
                stillNot = true; Haptic.warning()
                UIAccessibility.post(notification: .layoutChanged, argument: "Not allowed yet. \(Self.againText)")
            }
        }
    }
    private func go(_ p: Int) {
        Setup.page = p; withAnimation(calm ? .easeInOut(duration: 0.2) : .spring(response: 0.4, dampingFraction: 1)) { page = p }
        UIAccessibility.post(notification: .screenChanged, argument: nil)     // VoiceOver starts on the new screen
    }
    private func screen(_ art: some View, _ title: String, _ text: String) -> some View {
        VStack(spacing: 0) {
            art.frame(height: 240)
            Text(title).font(.largeTitle.weight(.bold)).padding(.top, 26).padding(.bottom, 10)
            Text(text).font(.body).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 32)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct Welcome: View {
    /// A laptop and an iPhone with YummyOrange's line strung between them, a photo and a note hanging on it.
    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(systemName: "laptopcomputer").font(.system(size: 96, weight: .light)).foregroundStyle(.secondary).position(x: 62, y: 110)
            Image(systemName: "iphone").font(.system(size: 86, weight: .light)).foregroundStyle(.secondary).position(x: 262, y: 104)
            Path { p in p.move(to: CGPoint(x: 112, y: 96)); p.addQuadCurve(to: CGPoint(x: 236, y: 92), control: CGPoint(x: 172, y: 150)) }
                .stroke(Color(red: 0.88, green: 0.34, blue: 0.61), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            RoundedRectangle(cornerRadius: 4).fill(LinearGradient(colors: [Color(red: 0.55, green: 0.55, blue: 0.85), Color(red: 0.97, green: 0.7, blue: 0.6)], startPoint: .top, endPoint: .bottom))
                .frame(width: 28, height: 28).overlay(RoundedRectangle(cornerRadius: 4).stroke(.white, lineWidth: 3))
                .rotationEffect(.degrees(-7), anchor: .top).position(x: 152, y: 132)
            RoundedRectangle(cornerRadius: 4).fill(Color(red: 1, green: 0.99, blue: 0.96)).frame(width: 28, height: 28)
                .overlay(Image(systemName: "text.alignleft").font(.system(size: 11, weight: .bold)).foregroundStyle(Color("Brand")))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(.white, lineWidth: 3))
                .rotationEffect(.degrees(6), anchor: .top).position(x: 192, y: 131)
        }
        .frame(width: 320, height: 200)
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }
}

private struct FindMac: View {
    @State private var on = false
    @Environment(\.accessibilityReduceMotion) private var calm
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "wave.3.up").font(.system(size: 44, weight: .medium)).foregroundStyle(Color("BrandText"))
                .opacity(on ? 1 : 0.35)
            Image(systemName: "laptopcomputer").font(.system(size: 110, weight: .light)).foregroundStyle(.secondary)
        }
        // A slow, calm pulse while it looks (none with Reduce Motion).
        .onAppear { if !calm { withAnimation(.easeInOut(duration: 1.2).repeatForever()) { on = true } } else { on = true } }
    }
}

struct WindowArt: View {
    /// The floating window as it looks, drawn by the same code that draws the real one.
    static let strip: UIImage = {
        let size = CGSize(width: 664, height: 166)
        return UIGraphicsImageRenderer(size: size).image { c in
            Glass(title: "On Your Mac", detail: "IMG_2041.HEIC · ⌘V to paste", symbol: "checkmark", progress: nil, tone: .done).draw(c.cgContext, size)
        }
    }()
    var body: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(LinearGradient(colors: [Color(red: 0.49, green: 0.55, blue: 0.77), Color(red: 0.78, green: 0.58, blue: 0.72), Color(red: 0.94, green: 0.72, blue: 0.6)], startPoint: .top, endPoint: .bottom))
            .frame(width: 190, height: 236)
            .overlay(alignment: .top) {
                VStack(spacing: 18) {
                    Capsule().fill(.black).frame(width: 56, height: 16).padding(.top, 8)
                    Image(uiImage: Self.strip).resizable().aspectRatio(4, contentMode: .fit).frame(width: 166)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(30), spacing: 12), count: 4), spacing: 12) {
                        ForEach(0..<8, id: \.self) { _ in RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.5)).frame(width: 30, height: 30) }
                    }
                }
            }
            .shadow(color: .black.opacity(0.15), radius: 18, y: 8)
            .accessibilityHidden(true)
    }
}
