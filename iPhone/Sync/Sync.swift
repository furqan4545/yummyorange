import Combine
import CryptoKit
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

/// One copy, as it travels.
struct Copy: Codable, Identifiable, Equatable {
    var id = UUID()
    var origin: String
    var date: Date
    var type: String
    var name: String?
    var size: Int
    var sum: String
    var parts: [Part]?
    var ut: UTType { UTType(type) ?? .data }
    static func sum(_ d: Data) -> String { SHA256.hash(data: d).map { String(format: "%02x", $0) }.joined() }
}
enum Way: String, Codable { case bluetooth = "Bluetooth", wifi = "Wi-Fi", icloud = "iCloud" }
/// What became of a copy on the device it went to.
enum End: String, Codable { case sending, arrived, waiting, older, failed }
/// What became of a copy handed to arrived(): taken (or here already), damaged (refused for good), or later (sync off, or it couldn't be saved: keep it and try again).
enum Took { case taken, damaged, later }
/// How a route has been doing: bytes a second, and seconds before anything moves. Learned from real transfers only.
struct Pace: Codable { var rate: Double, lag: Double }
struct Row: Identifiable { var copy: Copy, end: End, way: Way?, took: TimeInterval?, peek: Peek? = nil, done: Double? = nil, note: String? = nil, cable = false, parked = false; var id: UUID { copy.id } }

/// A clipboard: the real one, or a private one in tests.
protocol Board: AnyObject {
    var count: Int { get }
    var any: Bool { get }
    /// Answers on the main thread; nil when empty, private or not allowed.
    func read(_ done: @escaping ([Piece]?) -> Void)
    /// False when the system refuses (phone locked, app not allowed).
    func write(_ c: Copy, _ d: Data, _ file: URL) -> Bool
    /// Tests only: is exactly this on the clipboard now?
    func holds(_ c: Copy, _ d: Data) -> Bool
    /// Apple's Universal Clipboard put another device's copy here (same Apple Account). It wasn't copied here, so it never outranks one of ours.
    var remote: Bool { get }
    /// Whether this app may read the clipboard right now (iOS refuses a background app unless its small window is showing).
    var readable: Bool { get }
    /// Files the last read left out, and why (too big, unreadable): shown, never dropped in silence.
    var skipped: [(name: String, why: String)] { get }
    /// The clipboard's change number and the kinds of things on it, read without touching what is on it.
    var shape: String { get }
    /// The kinds of things on it, without Universal Clipboard's mark, also read without touching what is on it. Empty: not told.
    var kinds: String { get }
    /// Seconds the last read's first look at the copy took. iOS puts its paste question to a person right there and waits for
    /// the answer, so a long first look means it asked, however big the copy is. 0 where nothing ever asks (the Mac, tests).
    var gate: Double { get }
}
extension Board { var remote: Bool { false }; var readable: Bool { true }; var skipped: [(name: String, why: String)] { [] }; var shape: String { "" }; var kinds: String { "" }; var gate: Double { 0 } }

/// Watches one clipboard, sends what is copied by the nearest route that answers, and fills in what arrives. Newest wins. Main thread.
final class Sync: ObservableObject {
    @Published private(set) var rows: [Row] = []
    @Published var ways: Set<Way> = []
    @Published var cloudNote = "Off"
    /// The other device as it named itself, and a fingerprint of each side's Apple Account (never the account itself).
    @Published private(set) var otherDevice: String?
    @Published private(set) var otherAccount: String?
    @Published var account: String? { didSet { if account != nil, account != oldValue { near.introduce() } } }
    /// This device's connections, and the other's as it last said. Told only when they change.
    @Published var here = Net(wifi: true, online: true) { didSet { guard here != oldValue else { return }; say("this \(me): Wi-Fi \(here.wifi ? "on" : "off"), \(here.online ? "online" : "offline")"); if here.online, !oldValue.online { cloud?.online() }; near.introduce(); near.rethink(); relinked() } }
    @Published private(set) var peer: Net?
    /// The nearby line runs over a USB cable rather than Wi-Fi.
    @Published var wired = false
    @Published private(set) var pace: [Way: Pace] = [:]
    private var watch: Watch?
    /// iPhone only: the system asks a person before an app reads another app's copy, unless Paste from Other Apps is Allow, and an app
    /// can't see or change that setting. So until a read has gone through without a question, look once each time the app is opened.
    var asks = false
    @Published private(set) var allowed: Bool { didSet { defaults.set(allowed, forKey: "allowed"); unsure = false; if allowed { pasteAsked = true } } }
    /// iOS has put its own paste question to this app at least once (or let it read another app's copy without one): from then
    /// on Paste from Other Apps is on this app's page in Settings, so Open Settings goes straight there, nothing to copy first.
    /// Any read of another app's copy that brought something back counts: iOS either asked first, or paste is allowed already.
    @Published private(set) var pasteAsked: Bool { didSet { if pasteAsked != oldValue { defaults.set(pasteAsked, forKey: "pasteAsked") } } }
    /// Allowed on the person's word: back from Settings, where they went to allow it, with nothing on the clipboard that could
    /// tell. The next copy from another app settles it, and one question from iOS takes it back.
    private var unsure = false { didSet { defaults.set(unsure, forKey: "allowedUnsure") } }
    /// The clipboard (by its change number) that Allow Paste or the check after Settings last opened. Once a person has said
    /// Allow Paste to a copy, iOS lets this app read that copy again without asking, so a quick second read of it tells nothing.
    private var readCount = -1
    private var tried = true, slow = 0
    /// What is on this clipboard, and whether iOS has hidden it (locked phone). When it shows again it looks like a new copy, but isn't.
    private var boardSum: String { didSet { defaults.set(boardSum, forKey: "boardSum") } }
    private var hidden = false
    /// The clipboard as this app last had it all handled: its change number and the kinds of things on it. Exactly the same at the
    /// next launch means nothing was copied in between, so it isn't read and sent again. (A copy of several things this app put on
    /// the clipboard doesn't read back exactly as written, so its fingerprint alone made it look new after a restart.)
    private var handled = "" { didSet { defaults.set(handled, forKey: "handled") } }
    private var handledCount = -1
    /// The clipboard as this app last dealt with it (read it, filled it, or left Universal Clipboard's copy alone): its change number,
    /// the kinds of things on it, and the change number at which iOS hid it (the phone locked). Locking and unlocking move the change
    /// number with nothing copied, and opening the clipboard to find that out is what makes iOS say "YummyOrange pasted from …"
    /// (from the Mac, when Universal Clipboard's copy is what's on it). So the same clipboard showing again isn't opened: the same
    /// change number, or the very next one after it was hidden, with the same kinds on it. Kept per boot: change numbers start again.
    private struct Known: Codable { var boot: Int, count: Int, kinds: String, hid: Int? }
    private var known: Known? { didSet { defaults.set(try? JSONEncoder().encode(known), forKey: "known") } }
    private static let boot: Int = {
        var t = timeval(), n = MemoryLayout<timeval>.size
        return sysctlbyname("kern.boottime", &t, &n, nil, 0) == 0 ? t.tv_sec : 0
    }()
    /// This clipboard, as it is now, is the one dealt with.
    private func know() { let k = board.kinds; known = k.isEmpty ? nil : Known(boot: Self.boot, count: board.count, kinds: k, hid: nil) }
    /// The same clipboard as the one dealt with, showing again: nothing to read.
    private func same(_ n: Int) -> Bool {
        guard let s = known, n != echoCount, board.any, board.kinds == s.kinds else { return false }
        return n == s.count || s.hid.map { n == $0 &+ 1 } == true
    }
    /// Hidden by the lock at change number `n`: noted only if what was there just before is the clipboard dealt with
    /// (so a copy made just before the lock, and not read yet, is still read once the phone is unlocked).
    private func hide(_ n: Int) { if !missed, var s = known, lastCount == s.count || lastCount == s.hid { s.hid = n; known = s } }
    /// iPhone only: the phone is locked (iOS hides the clipboard meanwhile). Told by the app.
    var locked = false
    func opened() { tried = false }
    /// iPhone only: when the app last came to the front, nil while it isn't. Told by the app.
    var frontSince: Date?
    @Published var on: Bool { didSet { defaults.set(on, forKey: "on"); on ? start(launch: false) : stop() } }
    let me: String, other: String, board: Board, near: Near, cloud: Cloud?, defaults: UserDefaults, folder: URL
    /// Tests only: an old date makes a copy travel without replacing anything on the other clipboard.
    var backdate = 0.0
    /// Tests only: after filling the clipboard, read it back and compare.
    var check = false
    var mirror = false                                // the phone's log lines also go to the Mac's log
    /// Copied again inside the app (from its history): read back and sent to the other device like any copy made here, so it lands
    /// on that clipboard too. It's already in the chat, so its copy is listed in `echoes` and the app gives it no new bubble.
    /// It always goes, even when it's the same as the last copy: the person asked for exactly this, now.
    func echo(_ work: () -> Void) { work(); echoCount = board.count; tryNow() }
    private var echoCount = -1
    /// One thing copied again inside the app: its words, or its files as the app keeps them.
    enum Again { case text(String), files([URL]) }
    /// Several things copied inside the app at once (Select): each goes to the other device as a copy of its own, in this order,
    /// so it lists every one (texts as texts, not one block). `write` puts all of them on this clipboard together; that isn't
    /// read back as one more copy. Kept files are cloned, never moved: they stay in the app.
    func echo(each things: [Again], write: () -> Void) {
        write(); lastCount = board.count; hidden = false; missed = false; know()
        let n = board.count
        // What the clipboard holds now, so a lock and unlock don't make it look like a new copy.
        board.read { [weak self] p in guard let self, let p, !p.isEmpty, self.board.count == n else { return }; self.boardSum = Copy(origin: self.me, date: Date(), pieces: p).sum }
        guard on else { return say("copied in the app: sync is off, \(things.count) not sent") }
        let start = Date(), fm = FileManager.default
        var last: Copy?
        for (i, t) in things.enumerated() {
            let date = start.addingTimeInterval(Double(i) * 0.001)
            let c: Copy, d: Data
            switch t {
            case .text(let s):
                let data = Data(s.utf8)
                c = Copy(origin: me, date: date, pieces: [Piece(type: Picker.plain, name: nil, data: data)])
                guard (try? data.write(to: file(c), options: .atomic)) != nil else { say("copied in the app: couldn't keep a text"); continue }
                d = data
            case .files(let urls):
                guard let made = Copy.of(files: urls, origin: me, date: date) else { say("copied in the app: files unreadable"); continue }
                c = made
                let dest = file(c)
                do {
                    try? fm.removeItem(at: dest)
                    if urls.count == 1 { try fm.copyItem(at: urls[0], to: dest) } else {
                        fm.createFile(atPath: dest.path, contents: nil)
                        let w = try FileHandle(forWritingTo: dest); defer { try? w.close() }
                        for u in urls {
                            let r = try FileHandle(forReadingFrom: u); defer { try? r.close() }
                            while try autoreleasepool(invoking: { () -> Bool in guard let b = try r.read(upToCount: 1 << 20), !b.isEmpty else { return false }; try w.write(contentsOf: b); return true }) {}
                        }
                    }
                } catch { say("copied in the app: couldn't keep \(c.id.short): \((error as NSError).code)"); continue }
                guard let m = try? Data(contentsOf: dest, options: .alwaysMapped), Copy.sum(m) == c.sum else { say("copied in the app: files changed \(c.id.short)"); continue }
                d = m
            }
            echoes.append(c.id); if echoes.count > 300 { echoes.removeFirst(echoes.count - 300) }
            outbox[c.id] = c
            show(Row(copy: c, end: .sending, way: nil, took: nil)); look(c, d)
            say("copied in the app, \(i + 1) of \(things.count): \(c.type) \(c.size) B \(c.id.short)")
            send(c, d); last = c
        }
        if let last { lastSum = last.sum; lastDate = max(lastDate, last.date); drop(); defaults.set(lastDate, forKey: "lastDate") }
    }
    /// Copies made by copying an earlier one inside the app (the newest few hundred).
    private(set) var echoes: [UUID] = [] { didSet { defaults.set(echoes.map(\.uuidString), forKey: "echoes") } }
    var waitForNear = 2.5, waitForFile = 90.0
    private var reading: UUID?
    /// The clipboard just before the last copy made here, and when that copy was made (see copied()).
    private var beforeSum = "", copiedAt = Date.distantPast
    private var lastCount = 0, lastSum = "", lastDate: Date, busy = false, noticed = Date.distantPast, lastLook = Date(), noticedCount = -1, timer: Timer?, held: (Copy, Data, Way)?
    private var retryAt = Date.distantPast
    /// The app came to the front, the small window opened or the phone was unlocked: a waiting copy may fit now.
    func tryNow() { retryAt = .distantPast; if on { tick() } }
    /// The date of the newest copy on this clipboard.
    var newest: Date { lastDate }
    private var seen: [UUID: End] = [:], uploaded: Set<UUID> = []
    /// Copies of ours already in iCloud, waiting for the other device to collect them: never uploaded again, and labelled iCloud.
    private var inCloud: Set<UUID> = []
    /// Copies made here that the other device doesn't have yet. Saved at once, so quitting, a crash or a restart can't lose them.
    private var outbox: [UUID: Copy] = [:] { didSet { defaults.set(try? JSONEncoder().encode(Array(outbox.values)), forKey: "outbox") } }
    /// The copy last put on this clipboard (its file must stay), answers that came before their row, and when the app last ran.
    private var lastFilled: UUID? { didSet { defaults.set(lastFilled?.uuidString, forKey: "filled") } }
    private var aliveSaved = Date.distantPast, launchRead: Date?, restored: Set<UUID> = [], missed = false
    /// Answers that came before their row (a share through iCloud): saved, so a restart in between doesn't lose them.
    private struct Early: Codable { var end: End, way: Way, at: Date }
    private var early: [UUID: Early] = [:] { didSet { defaults.set(try? JSONEncoder().encode(early), forKey: "early") } }
    /// Tests turn this off: the real network's changes would set off resends a test doesn't expect.
    static var watchNet = true
    var onChange: () -> Void = {}
    /// A copy's row changed (state or progress), or it went up to iCloud: the iPhone app passes this on to the share sheet and its notification.
    var onRow: (Row) -> Void = { _ in }, onUploaded: (UUID) -> Void = { _ in }

