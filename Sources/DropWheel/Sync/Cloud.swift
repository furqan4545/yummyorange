import CloudKit
import CryptoKit

/// iCloud: one sealed record per copy in the user's private database. Used when the other device doesn't answer nearby.
/// Nothing here is dropped for being slow, old or offline: uploads, downloads and answers wait in queues that survive a restart,
/// and a record leaves iCloud only once the device it was meant for has it.
final class Cloud {
    weak var sync: Sync!
    private let db: CKDatabase, zone: CKRecordZone.ID, box: CKContainer, defaults: UserDefaults
    private var token: CKServerChangeToken?, task: Task<Void, Never>?, fetching = false, again = false
    /// Records this device wrote, and when. Tidied only by age, never before the other side could read them.
    private var mine: [String: Date] = [:]
    /// Copies not in iCloud yet; files still to fetch from it, oldest first; answers not saved yet. All survive a restart.
    private var pending: [Copy] = [], queue: [Copy] = [], answers: [Answer] = [], deletes: [String] = []
    private var pulling: Task<Void, Never>?, pullID: UUID?, answering = false, deleting = false, uploading: Set<UUID> = [], ups: [UUID: Task<Void, Never>] = [:]
    /// Delivered another way while still going up: the upload stops (the copy is answered for, nothing is lost).
    func stopUpload(_ id: UUID) { if let t = ups.removeValue(forKey: id) { t.cancel(); sync.say("iCloud upload stopped, delivered nearby \(id.short)") }; uploading.remove(id); pending.removeAll { $0.id == id }; keep() }
    struct Answer: Codable, Equatable { var id: UUID, end: End, via: Way }
    var pendingIDs: Set<UUID> { Set(pending.map(\.id)) }
    /// No iCloud sync has ever run on this device: whatever waits in iCloud is older than anything copied from now on.
    let fresh: Bool
    init(_ container: String, zone: String = Pairing.zone, defaults: UserDefaults = .standard) {
        box = CKContainer(identifier: container); db = box.privateCloudDatabase; self.zone = .init(zoneName: zone); self.defaults = defaults
        if let d = defaults.data(forKey: "cloudToken"), let t = try? NSKeyedUnarchiver.unarchivedObject(ofClass: CKServerChangeToken.self, from: d) { token = t }
        fresh = token == nil
        mine = defaults.dictionary(forKey: "cloudMineDates") as? [String: Date] ?? Dictionary((defaults.stringArray(forKey: "cloudMine") ?? []).map { ($0, Date()) }, uniquingKeysWith: { a, _ in a })
        pending = defaults.data(forKey: "cloudPending").flatMap { try? JSONDecoder().decode([Copy].self, from: $0) } ?? []
        queue = defaults.data(forKey: "cloudQueue").flatMap { try? JSONDecoder().decode([Copy].self, from: $0) } ?? []
        answers = defaults.data(forKey: "cloudAnswers").flatMap { try? JSONDecoder().decode([Answer].self, from: $0) } ?? []
        deletes = defaults.stringArray(forKey: "cloudDeletes") ?? []
    }
    /// Without limits of its own a CloudKit request can wait for days, and everything behind it with it.
    private static func limits(_ answer: TimeInterval, _ whole: TimeInterval) -> CKOperation.Configuration { let c = CKOperation.Configuration(); c.qualityOfService = .userInitiated; c.timeoutIntervalForRequest = answer; c.timeoutIntervalForResource = whole; return c }
    /// Small records; the change feed in small pages (a page may carry inline copies of up to 500 KB each); a file, by its size:
    /// a long allowance for the whole, assuming at least 50 KB/s, and a short one for silence, so a stall is still caught.
    private static let now = limits(10, 20), feed = limits(30, 900)
    private static func inline(_ bytes: Int) -> CKOperation.Configuration { limits(30, max(120, Double(bytes) / 5_000)) }
    private static func big(_ bytes: Int) -> CKOperation.Configuration { limits(60, max(900, 120 + Double(bytes) / 10_000)) }
    private static func retryAfter(_ e: Error) -> Double? { (e as? CKError)?.retryAfterSeconds }
    private struct Late: Error {}
    private struct Missing: Error {}
    /// Gives up after a while, also on calls that take no limits and don't stop when asked to.
    private static func within<T: Sendable>(_ s: Double, _ work: @escaping @Sendable () async throws -> T) async throws -> T {
        let t = Task { try await work() }, lock = NSLock(); var answered = false
        // Exactly one of the two may answer: the flag is set while the lock is held.
        func first() -> Bool { lock.lock(); defer { lock.unlock() }; if answered { return false }; answered = true; return true }
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { k in
                Task { do { let v = try await t.value; if first() { k.resume(returning: v) } } catch { if first() { k.resume(throwing: error) } } }
                Task { try? await Task.sleep(nanoseconds: UInt64(s * 1e9)); if first() { t.cancel(); k.resume(throwing: Late()) } }
            }
        } onCancel: { t.cancel() }
    }
    static func short(_ e: Error) -> String { (e as? CKError).map { "iCloud error \($0.code.rawValue)" } ?? "\((e as NSError).domain) \((e as NSError).code)" }
    private func note(_ s: String) { DispatchQueue.main.async { if self.sync.cloudNote != s { self.sync.cloudNote = s; self.sync.say("iCloud: \(s)") }; if (s == "Ready") != self.sync.ways.contains(.icloud) { if s == "Ready" { self.sync.ways.insert(.icloud) } else { self.sync.ways.remove(.icloud) } } } }   // only a real change: each set told the menu to rebuild (every 2-5 s)
    private func main(_ w: @escaping () -> Void) { DispatchQueue.main.async(execute: w) }
    /// Waits between tries. Each ends early the moment this device is back online, so nothing sits out a long wait once it could go.
    private var sleepers: [UUID: CheckedContinuation<Void, Never>] = [:]
    private func wake(_ key: UUID) { sleepers.removeValue(forKey: key)?.resume() }
    /// The internet is back: every upload, download, answer and fetch waiting to try again goes now. Main thread.
    func online() { sleepers.keys.forEach(wake); nudge() }
    private func pause(_ secs: Double) async {
        let key = UUID()
        await withTaskCancellationHandler {
            await withCheckedContinuation { (k: CheckedContinuation<Void, Never>) in
                main { self.sleepers[key] = k; DispatchQueue.main.asyncAfter(deadline: .now() + secs) { self.wake(key) } }
            }
        } onCancel: { self.main { self.wake(key) } }
    }

    func start() {
        guard task == nil else { return }
        note("Connecting")
        task = Task {
            while !Task.isCancelled {
                do {
                    let box = box, db = db, zone = zone
                    guard try await Self.within(15, { try await box.accountStatus() }) == .available else { note("Not Signed In"); try await Task.sleep(nanoseconds: 10_000_000_000); continue }
                    if let n = try? await Self.within(15, { try await box.userRecordID().recordName }) { let a = String(Copy.sum(Data(n.utf8)).prefix(16)); await MainActor.run { self.sync.account = a } }
                    _ = try await Self.within(25) { try await db.configuredWith(configuration: Self.now) { try await $0.save(CKRecordZone(zoneID: zone)) } }; break
                } catch { note("No Connection"); await pause(5) }
            }
            await MainActor.run {
                for c in pending { if FileManager.default.fileExists(atPath: sync.file(c).path) { sync.say("iCloud carries on \(c.id.short)"); send(c, sync.file(c)) } else { lost(c) } }
                keep(); pull(); drain(); drainDeletes()
            }
            while !Task.isCancelled {
                do { try await fetch(); note("Ready") } catch {
                    // Expired: read the whole zone again. take() answers and removes what it already has, and takes the rest.
                    if (error as? CKError)?.code == .changeTokenExpired { token = nil }
                    else if !(error is CancellationError) { note("No Connection"); await MainActor.run { sync.say(Self.short(error)) } }
                }
                let (near, mac) = await MainActor.run { (!sync.near.linked.isEmpty, sync.me == "Mac") }
                await pause(near ? (mac ? 5 : 15) : 2)
            }
        }
    }
    func stop() { task?.cancel(); task = nil; pulling?.cancel(); pulling = nil; pullID = nil; note("Off") }
    private func keep() {
        let e = JSONEncoder()
        defaults.set(try? e.encode(pending), forKey: "cloudPending"); defaults.set(try? e.encode(queue), forKey: "cloudQueue"); defaults.set(try? e.encode(answers), forKey: "cloudAnswers"); defaults.set(deletes, forKey: "cloudDeletes")
    }
    /// Ask right away, for example when the phone is unlocked.
    func nudge() { guard task != nil else { return }; Task { try? await fetch() } }

    // MARK: Up
    /// A copy waiting to go up whose file is gone: shown as not sent, never dropped in silence.
    private func lost(_ c: Copy) { sync.say("iCloud can't send \(c.id.short): its file is gone"); pending.removeAll { $0.id == c.id }; keep(); sync.lost(c) }
    private func ended(_ id: UUID) { uploading.remove(id); ups.removeValue(forKey: id); sync.cloudDone(id, sent: false) }
    private func sent(_ id: UUID) { uploading.remove(id); ups.removeValue(forKey: id); pending.removeAll { $0.id == id }; keep(); sync.cloudDone(id, sent: true) }
    /// Keeps trying while sync is on, for however long iCloud is out of reach; a restart carries on with it.
    func send(_ c: Copy, _ file: URL) {
        guard uploading.insert(c.id).inserted else { return }
        if !pending.contains(where: { $0.id == c.id }) { pending.append(c); keep() }
        ups[c.id] = Task {
            // Sealed once, a piece at a time, into a file of its own that every try reuses.
            let fm = FileManager.default, sealed = fm.temporaryDirectory.appendingPathComponent("up-\(c.id.uuidString)"), part = sealed.appendingPathExtension("part")
            try? fm.removeItem(at: sealed); defer { try? fm.removeItem(at: sealed); try? fm.removeItem(at: part) }
            for attempt in 0... {
                if Task.isCancelled { return }
                // The other device has it already (nearby got there first): nothing left to upload.
                if await MainActor.run(body: { [End.arrived, .older, .waiting].contains(sync.known(c.id) ?? .sending) }) { await MainActor.run { self.sent(c.id) }; return }
                guard await MainActor.run(body: { sync.on }) else { await MainActor.run { self.ended(c.id) }; return }
                do {
                    if !FileManager.default.fileExists(atPath: sealed.path) {
                        guard FileManager.default.fileExists(atPath: file.path) else { await MainActor.run { self.ended(c.id); self.lost(c) }; return }
                        try? fm.removeItem(at: part); try Near.seal([file], to: part); try fm.moveItem(at: part, to: sealed)
                    }
                    let size = (try? sealed.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                    let r = CKRecord(recordType: "Copy", recordID: .init(recordName: c.id.uuidString, zoneID: zone))
                    r.encryptedValues["meta"] = try JSONEncoder().encode(c); r["pieces"] = 1 as NSNumber
                    if size <= 500_000 { r.encryptedValues["data"] = try Data(contentsOf: sealed) } else { r["file"] = CKAsset(fileURL: sealed) }
                    let t = Date(); try await put(r, size <= 500_000 ? Self.inline(size) : Self.big(size))
                    await MainActor.run { sync.say(String(format: "iCloud took %d B in %.2f s %@", c.size, Date().timeIntervalSince(t), c.id.short)); sync.measured(.icloud, c.size, Date().timeIntervalSince(t)) }
                    await MainActor.run { self.sent(c.id); var m = Msg("cloud"); m.id = c.id; self.sync.near.push(m) }; await tidy(c.id.uuidString); return
                } catch {
                    if attempt % 12 == 0 { await MainActor.run { sync.say("upload: \(Self.short(error)) \(c.id.short)") } }
                    await pause(Self.retryAfter(error) ?? Double(min(attempt + 1, 6) * 5))
                }
            }
        }
    }
    /// "Got it": saved first, then sent until it is in iCloud. The sender's row waits on it.
    func answer(_ id: UUID, _ e: End, _ via: Way = .icloud) {
        main {
            self.answers.removeAll { $0.id == id }; self.answers.append(.init(id: id, end: e, via: via)); self.keep(); self.drain()
        }
    }
    private func drain() {
        guard !answering, task != nil, !answers.isEmpty else { return }
        answering = true
        Task {
            var tries = 0
            while let a = await MainActor.run(body: { self.task != nil ? self.answers.first : nil }) {
                let r = CKRecord(recordType: "Copy", recordID: .init(recordName: "got-\(a.id.uuidString)-\(a.end.rawValue)", zoneID: zone))
                r.encryptedValues["got"] = try? JSONEncoder().encode([a.id.uuidString, a.end.rawValue, sync.me, a.via.rawValue])
                do {
                    try await put(r); tries = 0
                    await MainActor.run { if let i = self.answers.firstIndex(of: a) { self.answers.remove(at: i) }; self.keep() }
                    await tidy(r.recordID.recordName)
                } catch {
                    tries += 1; if tries == 1 || tries % 10 == 0 { await MainActor.run { sync.say("answer: \(Self.short(error)) \(a.id.short)") } }
                    await pause(Self.retryAfter(error) ?? Double(min(tries * 2, 60)))
                }
            }
            await MainActor.run { self.answering = false; self.drain() }
        }
    }
    /// iCloud reports a failed save inside its answer, not as an error: offline, the call "succeeds" in a tenth of a second with nothing uploaded.
    private struct Unsaved: Error {}
    private func put(_ r: CKRecord, _ limits: CKOperation.Configuration = Cloud.now) async throws {
        try await db.configuredWith(configuration: limits) { d in
            let (saved, _) = try await d.modifyRecords(saving: [r], deleting: [], savePolicy: .allKeys)
            guard let one = saved[r.recordID] else { throw Unsaved() }
            _ = try one.get()
        }
    }
    /// The device that receives a record removes it once it has it. This only clears what was never collected:
    /// answers after a week, copies after a month. Never by count, so nothing goes before the other side could read it.
    private func tidy(_ name: String) async {
        let old: [String] = await MainActor.run {
            mine[name] = Date()
            let o = mine.filter { n, d in Date().timeIntervalSince(d) > (n.hasPrefix("got-") ? 7 : 30) * 86400 }.map(\.key)
            o.forEach { mine.removeValue(forKey: $0) }; defaults.set(mine, forKey: "cloudMineDates"); return o
        }
        if !old.isEmpty { _ = try? await db.configuredWith(configuration: Self.now, body: { try await $0.modifyRecords(saving: [], deleting: old.map { .init(recordName: $0, zoneID: self.zone) }) }) }
    }

    // MARK: Down
    private func fetch() async throws {
        // Asked while already asking: ask once more afterwards, the first answer may be too old.
        guard await MainActor.run(body: { if fetching { again = true; return false }; fetching = true; return true }) else { return }
        defer { DispatchQueue.main.async { self.fetching = false; if self.again { self.again = false; self.nudge() } } }
        var more = true
        while more {
            // Every record is read, also on the very first fetch and after an expired token: take() skips what it has already.
            let since = token, zone = zone, db = db
            let c = try await Self.within(930) { try await db.configuredWith(configuration: Self.feed) { try await $0.recordZoneChanges(inZoneWith: zone, since: since, desiredKeys: ["meta", "data", "got", "pieces"], resultsLimit: 4) } }
            // Sync was turned off meanwhile: this page is read again later rather than half taken.
            guard await MainActor.run(body: { self.sync.on && self.task != nil }) else { throw CancellationError() }
            for (_, m) in c.modificationResultsByID { if let r = try? m.get().record { await take(r) } }
            token = c.changeToken; more = c.moreComing
            if let d = try? NSKeyedArchiver.archivedData(withRootObject: c.changeToken, requiringSecureCoding: true) { defaults.set(d, forKey: "cloudToken") }
        }
    }
    private func take(_ r: CKRecord) async {
        if let g = r.encryptedValues["got"] as? Data, let a = try? JSONDecoder().decode([String].self, from: g), a.count >= 3, a[2] != sync.me, let id = UUID(uuidString: a[0]), let e = End(rawValue: a[1]) {
            await MainActor.run { sync.answered(id, e, a.count > 3 ? Way(rawValue: a[3]) ?? .icloud : .icloud, at: Date()) }; return gone(r.recordID)
        }
        guard let d = r.encryptedValues["meta"] as? Data, let c = try? JSONDecoder().decode(Copy.self, from: d), c.origin != sync.me else { return }
        if let e = await MainActor.run(body: { sync.known(c.id) }) { answer(c.id, e); return gone(r.recordID) }      // came by another route already
        if let s = r.encryptedValues["data"] as? Data {
            guard let b = r["pieces"] == nil ? Near.open(s) : Near.openPieces(s) else { return refuse(c, r.recordID) }
            switch await MainActor.run(body: { sync.arrived(c, b, .icloud) }) {
            case .taken: gone(r.recordID)
            case .damaged: refuse(c, r.recordID)
            case .later: await MainActor.run { self.get(c) }      // kept: fetched again by its id
            }
            return
        }
        await MainActor.run { self.get(c) }
    }
    /// Read: this device has it now, so it can leave iCloud.
    private func gone(_ id: CKRecord.ID) { main { if !self.deletes.contains(id.recordName) { self.deletes.append(id.recordName); self.keep() }; self.drainDeletes() } }
    private func drainDeletes() {
        guard !deleting, task != nil, !deletes.isEmpty else { return }
        deleting = true
        Task {
            var tries = 0
            while let n = await MainActor.run(body: { self.task != nil ? self.deletes.first : nil }) {
                do {
                    let rid = CKRecord.ID(recordName: n, zoneID: self.zone)
                    let (_, del) = try await db.configuredWith(configuration: Self.now) { try await $0.modifyRecords(saving: [], deleting: [rid]) }
                    guard let one = del[rid] else { throw Unsaved() }
                    try one.get()
                    tries = 0; await MainActor.run { self.deletes.removeAll { $0 == n }; self.keep() }
                } catch {
                    if (error as? CKError)?.code == .unknownItem { await MainActor.run { self.deletes.removeAll { $0 == n }; self.keep() }; continue }
                    tries += 1; await pause(Self.retryAfter(error) ?? Double(min(tries * 3, 60)))
                }
            }
            await MainActor.run { self.deleting = false; self.drainDeletes() }
        }
    }
    /// Contents that won't open or don't match (another key, or damaged): the sender hears it wasn't delivered, and the record goes.
    private func refuse(_ c: Copy, _ id: CKRecord.ID) { main { self.sync.say("iCloud copy won't open \(c.id.short)") }; answer(c.id, .failed); gone(id) }
    /// Files, one after another, oldest first. Every one is fetched, whatever came after it: what isn't the newest still lands in Recent.
    private func get(_ c: Copy) {
        guard !queue.contains(where: { $0.id == c.id }) else { return }
        let i = c.size < 5_000_000 ? (queue.dropFirst().firstIndex { $0.size >= 5_000_000 } ?? queue.count) : queue.count
        queue.insert(c, at: i); keep(); pull()
    }
    private enum Then { case done, later, stop }
    /// Fetches the first file in the queue until it is here. Never given up on: after a few failed tries it moves behind the others and comes back.
    private func pull() {
        guard pulling == nil, task != nil, let c = queue.first else { return }
        let id = CKRecord.ID(recordName: c.id.uuidString, zoneID: zone), run = UUID(); pullID = run
        pulling = Task {
            var then = Then.stop, tries = 0
            while !Task.isCancelled {
                if await MainActor.run(body: { sync.known(c.id) != nil }) { gone(id); then = .done; break }
                do {
                    let db = db, cfg = Self.big(c.size)
                    let r = try await Self.within(cfg.timeoutIntervalForResource + 30) { try await db.configuredWith(configuration: cfg) { try await $0.record(for: id) } }
                    guard !Task.isCancelled, await MainActor.run(body: { sync.on }) else { break }      // stays queued for when sync is back
                    let took: Took
                    if let s = r.encryptedValues["data"] as? Data {
                        guard let b = r["pieces"] == nil ? Near.open(s) : Near.openPieces(s) else { refuse(c, id); then = .done; break }
                        took = await MainActor.run { sync.arrived(c, b, .icloud) }
                    } else {
                        guard let u = (r["file"] as? CKAsset)?.fileURL else { throw Missing() }
                        // Unsealed file to file, then handed over mapped: a big file never sits whole in memory.
                        let out = FileManager.default.temporaryDirectory.appendingPathComponent("down-\(c.id.uuidString)-\(run.uuidString)")
                        defer { try? FileManager.default.removeItem(at: out) }
                        let res: Near.Unseal
                        if r["pieces"] != nil { res = Near.openPieces(from: u, to: out) }
                        else if let s = try? Data(contentsOf: u) { res = Near.open(s).map { (try? $0.write(to: out)) != nil ? .ok : .io } ?? .damaged } else { res = .io }
                        if res == .damaged { refuse(c, id); then = .done; break }
                        guard res == .ok, let b = try? Data(contentsOf: out, options: .alwaysMapped) else {
                            await MainActor.run { sync.say("iCloud file: couldn't unseal here \(c.id.short), later") }; then = .later; try? await Task.sleep(nanoseconds: 30_000_000_000); break
                        }
                        guard !Task.isCancelled, await MainActor.run(body: { self.pullID == run }) else { break }
                        took = await MainActor.run { sync.arrived(c, b, .icloud, src: out) }
                    }
                    switch took {
                    case .taken: gone(id); then = .done
                    case .damaged: refuse(c, id); then = .done
                    case .later: then = .later; try? await Task.sleep(nanoseconds: 30_000_000_000)      // couldn't be saved: later, behind the others
                    }
                    break
                } catch {
                    if Task.isCancelled { break }
                    if (error as? CKError)?.code == .unknownItem { then = .done; break }     // withdrawn, or another route delivered it
                    tries += 1; let n = tries
                    if n == 1 || n % 10 == 0 { await MainActor.run { sync.say("iCloud file: \(Self.short(error)) \(c.id.short), try \(n)") } }
                    if tries % 5 == 0 { then = .later; break }
                    await pause(Self.retryAfter(error) ?? Double(min(tries * 2, 60)))
                }
            }
            let result = then
            await MainActor.run {
                guard self.pullID == run else { return }
                switch result {
                case .done: self.queue.removeAll { $0.id == c.id }
                case .later: if let i = self.queue.firstIndex(where: { $0.id == c.id }) { self.queue.append(self.queue.remove(at: i)) }
                case .stop: break
                }
                self.keep(); self.pulling = nil; self.pullID = nil
                if result != .stop { self.pull() }
            }
        }
    }
}
