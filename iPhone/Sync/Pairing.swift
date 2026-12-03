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
enum Pairing {
    static let bonjour = "_yummyorange._tcp"
    static let zone = "YummyOrange"
    static let container = "iCloud.com.yummyorange.app"
    /// Posted (on the main thread) when the key changed: nearby links have to start again with the new names.
    static let changed = Notification.Name("YummyOrangePairingChanged")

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

    /// Bluetooth ids: 0 the service, 1 Mac to iPhone, 2 iPhone to Mac. A version-8 (custom) UUID from the key.
    static func uuid(_ n: UInt8) -> UUID {
        var b = Array(SHA256.hash(data: Data("yummyorange bluetooth".utf8) + key + [n]).prefix(16))
        b[6] = (b[6] & 0x0F) | 0x80; b[8] = (b[8] & 0x3F) | 0x80
        return UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
    }
    /// The Mac's Wi-Fi name: says nothing about the key, only lets its own iPhone pick it out.
    static var tag: String { SHA256.hash(data: Data("yummyorange bonjour".utf8) + key).prefix(6).map { String(format: "%02x", $0) }.joined() }

    private static let record = CKRecord.ID(recordName: "pairing")
    private static var settling = false
    /// Off where the build has no iCloud entitlement (the simulator, a local test build): CloudKit would stop the app.
    static var useCloud = true
    /// Agrees the key with iCloud: reads it, or writes this one if iCloud has none. Safe to call often (one fetch);
    /// `done(true)` once this device holds iCloud's key. No account, no network: false, and it tries again next time.
    static func settle(log: @escaping (String) -> Void = { _ in }, done: @escaping (Bool) -> Void = { _ in }) {
        guard useCloud else { return done(false) }
        guard !settling else { return }
        settling = true
        let db = CKContainer(identifier: container).privateCloudDatabase
        func finish(_ ok: Bool) { DispatchQueue.main.async { settling = false; done(ok) } }
        db.fetch(withRecordID: record) { r, e in
            if let r, let k = r.encryptedValues["key"] as? Data, k.count == 32 { adopt(k, log); return finish(true) }
            guard (e as? CKError)?.code == .unknownItem else { log("pairing: iCloud not reachable (\((e as? CKError)?.code.rawValue ?? -1)) \(e?.localizedDescription ?? "")"); return finish(false) }
            // None yet: this device's key becomes the pair's. If another device got there first, take its key instead.
            let new = CKRecord(recordType: "Pairing", recordID: record); new.encryptedValues["key"] = key
            let op = CKModifyRecordsOperation(recordsToSave: [new]); op.savePolicy = .ifServerRecordUnchanged; op.qualityOfService = .userInitiated
            op.perRecordSaveBlock = { _, result in
                switch result {
                case .success: store.set(true, forKey: "pairSettled"); log("pairing: this device's key is now in iCloud"); finish(true)
                case .failure(let e):
                    if let k = (e as? CKError)?.serverRecord?.encryptedValues["key"] as? Data, k.count == 32 { adopt(k, log); finish(true) }
                    else { log("pairing: couldn't save (\((e as? CKError)?.code.rawValue ?? -1))"); finish(false) }
                }
            }
            db.add(op)
        }
    }
    private static func adopt(_ k: Data, _ log: (String) -> Void) {
        let was = store.string(forKey: "pairKey")
        store.set(k.base64EncodedString(), forKey: "pairKey"); store.set(true, forKey: "pairSettled")
        guard was != k.base64EncodedString() else { return }
        log("pairing: took the key from iCloud")
        DispatchQueue.main.async { NotificationCenter.default.post(name: changed, object: nil) }
    }
}