    init(me: String, board: Board, near: Near, cloud: Cloud?, defaults: UserDefaults = .standard, folder: URL) {
        self.me = me; other = me == "Mac" ? "iPhone" : "Mac"; self.board = board; self.near = near; self.cloud = cloud
        self.defaults = defaults; self.folder = folder; on = defaults.bool(forKey: "on")
        otherDevice = defaults.string(forKey: "otherDevice"); otherAccount = defaults.string(forKey: "otherAccount")
        peer = defaults.data(forKey: "peer").flatMap { try? JSONDecoder().decode(Net.self, from: $0) }
        pace = defaults.data(forKey: "pace").flatMap { try? JSONDecoder().decode([Way: Pace].self, from: $0) } ?? [:]
        let ok = defaults.bool(forKey: "allowed"); allowed = ok; boardSum = defaults.string(forKey: "boardSum") ?? ""
        pasteAsked = ok || defaults.bool(forKey: "pasteAsked") || defaults.bool(forKey: "setupAskedPaste")
        unsure = ok && defaults.bool(forKey: "allowedUnsure")
        lastDate = defaults.object(forKey: "lastDate") as? Date ?? .distantPast
        if cloud?.fresh == true, defaults.object(forKey: "lastDate") == nil { lastDate = Date(); defaults.set(lastDate, forKey: "lastDate") }
        early = (defaults.data(forKey: "early").flatMap { try? JSONDecoder().decode([UUID: Early].self, from: $0) } ?? [:]).filter { Date().timeIntervalSince($0.value.at) < 7 * 86400 }
        outbox = Dictionary((defaults.data(forKey: "outbox").flatMap { try? JSONDecoder().decode([Copy].self, from: $0) } ?? []).map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        lastFilled = defaults.string(forKey: "filled").flatMap(UUID.init(uuidString:))
        handled = defaults.string(forKey: "handled") ?? ""
        known = defaults.data(forKey: "known").flatMap { try? JSONDecoder().decode(Known.self, from: $0) }.flatMap { $0.boot == Self.boot && Self.boot != 0 ? $0 : nil }
        echoes = (defaults.stringArray(forKey: "echoes") ?? []).compactMap(UUID.init(uuidString:))
        // A day-old file goes, unless something still needs it: an undelivered copy, an upload, the copy waiting for the clipboard, the one on it.
        let heldID = defaults.data(forKey: "held").flatMap { try? JSONDecoder().decode(Copy.self, from: $0) }?.id
        let needed = Set(outbox.keys).union(cloud?.pendingIDs ?? []).union([heldID, lastFilled].compactMap { $0 }).map(\.uuidString)
        let fm = FileManager.default; try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        for u in (try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.contentModificationDateKey])) ?? [] where !needed.contains(u.lastPathComponent) {
            if let d = try? u.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate, d < Date().addingTimeInterval(-86400) { try? fm.removeItem(at: u) }
        }
        near.sync = self; cloud?.sync = self
        if let j = defaults.data(forKey: "held"), let c = try? JSONDecoder().decode(Copy.self, from: j), c.date >= lastDate.addingTimeInterval(-0.01), let d = try? Data(contentsOf: file(c), options: .alwaysMapped), Copy.sum(d) == c.sum {
            if let n = defaults.object(forKey: "heldNoticed") as? Date { noticed = n }
            held = (c, d, .wifi); seen[c.id] = .waiting; lastSum = c.sum; rows = [Row(copy: c, end: .waiting, way: nil, took: nil)]; look(c, d)
        }
        // Copies made here before the app last stopped, not delivered yet: back in Recent as sending, and sent again once sync starts.
        for c in outbox.values.sorted(by: { $0.date > $1.date }) {
            guard let d = try? Data(contentsOf: file(c), options: .alwaysMapped), Copy.sum(d) == c.sum else {
                say("outbox: file gone for \(c.id.short)"); outbox.removeValue(forKey: c.id)
                rows.append(Row(copy: c, end: .failed, way: nil, took: 0, note: "Not sent: its file is gone")); continue
            }
            seen[c.id] = .sending; restored.insert(c.id); rows.append(Row(copy: c, end: .sending, way: nil, took: nil)); look(c, d)
        }
    }
    func resume() { if on { start(launch: true) } }
    /// A copy from the other device opened out of this Apple Account's own iCloud, so that device is on this account and
    /// holds this key. Only until the two have met nearby (and then iCloud counts as a link): what the other device says
    /// nearby is newer than an old copy still in iCloud.
    func sameAccount() { if otherAccount == nil, let account { met(nil, account) } }
    /// The other device said who it is.
    func met(_ device: String?, _ account: String?, _ net: Net? = nil) {
        if let device, device != otherDevice { otherDevice = device; defaults.set(device, forKey: "otherDevice") }
        if let account, account != otherAccount { otherAccount = account; defaults.set(account, forKey: "otherAccount") }
        if let net, net != peer {
            peer = net; defaults.set(try? JSONEncoder().encode(net), forKey: "peer"); say("\(other): Wi-Fi \(net.wifi ? "on" : "off"), \(net.online ? "online" : "offline")")
            if me == "iPhone" { Shelf.macNet = net }      // for the share add-on, which can't hear the Mac itself
            near.rethink(); relinked()
        }
    }
    /// A route's real speed, from a transfer that happened anyway. Nothing is ever sent just to measure.
    func measured(_ w: Way, _ bytes: Int, _ secs: Double) {
        guard secs > 0, !(w == .wifi && wired) else { return }       // a cable is far quicker than Wi-Fi: it would teach the wrong speed
        guard w != .icloud || Double(bytes) / secs < 60_000_000 else { return say("\(w.rawValue): \(bytes) B in \(secs) s can't be right, not counted") }
        let first = pace[w] == nil, k = first ? 1 : 0.3; var p = pace[w] ?? Self.guess[w]!
        if bytes < 64_000 { p.lag += (min(secs, 30) - p.lag) * k } else { p.rate += (Double(bytes) / max(secs - p.lag, secs * 0.5) - p.rate) * k }
        pace[w] = p; defaults.set(try? JSONEncoder().encode(pace), forKey: "pace")
        say(String(format: "%@ pace %.0f KB/s, %.2f s to start (%d B in %.2f s)", w.rawValue, p.rate / 1000, p.lag, bytes, secs))
    }
    /// Until a route has carried something: Wi-Fi 10 MB/s, Bluetooth's stream 25 KB/s (measured Mac to iPhone 17), iCloud 1 MB/s each way plus a few seconds.
    static let guess: [Way: Pace] = [.wifi: .init(rate: 10_000_000, lag: 0.3), .bluetooth: .init(rate: 25_000, lag: 0.3), .icloud: .init(rate: 1_000_000, lag: 6)]
    /// Seconds this many bytes should take by this route; iCloud carries them twice, up and down.
    func expect(_ w: Way, _ bytes: Int) -> Double { let p = pace[w] ?? Self.guess[w]!; return p.lag + Double(bytes) / p.rate * (w == .icloud ? 2 : 1) }
    /// Text and small files, up to this many bytes, go over Bluetooth: it carries them in about 2 s, sooner than iCloud's round trip.
    static let instant = 50_000
    /// iCloud can carry a copy now: this device has internet, and so does the Mac when it's the one sending (it has to upload it).
    /// The device receiving may be offline: it collects the copy the moment it's back online.
    func cloudCan(sending: Bool) -> Bool { cloud != nil && here.online && (sending || peer?.online != false) }
    /// The way for a copy of this many bytes, by fixed rules: Wi-Fi or the cable whenever it reaches the other device (quickest of all);
    /// text and small files over Bluetooth; anything bigger through iCloud, and over Bluetooth only while iCloud can't take it (no internet).
    /// nil: no way right now. The copy is kept, and goes the moment one opens: the internet back, or Bluetooth or Wi-Fi in reach.
    /// `sending`: this device sends it (else it fetches it from the Mac).
    func route(_ size: Int, sending: Bool, without: Set<Way> = []) -> Way? {
        let pipe = near.pipeOpen && !without.contains(.bluetooth), wifi = !without.contains(.wifi)
        if wifi, ways.contains(.wifi) { return .wifi }
        if pipe, size <= Self.instant { return .bluetooth }
        // No Wi-Fi line up: a 3 s look over the direct link AirDrop uses, unless the Mac said its Wi-Fi is off.
        if wifi, peer?.wifi != false, me != "Mac" || here.wifi { return .wifi }
        if !without.contains(.icloud), cloudCan(sending: sending) { return .icloud }
        if pipe { return .bluetooth }
        return nil
    }
    /// For a file already crawling over Bluetooth: a way that is up right now, and the seconds it should take for what's left.
    func quicker(_ size: Int, sending: Bool, without: Set<Way>) -> (way: Way, time: Double)? {
        var best: (way: Way, time: Double)?
        func take(_ w: Way, _ t: Double) { if !without.contains(w), best.map({ t < $0.time }) ?? true { best = (w, t) } }
        if ways.contains(.wifi) { take(.wifi, expect(.wifi, size)) }
        if cloudCan(sending: sending) { take(.icloud, expect(.icloud, size)) }
        return best
    }
    /// How far a file going out has got, by the other side's count.
    func moved(_ id: UUID, _ bytes: Int) {
        guard let i = rows.firstIndex(where: { $0.id == id }), rows[i].end == .sending else { return }
        if rows[i].parked { rows[i].parked = false; rows[i].way = .bluetooth }      // it was queued behind another file on the Bluetooth stream
        rows[i].done = Double(bytes) / Double(max(rows[i].copy.size, 1)); onRow(rows[i])
    }
    /// How photos and videos travel now, when it isn't the usual way.
    var routeNote: String? {
        guard on, let peer else { return nil }
        if !here.online { return "This \(me) has no internet. Copies go to the \(other) over Wi-Fi or Bluetooth while it’s near, else wait here until the internet is back." }
        if other == "iPhone" { return peer.online ? nil : "The iPhone has no internet. Copies go to it over Wi-Fi or Bluetooth while it’s near, else through iCloud once it’s back online." }
        switch (peer.wifi, peer.online) {
        case (false, true): return "The Mac’s Wi-Fi is off. Text and small files go over Bluetooth; photos and videos through iCloud (or the cable, if it’s plugged in)."
        case (false, false): return "The Mac is offline with Wi-Fi off. Text and small files go over Bluetooth; photos and videos up to iCloud, and reach it the moment it’s online."
        case (true, false): return "The Mac is offline. Photos and videos go over the direct Wi-Fi link while it’s near, else up to iCloud for when it’s online."
        default: return nil
        }
    }
    /// "Connected, 180 KB/s" once a route has been measured.
    func speed(_ w: Way) -> String? { pace[w].map { Int64($0.rate).formatted(.byteCount(style: .file)) + "/s" } }
    /// iCloud carries copies only within one Apple Account.
    var accountNote: String {
        guard cloud != nil, on else { return cloud == nil ? "Not Set Up" : "Off" }
        if cloudNote == "Not Signed In" { return "Not Signed In" }
        guard let account else { return "Checking" }
        guard let otherAccount else { return "Signed In" }
        return account == otherAccount ? "Same on Both" : "Different Accounts"
    }
    /// Whether the other device can be reached: nearby, or through iCloud on the same Apple Account.
    var reach: (String, Bool) {
        guard on else { return ("Off", false) }
        if ways.contains(.bluetooth) || ways.contains(.wifi) { return ("Connected", true) }
        if ways.contains(.icloud), accountNote == "Same on Both" { return ("Through iCloud", true) }
        return ("Looking", false)
    }
    private func start(launch: Bool) {
        guard timer == nil else { return }
        lastCount = board.count; hidden = !board.any
        // Launched (not switched on): something copied while the app wasn't running is read once, dated when the app last ran.
        // The same clipboard as before is recognised by its fingerprint and left alone.
        if launch, !boardSum.isEmpty, !handled.isEmpty, board.shape == handled {
            say("clipboard as it was at the last run: not read again")
        } else if launch, !boardSum.isEmpty {
            let alive = defaults.object(forKey: "alive") as? Date ?? Date()
            lastCount = board.count &- 1; hidden = true; launchRead = max(alive, lastDate.addingTimeInterval(0.001)); noticed = launchRead!; noticedCount = board.count
            // A copy from the other device was waiting behind an unread one here: that moment, not the launch, decides which is newer.
            if held != nil, let hn = defaults.object(forKey: "heldNoticed") as? Date, defaults.object(forKey: "heldCount") as? Int == board.count { launchRead = hn; noticed = hn }
        }
        near.start(); cloud?.start(); if Sync.watchNet { watch = Watch { [weak self] n in self?.here = n } }
        let t = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common); timer = t; say("sync on")
        // Copies from before a restart go again once the links have had a moment to come up: nearby if they can, else iCloud.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.resendRestored() }
    }
    private func stop() { timer?.invalidate(); timer = nil; watch = nil; near.stop(); cloud?.stop(); ways = []; say("sync off") }

    /// iOS stopped this read to put its paste question to a person: the read's first look waited, or the whole read took far
    /// longer than its size explains (in case iOS asks at a later step). A read nobody is asked about takes milliseconds, so this
    /// holds for a photo as well as a word (before, a slow big copy told nothing, and a question about it went unnoticed).
    private func waited(_ took: Double, _ size: Int) -> Bool { board.gate >= 0.5 || took - Double(size) / 20_000_000 >= 0.5 }
    /// A paste check read the clipboard the sync had already dealt with (`n` is its change number: copied before the app was
    /// installed, or already synced). Its contents are remembered as here and sent, so they never come in as a new copy later:
    /// iOS moves the change number without a copy (tapping into Search did, on the iPhone 17), and the read after that finds them
    /// again. A copy made since (another change number) isn't touched: the sync reads and sends it as usual.
    private func settled(_ n: Int, _ c: [Piece]?) {
        guard n == lastCount, board.count == n, let c, !c.isEmpty else { return }
        let s = Copy(origin: me, date: Date(), pieces: c).sum; boardSum = s; lastSum = s
    }

    /// Back from Settings: one quiet read of what is already on the clipboard tells whether Paste from Other Apps is Allow
    /// (it reads at once) or still Ask (iOS asks first, so it takes a person's answer). Nothing is sent; an empty clipboard tells nothing.
    /// `trust`: they went to Settings from Open Settings to allow it, and stayed long enough to. When the clipboard can't tell
    /// (empty, a Mac copy, or one this app has read before: those read at once either way), their word is taken until iOS asks.
    func probe(trust: Bool = false) {
        guard asks else { return }
        let believe = { [weak self] in
            // Only once iOS has asked here: before that there is no Paste from Other Apps on this app's page in Settings, so
            // nothing there could have been set to Allow (5 Dec: a copy that read as 0 B made setup say "Paste allowed" anyway).
            guard let self, trust, self.pasteAsked, !self.allowed else { return }
            self.allowed = true; self.unsure = true; self.say("paste check: the clipboard can't tell, taken as allowed")
        }
        // A Universal Clipboard copy from the Mac isn't opened (it's on its way here anyway), so it tells nothing.
        guard board.any, !board.remote, !busy else { return believe() }
        let began = Date(), token = startRead(), n = board.count
        board.read { [weak self] c in
            guard let self, self.reading == token else { return }
            self.reading = nil; self.busy = false
            let took = Date().timeIntervalSince(began), size = c?.reduce(0) { $0 + $1.data.count } ?? 0
            // Reading back what this app put there itself, or a copy it has read before, is always quick: it tells nothing.
            let ours = n == self.echoCount || n == self.readCount || (c.map { !$0.isEmpty && Copy(origin: self.me, date: Date(), pieces: $0).sum == self.boardSum } ?? false)
            self.readCount = n; self.settled(n, c)
            let slow = self.waited(took, size)
            if size > 0, !ours { self.pasteAsked = true; self.allowed = !slow }
            // iOS asked again (even about a copy it had let through once), or a person said Don't Allow: still Ask.
            else if slow { self.pasteAsked = true; self.allowed = false }
            else { believe() }
            self.say(String(format: "paste check: %d B in %.2f s (first look %.2f s), ours %@, allowed %@", size, took, self.board.gate, "\(ours)", "\(self.allowed)"))
        }
    }
    /// allowed: no question needed. asked: iOS asked (its row is in Settings now). empty: nothing iOS would ask about (an
    /// empty clipboard, this app's own copy, or one that reads as nothing; tested on a real iPhone: reading this app's own copy
    /// back doesn't add the row): iOS asks the first time something copied in another app is read, and Open Settings works from then on.
    enum Asked { case allowed, asked, empty }
    /// Allow Paste's button. iOS lists Paste from Other Apps on this app's page in Settings only once it has asked about pasting
    /// here at least once, and only reading another app's copy makes it ask. So this reads what is on the clipboard now: iOS asks
    /// its own Allow Paste question, and from then on the row is in Settings. Nothing is sent. `.allowed`: it read without a
    /// question, so paste is allowed already. `.empty`: nothing on the clipboard, and iOS can't be made to ask.
    func askPaste(tries: Int = 0, _ done: @escaping (Asked) -> Void) {
        guard asks, !allowed else { return done(.allowed) }
        // iOS has asked here before, so its row is in Settings already: straight there, nothing to read or copy first.
        // (Before, this read the clipboard every time, and a copy it had already read told it nothing: "copy something first".)
        if pasteAsked { say("asked to paste: iOS asked before, straight to Settings"); return done(.asked) }
        // Empty, or only the Mac's Universal Clipboard copy (the sync never opens it): nothing iOS would ask about here.
        guard board.any, !board.remote else { return done(.empty) }
        // Another read is under way (it may be iOS's question itself): ask again once it's over, not before.
        guard !busy else {
            if tries < 20 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.askPaste(tries: tries + 1, done) } } else { done(.asked) }
            return
        }
        let began = Date(), token = startRead(), n = board.count
        board.read { [weak self] c in
            guard let self else { return }
            let size = c?.reduce(0) { $0 + $1.data.count } ?? 0
            // Answered after the 60 s read limit: something came back, so iOS asked and a person said Allow Paste.
            guard self.reading == token else { if size > 0 { self.pasteAsked = true }; self.readCount = n; return done(self.pasteAsked ? .asked : .empty) }
            self.reading = nil; self.busy = false
            let took = Date().timeIntervalSince(began)
            let ours = n == self.echoCount || n == self.readCount || (c.map { !$0.isEmpty && Copy(origin: self.me, date: Date(), pieces: $0).sum == self.boardSum } ?? false)
            // iOS's question waits on a person; a read it didn't ask about comes back at once. Reading another app's copy is
            // what puts Paste from Other Apps in Settings. This app's own copy is read without a question and puts nothing there
            // (checked on a real iPhone). Nothing back after a wait: the person said Don't Allow, and the row is there too.
            // Nothing back at once: iOS didn't ask (on the iPhone 17, 5 Dec: an app's copy whose app had gone read as 0 B in
            // 0.01 s, setup took it as asked and sent the person to a Settings page with no Paste from Other Apps on it).
            let refused = size == 0 && self.board.any && self.waited(took, 0)
            self.readCount = n; self.settled(n, c)
            if (size > 0 && !ours) || refused { self.pasteAsked = true }
            if size > 0, !ours, !self.waited(took, size) { self.allowed = true }
            self.say(String(format: "asked to paste: %d B in %.2f s (first look %.2f s), ours %@, kinds %@, asked %@, allowed %@", size, took, self.board.gate, "\(ours)", self.board.kinds, "\(self.pasteAsked)", "\(self.allowed)"))
            done(self.allowed ? .allowed : self.pasteAsked ? .asked : .empty)
        }
    }
    /// Setup's proof, back from Settings: a photo copied just now in the Safari view (another app's copy, never read here) is
    /// read once. Paste from Other Apps set to Allow: it reads at once, with no question. Still Ask: iOS asks first, and the read
    /// waits on the person's answer. Deny: it reads as nothing. Only the first is allowed. (Re-reading the copy iOS asked about
    /// before proves nothing: after a tap on iOS's Allow Paste, that same copy reads at once even with Settings left at Ask.)
    func checkPaste(tries: Int = 0, _ done: @escaping (Bool) -> Void) {
        guard asks else { return done(allowed) }
        guard board.any, !board.remote else { return done(false) }
        guard !busy else {
            if tries < 20 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.checkPaste(tries: tries + 1, done) } } else { done(false) }
            return
        }
        let began = Date(), token = startRead(), n = board.count
        board.read { [weak self] c in
            guard let self else { return }
            let size = c?.reduce(0) { $0 + $1.data.count } ?? 0
            guard self.reading == token else { self.readCount = n; return done(false) }
            self.reading = nil; self.busy = false
            let took = Date().timeIntervalSince(began)
            self.readCount = n; self.settled(n, c)
            let ok = size > 0 && !self.waited(took, size)
            self.pasteAsked = true; self.allowed = ok
            self.say(String(format: "paste proof: %d B in %.2f s (first look %.2f s), allowed %@", size, took, self.board.gate, "\(ok)"))
            done(ok)
        }
    }
    /// A read can wait on another app's promise that never comes (an app that quit before handing its copy over).
    /// After 60 s it is given up (long enough for a person to answer iOS's paste question): this clipboard is passed over,
    /// and the sync carries on with the next copy.
    private func startRead() -> UUID {
        let token = UUID(); reading = token; busy = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 60) { [weak self] in
            guard let self, self.reading == token else { return }
            self.reading = nil; self.busy = false; self.lastCount = self.board.count
            self.say("read gave up after 60 s: this clipboard is skipped")
        }
        return token
    }
    private func tick() {
        // Something unread here is looked at before a waiting copy may replace it.
        if let h = held, Date() >= retryAt, board.count == lastCount || !board.any { retryAt = Date().addingTimeInterval(3); if fill(h.0, h.1) { hold(nil); finish(h.0, .arrived, h.2); reply(h.0, .arrived, h.2, late: true) } }
        let n = board.count; if n != lastCount, n != noticedCount { noticedCount = n; noticed = lastLook; say("clipboard change number \(n) (dealt with \(lastCount))") }
        lastLook = Date(); if lastLook.timeIntervalSince(aliveSaved) > 30 { aliveSaved = lastLook; defaults.set(lastLook, forKey: "alive") }
        // Caught up with this clipboard: remember how it looks, for the next launch.
        if !busy, n == lastCount, n != handledCount, board.readable { handledCount = n; let s = board.shape; if s != handled { handled = s } }
        guard !busy, n != lastCount else { return }
        // Locked: iOS hides the clipboard and moves its change number. Nothing is copied here meanwhile, so nothing to read.
        if locked, !board.any { hide(n); lastCount = n; hidden = true; return }
        guard board.readable else { missed = true; return }
        // Usually the very copy that is on its way here: leave it, and let ours replace it.
        if board.remote { lastCount = n; launchRead = nil; know(); return say("Universal Clipboard copy, left alone") }
        // Unlocked, or opened after a lock: the clipboard dealt with before is showing again. Opening it would only make iOS
        // say "YummyOrange pasted from …", so it isn't opened.
        if same(n) {
            lastCount = n; hidden = false; missed = false; launchRead = nil; retryAt = .distantPast; known!.count = n; known!.hid = nil
            return say("the same clipboard is showing again: not read")
        }
        // This app's own write: reading it back never asks, so it's read even while Paste from Other Apps may be Ask.
        let echo = n == echoCount
        if asks, !allowed, !echo {
            // Moved while the app stayed in front: nothing was copied in another app meanwhile (none can be, with this one in front).
            // iOS moves the change number itself (tapping into Search did, on the iPhone 17), and reading now would only make it
            // ask about the copy that was already here. Not read; a copy made in another app is read once this app is back in front.
            if let f = frontSince, noticed > f { lastCount = n; know(); return say("change number moved with the app in front: not read") }
            guard !tried else { return }; tried = true
        }
        let began = Date(), token = startRead()
        board.read { [weak self] c in
            guard let self, self.reading == token else { return }
            self.reading = nil
            let took = Date().timeIntervalSince(began); self.busy = false
            // Reading takes milliseconds; a first look that waited means a person had to answer. Twice running, so one hiccup
            // doesn't stop the sync (once is enough when allowed was only taken on the person's word).
            let size = c?.reduce(0) { $0 + $1.data.count } ?? 0
            let ours = n == self.readCount || (c.map { !$0.isEmpty && Copy(origin: self.me, date: Date(), pieces: $0).sum == self.boardSum } ?? false)
            if self.asks, size > 0, !ours, !echo {
                self.pasteAsked = true
                // Allowed only on the person's word: one question from iOS is enough to take it back.
                if !self.waited(took, size) { self.allowed = true; self.slow = 0 } else { self.slow += 1; if self.slow > 1 || self.unsure { self.allowed = false } }
            }
            if took > 0.2 || self.board.gate > 0.2 { self.say(String(format: "read took %.2f s (first look %.2f s), %d B, allowed %@", took, self.board.gate, size, "\(self.allowed)")) }
            guard self.on, self.board.count == n else { return }     // changed while reading: the next look takes the newer one
            if self.board.any { self.know() } else if self.locked { self.hide(n) }
            self.lastCount = n
            // Emptied, or hidden by iOS while the phone is locked: not a copy, so it must not drop what waits.
            let skipped = self.board.skipped; if !skipped.isEmpty { self.notSent(skipped) }
            let at = self.launchRead; self.launchRead = nil
            // Unreadable or private here, while a newer copy from the other device waits: that one still goes on the clipboard.
            let newer = self.held.map { $0.0.date > self.noticed } ?? false
            // Nothing back although something is there: refused only if iOS made a person answer first (a slow read). A quick empty
            // answer is just as likely a copy with nothing this app takes (a .zip in Files, an empty text), so it changes nothing.
            guard let c else { if !self.board.any { self.hidden = true }; if self.board.any { if self.asks, self.waited(took, 0) { self.allowed = false; self.pasteAsked = true }; if newer { self.lastSum = ""; self.retryAt = .distantPast } else { self.keep() } }; return self.say("copied here: nothing readable") }
            // Hidden by a lock, or changed while reading wasn't allowed: the same contents as before aren't a new copy.
            let back = self.hidden || self.missed; self.hidden = false; self.missed = false
            guard c.contains(where: { !$0.data.isEmpty }) else { if newer { self.retryAt = .distantPast } else { self.keep() }; return self.say("copied here: private, not sent") }
            if back, !c.isEmpty, Copy(origin: self.me, date: Date(), pieces: c).sum == self.boardSum { self.retryAt = .distantPast; return self.say("the same clipboard is back") }
            // A sleeping app sees a copy late: one from the other device that came after it is the newer one.
            // A newer copy from the other device waits to replace this one: this one still goes out, dated before it.
            if let h = self.held, h.0.date > self.noticed { self.retryAt = .distantPast; self.say("a newer copy is waiting"); return self.copied(c, at: min(at ?? self.noticed, h.0.date.addingTimeInterval(-0.001)), older: true, echo: echo) }
            self.copied(c, at: self.held.map { max(at ?? Date(), $0.0.date.addingTimeInterval(0.001)) } ?? at, echo: echo)
        }
    }
    /// Something stays here only: what was copied before it on the other device must not replace it.
    private func keep() { lastDate = Date(); lastSum = ""; drop(); defaults.set(lastDate, forKey: "lastDate") }
    /// A copy made here. `at`: when, if not now. `older`: a newer copy waits to replace it, so it goes out without taking the clipboard's place.
    private func copied(_ pieces: [Piece], at: Date? = nil, older: Bool = false, echo: Bool = false) {
        let when = at ?? Date(), c = Copy(origin: me, date: when.addingTimeInterval(-backdate), pieces: pieces), was = boardSum; boardSum = c.sum
        // Dictation and text tools paste by putting words on the clipboard, pasting, and putting back what was there before.
        // That put-back, seconds after a copy, is the old clipboard, not a new copy: it isn't sent (the words are).
        if !older, !echo, c.sum == beforeSum, Date().timeIntervalSince(copiedAt) < 5 { return say("put back after a paste, not a new copy \(c.id.short)") }
        if !older { beforeSum = was; copiedAt = Date() }
        guard older || echo || c.sum != lastSum else { return }
        let d = pieces.count == 1 ? pieces[0].data : pieces.reduce(into: Data()) { $0.append($1.data) }
        if !older { lastSum = c.sum; lastDate = max(lastDate, when); drop(); defaults.set(lastDate, forKey: "lastDate") }
        do { try d.write(to: file(c), options: .atomic) } catch {
            say("copied here: couldn't save \(c.id.short): \((error as NSError).code)"); return show(Row(copy: c, end: .failed, way: nil, took: nil, note: "Couldn’t be saved on this \(me)"))
        }
        if echo { echoes.append(c.id); if echoes.count > 300 { echoes.removeFirst(echoes.count - 300) } }
        outbox[c.id] = c
        show(Row(copy: c, end: .sending, way: nil, took: nil)); look(c, d); say("copied here: \(c.type) \(d.count) B \(c.id.short)\(c.parts.map { " \(c.items) items \($0.count) parts" } ?? "")")
        send(c, d)
    }
    private func send(_ c: Copy, _ d: Data) {
        seen[c.id] = .sending
        guard near.offer(c, d) else { return upload(c) }
        DispatchQueue.main.asyncAfter(deadline: .now() + waitForNear) { [weak self] in
            guard let self, self.seen[c.id] == .sending, !self.near.moving.contains(c.id) else { return }
            self.say("no answer nearby \(c.id.short)"); self.upload(c)
        }
        safety(c)
    }
    /// Still not there after a while: up to iCloud as well, unless it is visibly on its way (a slow Bluetooth transfer still moving), then looked at again later.
    private func safety(_ c: Copy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + waitForFile) { [weak self] in
            guard let self, self.seen[c.id] == .sending else { return }
            if self.near.progressing(c.id) { return self.safety(c) }
            self.upload(c)
        }
    }
    /// A nearby line is back: the newest copy from here that didn't get through goes again.
    func relinked() {
        guard on else { return }
        for r in rows.reversed() where r.copy.origin == me && (r.end == .failed || r.end == .sending) && !restored.contains(r.id) && (me == "Mac" || !near.moving.contains(r.copy.id)) {
            guard let d = try? Data(contentsOf: file(r.copy), options: .alwaysMapped), let i = rows.firstIndex(where: { $0.id == r.id }) else { continue }
            rows[i].end = .sending; say("again \(r.copy.id.short)"); send(r.copy, d)
        }
        // Not in Recent any more but still not delivered: sent again all the same.
        for c in outbox.values.sorted(by: { $0.date < $1.date }) where seen[c.id] == .sending && !restored.contains(c.id) && !near.moving.contains(c.id) && !rows.contains(where: { $0.id == c.id }) {
            if let d = try? Data(contentsOf: file(c), options: .alwaysMapped) { say("again, not in Recent \(c.id.short)"); send(c, d) }
        }
    }
    private func resendRestored() {
        guard on else { return }
        for r in rows.reversed() where restored.contains(r.id) && r.end == .sending { if let d = try? Data(contentsOf: file(r.copy), options: .alwaysMapped) { say("again after restart \(r.id.short)"); send(r.copy, d) } }
        restored = []
    }
    /// Photos and videos sent from this app: picked here, or handed over by the share add-on. To the other device and into Recent,
    /// without touching this clipboard. The files become the copy's own (moved, not copied, when there's one).
    /// False only while sync is off: then the files wait where they are.
    @discardableResult func send(files: [URL], as made: Copy? = nil, from: String = "picked", sent: (Copy) -> Void = { _ in }) -> Bool {
        guard on else { say("send: sync is off, \(files.count) file(s) wait"); return false }
        guard let c = made ?? Copy.of(files: files, origin: me) else { say("send: nothing readable"); return true }
        guard outbox[c.id] == nil, !rows.contains(where: { $0.id == c.id }) else { return true }
        guard c.size < Near.limit else { say("send: \(c.size) B is over the limit"); show(Row(copy: c, end: .failed, way: nil, took: 0, note: "Not sent: over the 1 GB a copy can carry")); return true }
        let fm = FileManager.default, dest = file(c)
        do {
            if files.count == 1 {
                // Moved already by an earlier try that was cut short: the file in place is it.
                if fm.fileExists(atPath: files[0].path) { try? fm.removeItem(at: dest); try fm.moveItem(at: files[0], to: dest) }
            } else {
                let part = dest.appendingPathExtension("part"); fm.createFile(atPath: part.path, contents: nil)
                let w = try FileHandle(forWritingTo: part); defer { try? w.close() }
                for u in files {
                    let r = try FileHandle(forReadingFrom: u); defer { try? r.close() }
                    while try autoreleasepool(invoking: { () -> Bool in guard let d = try r.read(upToCount: 1 << 20), !d.isEmpty else { return false }; try w.write(contentsOf: d); return true }) {}
                }
                try? fm.removeItem(at: dest); try fm.moveItem(at: part, to: dest)
            }
        } catch { say("send: couldn't keep \(c.id.short): \((error as NSError).code)"); show(Row(copy: c, end: .failed, way: nil, took: nil, note: "Couldn’t be saved on this \(me)")); return true }
        guard let d = try? Data(contentsOf: file(c), options: .alwaysMapped), Copy.sum(d) == c.sum else { say("send: files changed \(c.id.short)"); show(Row(copy: c, end: .failed, way: nil, took: nil, note: "Changed while being read")); return true }
        outbox[c.id] = c
        show(Row(copy: c, end: .sending, way: nil, took: nil)); look(c, d); say("\(from): \(c.kind) \(c.size) B \(c.id.short)")
        sent(c); send(c, d); return true
    }
    /// Cloud finished with an upload: sent, or stopped (sync off). Either way it may be uploaded again later.
    func cloudDone(_ id: UUID, sent: Bool) { uploaded.remove(id); if sent { inCloud.insert(id); outbox.removeValue(forKey: id); onUploaded(id) } }
    /// A copy whose file is gone before it could go up: shown as not sent.
    func lost(_ c: Copy) { outbox.removeValue(forKey: c.id); if let i = rows.firstIndex(where: { $0.id == c.id }) { rows[i].note = "File gone" }; finish(c, .failed, nil) }
    /// Files the clipboard read left out: each gets a row saying why, on this device.
    func notSent(_ s: [(name: String, why: String)]) {
        for f in s { show(Row(copy: Copy(origin: me, date: Date(), type: "public.data", name: f.name, size: 0, sum: "", parts: nil), end: .failed, way: nil, took: 0, note: f.why)) }
        say("copied here: \(s.count) file(s) not sent")
    }
    /// The way a copy is going right now, shown on its row while it goes: Wi-Fi, Cable, Bluetooth or iCloud.
    func routing(_ id: UUID, _ w: Way) {
        guard let i = rows.firstIndex(where: { $0.id == id }), rows[i].end == .sending else { return }
        let cable = w == .wifi && wired
        guard rows[i].way != w || rows[i].cable != cable || rows[i].parked else { return }
        rows[i].way = w; rows[i].cable = cable; rows[i].parked = false; onRow(rows[i])
    }
    func upload(_ c: Copy) {
        guard let cloud else { return finish(c, .failed, nil) }
        guard seen[c.id] == .sending else { return }
        // In iCloud already: the other device collects it from there. Never uploaded twice.
        if inCloud.contains(c.id) { return routing(c.id, .icloud) }
        // No internet here: kept, and not tried over and over. It goes the moment the internet is back (relinked()), or a nearby way opens first.
        // A copy still on its way nearby (queued on the Bluetooth stream) isn't waiting for anything: left as it is.
        guard here.online else { if !near.moving.contains(c.id) { park(c.id) }; return }
        // Going up already (a nearby try failed meanwhile): the label goes back to iCloud.
        guard uploaded.insert(c.id).inserted else { return routing(c.id, .icloud) }
        routing(c.id, .icloud); cloud.send(c, file(c))
    }
    /// A copy waiting for the internet: its row says so, here and in the small window.
    private func park(_ id: UUID) {
        guard let i = rows.firstIndex(where: { $0.id == id }), rows[i].end == .sending, !rows[i].parked else { return }
        rows[i].parked = true; rows[i].way = nil; rows[i].done = nil; say("no internet: \(id.short) waits for it"); onRow(rows[i])
    }
    /// The other device has answered about a copy of ours.
    func answered(_ id: UUID, _ e: End, _ way: Way, at: Date) {
        if [End.arrived, .older, .waiting].contains(e) { outbox.removeValue(forKey: id); cloud?.stopUpload(id); if way != .bluetooth { near.stopStream(id) } }
        if e == .failed { inCloud.remove(id); uploaded.remove(id) }
        guard let r = rows.first(where: { $0.id == id }) else {      // a share whose row isn't in yet: kept, the furthest answer wins
            if let x = early[id], Self.rank(x.end) >= Self.rank(e) { return }
            if early.count >= 200, let old = early.min(by: { $0.value.at < $1.value.at })?.key { early.removeValue(forKey: old) }
            early[id] = Early(end: e, way: way, at: at); return
        }
        // Answers can come late and out of order (two routes, iCloud pages): only a step forward counts.
        guard r.copy.origin == me, Self.rank(e) > Self.rank(r.end) else { return }
        seen[id] = e; near.moving.remove(id)
        finish(r.copy, e, way, took: way == .icloud ? Date().timeIntervalSince(r.copy.date) : at.timeIntervalSince(r.copy.date))
    }
    private static func rank(_ e: End) -> Int { switch e { case .sending: 0; case .failed: 1; case .waiting: 2; case .arrived, .older: 3 } }
    func wants(_ id: UUID) -> Bool { seen[id] == nil && !near.moving.contains(id) }
    func known(_ id: UUID) -> End? { seen[id] }
    /// A copy from the other device.
    /// A copy from the other device. `src`: its contents already in a file of their own (a big download), moved in rather than written again.
    @discardableResult func arrived(_ c: Copy, _ d: Data, _ way: Way, src: URL? = nil) -> Took {
        if way == .icloud, c.origin != me { sameAccount() }
        near.moving.remove(c.id)
        guard on else { return .later }
        guard c.origin != me else { return .taken }
        // Here already (sent again, or by two ways at once): answered again, since the first answer may have been lost.
        if let e = seen[c.id] { if e != .sending { reply(c, e, way, late: true) }; if way != .bluetooth { near.stopStream(c.id) }; return .taken }
        guard Copy.sum(d) == c.sum, c.pieces(d) != nil else { say("arrived damaged \(c.id.short), refused"); return .damaged }
        // Something copied here hasn't been read yet (a read under way, a question unanswered, the app not allowed to read now):
        // it must be read and sent first, so the newer copy from the other device waits instead of overwriting it.
        if board.count != lastCount, !busy { tick() }
        let unread = busy || board.count != lastCount
        rows.removeAll { $0.id == c.id }      // an earlier try that couldn't be saved
        do {
            if let src { try? FileManager.default.removeItem(at: file(c)); try FileManager.default.moveItem(at: src, to: file(c)) } else { try d.write(to: file(c), options: .atomic) }
        } catch {
            // Not marked as had: the sender shows Not Sent and sends again, and that try is taken.
            say("couldn't save \(c.id.short): \((error as NSError).code)"); show(Row(copy: c, end: .failed, way: way, took: nil, note: "Couldn’t be saved on this \(me). It will come again."))
            reply(c, .failed, way, late: false); return .later
        }
        show(Row(copy: c, end: .sending, way: way, took: nil)); look(c, d)
        var e = End.older
        if c.date > lastDate {
            lastDate = c.date; lastSum = c.sum; defaults.set(lastDate, forKey: "lastDate")
            drop(); if !unread, fill(c, d) { e = .arrived } else { e = .waiting; hold((c, d, way)) }
        }
        seen[c.id] = e; finish(c, e, way); reply(c, e, way, late: false)
        if way != .bluetooth { near.stopStream(c.id) }      // a slow Bluetooth transfer of the same copy, still going
        return .taken
    }
    /// A newer copy goes on the clipboard instead of one still waiting for the unlock; that one stays in Recent.
    private func drop() { if let h = held { hold(nil); finish(h.0, .older, h.2); reply(h.0, .older, h.2, late: true) } }
    /// What waits for a clipboard that can't be filled yet also survives the app being closed.
    private func hold(_ h: (Copy, Data, Way)?) { held = h; defaults.set(h.flatMap { try? JSONEncoder().encode($0.0) }, forKey: "held"); defaults.set(h == nil ? nil : noticed, forKey: "heldNoticed"); defaults.set(h == nil ? nil : noticedCount, forKey: "heldCount") }
    private func fill(_ c: Copy, _ d: Data) -> Bool { let ok = board.write(c, d, file(c)); if ok { lastCount = board.count; lastFilled = c.id; launchRead = nil; know(); filled(c); if check { let h = board.holds(c, d); DispatchQueue.main.async { self.say("\(h ? "verified" : "MISMATCH") \(c.id.short)") } } }; return ok }
    /// Remembers what is really on the clipboard now; the system may hand it back in other forms than it got.
    private func filled(_ c: Copy) {
        boardSum = c.sum; hidden = false; guard asks, c.size < 20_000_000 else { return }
        let n = board.count; board.read { [weak self] p in guard let self, let p, !p.isEmpty, self.board.count == n else { return }; self.boardSum = Copy(origin: c.origin, date: c.date, pieces: p).sum }
    }
    private func reply(_ c: Copy, _ e: End, _ way: Way, late: Bool) { if !near.answer(c.id, e, way) || way == .icloud { cloud?.answer(c.id, e, way) } }
    /// Puts an earlier copy back on this clipboard, which sends it again.
    func again(_ r: Row) { if let d = try? Data(contentsOf: file(r.copy), options: .alwaysMapped) { lastSum = ""; if board.write(r.copy, d, file(r.copy)) { lastCount = board.count; lastFilled = r.id; know(); if let p = r.copy.pieces(d) { copied(p) } } } }

    /// A copy as files other apps can open: one per thing copied (three photos: three files), named as they came.
    /// A copy of one thing is its own file; several are cut out of the block once, into a folder beside it. Empty: its file is gone.
    /// Safe off the main thread (big videos are copied a megabyte at a time).
    func openable(_ c: Copy) -> [URL] {
        let f = file(c), fm = FileManager.default
        guard fm.fileExists(atPath: f.path) else { return [] }
        guard let parts = c.parts, !parts.isEmpty, parts.reduce(0, { $0 + $1.size }) == c.size else { return [f] }
        var at: [Int] = [], n = 0
        for p in parts { at.append(n); n += p.size }
        // Each thing once, in the form that shows it best: the picture, film or document over the text beside it, plain text over formatted.
        func rank(_ t: String) -> Int { let u = UTType(t) ?? .data; return u.conforms(to: .plainText) ? 2 : u.conforms(to: .text) ? 1 : 3 }
        var best: [Int: Int] = [:], order: [Int] = []
        for (i, p) in parts.enumerated() {
            if let k = best[p.item] { if rank(p.type) > rank(parts[k].type) { best[p.item] = i } } else { best[p.item] = i; order.append(p.item) }
        }
        let dir = f.deletingLastPathComponent().appendingPathComponent(c.kind)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        var out: [URL] = [], names: Set<String> = []
        for (k, item) in order.enumerated() {
            let i = best[item]!, p = parts[i], ut = UTType(p.type) ?? .data
            var name = ((p.name ?? "") as NSString).lastPathComponent
            if name.isEmpty || name == "." || name == ".." || name.hasPrefix(".") { name = "\(Copy.kind(ut)) \(k + 1).\(ut.preferredFilenameExtension ?? "data")" }
            while !names.insert(name.lowercased()).inserted { name = "\(k + 1) \(name)" }
            let u = dir.appendingPathComponent(name)
            if fm.fileExists(atPath: u.path) || Self.cut(f, at[i], p.size, to: u) { out.append(u) }
        }
        return out
    }
    /// Bytes from one file into a new one, a megabyte at a time; the new file appears only once it is whole.
    private static func cut(_ from: URL, _ offset: Int, _ count: Int, to: URL) -> Bool {
        let fm = FileManager.default, part = to.appendingPathExtension("part")
        guard let r = try? FileHandle(forReadingFrom: from), fm.createFile(atPath: part.path, contents: nil), let w = try? FileHandle(forWritingTo: part) else { return false }
        defer { try? r.close() }
        do {
            try r.seek(toOffset: UInt64(offset)); var left = count
            while left > 0, try autoreleasepool(invoking: { () -> Bool in guard let d = try r.read(upToCount: min(left, 1 << 20)), !d.isEmpty else { return false }; try w.write(contentsOf: d); left -= d.count; return true }) {}
            try w.close()
            guard left == 0 else { try? fm.removeItem(at: part); return false }
            try fm.moveItem(at: part, to: to); return true
        } catch { try? w.close(); try? fm.removeItem(at: part); return false }
    }
    /// Whether this copy's contents are still kept here (sent, received or waiting), so it can be opened.
    func kept(_ c: Copy) -> Bool { c.size > 0 && FileManager.default.fileExists(atPath: file(c).path) }

    /// Names come from the other device: keep only the last part.
    func file(_ c: Copy) -> URL {
        let d = folder.appendingPathComponent(c.id.uuidString); try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        let n = c.parts == nil ? ((c.name ?? "") as NSString).lastPathComponent : "Copy.data"
        return d.appendingPathComponent(n.isEmpty || n == "." || n == ".." || n == "/" ? "\(c.kind).\(c.ut.preferredFilenameExtension ?? "data")" : n)
    }
    private func show(_ r: Row) {
        withAnimation(.spring(response: 0.35, dampingFraction: 1)) { rows.insert(r, at: rows.firstIndex { $0.copy.date < r.copy.date } ?? rows.count) }
        // Never a copy of ours that still has to go out: relinked() sends those again from their rows.
        while rows.count > 100, let k = rows.lastIndex(where: { !($0.copy.origin == me && $0.end == .sending) }) { let r = rows.remove(at: k); if !needs(r.id) { try? FileManager.default.removeItem(at: folder.appendingPathComponent(r.id.uuidString)) } }
        onChange()
    }
    /// Files still needed: copies not delivered or uploaded yet, the one waiting for the clipboard, the one on it. The day-old sweep takes the rest later.
    private func needs(_ id: UUID) -> Bool { outbox[id] != nil || held?.0.id == id || id == lastFilled || cloud?.pendingIDs.contains(id) == true || rows.contains { $0.id == id && $0.end == .sending } }
    /// Sent from the share sheet by the add-on: shown here too, in date order. Through iCloud it shows as sending until the Mac answers.
    func shared(_ e: Shelf.Entry) {
        guard !rows.contains(where: { $0.id == e.copy.id }) else { return }
        let first: End = e.way == .icloud ? .sending : .arrived
        seen[e.copy.id] = first
        say(String(format: "shared %@ %d B: Photos %.1f s, fingerprint %.1f s, then %@ %.1f s", e.copy.kind, e.copy.size, e.photos ?? -1, e.check ?? -1, e.way.rawValue, e.took))
        if let o = e.offered { say("shared: Photos offered \(o.joined(separator: ", ")); asked for \(e.asked ?? "?")") }
        let image = e.thumb.flatMap { CGImageSourceCreateWithData($0 as CFData, nil) }.flatMap { CGImageSourceCreateImageAtIndex($0, 0, nil) }
        let r = Row(copy: e.copy, end: first, way: e.way, took: first == .arrived ? e.took : nil, peek: Peek(name: e.copy.name, image: image))
        withAnimation(.spring(response: 0.35, dampingFraction: 1)) { rows.insert(r, at: rows.firstIndex { $0.copy.date < r.copy.date } ?? rows.count) }
        while rows.count > 100, let k = rows.lastIndex(where: { !($0.copy.origin == me && $0.end == .sending) }) { rows.remove(at: k) }
        if let x = early.removeValue(forKey: e.copy.id) { answered(e.copy.id, x.end, x.way, at: x.at) }
    }
    /// Works out what a copy looks like, away from the main thread.
    private func look(_ c: Copy, _ d: Data) {
        let u = file(c)
        Task.detached(priority: .utility) { let p = await Peek.make(c, d, u); await MainActor.run { if let i = self.rows.firstIndex(where: { $0.id == c.id }) { self.rows[i].peek = p } } }
    }
    private func finish(_ c: Copy, _ e: End, _ way: Way?, took: TimeInterval? = nil) {
        guard let i = rows.firstIndex(where: { $0.id == c.id }) else { return }
        rows[i].end = e; rows[i].parked = false; if let way { rows[i].way = way; rows[i].cable = way == .wifi && wired }; rows[i].took = max(0, took ?? Date().timeIntervalSince(c.date))
        seen[c.id] = e; onChange(); onRow(rows[i])
        say("\(c.origin == me ? "to \(other)" : "from \(other)") \(c.type) \(c.size) B \(e.rawValue) by \(way?.rawValue ?? "-") \(String(format: "%.2f s", rows[i].took!)) \(c.id.short)")
    }
    /// A log of types, sizes and times. Never contents or names.
    func say(_ s: String) {
        if mirror { DispatchQueue.main.async { var m = Msg("note"); m.plan = s; self.near.push(m) } }
        let d = Data("\(Self.clock.string(from: Date())) \(s)\n".utf8), u = folder.deletingLastPathComponent().appendingPathComponent("\(me).log")
        if let h = try? FileHandle(forWritingTo: u) { h.seekToEndOfFile(); h.write(d); try? h.close() } else { try? d.write(to: u) }
    }
    static let clock: DateFormatter = { let f = DateFormatter(); f.dateFormat = "dd HH:mm:ss.SSS"; return f }()
}
extension UUID { var short: String { String(uuidString.prefix(4)) } }

