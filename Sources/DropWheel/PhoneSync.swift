import AppKit
import CloudKit
import Combine
import Security

/// Sync with iPhone: copy on the iPhone, paste on this Mac, and the other way round, with the YummyOrange iPhone app.
///
/// Off until Settings › iPhone turns it on, and until then none of it runs: nothing reads the clipboard, nothing opens
/// Bluetooth or the network, and macOS asks nothing (it asks about Bluetooth and the local network the moment the switch
/// is turned on). The menu stays as it was. On, the menu gets one row at its top (PhoneMenu); photos, videos and files
/// from the iPhone go quietly onto the Clothesline (or your shelf), without the line coming down for each copy (copied
/// text only goes on the clipboard); and everything copied here, in Finder or any app, goes to the iPhone.
///
/// The engine is the iPhone app's own (Sync/, the same files). Its preferences live in a suite of their own, its working
/// copies in Caches, and what went either way in Application Support (PhoneHistory).
///
/// Launch options for tests with the iPhone simulator, which never touch the real clipboard: -phoneBoard <name> (a
/// private clipboard), -phoneSuite <name> (preferences and caches of their own), -phoneNoCloud YES, -phoneNoBluetooth YES.
final class PhoneSync {
    static let shared = PhoneSync()
    /// Posted on the main thread when something the menu row or Settings › iPhone shows has changed.
    static let changed = Notification.Name("YummyOrangePhoneSyncChanged")
    static let suite = "com.yummyorange.app.iphone"

    private(set) var sync: Sync?
    /// Self-tests and `--snapshot phone-menu` put in one of their own, in a temporary folder.
    lazy var history = PhoneHistory(folder: Self.historyFolder)
    /// Shown instead of the live link by `--snapshot phone-menu` and self-tests.
    var stand: (name: String, status: String, connected: Bool)?
    private let args = UserDefaults.standard
    private var running = false, posting = false, launchedOnce = false
    private var awake: NSObjectProtocol?, watching: AnyCancellable?, lastPeek: Date?

    /// Whether this build may use iCloud: a release signed with YummyOrange's iCloud container. CloudKit stops an app
    /// without it, so a local build has no iCloud, and pairs only with a key put in by hand (tests).
    static let hasCloud: Bool = {
        guard let task = SecTaskCreateFromSelf(nil),
              let ids = SecTaskCopyValueForEntitlement(task, "com.apple.developer.icloud-container-identifiers" as CFString, nil) as? [String]
        else { return false }
        return ids.contains(Pairing.container)
    }()

    /// `YummyOrange --phone-check`: can this copy link with the iPhone? Says whether it has the iCloud entitlement,
    /// whether iCloud is signed in, this Mac's pair code and iCloud's (the iPhone shows iCloud's once it has paired). It only
    /// reads: no key is made or written.
    static func check(_ say: @escaping (String) -> Void, done: @escaping (Bool) -> Void) {
        say("iCloud entitlement: \(hasCloud ? "yes" : "no")")
        let mine = UserDefaults(suiteName: suite)?.string(forKey: "pairKey").flatMap { Data(base64Encoded: $0) }.flatMap { $0.count == 32 ? Pairing.code(for: $0) : nil }
        say("This Mac’s pair code: \(mine ?? "none yet (turn on Sync with iPhone)")")
        guard hasCloud else { return done(false) }
        CKContainer(identifier: Pairing.container).accountStatus { status, error in
            DispatchQueue.main.async {
                switch status {
                case .available: say("iCloud account: signed in")
                case .noAccount: say("iCloud account: not signed in")
                case .restricted: say("iCloud account: restricted")
                case .temporarilyUnavailable: say("iCloud account: temporarily unavailable")
                default: say("iCloud account: unknown\(error.map { " (\($0.localizedDescription))" } ?? "")")
                }
                guard status == .available else { return done(false) }
                Pairing.useCloud = true
                Pairing.peek { found, code, error in
                    switch found {
                    case true?:
                        let same = code == nil || mine == nil ? "" : code == mine ? " (the same as this Mac’s)" : " (NOT this Mac’s: open Settings › iPhone, or quit and reopen YummyOrange)"
                        say("iCloud’s pair code: \(code ?? "unreadable")\(same)")
                    case false?: say("iCloud’s pair code: none yet (open YummyOrange on the iPhone)")
                    case nil:
                        let code = (error as? CKError).map { " [CKError \($0.code.rawValue)]" } ?? ""
                        say("iCloud’s pair code: couldn’t check: \(error.map { String(describing: $0) } ?? "no answer")\(code)")
                    }
                    done(found != nil)
                }
            }
        }
    }

