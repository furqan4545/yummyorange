import CoreBluetooth
import CryptoKit
import Foundation
import Network

struct Msg: Codable {
    var t: String
    var copy: Copy?, data: Data?, id: UUID?, end: End?, hosts: [String]?, port: UInt16?, plan: String?, device: String?, account: String?, net: Net?, psm: UInt16?, via: Way?, date = Date()
    init(_ t: String) { self.t = t }
    /// 4-byte length, then the sealed message.
    func frame() -> Data { let b = try! Near.seal(JSONEncoder().encode(self)); return withUnsafeBytes(of: UInt32(b.count).bigEndian) { Data($0) } + b }
}
/// Puts pieces back together into messages.
struct Joiner {
    private var buf = Data()
    mutating func reset() { buf = Data() }
    mutating func add(_ d: Data) -> [Msg] {
        buf.append(d); var out: [Msg] = []
        while buf.count >= 4 {
            let n = Int(buf.prefix(4).reduce(UInt32(0)) { $0 << 8 | UInt32($1) })
            guard n < 1 << 20 else { buf = Data(); break }
            guard buf.count >= 4 + n else { break }
            let body = Data(buf.dropFirst(4).prefix(n)); buf = Data(buf.dropFirst(4 + n))
            if let j = Near.open(body), let m = try? JSONDecoder().decode(Msg.self, from: j) { out.append(m) }
        }
        return out
    }
}
extension NWConnection {
    /// Exactly n bytes, straight into a file: a big file never sits whole in memory.
    func take(_ n: Int, to url: URL, _ done: @escaping (Bool) -> Void) {
        FileManager.default.createFile(atPath: url.path, contents: nil)
        guard let w = try? FileHandle(forWritingTo: url) else { return done(false) }
        var got = 0
        func more() {
            if got >= n { try? w.close(); return done(true) }
            receive(minimumIncompleteLength: 1, maximumLength: min(n - got, 1 << 20)) { d, _, _, e in
                guard let d, e == nil, (try? w.write(contentsOf: d)) != nil else { try? w.close(); return done(false) }
                got += d.count; more()
            }
        }
        more()
    }
    /// Exactly n bytes, in one buffer that grows as they come.
    func take(_ n: Int, _ done: @escaping (Data?) -> Void) {
        var all = Data(); all.reserveCapacity(min(n, 1 << 30))
        func more() {
            if all.count >= n { return done(all) }
            receive(minimumIncompleteLength: 1, maximumLength: min(n - all.count, 1 << 20)) { d, _, _, e in
                guard let d, e == nil else { return done(nil) }
                all.append(d); more()
            }
        }
        more()
    }
}

