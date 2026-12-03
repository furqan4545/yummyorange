import Foundation

/// The iPhone app and its share add-on share one folder: what the add-on sent shows in the app's Recent too.
enum Shelf {
    static let group = "group.com.yummyorange.ios", note = "com.yummyorange.ios.shared"
    struct Entry: Codable { var copy: Copy, way: Way, took: Double, thumb: Data?, photos: Double? = nil, check: Double? = nil, offered: [String]? = nil, asked: String? = nil }
    private static var file: URL? { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?.appendingPathComponent("Shared.json") }
    /// The Mac's connections as it last told the iPhone app: the add-on can't hear the Mac itself.
    static var macNet: Net? {
        get { UserDefaults(suiteName: group)?.data(forKey: "macNet").flatMap { try? JSONDecoder().decode(Net.self, from: $0) } }
        set { UserDefaults(suiteName: group)?.set(try? JSONEncoder().encode(newValue), forKey: "macNet") }
    }
    static let handNote = "com.yummyorange.ios.outbox"
    private static var container: URL? { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) }
    /// The app beats every few seconds while sync is on. The add-on hands its files over only to an app that is running, so nothing waits on one that isn't.
    static func beat() { UserDefaults(suiteName: group)?.set(Date(), forKey: "appAlive") }
    static func unbeat() { UserDefaults(suiteName: group)?.removeObject(forKey: "appAlive") }
    static var appAlive: Bool { (UserDefaults(suiteName: group)?.object(forKey: "appAlive") as? Date).map { Date().timeIntervalSince($0) < 5 } ?? false }
    /// The add-on: the files move into the shared folder, then a description is written last, so the app never sees half a handover.
    static func hand(_ c: Copy, _ files: [URL], left: Int = 0) -> Bool {
        guard let box = container?.appendingPathComponent("Outbox/\(c.id.uuidString)") else { return false }
        let fm = FileManager.default; var moved: [(URL, URL)] = []
        do {
            try fm.createDirectory(at: box, withIntermediateDirectories: true)
            var names: [String] = []
            for (i, u) in files.enumerated() { let n = "\(i)-\(u.lastPathComponent)", to = box.appendingPathComponent(n); try fm.moveItem(at: u, to: to); moved.append((u, to)); names.append(n) }
            try JSONEncoder().encode(Hand(copy: c, files: names, left: left)).write(to: box.appendingPathComponent("hand.json"), options: .atomic)
        } catch {
            // Half moved: everything goes back where it was, so the add-on can still send it itself.
            for (from, to) in moved.reversed() { try? fm.moveItem(at: to, to: from) }
            try? fm.removeItem(at: box); return false
        }
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), CFNotificationName(handNote as CFString), nil, nil, true)
        return true
    }
    struct Hand: Codable { var copy: Copy, files: [String], left: Int? = nil }
    /// The screenless action couldn't hand anything over: the app says so in Recent.
    static func handFailed(_ n: Int, _ why: String) {
        let d = UserDefaults(suiteName: group); d?.set((d?.stringArray(forKey: "handFailures") ?? []) + ["\(n)|\(why)"], forKey: "handFailures")
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), CFNotificationName(handNote as CFString), nil, nil, true)
    }
    static func takeFailed() -> [(Int, String)] {
        let d = UserDefaults(suiteName: group), a = d?.stringArray(forKey: "handFailures") ?? []; if !a.isEmpty { d?.removeObject(forKey: "handFailures") }
        return a.compactMap { s in let p = s.split(separator: "|", maxSplits: 1); return p.count == 2 ? (Int(p[0]) ?? 1, String(p[1])) : nil }
    }
    /// How a handed-over copy is doing, in the app's words: the share sheet shows it while it stays open.
    struct Status: Codable { var text: String, done: Double?, over: Bool }
    static func tell(_ id: UUID, _ s: Status) { UserDefaults(suiteName: group)?.set(try? JSONEncoder().encode(s), forKey: "status-\(id.uuidString)") }
    static func status(_ id: UUID) -> Status? { UserDefaults(suiteName: group)?.data(forKey: "status-\(id.uuidString)").flatMap { try? JSONDecoder().decode(Status.self, from: $0) } }
    /// The add-on: whether the app has claimed it (its folder left the outbox).
    static func claimed(_ id: UUID) -> Bool { guard let b = container?.appendingPathComponent("Outbox/\(id.uuidString)") else { return true }; return !FileManager.default.fileExists(atPath: b.path) }
    /// The add-on takes a handover back (the app didn't claim it in time: it was paused), files back where they were.
    /// The move out of the outbox is atomic: either the add-on has it or the app does. False: the app took it meanwhile.
    static func reclaim(_ c: Copy, _ files: [URL]) -> Bool {
        let fm = FileManager.default
        guard let box = container?.appendingPathComponent("Outbox/\(c.id.uuidString)") else { return false }
        let mine = fm.temporaryDirectory.appendingPathComponent("reclaim-\(c.id.uuidString)")
        guard (try? fm.moveItem(at: box, to: mine)) != nil else { return false }
        for (i, u) in files.enumerated() { try? fm.moveItem(at: mine.appendingPathComponent("\(i)-\(u.lastPathComponent)"), to: u) }
        try? fm.removeItem(at: mine); return true
    }
    /// The app: claims every complete handover (moved out of the outbox, at once), and returns those it claimed before, perhaps before a crash.
    /// It removes each folder once the copy is its own.
    static func handed() -> [(Copy, [URL], URL, Int)] {
        let fm = FileManager.default
        guard let out = container?.appendingPathComponent("Outbox"), let taking = container?.appendingPathComponent("Taking") else { return [] }
        try? fm.createDirectory(at: taking, withIntermediateDirectories: true)
        for b in (try? fm.contentsOfDirectory(at: out, includingPropertiesForKeys: nil)) ?? [] where fm.fileExists(atPath: b.appendingPathComponent("hand.json").path) {
            try? fm.moveItem(at: b, to: taking.appendingPathComponent(b.lastPathComponent))
        }
        let boxes = (try? fm.contentsOfDirectory(at: taking, includingPropertiesForKeys: nil)) ?? []
        return boxes.compactMap { b in
            guard let d = try? Data(contentsOf: b.appendingPathComponent("hand.json")), let h = try? JSONDecoder().decode(Hand.self, from: d) else { return nil }
            return (h.copy, h.files.map { b.appendingPathComponent($0) }, b, h.left ?? 0)
        }
    }
    /// The add-on: one more, and a nudge to the app if it is running.
    static func add(_ e: Entry) {
        guard let u = file else { return }
        let all = ((try? Data(contentsOf: u)).flatMap { try? JSONDecoder().decode([Entry].self, from: $0) } ?? []) + [e]
        try? JSONEncoder().encode(Array(all.suffix(20))).write(to: u, options: .atomic)
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), CFNotificationName(note as CFString), nil, nil, true)
    }
    /// The app: all of them, once.
    static func take() -> [Entry] {
        guard let u = file, let d = try? Data(contentsOf: u) else { return [] }
        try? FileManager.default.removeItem(at: u)
        return (try? JSONDecoder().decode([Entry].self, from: d)) ?? []
    }
}