/// One line in Recent, the same on both devices: what was copied, where from, and what became of it.
struct RowView: View {
    let row: Row, me: String
    @ScaledMetric(relativeTo: .body) private var side = 40.0
    private var other: String { me == "Mac" ? "iPhone" : "Mac" }
    var body: some View {
        HStack(spacing: 12) {
            thumb.frame(width: side, height: side).clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).lineLimit(2)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Label(word, systemImage: sign).labelStyle(TrailingIcon()).foregroundStyle(row.end == .failed ? Color.red : .secondary)
                if let detail { Text(detail).font(.subheadline).foregroundStyle(.secondary) }
            }.monospacedDigit().fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
    @ViewBuilder private var thumb: some View {
        if let i = row.peek?.image { Image(decorative: i, scale: 1).resizable().scaledToFill() }
        else { Image(systemName: row.copy.symbol).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity).background(.quaternary) }
    }
    /// The words themselves, the file's name, or what kind of thing it is.
    private var title: String { row.peek?.text ?? row.peek?.name ?? row.copy.kind }
    private var subtitle: String {
        if let n = row.note { return n }
        var s: [String] = []
        let size = row.copy.size.formatted(.byteCount(style: .file))
        if row.peek?.text == nil { s.append(title == row.copy.kind ? size : "\(row.copy.kind), \(size)") } else if row.copy.size > 0 { s.append(size) }
        s.append("From \(row.copy.origin)"); s.append(row.copy.date.formatted(date: .omitted, time: .shortened))
        return s.joined(separator: " · ")
    }
    private var word: String {
        switch row.end {
        case .sending: row.parked ? "Waiting" : (row.copy.origin == me ? "Sending" : "Receiving") + (row.done.map { " \(Int($0 * 100))%" } ?? "")
        case .arrived: row.copy.origin == me ? "Sent" : "Received"
        case .waiting: row.copy.origin == me ? "Waiting on \(other)" : "Waiting"
        case .older: row.copy.origin == me ? "Sent" : "Received"
        case .failed: row.copy.origin == me ? "Not Sent" : "Not Saved"
        }
    }
    /// How it went, and how long it took.
    private var route: String? { row.way.map { $0 == .wifi && row.cable ? "Cable" : $0.rawValue } }
    private var detail: String? {
        guard row.end != .sending else { return row.parked ? "No internet" : route.map { "via \($0)" } }
        let took = row.end == .arrived || row.end == .older ? row.took.map { $0 < 0.05 ? "instant" : $0.formatted(.number.precision(.fractionLength($0 < 10 ? 1 : 0))) + " s" } : nil
        let d = [route, took].compactMap { $0 }
        return d.isEmpty ? nil : d.joined(separator: ", ")
    }
    private var sign: String { row.parked && row.end == .sending ? "wifi.slash" : [.sending: "arrow.up.arrow.down", .arrived: "checkmark", .waiting: "hourglass", .older: "checkmark", .failed: "exclamationmark.triangle"][row.end]! }
}
struct TrailingIcon: LabelStyle {
    func makeBody(configuration c: Configuration) -> some View { HStack(spacing: 6) { c.title; c.icon.imageScale(.small).accessibilityHidden(true) } }
}
/// A device, route or account and how it stands, in a word and a symbol.
struct RouteView: View {
    let name: String, value: String, good: Bool
    var warn = false, symbol: String? = nil
    var body: some View {
        LabeledContent {
            Label(value, systemImage: good ? "checkmark.circle.fill" : warn ? "exclamationmark.triangle.fill" : "circle").labelStyle(RouteStyle(good: good, warn: warn))
        } label: {
            if let symbol { Label(name, systemImage: symbol) } else { Text(name) }
        }
    }
    private struct RouteStyle: LabelStyle {
        let good: Bool, warn: Bool
        func makeBody(configuration c: Configuration) -> some View { HStack(spacing: 6) { c.title.foregroundStyle(.secondary); c.icon.foregroundStyle(good ? Color.green : warn ? .orange : .secondary).accessibilityHidden(true) } }
    }
}
/// The other device, its routes and the Apple Account, as one section on both devices.
struct LinkSection: View {
    @ObservedObject var sync: Sync
    var bluetooth: String
    var body: some View {
        let other = sync.me == "Mac" ? "iPhone" : "Mac", a = sync.accountNote
        Section {
            RouteView(name: sync.otherDevice ?? other, value: sync.reach.0, good: sync.reach.1, symbol: other == "Mac" ? "laptopcomputer" : "iphone")
            RouteView(name: "Bluetooth", value: fast(bluetooth, .bluetooth), good: sync.ways.contains(.bluetooth))
            RouteView(name: sync.wired ? "Cable" : "Wi-Fi", value: fast(sync.ways.contains(.wifi) ? "Connected" : sync.on ? "Looking" : "Off", .wifi), good: sync.ways.contains(.wifi))
            RouteView(name: "iCloud", value: fast(sync.cloud == nil ? "Not Set Up" : sync.cloudNote, .icloud), good: sync.ways.contains(.icloud))
            RouteView(name: "Apple Account", value: a, good: a == "Same on Both", warn: a == "Different Accounts" || a == "Not Signed In")
        } header: { Text(other) } footer: {
            if a == "Different Accounts" { Text("iCloud carries copies only between devices on the same Apple Account.") }
            else if sync.on, sync.otherDevice == nil { Text("Open YummyOrange on the \(other).") }
            else if let n = sync.routeNote { Text(n) }
        }
    }
    private func fast(_ v: String, _ w: Way) -> String { ["Connected", "Ready"].contains(v) ? sync.speed(w).map { "\(v), \($0)" } ?? v : v }
}
