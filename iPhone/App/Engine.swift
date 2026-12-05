import CloudKit
import PhotosUI
import QuickLook
import SwiftUI
import UIKit
import UniformTypeIdentifiers

final class PhoneBoard: Board {
    let pb: UIPasteboard, queue = DispatchQueue(label: "read")
    init(_ pb: UIPasteboard) { self.pb = pb }
    var count: Int { pb.changeCount }
    var any: Bool { pb.numberOfItems > 0 }
    var remote: Bool { (pb.types(forItemSet: nil) ?? []).contains { $0.contains("com.apple.is-remote-clipboard") } }
    var shape: String { "\(pb.changeCount) " + (pb.types(forItemSet: nil) ?? []).map { $0.joined(separator: ",") }.joined(separator: "|") }
    var kinds: String { (pb.types(forItemSet: nil) ?? []).map { $0.filter { !Picker.secret.contains($0) }.joined(separator: ",") }.filter { !$0.isEmpty }.joined(separator: "|") }
    /// iOS shows the clipboard to an app in front, or one whose small window is showing; asking at other times only marks the copy as seen.
    var readable: Bool { UIApplication.shared.applicationState == .active || LittleWindow.shared.showing }
    /// How long the last read's first look at the copy took (see Board.gate). Main thread.
    private(set) var gate = 0.0
    func read(_ done: @escaping ([Piece]?) -> Void) {
        let task = UIApplication.shared.beginBackgroundTask(withName: "read")
        queue.async { [self, pb] in
            let all = (pb.types(forItemSet: nil) ?? []).prefix(Picker.most); var out: [Piece]? = [], first = 0.0
            let marks = Set(all.flatMap { $0 }).intersection(Picker.secret); if !marks.isEmpty { DispatchQueue.main.async { sync.say("marked \(marks.sorted())") } }
            if marks.isEmpty {
                // The first look at the copy itself: when iOS asks a person about pasting, it waits for the answer here.
                let t = Date(); let names = pb.itemProviders.map(\.suggestedName); first = Date().timeIntervalSince(t)
                for (i, types) in all.enumerated() { out! += Self.item(pb, i, types, i < names.count ? names[i] : nil) }
            }
            // Nothing readable (or only a Universal Clipboard copy, which isn't opened): nil, never an empty list.
            if out?.isEmpty ?? true { out = nil }
            DispatchQueue.main.async { self.gate = first; done(out); UIApplication.shared.endBackgroundTask(task) }
        }
    }
    private static func item(_ pb: UIPasteboard, _ i: Int, _ types: [String], _ name: String?) -> [Piece] {
        let at = IndexSet(integer: i)
        func data(_ t: String) -> Data? { pb.data(forPasteboardType: t, inItemSet: at)?.first }
        func text() -> String? {
            for t in types where UTType(t).map({ $0.conforms(to: .plainText) }) ?? false { if let d = data(t), let s = String(data: d, encoding: t.contains("utf16") ? .utf16 : .utf8) { return s } }
            for t in types where t == "public.url" { if let v = pb.values(forPasteboardType: t, inItemSet: at)?.first { return (v as? URL)?.absoluteString ?? (v as? Data).flatMap { String(data: $0, encoding: .utf8) } ?? v as? String } }
            return i == 0 ? pb.string : nil
        }
        var p = Picker.pick(i, types, text: text, picture: {
            for t in Picker.pictures where types.contains(t) { if let d = data(t), !d.isEmpty { return (t, d) } }
            guard types.contains(where: { UTType($0)?.conforms(to: .image) ?? false || $0 == "com.apple.uikit.image" }) else { return nil }
            return (pb.values(forPasteboardType: "com.apple.uikit.image", inItemSet: at)?.first as? UIImage ?? (i == 0 ? pb.image : nil))?.pngData().map { ("public.png", $0) }
        }, data: data)
        if p.isEmpty, let t = types.first(where: { UTType($0) != nil }) ?? types.first, let d = data(t), !d.isEmpty { p = [Piece(item: i, type: t, name: nil, data: d)] }
        if p.count == 1, let n = name, !n.isEmpty, !p[0].ut.conforms(to: .plainText) {
            let e = p[0].ut.preferredFilenameExtension; p[0].name = (n as NSString).pathExtension.isEmpty && e != nil ? "\(n).\(e!)" : n
        }
        return p
    }
    /// For this iPhone only, so Apple's Universal Clipboard doesn't send it back.
    func write(_ c: Copy, _ d: Data, _ file: URL) -> Bool {
        let n = pb.changeCount; var items: [[String: Any]] = [], last = -1
        guard let ps = c.pieces(d) else { return false }
        for p in ps { if p.item != last { items.append([:]); last = p.item }; items[items.count - 1][p.ut.conforms(to: .plainText) && p.name == nil ? Picker.plain : p.type] = p.data }
        if ps.contains(where: { $0.name != nil }) {
            // Providers carry the file name, plain items can't.
            pb.setItemProviders(items.enumerated().map { i, it in
                let v = NSItemProvider(), name = ps.first { $0.item == i }?.name; v.suggestedName = name.map { ($0 as NSString).deletingPathExtension }
                for (t, d) in it { v.registerDataRepresentation(forTypeIdentifier: t, visibility: .all) { $0(d as? Data, nil); return nil } }
                return v
            }, localOnly: true, expirationDate: nil)
        } else { pb.setItems(items, options: [.localOnly: true]) }
        return pb.changeCount != n
    }
    func holds(_ c: Copy, _ d: Data) -> Bool {
        guard let ps = c.pieces(d), pb.numberOfItems == c.items else { return false }
        return ps.allSatisfy { p in pb.data(forPasteboardType: p.ut.conforms(to: .plainText) && p.name == nil ? Picker.plain : p.type, inItemSet: IndexSet(integer: p.item))?.first == p.data }
    }
}