    private var suiteName: String { args.string(forKey: "phoneSuite") ?? Self.suite }
    static var historyFolder: URL {
        let fm = FileManager.default
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support", isDirectory: true)
        let test = UserDefaults.standard.string(forKey: "phoneSuite")
        return support.appendingPathComponent(test.map { "YummyOrange/\($0)" } ?? "YummyOrange/iPhone", isDirectory: true)
    }
    private var caches: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(suiteName, isDirectory: true)
    }

    // MARK: On and off

    /// At launch (app mode only): sync starts again if it was on, and the Clothesline may ask once (PhoneOffer).
    func launched() {
        guard !launchedOnce else { return }
        launchedOnce = true
        let center = NotificationCenter.default
        center.addObserver(forName: Settings.didChange, object: nil, queue: .main) { [weak self] _ in self?.follow() }
        center.addObserver(forName: Pairing.changed, object: nil, queue: .main) { [weak self] _ in self?.relink() }
        center.addObserver(forName: Pairing.checked, object: nil, queue: .main) { [weak self] _ in self?.post() }
        center.addObserver(forName: .CKAccountChanged, object: nil, queue: .main) { [weak self] _ in self?.settle() }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.sync?.cloud?.nudge(); self?.settle(); self?.offerIfWanted()
        }
        // Old copies go after 30 days even while sync is off.
        if FileManager.default.fileExists(atPath: Self.historyFolder.path) { _ = history }
        follow()
        offerIfWanted()
    }

    /// Follows the setting: the engine is made the first time it is wanted, then turned on or off with the switch.
    func follow() {
        let want = Settings.syncWithIPhone
        if want, sync == nil { make() }
        guard let sync else { return }
        if want, !running {
            running = true
            awake = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Syncs the clipboard with the iPhone")
            if sync.on { sync.resume() } else { sync.on = true }
            settle()
        } else if !want, running {
            running = false
            settleTimer?.invalidate(); settleTimer = nil
            sync.on = false
            if let awake { ProcessInfo.processInfo.endActivity(awake) }; awake = nil
        }
        post()
    }

    /// Agrees the pair key with iCloud now, and keeps at it: every 30 seconds until it has, then every 15 minutes (and on
    /// wake or an Apple Account change). A Mac that started before iCloud could answer (a login at startup, no network yet)
    /// pairs as soon as it can, and one whose iCloud key was replaced takes the new one, without being reopened.
    private func settle() {
        guard running, Pairing.useCloud else { return }
        Pairing.settle(log: { [weak self] in self?.sync?.say($0) }) { [weak self] ok in
            guard let self, self.running else { return }
            self.settleTimer?.invalidate()
            self.settleTimer = Timer.scheduledTimer(withTimeInterval: ok ? 900 : 30, repeats: false) { [weak self] _ in self?.settle() }
        }
    }
    private var settleTimer: Timer?

    /// Self-tests make the engine themselves: a private clipboard, nothing nearby, no iCloud.
    var engine: (() -> Sync)?

    private func make() {
        if let engine { Pairing.useCloud = false; return attach(engine()) }
        let store = UserDefaults(suiteName: suiteName) ?? .standard
        Pairing.store = store
        Pairing.useCloud = Self.hasCloud && !args.bool(forKey: "phoneNoCloud")
        let near = MacNear()
        near.useBluetooth = !args.bool(forKey: "phoneNoBluetooth")
        let cloud = Pairing.useCloud ? Cloud(Pairing.container, zone: Pairing.zone, defaults: store) : nil
        let board = MacBoard(args.string(forKey: "phoneBoard").map { NSPasteboard(name: .init($0)) } ?? .general)
        let s = Sync(me: "Mac", board: board, near: near, cloud: cloud, defaults: store, folder: caches.appendingPathComponent("Copies", isDirectory: true))
        board.log = { [weak s] in s?.say($0) }
        attach(s)
    }

    /// Follows an engine: its finished copies are kept, its changes reach the menu and Settings.
    func attach(_ s: Sync) {
        s.onRow = { [weak self] r in self?.finished(r) }
        watching = s.objectWillChange.sink { [weak self] _ in self?.post() }
        sync = s
    }

    /// The pair's key changed (iCloud had another one): nearby links start again under the new names.
    private func relink() {
        guard let sync else { return }
        (sync.near as? MacNear)?.name = Pairing.tag
        if sync.on { sync.on = false; sync.on = true }
    }

    /// Once per turn of the run loop, after the change has happened (objectWillChange comes before it).
    private func post() {
        guard !posting else { return }
        posting = true
        DispatchQueue.main.async { [weak self] in
            self?.posting = false
            NotificationCenter.default.post(name: Self.changed, object: nil)
        }
    }

    // MARK: What the menu and Settings show

    var isOn: Bool { Settings.syncWithIPhone }
    /// "iPhone 17 Pro Max", or "iPhone" before it has said.
    var phoneName: String { stand?.name ?? sync?.otherDevice ?? "iPhone" }
    /// How it is linked now: "Wi-Fi", "Cable", "Bluetooth", "iCloud", or "Looking…".
    var status: String {
        if let stand { return stand.status }
        guard let sync, sync.on else { return "Off" }
        if sync.ways.contains(.wifi) { return sync.wired ? "Cable" : "Wi-Fi" }
        if sync.ways.contains(.bluetooth) { return "Bluetooth" }
        if sync.reach.1 { return "iCloud" }
        return "Looking…"
    }
    var connected: Bool { stand?.connected ?? sync.map { $0.on && $0.reach.1 } ?? false }

    /// Why the iPhone isn't linked, the most useful first, and the System Settings page that fixes it (if one does).
    struct Why: Equatable { let text: String; var fix: String? = nil; var url: URL? = nil }
    /// nil while linked or off.
    var why: Why? {
        guard stand == nil, let sync, sync.on, !connected else { return nil }
        let near = sync.near as? MacNear, privacy = "x-apple.systempreferences:com.apple.preference.security?"
        if !Pairing.useCloud { return Why(text: "This copy of YummyOrange can’t use iCloud, so it can’t pair with your iPhone.") }
        if sync.cloudNote == "Not Signed In" {
            return Why(text: "Sign in to iCloud on this Mac, with the same Apple Account as your iPhone.",
                       fix: "Open Apple Account Settings…", url: URL(string: "x-apple.systempreferences:com.apple.systempreferences.AppleIDSettings"))
        }
        // Never paired through iCloud: nothing nearby can match until it has. Paired before: the key in hand still works
        // nearby without iCloud (offline, say), so what blocks nearby comes first.
        if !Pairing.settled, case .failed(let w) = Pairing.check { return Why(text: "Can’t reach iCloud to pair with your iPhone: \(w). Trying again.") }
        if !Pairing.settled, Pairing.check == .notYet { return Why(text: "Pairing with your iPhone through iCloud…") }
        if near?.bluetooth == "Not Allowed" {
            return Why(text: "Allow YummyOrange to use Bluetooth, so your iPhone can find this Mac.", fix: "Open Privacy & Security…", url: URL(string: privacy + "Privacy_Bluetooth"))
        }
        if near?.localNetworkDenied == true {
            return Why(text: "Allow YummyOrange on the local network, so your iPhone can reach this Mac over Wi-Fi.", fix: "Open Privacy & Security…", url: URL(string: privacy + "Privacy_LocalNetwork"))
        }
        if sync.accountNote == "Different Accounts" { return Why(text: "Your iPhone uses another Apple Account. Sign both in to the same one.") }
        if near?.bluetooth == "Off" {
            return Why(text: "Bluetooth is off. Turn it on, or put your iPhone on the same Wi-Fi as this Mac.", fix: "Open Bluetooth Settings…", url: URL(string: "x-apple.systempreferences:com.apple.BluetoothSettings"))
        }
        if case .failed(let w) = Pairing.check { return Why(text: "Can’t reach iCloud: \(w). Trying again.") }
        return Why(text: "Open YummyOrange on your iPhone. It needs the same Apple Account as this Mac.")
    }
    /// Copies on their way, not kept yet: shown above the history.
    var moving: [Row] { (sync?.rows ?? []).filter { ($0.end == .sending || $0.end == .failed) && !history.has($0.id) } }

    /// Puts a kept copy back on this clipboard (which sends it to the iPhone again, as any copy here does).
    func copyAgain(_ item: PhoneHistory.Item) {
        let pb = NSPasteboard.general
        if let text = item.text {
            pb.clearContents(); pb.setString(text, forType: .string)
        } else {
            let urls = history.urls(item); guard !urls.isEmpty else { return }
            pb.clearContents(); pb.writeObjects(urls as [NSURL])
        }
    }

    // MARK: A copy that finished

    /// A copy went or came: kept for the menu, and a photo, video or file from the iPhone shown where new files go.
    private func finished(_ r: Row) {
        guard let sync, [End.arrived, .waiting, .older].contains(r.end), !history.has(r.id) else { return }
        let show = r.copy.origin != sync.me && r.end != .older
        history.keep(r, from: sync) { [weak self] item in
            self?.post()
            guard show, !item.isText, let self else { return }
            Self.present(self.history.urls(item))
        }
    }

    /// Quietly, so a copy on the iPhone never brings the line down: on the Clothesline (it is simply there the next time
    /// the line comes out; a line already out takes it in where it can be seen), or on your shelf without opening it.
    /// Never a Finder window per copy.
    static var present: ([URL]) -> Void = { urls in
        guard !urls.isEmpty else { return }
        switch Settings.resultsDestination {
        case .clothesline: urls.reversed().forEach(Clothesline.shared.placeQuietly)
        case .shelf: ShelfManager.shared.addToMine(urls, show: false)
        case .finder, .none: break
        }
    }

    // MARK: The one question

    /// Sync was never turned on and the Clothesline hasn't asked yet: a quiet look in iCloud for the iPhone app's pair
    /// key (nothing read, nothing written), at launch and at most once a day after. Found: the Clothesline asks once.
    func offerIfWanted() {
        guard Self.hasCloud, !Settings.syncWithIPhone, !Settings.iPhoneOfferAnswered,
              Settings.resultsDestination == .clothesline, ResultsPresenter.canPresent() else { return }
        if let lastPeek, Date().timeIntervalSince(lastPeek) < 86400 { return }
        lastPeek = Date()
        Pairing.useCloud = !args.bool(forKey: "phoneNoCloud")
        Pairing.peek { found, _, _ in
            guard found == true, !Settings.syncWithIPhone, !Settings.iPhoneOfferAnswered else { return }
            PhoneOffer.show()
        }
    }
}