/// The nearby link. Bluetooth reaches a sleeping iPhone; Wi-Fi carries anything big. Both ends share the pair's key
/// (Pairing.swift): it seals everything, and the ids they look for each other by come from it.
class Near: NSObject {
    static var service: CBUUID { CBUUID(nsuuid: Pairing.uuid(0)) }
    static var down: CBUUID { CBUUID(nsuuid: Pairing.uuid(1)) }   // Mac to iPhone
    static var up: CBUUID { CBUUID(nsuuid: Pairing.uuid(2)) }     // iPhone to Mac
    /// Only this pair's Mac: other people's Macs nearby advertise other names.
    static func ours(_ r: NWBrowser.Result) -> Bool { if case let .service(name, _, _, _) = r.endpoint { return name == Pairing.tag }; return false }
    static let bonjour = Pairing.bonjour, inline = 3000, limit = 1 << 30
    private static var key: SymmetricKey { SymmetricKey(data: Pairing.key) }
    static func seal(_ d: Data) throws -> Data { try ChaChaPoly.seal(d, using: key).combined }
    static func open(_ d: Data) -> Data? { (try? ChaChaPoly.SealedBox(combined: d)).flatMap { try? ChaChaPoly.open($0, using: key) } }
    /// Big files for iCloud, sealed a megabyte at a time so nothing has to hold them whole: a 4-byte length, then each sealed piece.
    static func seal(_ files: [URL], to out: URL) throws {
        FileManager.default.createFile(atPath: out.path, contents: nil); let w = try FileHandle(forWritingTo: out); defer { try? w.close() }
        for u in files {
            let r = try FileHandle(forReadingFrom: u); defer { try? r.close() }
            while true {
                let more = try autoreleasepool { () -> Bool in
                    guard let d = try r.read(upToCount: 1 << 20), !d.isEmpty else { return false }
                    let b = try ChaChaPoly.seal(d, using: key).combined; try w.write(contentsOf: withUnsafeBytes(of: UInt32(b.count).bigEndian) { Data($0) } + b); return true
                }
                if !more { break }
            }
        }
    }
    /// Sealed pieces opened file to file, a piece at a time.
    /// Unsealed, damaged (refused for good), or a local file problem such as a full disk (try again later).
    enum Unseal { case ok, damaged, io }
    static func openPieces(from: URL, to: URL) -> Unseal {
        guard let r = try? FileHandle(forReadingFrom: from) else { return .io }; defer { try? r.close() }
        guard FileManager.default.createFile(atPath: to.path, contents: nil), let w = try? FileHandle(forWritingTo: to) else { return .io }; defer { try? w.close() }
        while true {
            let step = autoreleasepool { () -> Unseal? in      // nil: one more piece written
                let h: Data?; do { h = try r.read(upToCount: 4) } catch { return .io }
                guard let h, !h.isEmpty else { return .ok }
                guard h.count == 4 else { return .damaged }
                let n = Int(h.reduce(UInt32(0)) { $0 << 8 | UInt32($1) })
                guard n > 0 else { return .damaged }
                let b: Data?; do { b = try r.read(upToCount: n) } catch { return .io }
                guard let b, b.count == n, let p = open(b) else { return .damaged }
                do { try w.write(contentsOf: p) } catch { return .io }
                return nil
            }
            if let step { return step }
        }
    }
    static func openPieces(_ d: Data) -> Data? {
        var out = Data(), at = d.startIndex
        while at < d.endIndex {
            guard d.endIndex - at >= 4 else { return nil }
            let n = Int(d[at..<at + 4].reduce(UInt32(0)) { $0 << 8 | UInt32($1) }); at += 4
            guard n > 0, d.endIndex - at >= n, let p = open(Data(d[at..<at + n])) else { return nil }
            out.append(p); at += n
        }
        return out
    }
    static func params(wifiOnly: Bool) -> NWParameters {
        let tls = NWProtocolTLS.Options(), k = Pairing.key.withUnsafeBytes { DispatchData(bytes: $0) }, id = Data("yummyorange".utf8).withUnsafeBytes { DispatchData(bytes: $0) }
        sec_protocol_options_add_pre_shared_key(tls.securityProtocolOptions, k as __DispatchData, id as __DispatchData)
        sec_protocol_options_append_tls_ciphersuite(tls.securityProtocolOptions, tls_ciphersuite_t(rawValue: UInt16(TLS_PSK_WITH_AES_128_GCM_SHA256))!)
        sec_protocol_options_set_max_tls_protocol_version(tls.securityProtocolOptions, .TLSv12)
        let tcp = NWProtocolTCP.Options(); tcp.noDelay = true; tcp.enableKeepalive = true; tcp.keepaliveIdle = 5; tcp.keepaliveInterval = 2; tcp.keepaliveCount = 3
        // Peer to peer: the direct Wi-Fi link AirDrop uses, so the two find each other without a shared network (and with Wi-Fi off in Control Center).
        let p = NWParameters(tls: tls, tcp: tcp); p.includePeerToPeer = true; if wifiOnly { p.prohibitedInterfaceTypes = [.cellular] }; return p
    }
    /// Looking for the Mac by Bonjour, on the network and over the direct link.
    static func finder() -> NWParameters { let p = NWParameters.tcp; p.includePeerToPeer = true; return p }
    static func bytes(_ n: Int) -> Data { withUnsafeBytes(of: UInt64(n).bigEndian) { Data($0) } }
    static func int(_ d: Data) -> Int { Int(clamping: d.reduce(UInt64(0)) { $0 << 8 | UInt64($1) }) }

