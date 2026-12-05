import CoreBluetooth
import Network
import UIKit

/// The iPhone waits for the Mac over Bluetooth (which wakes this app), and keeps a Wi-Fi line to it while awake.
final class PhoneNear: Near, CBPeripheralManagerDelegate {
    private var pm: CBPeripheralManager?, upC: CBMutableCharacteristic?, subs: [CBCentral] = [], out: [Data] = [], join = Joiner()
    private var browser: NWBrowser?, line: NWConnection?, lineUp = false, place: NWEndpoint?, retry: Timer?, publishing = false, asking: [UUID: UUID] = [:]
    private(set) var bluetooth = "Off"
    /// iOS keeps the Wi-Fi browser from looking: Local Network is off for YummyOrange in Settings.
    private(set) var localNetworkDenied = false
    /// A Mac on this Wi-Fi runs YummyOrange under another pair key: likely this person's, on another Apple Account.
    private(set) var otherMac = false
    #if targetEnvironment(simulator)
    private let simulator = true
    #else
    private let simulator = false
    #endif

    override func start() {
        if pm == nil, !simulator { pm = CBPeripheralManager(delegate: self, queue: .main, options: [CBPeripheralManagerOptionRestoreIdentifierKey: "yummyorange"]) }
        browse()
        if retry == nil { let t = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.connect() }; RunLoop.main.add(t, forMode: .common); retry = t }
    }
    override func stop() {
        if let psm { pm?.unpublishL2CAPChannel(CBL2CAPPSM(psm)) }; psm = nil; publishing = false; pipe?.close()
        pm?.stopAdvertising(); pm?.removeAllServices(); pm = nil; upC = nil; subs = []; out = []
        browser?.cancel(); browser = nil; retry?.invalidate(); retry = nil; otherMac = false; localNetworkDenied = false; drop(); super.stop()
    }

    // MARK: Wi-Fi
    private func browse() {
        guard browser == nil else { return }
        let b = NWBrowser(for: .bonjour(type: Near.bonjour, domain: nil), using: .tcp)
        b.browseResultsChangedHandler = { [weak self] r, _ in
            DispatchQueue.main.async {
                guard let self else { return }
                self.place = r.first(where: Near.ours)?.endpoint
                let other = r.contains { !Near.ours($0) }
                if other != self.otherMac { self.otherMac = other; self.sync.objectWillChange.send() }
                self.connect()
            }
        }
        b.stateUpdateHandler = { [weak self] s in
            DispatchQueue.main.async {
                guard let self else { return }
                // Local Network denied shows as a DNS policy error (kDNSServiceErr_PolicyDenied) while the browser waits or fails.
                var denied = self.localNetworkDenied
                switch s {
                case .ready: denied = false
                case .waiting(let e), .failed(let e): if case .dns(let code) = e { denied = code == -65570 }
                default: break
                }
                if denied != self.localNetworkDenied { self.localNetworkDenied = denied; self.sync.say("local network \(denied ? "not allowed" : "allowed")"); self.sync.objectWillChange.send() }
                if case .failed = s { self.browser = nil; self.browse() }
            }
        }
        b.start(queue: net); browser = b
    }
    private func connect() {
        guard line == nil, let place, sync.on else { return }
        let c = NWConnection(to: place, using: Near.params(wifiOnly: !simulator)); line = c; lineUp = false
        c.stateUpdateHandler = { [weak self] s in
            DispatchQueue.main.async {
                guard let self, self.line === c else { return }
                switch s {
                case .ready: self.lineUp = true; self.sync.wired = Near.wired(c); self.linked.insert(.wifi); c.send(content: Data([UInt8(ascii: "M")]), completion: .contentProcessed { _ in }); self.read(c, Joiner())
                case .failed, .cancelled, .waiting: self.drop()
                default: break
                }
            }
        }
        c.viabilityUpdateHandler = { [weak self] ok in if !ok { DispatchQueue.main.async { if self?.line === c, self?.lineUp == true { self?.drop() } } } }
        c.start(queue: net)
    }
    private func drop() { let l = line; line = nil; lineUp = false; l?.cancel(); linked.remove(.wifi); sync.wired = false }
    /// iOS closes lines of a sleeping app without saying so: start a fresh one on waking.
    func woke() { if line != nil { drop() }; connect() }
    private func read(_ c: NWConnection, _ j: Joiner) {
        c.receive(minimumIncompleteLength: 1, maximumLength: 1 << 16) { [weak self] d, _, end, e in
            var j = j
            if let d { let ms = j.add(d); DispatchQueue.main.async { ms.forEach { self?.got($0, .wifi) } } }
            if end || e != nil { DispatchQueue.main.async { if self?.line === c { self?.drop() } } } else { self?.read(c, j) }
        }
    }

    @discardableResult override func push(_ m: Msg) -> Bool {
        let f = m.frame(); var any = false
        if let line, lineUp { line.send(content: f, completion: .contentProcessed { _ in }); any = true }
        if pipeMessage(m) { any = true } else if !subs.isEmpty {
            let n = subs.map(\.maximumUpdateValueLength).min() ?? 20; var rest = f
            while !rest.isEmpty { out.append(Data(rest.prefix(n))); rest = Data(rest.dropFirst(n)) }
            pump(); any = true
        }
        return any
    }
    override func offer(_ c: Copy, _ d: Data) -> Bool {
        guard d.count > Near.inline else { var m = Msg("copy"); m.copy = c; m.data = d; return push(m) }
        guard !linked.isEmpty else { return false }
        return out(c, d, tried: [])
    }
    /// A copy's contents to the Mac, by the rules in Sync.route; if that fails, the next way.
    /// False: iCloud, or kept until the internet is back when there's no way at all right now.
    private func out(_ c: Copy, _ d: Data, tried: Set<Way>) -> Bool {
        let again = { (w: Way) in
            self.moving.remove(c.id)
            // Bluetooth stopped while a Wi-Fi line or cable is up now: an earlier failed Wi-Fi look doesn't count against it.
            let t = w == .bluetooth && self.sync.ways.contains(.wifi) ? tried.subtracting([.wifi]).union([.bluetooth]) : tried.union([w])
            if !self.out(c, d, tried: t) { self.sync.upload(c) }
        }
        guard let w = sync.route(d.count, sending: true, without: tried) else { sync.say("route for \(c.id.short): none now, kept"); return false }
        sync.say("route for \(c.id.short): \(w.rawValue)")
        switch w {
        case .wifi: sync.routing(c.id, w); moving.insert(c.id); give(c, d) { if !$0 { again(.wifi) } }
        case .bluetooth where d.count <= Sync.instant:
            // Small: one message on the stream, which goes ahead of any big file already on it. The Mac's answer finishes it.
            var m = Msg("copy"); m.copy = c; m.data = d
            guard pipeMessage(m) else { return out(c, d, tried: tried.union([.bluetooth])) }
            sync.routing(c.id, w); moving.insert(c.id)
            DispatchQueue.main.asyncAfter(deadline: .now() + sync.expect(.bluetooth, d.count * 4 / 3) * 3 + 5) { [weak self] in
                guard let self, self.moving.contains(c.id), self.sync.known(c.id) == .sending else { return }
                self.sync.say("bluetooth: no answer for \(c.id.short)"); again(.bluetooth)
            }
        case .bluetooth: sync.routing(c.id, w); moving.insert(c.id); guard pipeSend(c, d, tried: tried, { if !$0 { again(.bluetooth) } }) else { moving.remove(c.id); return out(c, d, tried: tried.union([.bluetooth])) }
        case .icloud: return false
        }
        return true
    }
    /// Where the Mac is: the Wi-Fi line already up, else a short look nearby that includes the direct link AirDrop uses.
    /// Only when there is something to carry, so an idle app never keeps the direct link busy.
    private func reach(_ got: @escaping (NWEndpoint?) -> Void) {
        if simulator || (lineUp && place != nil) { return got(place) }
        let b = NWBrowser(for: .bonjour(type: Near.bonjour, domain: nil), using: Near.finder()); var done = false
        func finish(_ e: NWEndpoint?) { guard !done else { return }; done = true; b.cancel(); got(e) }
        b.browseResultsChangedHandler = { r, _ in if let e = r.first(where: Near.ours)?.endpoint { DispatchQueue.main.async { finish(e) } } }
        b.start(queue: net); DispatchQueue.main.asyncAfter(deadline: .now() + 3) { finish(nil) }
    }
    /// One connection for one file, with iOS's background time around it. Not connected within 3 s: the Mac isn't reachable this way.
    private func carry(_ size: Int, _ what: String, _ work: @escaping (NWConnection, @escaping (Data?) -> Void) -> Void, _ done: @escaping (Data?) -> Void) {
        let a = UIApplication.shared; var task = UIBackgroundTaskIdentifier.invalid, over = false, line: NWConnection?
        func end(_ d: Data?) { DispatchQueue.main.async { guard !over else { return }; over = true; line?.cancel(); done(d); if task != .invalid { a.endBackgroundTask(task) } } }
        task = a.beginBackgroundTask(withName: what) { end(nil) }
        reach { p in
            guard let p, !over else { return end(nil) }
            let c = NWConnection(to: p, using: Near.params(wifiOnly: !self.simulator)); line = c
            c.stateUpdateHandler = { s in if case .ready = s { work(c, end) } else if case .failed = s { end(nil) } }
            c.start(queue: self.net)
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { if case .ready = c.state {} else { end(nil) } }
            DispatchQueue.main.asyncAfter(deadline: .now() + 20 + Double(size) / 2_000_000) { end(nil) }
        }
    }
    override func fetch(_ c: Copy, _ m: Msg) {
        moving.insert(c.id); var r = Msg("moving"); r.id = c.id; push(r)
        pull(c, tried: [])
    }
    /// A copy's contents from the Mac, by the rules in Sync.route; if that fails, the next way.
    /// iCloud, or no way at all right now: the Mac keeps it for iCloud (it uploads once it has internet), and offers it again when a nearby way opens.
    private func pull(_ c: Copy, tried: Set<Way>) {
        let next = { (w: Way) in self.pull(c, tried: tried.union([w])) }
        let w = sync.route(c.size, sending: false, without: tried); sync.say("route for \(c.id.short): \(w?.rawValue ?? "none now")")
        switch w {
        case .wifi?:
            let t = Date()
            // Straight into a file, handed over mapped: a big video never sits whole in memory.
            let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("in-\(c.id.uuidString)-\(UUID().uuidString)")
            carry(c.size, "fetch", { n, end in
                n.send(content: Data([UInt8(ascii: "G")]) + Near.bytes(c.id), completion: .contentProcessed { _ in }); n.take(c.size, to: tmp) { end($0 ? Data() : nil) }
            }) { d in
                if d != nil, let m = try? Data(contentsOf: tmp, options: .alwaysMapped) { self.sync.measured(.wifi, m.count, Date().timeIntervalSince(t)); self.sync.arrived(c, m, .wifi, src: tmp); try? FileManager.default.removeItem(at: tmp); return }
                try? FileManager.default.removeItem(at: tmp)
                self.sync.say("wifi fetch failed \(c.id.short)"); next(.wifi)
            }
        case .bluetooth?:
            guard let p = pipe else { return next(.bluetooth) }
            // A token per request: a late timer from an earlier request can't fire this one's fallback.
            let token = UUID(); asking[c.id] = token
            // If it stops while a Wi-Fi line or cable is up now, an earlier failed Wi-Fi look doesn't count against the line.
            asked[c.id] = { [weak self] in guard let self else { return }; self.pull(c, tried: (self.sync.ways.contains(.wifi) ? tried.subtracting([.wifi]) : tried).union([.bluetooth])) }
            askedTried[c.id] = tried; p.send("G", Near.bytes(c.id))
            DispatchQueue.main.asyncAfter(deadline: .now() + sync.expect(.bluetooth, c.size) * 3 + 15) {
                guard self.asking[c.id] == token, let f = self.asked.removeValue(forKey: c.id) else { return }
                self.askedTried.removeValue(forKey: c.id); self.sync.say("bluetooth fetch too slow \(c.id.short)"); f()
            }
        case .icloud?, nil:
            moving.remove(c.id); var f = Msg("failed"); f.id = c.id; push(f)
        }
    }
    private func give(_ c: Copy, _ d: Data, _ done: @escaping (Bool) -> Void) {
        let j = try! JSONEncoder().encode(c), t = Date()
        carry(d.count, "give", { n, end in
            n.send(content: Data([UInt8(ascii: "P")]) + Near.bytes(j.count) + j, completion: .contentProcessed { _ in }); n.send(content: d, completion: .contentProcessed { _ in }); n.take(8) { end($0) }
        }) { b in
            if let b, Near.int(b) == d.count { self.sync.measured(.wifi, d.count, Date().timeIntervalSince(t)); return done(true) }
            self.sync.say("wifi give failed \(c.id.short)"); done(false)
        }
    }

    // MARK: Bluetooth
    func peripheralManager(_ p: CBPeripheralManager, willRestoreState d: [String: Any]) {
        for s in d[CBPeripheralManagerRestoredStateServicesKey] as? [CBMutableService] ?? [] { for c in s.characteristics ?? [] where c.uuid == Near.up { upC = c as? CBMutableCharacteristic; subs = upC?.subscribedCentrals ?? [] } }
        sync.say("iOS reopened the app"); if !subs.isEmpty { linked.insert(.bluetooth) }
    }
    func peripheralManagerDidUpdateState(_ p: CBPeripheralManager) {
        bluetooth = p.state == .poweredOn ? "On" : p.state == .unauthorized ? "Not Allowed" : "Off"; sync.objectWillChange.send()
        guard p.state == .poweredOn else { subs = []; linked.remove(.bluetooth); psm = nil; publishing = false; pipe?.close(); return }
        if psm == nil, !publishing { publishing = true; p.publishL2CAPChannel(withEncryption: false) }
        if upC == nil {
            let up = CBMutableCharacteristic(type: Near.up, properties: [.notify], value: nil, permissions: [.readable]), down = CBMutableCharacteristic(type: Near.down, properties: [.write], value: nil, permissions: [.writeable])
            let s = CBMutableService(type: Near.service, primary: true); s.characteristics = [up, down]; upC = up; p.removeAllServices(); p.add(s)
        }
        if !p.isAdvertising { p.startAdvertising([CBAdvertisementDataServiceUUIDsKey: [Near.service]]) }
    }
    func peripheralManager(_ p: CBPeripheralManager, central: CBCentral, didSubscribeTo c: CBCharacteristic) {
        subs.removeAll { $0.identifier == central.identifier }; subs.append(central); join.reset(); out = []
        p.setDesiredConnectionLatency(.low, for: central); linked.insert(.bluetooth)
    }
    func peripheralManager(_ p: CBPeripheralManager, central: CBCentral, didUnsubscribeFrom c: CBCharacteristic) {
        subs.removeAll { $0.identifier == central.identifier }; if subs.isEmpty { linked.remove(.bluetooth) }
        if !p.isAdvertising { p.startAdvertising([CBAdvertisementDataServiceUUIDsKey: [Near.service]]) }
    }
    func peripheralManager(_ p: CBPeripheralManager, didReceiveWrite rs: [CBATTRequest]) {
        p.respond(to: rs[0], withResult: .success)
        for q in rs { for m in join.add(q.value ?? Data()) { got(m, .bluetooth) } }
    }
    func peripheralManagerIsReady(toUpdateSubscribers p: CBPeripheralManager) { pump() }
    /// The Bluetooth stream for files: its address goes to the Mac with the next "info", and the Mac opens it.
    func peripheralManager(_ p: CBPeripheralManager, didPublishL2CAPChannel PSM: CBL2CAPPSM, error: Error?) {
        publishing = false; guard error == nil else { return sync.say("bluetooth stream not published \((error! as NSError).code)") }
        psm = PSM; introduce()
    }
    func peripheralManager(_ p: CBPeripheralManager, didOpen ch: CBL2CAPChannel?, error: Error?) { if let ch { piped(Pipe(ch)) } }
    private func pump() { guard let pm, let c = upC else { return }; while let f = out.first, pm.updateValue(f, for: c, onSubscribedCentrals: nil) { out.removeFirst() } }
}