/// No petals: Settings › iPhone, the menu's iPhone row and the Clothesline's question (`--selftest phone-sync`,
/// `--snapshot phone-menu`, `--snapshot phone-offer [--opt dark=true]`).
enum PhoneSyncModule: FeatureModule {
    static var commands: [WheelCommand] { [] }
    static func appDidLaunch() { PhoneSync.shared.launched() }

    /// `--snapshot phone-menu <out.png> [--opt dark=true] [--opt search=<words>] [--opt empty=true] [--opt long=true]`: the menu with Sync
    /// with iPhone on and its iPhone list open, holding made-up copies (a temporary folder; nothing real is read or saved).
    static func snapshot(_ id: String, files: [URL], options: ToolOptions) -> NSView? {
        if id == "phone-offer" { return PhoneOffer.snapshotView(dark: options.bool("dark", false)) }
        guard id == "phone-menu" else { return nil }
        var o = options; o["iphone"] = "on"
        AppShell.useSnapshotSettings(o)
        let sync = PhoneSync.shared
        sync.stand = ("iPhone 17 Pro Max", "Wi-Fi", true)
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("YummyOrange phone-menu \(UUID().uuidString)", isDirectory: true)
        sync.history = PhoneHistory(folder: dir)
        if !options.bool("empty", false) { PhoneSamples.fill(sync.history) }
        if options.bool("long", false) { PhoneSamples.longName(sync.history) }
        let menu = AppDelegate.makeMenu(target: nil)
        guard let row = menu.item(withTag: PhoneMenu.rowTag), let list = row.submenu else { return nil }
        list.delegate?.menuNeedsUpdate?(list)
        if let words = options["search"] { PhoneMenu.shared.search(words, in: list) }
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))   // Quick Look's thumbnails
        defer { try? FileManager.default.removeItem(at: dir) }
        return MenuSnapshotView(menu: menu, open: row)
    }

    static func selfTest(_ name: String) -> String? {
        #if DEBUG
        if name == "phone-sync" { return PhoneSyncTests.run() }
        #endif
        return nil
    }
}