let sync: Sync = {
    #if targetEnvironment(simulator)
    let cloud: Cloud? = nil
    #else
    let cloud: Cloud? = Cloud("iCloud.com.yummyorange.app", zone: Pairing.zone)
    #endif
    let b = UIPasteboard.general
    return Sync(me: "iPhone", board: PhoneBoard(b), near: PhoneNear(), cloud: cloud, folder: URL.cachesDirectory.appending(path: "Copies"))
}()

/// Files the share add-on handed over: this app sends them (nearby or iCloud) so the share sheet could close at once.
func takeHanded() {
    for (c, fs, box, left) in Shelf.handed() {
        // Sent now, so it's the newest copy on the Mac too, even if it waited here a while.
        var now = c; now.date = Date()
        guard sync.send(files: fs, as: now, from: "shared", sent: { Done.watch($0) }) else { continue }
        try? FileManager.default.removeItem(at: box)
        if left > 0 { sync.notSent([(name: "\(left) from Photos", why: "Not sent: Photos couldn’t hand them over")]) }
    }
    for (n, why) in Shelf.takeFailed() { sync.notSent([(name: "\(n) from Photos", why: why)]) }
}
/// Photos and videos sent from Photos or the picker: their state goes to the share sheet while it's open, and to the small window,
/// which floats over whatever app is in use: "Sending to Mac 40%", then "On Mac" for a few seconds, then back to normal.
/// No notification and no permission: nothing interrupts.
enum Done {
    private static var watched: [UUID: String] = [:]
    /// While this is in the future, the small window belongs to a send, not to the last clipboard copy.
    static var until = Date.distantPast
    static func watch(_ c: Copy) { watched[c.id] = c.name ?? c.kind; Shelf.tell(c.id, .init(text: "Sending to your Mac…", done: nil, over: false)); show("Sending to Mac", c.name ?? c.kind, 0, "arrow.up", 3600, .sending) }
    static func row(_ r: Row) {
        guard let name = watched[r.id] else { return }
        let mac = sync.otherDevice ?? "your Mac"
        switch r.end {
        case .sending where r.parked:
            Shelf.tell(r.id, .init(text: "No internet. It goes to \(mac) the moment it can.", done: nil, over: false))
            show("Waiting for Internet", name, nil, "wifi.slash", 3600, .waiting)
        case .sending:
            Shelf.tell(r.id, .init(text: r.done.map { "Sending to \(mac)… \(Int($0 * 100))%" } ?? "Sending to \(mac)…", done: r.done, over: false))
            let via = r.way.map { $0 == .wifi && r.cable ? "Cable" : $0.rawValue }
            show(via.map { "Sending via \($0)" } ?? "Sending to Mac", r.done.map { "\(name) · \(Int($0 * 100))%" } ?? name, r.done ?? 0, "arrow.up", 3600, .sending)
        case .arrived:
            watched.removeValue(forKey: r.id); Shelf.tell(r.id, .init(text: "On \(mac). Paste with ⌘V.", done: 1, over: true))
            show("On Your Mac", "\(name) · ⌘V to paste", nil, "checkmark", 6, .done, shine: true)
        case .waiting:
            watched.removeValue(forKey: r.id); Shelf.tell(r.id, .init(text: "On \(mac). On its clipboard in a moment.", done: 1, over: true))
            show("On Your Mac", "\(name) · clipboard in a moment", nil, "checkmark", 6, .done, shine: true)
        case .older:
            watched.removeValue(forKey: r.id); Shelf.tell(r.id, .init(text: "On \(mac), in Recent. Something newer is on its clipboard.", done: 1, over: true))
            show("On Your Mac", "\(name) · in its Recent", nil, "tray.and.arrow.down", 6, .done, shine: true)
        case .failed:
            watched.removeValue(forKey: r.id); Shelf.tell(r.id, .init(text: "Couldn’t send it. Open YummyOrange to see why.", done: nil, over: true))
            show("Not Sent", name, nil, "exclamationmark", 8, .failed)
        }
    }
    static func uploaded(_ id: UUID) {
        guard let name = watched[id] else { return }
        Shelf.tell(id, .init(text: "In iCloud. \(sync.otherDevice ?? "Your Mac") gets it when it’s online.", done: 1, over: false))
        show("In iCloud", "\(name) · Mac gets it when online", nil, "icloud.and.arrow.up", 6, .sending, shine: true)
    }
    private static func show(_ title: String, _ detail: String, _ progress: Double?, _ symbol: String, _ seconds: Double, _ tone: Tone, shine: Bool = false) {
        LittleWindow.shared.show(title, detail, progress: progress, symbol: symbol, tone: tone, shine: shine)
        until = Date().addingTimeInterval(seconds)
        // Once it has said its piece, the window goes back to showing the last copy.
        if seconds < 60 { DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { if Date() >= until { back() } } }
    }
    /// The newest copy shown last time: a different one from the Mac is new, and lights the window up for a few seconds.
    /// `primed`: the first look after launch only learns what is there; from then on a new copy from the Mac shines.
    /// One held for a locked phone shines when it reaches the clipboard after unlock, when the window can be seen.
    private static var lastTop: UUID?, primed = false
    static func back() {
        defer { primed = true }
        guard let r = sync.rows.first else { return LittleWindow.shared.show("YummyOrange", "", symbol: "doc.on.clipboard", tone: .idle) }
        let fresh = primed && r.id != lastTop && r.copy.origin != sync.me && [End.arrived, .older].contains(r.end)
        if r.end != .sending && r.end != .waiting { lastTop = r.id }
        let what = "\(r.copy.kind) from \(r.copy.origin)"
        if fresh { return show(what, r.end == .arrived ? "On your clipboard" : "In Recent", nil, "arrow.down", 4, .done, shine: true) }
        LittleWindow.shared.show(what, r.copy.date.formatted(date: .omitted, time: .shortened), symbol: r.copy.symbol, tone: .idle)
    }
}
/// Agrees the pair key with iCloud: at launch, on an Apple Account change, and on every return to the app until it has in
/// this run. After a failure, again every 30 seconds while the app is in front or its floating window is open.
enum Pair {
    private static var retrying = false
    static func settle() {
        guard Pairing.useCloud else { return }
        Pairing.settle(log: { sync.say($0) }) { ok in
            guard !ok, !retrying else { return }
            retrying = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
                retrying = false
                if !Pairing.confirmed, UIApplication.shared.applicationState == .active || LittleWindow.shared.showing { settle() }
            }
        }
    }
}