    weak var sync: Sync!
    /// Copies whose contents are on their way over Wi-Fi right now.
    var moving: Set<UUID> = []
    var linked: Set<Way> = [] { didSet { guard linked != oldValue else { return }; sync.ways.remove(.bluetooth); sync.ways.remove(.wifi); sync.ways.formUnion(linked); sync.say("nearby: \(linked.map(\.rawValue).sorted().joined(separator: ", "))"); if linked.count < oldValue.count { sync.cloud?.nudge() } else { DispatchQueue.main.async { self.sync.relinked(); self.rethink() } } } }
    let net = DispatchQueue(label: "net")
    func start() {}
    func stop() { moving = []; linked = [] }
    /// Sends on every live channel; the other side takes whichever comes first. False when there is none.
    @discardableResult func push(_ m: Msg) -> Bool { false }
    func offer(_ c: Copy, _ d: Data) -> Bool { false }
    /// Who this device is, for the other one's screen.
    func intro(_ t: String) -> Msg { var m = Msg(t); m.device = Device.name; m.account = sync.account; m.net = sync.here; m.psm = psm; return m }
    /// Says it again, for example once iCloud has answered.
    func introduce() { push(intro("info")) }
    /// "Got it", and which way the contents came: the answer itself may come another way.
    func answer(_ id: UUID, _ e: End, _ via: Way? = nil) -> Bool { var m = Msg("got"); m.id = id; m.end = e; m.via = via; return push(m) }
    private var once: [Date] = []
    func got(_ m: Msg, _ way: Way) {
        if m.t == "run" || m.t == "note" { guard !once.contains(m.date) else { return }; once.append(m.date); if once.count > 200 { once.removeFirst(100) } }
        if m.device != nil || m.account != nil || m.net != nil { sync.met(m.device, m.account, m.net) }
        if let p = m.psm { heard(psm: p) }
        switch m.t {
        case "hello": if sync.me == "iPhone" { push(intro("info")) }
        case "note": sync.say("   phone: \(m.plan ?? "")")
        case "got": if let id = m.id, let e = m.end { sync.answered(id, e, m.via ?? way, at: Date()) }
        case "copy":
            guard let c = m.copy else { return }
            if let e = sync.known(c.id) { _ = answer(c.id, e) } else if let d = m.data { sync.arrived(c, d, way) } else if sync.wants(c.id) { fetch(c, m) }
                case "cloud": sync.cloud?.nudge()
        case "moving": if let id = m.id { moving.insert(id) }
        case "failed": if let id = m.id { moving.remove(id); if let r = sync.rows.first(where: { $0.id == id }) { sync.upload(r.copy) } else { sync.say("failed for \(id.short), which isn't here any more") } }
        default: break
        }
    }
    func fetch(_ c: Copy, _ m: Msg) {}

