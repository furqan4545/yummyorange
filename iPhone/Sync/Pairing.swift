import CloudKit
import CryptoKit
import Foundation

/// What keeps one person's iPhone and Mac talking to each other and to no one else.
///
/// The pair shares one secret: 32 random bytes. Everything nearby is sealed with it, and what goes through iCloud too.
/// It lives in the person's own iCloud (the private database, in an end-to-end encrypted field), so an iPhone and a Mac
/// on the same Apple Account find the same key with nothing to type or scan. The first device to get there writes it;
/// any other reads it. Until then each keeps one of its own, and adopts iCloud's the moment it can.
///
/// The names they look for each other by come from the key too: the Bluetooth service and its two characteristics, and
/// the Wi-Fi (Bonjour) name. A stranger's iPhone or Mac running YummyOrange nearby never matches, so it's never tried.
/// A short pair code comes from it too, for support only (logs and `--phone-check`): the same code means the same key.
enum Pairing {
    static let bonjour = "_yummyorange._tcp"
    static let zone = "YummyOrange"
    static let container = "iCloud.com.yummyorange.app"
    /// Posted (on the main thread) when the key changed: nearby links have to start again with the new names.
    static let changed = Notification.Name("YummyOrangePairingChanged")
    /// Posted (on the main thread) when a try to agree the key with iCloud ended, either way: what Settings shows follows it.
    static let checked = Notification.Name("YummyOrangePairingChecked")

    #if os(iOS)
    /// The app, the share add-on and "Send to Mac" read the same one.
    static var store: UserDefaults { UserDefaults(suiteName: Shelf.group) ?? .standard }
    #else
    static var store: UserDefaults = .standard
    #endif

    /// The pair's key. Made here if there is none yet (settle() replaces it with iCloud's when that differs).
    static var key: Data {
        if let s = store.string(forKey: "pairKey"), let k = Data(base64Encoded: s), k.count == 32 { return k }
        let k = SymmetricKey(size: .bits256).withUnsafeBytes { Data($0) }
        store.set(k.base64EncodedString(), forKey: "pairKey")
        return k
    }
    /// Whether this key is the one in iCloud.
    static var settled: Bool { store.bool(forKey: "pairSettled") }

    /// Four characters both devices show (the Mac in Settings › iPhone, the iPhone in Settings › Mac). The same four on
    /// each: they hold the same key. They say nothing about the key, and differ from every name sent over the air.
    /// No characters that read alike (0 O, 1 I L, 2 Z, 5 S, 6 G, 8 B).
    static var code: String { code(for: key) }
    static func code(for k: Data) -> String {
        let letters = Array("ACDEFHJKMNPRTUVWXY3479")
        return String(SHA256.hash(data: Data("yummyorange pair code".utf8) + k).prefix(4).map { letters[Int($0) % letters.count] })
    }

    /// Bluetooth ids: 0 the service, 1 Mac to iPhone, 2 iPhone to Mac. A version-8 (custom) UUID from the key.
    static func uuid(_ n: UInt8) -> UUID {
        var b = Array(SHA256.hash(data: Data("yummyorange bluetooth".utf8) + key + [n]).prefix(16))
        b[6] = (b[6] & 0x0F) | 0x80; b[8] = (b[8] & 0x3F) | 0x80
        return UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
    }
    /// The Mac's Wi-Fi name: says nothing about the key, only lets its own iPhone pick it out.
    static var tag: String { SHA256.hash(data: Data("yummyorange bonjour".utf8) + key).prefix(6).map { String(format: "%02x", $0) }.joined() }

    /// How the last try to agree the key with iCloud went, in this run of the app.
    enum Check: Equatable {
        /// None has ended yet.
        case notYet
        /// This device holds iCloud's key (iCloud had one, or now has this device's).
        case agreed
        /// Why not, in a few words a person can act on ("no internet connection"). Tried again later.
        case failed(String)
    }
    /// Main thread only.
    private(set) static var check = Check.notYet
    static var confirmed: Bool { check == .agreed }

    private static let record = CKRecord.ID(recordName: "pairing")
    private static var settling = false
    /// Off where the build has no iCloud entitlement (the simulator, a local test build): CloudKit would stop the app.
    static var useCloud = true
    /// Each request may take 15 seconds to answer and 30 in all (a fetch, then maybe a save: 60); if CloudKit never calls
    /// back, the try ends after 75.
    private static var limits: CKOperation.Configuration {
        let c = CKOperation.Configuration(); c.qualityOfService = .userInitiated; c.timeoutIntervalForRequest = 15; c.timeoutIntervalForResource = 30; return c
    }