final class Delegate: NSObject, UIApplicationDelegate {
    private var beat: Timer?
    func application(_ a: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Tests only (launch argument -freshSetup YES): setup as on a phone it was just installed on (a test simulator keeps
        // what earlier runs saved, and the app is opened again without arguments, the way a person does).
        if UserDefaults.standard.bool(forKey: "freshSetup") { for k in ["setupDone", "setupPage", "setupAskedPaste", "checkPaste", "allowed", "on", "pasteAsked", "pasteSentAt", "pasteNudged"] { UserDefaults.standard.removeObject(forKey: k) } }
        sync.asks = true; sync.check = true; sync.locked = !a.isProtectedDataAvailable
        // Started the way a launch should be: what was copied while the app was closed is read once (switching sync on here
        // instead skipped that look, so a copy made while YummyOrange was closed never went to the Mac).
        sync.say("launch: setup \(Setup.done ? "done" : "on screen \(Setup.page + 1)")\(sync.pasteAsked ? ", iOS asked about paste" : "")\(sync.allowed ? ", paste allowed" : "")")
        if Setup.done, !sync.on { sync.on = true } else { sync.resume() }
        if Setup.done, Setup.checkPaste { Setup.checkPaste = false; if !sync.allowed { let trust = Setup.backFromSettings(); DispatchQueue.main.asyncAfter(deadline: .now() + 1) { sync.probe(trust: trust) } } }
        // The pair's key comes from this person's iCloud; when it changes, the nearby link starts again under the new names.
        #if targetEnvironment(simulator)
        Pairing.useCloud = false
        #endif
        Pair.settle()
        NotificationCenter.default.addObserver(forName: Pairing.changed, object: nil, queue: .main) { _ in if sync.on { sync.on = false; sync.on = true } }
        NotificationCenter.default.addObserver(forName: Pairing.checked, object: nil, queue: .main) { _ in sync.objectWillChange.send() }
        NotificationCenter.default.addObserver(forName: .CKAccountChanged, object: nil, queue: .main) { _ in Pair.settle() }
        let w = LittleWindow.shared
        w.changed = { s in sync.say(s); if s == "window open" { sync.tryNow() }; if s == "window closed", UIApplication.shared.applicationState != .active { Shelf.unbeat() }; sync.objectWillChange.send() }
        sync.onRow = { Done.row($0) }; sync.onUploaded = { Done.uploaded($0) }
        sync.onChange = { if Date() >= Done.until { Done.back() } }
        UIDevice.current.isBatteryMonitoringEnabled = true
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), nil, { _, _, _, _, _ in DispatchQueue.main.async { Shelf.take().forEach(sync.shared) } }, Shelf.note as CFString, nil, .deliverImmediately)
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), nil, { _, _, _, _, _ in DispatchQueue.main.async { takeHanded() } }, Shelf.handNote as CFString, nil, .deliverImmediately)
        // While running with sync on: tell the add-on this app is here to take its files, and take any it left.
        let t = Timer(timeInterval: 2, repeats: true) { _ in
            if sync.on { takeHanded() }
            if sync.on, UIApplication.shared.applicationState == .active || LittleWindow.shared.showing { Shelf.beat() } else { Shelf.unbeat() }
        }; RunLoop.main.add(t, forMode: .common); beat = t
        NotificationCenter.default.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { _ in sync.frontSince = nil }
        for (n, t) in [(UIApplication.didEnterBackgroundNotification, "background"), (UIApplication.didBecomeActiveNotification, "active"), (UIApplication.protectedDataWillBecomeUnavailableNotification, "locked"), (UIApplication.protectedDataDidBecomeAvailableNotification, "unlocked")] {
            NotificationCenter.default.addObserver(forName: n, object: nil, queue: .main) { _ in
                sync.say("phone \(t), battery \(Int(UIDevice.current.batteryLevel * 100))%")
                if t == "active" { sync.opened(); sync.frontSince = Date(); Shelf.take().forEach(sync.shared); takeHanded(); if !Pairing.confirmed { Pair.settle() } }
                if t == "background", !LittleWindow.shared.showing { Shelf.unbeat() }
                if t == "locked" { sync.locked = true } else if t == "unlocked" { sync.locked = false }
                if t == "unlocked" || t == "active" { sync.tryNow(); (sync.near as? PhoneNear)?.woke(); sync.cloud?.nudge() }
            }
        }
        return true
    }
}
/// Apple's own photo picker: no access to the library is asked for, only what is picked is handed over, and as it is (no conversion).
struct PhotoPicker: UIViewControllerRepresentable {
    let done: ([NSItemProvider]) -> Void
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var c = PHPickerConfiguration(); c.selectionLimit = Picker.most; c.selection = .ordered; c.filter = .any(of: [.images, .videos])
        c.preferredAssetRepresentationMode = .current
        let v = PHPickerViewController(configuration: c); v.delegate = context.coordinator; return v
    }
    func updateUIViewController(_ v: PHPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(done) }
    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let done: ([NSItemProvider]) -> Void
        init(_ d: @escaping ([NSItemProvider]) -> Void) { done = d }
        func picker(_ p: PHPickerViewController, didFinishPicking r: [PHPickerResult]) { p.dismiss(animated: true); done(r.map(\.itemProvider)) }
    }
}