    // MARK: Bluetooth stream (L2CAP): files, when Wi-Fi can't reach
    var pipe: Pipe?
    var pipeOpen: Bool { pipe != nil }
    /// The iPhone's stream address, told to the Mac in its "info"; the Mac opens the stream with it.
    var psm: UInt16?
    func heard(psm: UInt16) {}
    /// The stream broke on its own (not replaced): the Mac opens a new one while still connected.
    func streamClosed() {}
    /// A USB cable between the two shows up as a network too, and is used like Wi-Fi (only faster): say which it is.
    static func wired(_ c: NWConnection) -> Bool {
        guard let i = c.currentPath?.availableInterfaces.first else { return false }
        return i.type == .wiredEthernet || (i.type == .other && !["awdl", "llw", "utun", "lo", "ipsec"].contains(where: i.name.hasPrefix))
    }
    /// Copies asked for over the stream, and what to try next if that doesn't work out.
    var asked: [UUID: () -> Void] = [:]
    /// A file coming in over the stream: written to disk as it comes, never held whole in memory.
    private final class Incoming {
        let copy: Copy, url: URL, handle: FileHandle, began = Date(); var count = 0, told = 0
        init(_ c: Copy, _ u: URL, _ h: FileHandle) { copy = c; url = u; handle = h }
    }
    private var incoming: Incoming?
    private func dropIncoming() { if let i = incoming { try? i.handle.close(); try? FileManager.default.removeItem(at: i.url); incoming = nil } }
    /// Files going out over the stream: how far the other side says it has got, and what to do when it's over.
    /// `served`: sent because the other side asked (G); only the side that asked decides to switch ways. `tried`: ways that already failed for it.
    private var going: [UUID: (size: Int, began: Date, got: Int, at: Date, served: Bool, tried: Set<Way>, done: (Bool) -> Void)] = [:]
    /// Ways that already failed for each copy asked for over the stream.
    var askedTried: [UUID: Set<Way>] = [:]
    func piped(_ p: Pipe) {
        if let old = pipe { pipe = nil; old.close(); pipeGone() }
        pipe = p; sync.say("bluetooth stream open")
        // Whatever fell back to iCloud while the stream was down may go this way now.
        DispatchQueue.main.async { [weak self] in self?.sync.relinked() }
        p.got = { [weak self, weak p] k, b in guard let self, self.pipe === p else { return }; self.pipeGot(k, b) }
        p.closed = { [weak self, weak p] in guard let self, self.pipe === p else { return }; self.pipe = nil; self.pipeGone(); self.streamClosed() }
    }
    /// The stream broke: what got through still teaches the real speed, and everything in flight tries the next way.
    private func pipeGone() {
        sync.say("bluetooth stream closed")
        if let i = incoming { moving.remove(i.copy.id); partly(i.count, i.began, Date()); dropIncoming() }
        let g = going, a = asked; going = [:]; asked = [:]; askedTried = [:]
        g.values.forEach { partly($0.got, $0.began, $0.at); $0.done(false) }; a.values.forEach { $0() }
    }
    private func partly(_ n: Int, _ from: Date, _ to: Date) { if n >= 64_000 { sync.measured(.bluetooth, n, to.timeIntervalSince(from)) } }
    static func uuid(_ d: Data) -> UUID? { d.count == 16 ? d.withUnsafeBytes { UUID(uuid: $0.loadUnaligned(as: uuid_t.self)) } : nil }
    static func bytes(_ id: UUID) -> Data { withUnsafeBytes(of: id.uuid) { Data($0) } }
    private func pipeGot(_ k: UInt8, _ b: Data) {
        switch k {
        case UInt8(ascii: "M"): if let m = try? JSONDecoder().decode(Msg.self, from: b) { got(m, .bluetooth) }
        case UInt8(ascii: "P"):
            guard let c = try? JSONDecoder().decode(Copy.self, from: b) else { pipe?.close(); return }
            // Too big to take: refused alone (the sender stops), not the whole stream closed and reopened forever.
            guard c.size >= 0, c.size < Near.limit else { pipe?.send("X", Near.bytes(c.id)); sync.say("bluetooth: \(c.size) B is over the limit, refused"); return }
            dropIncoming()
            let u = FileManager.default.temporaryDirectory.appendingPathComponent("pin-\(c.id.uuidString)-\(UUID().uuidString)")
            guard FileManager.default.createFile(atPath: u.path, contents: nil), let h = try? FileHandle(forWritingTo: u) else { pipe?.send("X", Near.bytes(c.id)); return }
            incoming = Incoming(c, u, h); moving.insert(c.id); pipeGot(UInt8(ascii: "D"), Data())
        case UInt8(ascii: "D"):
            guard let i = incoming else { return }
            if !b.isEmpty {
                do { try i.handle.write(contentsOf: b); i.count += b.count } catch {
                    sync.say("bluetooth: couldn't save \(i.copy.id.short)"); moving.remove(i.copy.id); pipe?.send("X", Near.bytes(i.copy.id)); return dropIncoming()
                }
            }
            if i.count >= i.copy.size {
                incoming = nil; try? i.handle.close(); asked.removeValue(forKey: i.copy.id); askedTried.removeValue(forKey: i.copy.id)
                if i.count > 0 { sync.measured(.bluetooth, i.count, Date().timeIntervalSince(i.began)) }
                // "All of it" only once it was taken: otherwise 0, and the sender tries another way.
                let ok = (try? Data(contentsOf: i.url, options: .alwaysMapped)).map { sync.arrived(i.copy, $0, .bluetooth, src: i.url) == .taken } ?? false
                try? FileManager.default.removeItem(at: i.url)
                pipe?.send("A", Near.bytes(i.copy.id) + Near.bytes(ok ? i.count : 0))
            } else if i.count - i.told >= 128 << 10 {      // tell the sender how far it got: its progress, and the real speed
                i.told = i.count; pipe?.send("K", Near.bytes(i.copy.id) + Near.bytes(i.count))
                sync.say(String(format: "bluetooth %d of %d KB, %.0f KB/s", i.count >> 10, i.copy.size >> 10, Double(i.count) / 1000 / max(Date().timeIntervalSince(i.began), 0.01)))
            }
        case UInt8(ascii: "K"):
            guard b.count == 24, let id = Near.uuid(Data(b.prefix(16))), going[id] != nil else { return }
            let n = Near.int(Data(b.suffix(8))); going[id]?.got = n; going[id]?.at = Date(); sync.moved(id, n)
        case UInt8(ascii: "A"):
            guard b.count == 24, let id = Near.uuid(Data(b.prefix(16))), let g = going.removeValue(forKey: id) else { return }
            let n = Near.int(Data(b.suffix(8))); if n == g.size, n > 0 { sync.measured(.bluetooth, n, Date().timeIntervalSince(g.began)) }
            g.done(n == g.size)
        case UInt8(ascii: "G"):
            guard let id = Near.uuid(b) else { return }
            // Asked for something no longer here (the app restarted, the file went): say so, so the asker tries another way at once.
            guard let c = sync.rows.first(where: { $0.id == id })?.copy, let d = try? Data(contentsOf: sync.file(c), options: .alwaysMapped) else { pipe?.send("X", b); return }
            sync.routing(id, .bluetooth); _ = pipeSend(c, d, served: true) { _ in }
        case UInt8(ascii: "X"):
            guard let id = Near.uuid(b) else { return }
            if incoming?.copy.id == id { dropIncoming() }
            // As the sender: the other side refused it, so this file stops and the next way is tried.
            if let g = going.removeValue(forKey: id) { _ = pipe?.cancel(id); g.done(false) }
            moving.remove(id); askedTried.removeValue(forKey: id); asked.removeValue(forKey: id)?()
        case UInt8(ascii: "C"): if let id = Near.uuid(b), let p = pipe, p.cancel(id) { going.removeValue(forKey: id) }
        default: break
        }
    }
    /// The copy got there another way (iCloud, Wi-Fi): a Bluetooth transfer of it stops, both ways.
    func stopStream(_ id: UUID) {
        if incoming?.copy.id == id { pipe?.send("C", Near.bytes(id)); moving.remove(id); dropIncoming(); asked.removeValue(forKey: id); askedTried.removeValue(forKey: id) }
        if going[id] != nil, pipe?.cancel(id) == true { going.removeValue(forKey: id) }
    }
    /// A Bluetooth transfer of this copy has moved in the last 30 s (going out, or coming in).
    func progressing(_ id: UUID) -> Bool { (going[id].map { Date().timeIntervalSince($0.at) < 30 } ?? false) || incoming?.copy.id == id }
    /// A copy's contents down the Bluetooth stream; done(true) once the other side has all of it.
    func pipeSend(_ c: Copy, _ d: Data, tried: Set<Way> = [], served: Bool = false, _ done: @escaping (Bool) -> Void) -> Bool {
        guard let p = pipe, let j = try? JSONEncoder().encode(c) else { return false }
        going[c.id] = (d.count, Date(), 0, Date(), served, tried, done); p.send(file: c.id, j, d); return true
    }
    /// A message over the stream, ahead of any file: the small messages beside it would wait behind the file.
    func pipeMessage(_ m: Msg) -> Bool { guard let p = pipe, let j = try? JSONEncoder().encode(m) else { return false }; p.send("M", j); return true }
    /// Something changed (the Mac's Wi-Fi came back, say): a file still crawling over Bluetooth moves to a quicker way, if there is one now.
    func rethink() {
        for (id, g) in going where !g.served {
            let left = g.size - g.got
            guard let (w, t) = sync.quicker(left, sending: true, without: [.bluetooth]), t < sync.expect(.bluetooth, left), let p = pipe, p.cancel(id) else { continue }
            sync.say("\(id.short): \(w.rawValue) is quicker now, Bluetooth stops"); going.removeValue(forKey: id); g.done(false)
        }
        if let i = incoming, let f = asked[i.copy.id] {
            let left = i.copy.size - i.count
            guard let (w, t) = sync.quicker(left, sending: false, without: [.bluetooth]), t < sync.expect(.bluetooth, left) else { return }
            sync.say("\(i.copy.id.short): \(w.rawValue) is quicker now, Bluetooth stops"); pipe?.send("C", Near.bytes(i.copy.id))
            dropIncoming(); asked.removeValue(forKey: i.copy.id); askedTried.removeValue(forKey: i.copy.id); f()
        }
    }
}