    /// Agrees the key with iCloud: reads it, or writes this one if iCloud has none. Safe to call often (one fetch); a call
    /// while one runs is dropped. `done(true)` once this device holds iCloud's key; false (no account, no network, an
    /// error), and `check` says why. Call on the main thread.
    static func settle(log: @escaping (String) -> Void = { _ in }, done: @escaping (Bool) -> Void = { _ in }) {
        guard useCloud else { return done(false) }
        guard !settling else { return }
        settling = true
        let db = CKContainer(identifier: container).privateCloudDatabase, mine = key
        var over = false
        // Exactly once, on the main thread, whatever CloudKit does (also if it never answers).
        func finish(_ why: String?, _ detail: String = "") {
            DispatchQueue.main.async {
                guard !over else { return }
                over = true; settling = false
                let was = check
                check = why.map { .failed($0) } ?? .agreed
                if let why { log("pairing: \(why)\(detail.isEmpty ? "" : " (\(detail))")") }
                else if was != .agreed { log("pairing: same key as iCloud, code \(code)") }   // for support: both devices' logs should match
                NotificationCenter.default.post(name: checked, object: nil)
                done(why == nil)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 75) { finish("iCloud didn’t answer") }

        func save() {
            // None yet: this device's key becomes the pair's. If another device got there first, take its key instead.
            let new = CKRecord(recordType: "Pairing", recordID: record); new.encryptedValues["key"] = mine
            let op = CKModifyRecordsOperation(recordsToSave: [new]); op.savePolicy = .ifServerRecordUnchanged; op.configuration = limits
            var saved: Result<CKRecord, Error>?
            op.perRecordSaveBlock = { _, r in saved = r }
            op.modifyRecordsResultBlock = { whole in
                switch saved {
                case .success?: store.set(true, forKey: "pairSettled"); log("pairing: this device's key is now in iCloud"); finish(nil)
                case .failure(let e)?:
                    if let k = (e as? CKError)?.serverRecord?.encryptedValues["key"] as? Data, k.count == 32 { adopt(k, log); finish(nil) }
                    else { finish(words(e), "couldn't save, \(number(e))") }
                case nil:
                    if case .failure(let e) = whole { finish(words(e), "couldn't save, \(number(e))") } else { finish("iCloud didn’t answer") }
                }
            }
            db.add(op)
        }

        let fetch = CKFetchRecordsOperation(recordIDs: [record]); fetch.configuration = limits
        var found: Result<CKRecord, Error>?
        fetch.perRecordResultBlock = { _, r in found = r }
        fetch.fetchRecordsResultBlock = { whole in
            switch found {
            case .success(let r)?:
                guard let k = r.encryptedValues["key"] as? Data, k.count == 32 else { return finish("iCloud’s pairing key can’t be read here") }
                adopt(k, log); finish(nil)
            case .failure(let e)? where (e as? CKError)?.code == .unknownItem: save()
            case .failure(let e)?: finish(words(e), number(e))
            case nil:
                if case .failure(let e) = whole { finish(words(e), number(e)) } else { finish("iCloud didn’t answer") }
            }
        }
        db.add(fetch)
    }

    /// An iCloud error the way a person can act on it.
    static func words(_ e: Error) -> String {
        guard let c = (e as? CKError)?.code else { return (e as NSError).domain == NSURLErrorDomain ? "no internet connection" : "iCloud error \((e as NSError).code)" }
        switch c {
        case .notAuthenticated: return "iCloud isn’t signed in"
        case .networkUnavailable, .networkFailure: return "no internet connection"
        case .accountTemporarilyUnavailable: return "iCloud needs your Apple Account password again"
        case .quotaExceeded: return "iCloud storage is full"
        case .serviceUnavailable, .requestRateLimited, .zoneBusy: return "iCloud is busy"
        case .managedAccountRestricted: return "iCloud is restricted on this device"
        default: return "iCloud error \(c.rawValue)"
        }
    }
    static func number(_ e: Error) -> String { (e as? CKError).map { "iCloud error \($0.code.rawValue)" } ?? "\((e as NSError).domain) \((e as NSError).code)" }

    private static func adopt(_ k: Data, _ log: (String) -> Void) {
        let was = store.string(forKey: "pairKey")
        store.set(k.base64EncodedString(), forKey: "pairKey"); store.set(true, forKey: "pairSettled")
        guard was != k.base64EncodedString() else { return }
        log("pairing: took the key from iCloud")
        DispatchQueue.main.async { NotificationCenter.default.post(name: changed, object: nil) }
    }
}
