#if os(macOS)
import CoreBluetooth
import Network

/// The Mac looks for the iPhone over Bluetooth, and listens on Wi-Fi.
final class MacNear: Near, CBCentralManagerDelegate, CBPeripheralDelegate {
    var useBluetooth = true, useWifi = true, name = Pairing.tag
    /// For Settings › iPhone: "On", "Off", "Not Allowed", or "" before macOS has said (or without Bluetooth).
    private(set) var bluetooth = ""
    /// macOS keeps the Wi-Fi listener from being found: Local Network is off for YummyOrange in Privacy & Security.
    private(set) var localNetworkDenied = false
    private var cm: CBCentralManager?, phone: CBPeripheral?, down: CBCharacteristic?, out: [Data] = [], writing = false, join = Joiner()
    private var listener: NWListener?, line: NWConnection?, files: [UUID: URL] = [:], openPSM: UInt16?
    /// The iPhone said where its Bluetooth stream is: open it, and keep it while connected (an idle stream costs nothing extra).
    private var opening = false, lastPSM: UInt16?, tries = 0
    override func heard(psm: UInt16) {
        // A new address, or word from the iPhone after the retries ran out: a fresh round.
        if psm != lastPSM || tries > 3 { tries = 0 }; lastPSM = psm; open(psm)
    }
    private func open(_ psm: UInt16) {
        guard tries <= 3, let p = phone, p.state == .connected, !opening, psm != openPSM || pipe == nil else { return }
        opening = true; openPSM = psm; p.openL2CAPChannel(CBL2CAPPSM(psm))
    }
    func peripheral(_ p: CBPeripheral, didOpen ch: CBL2CAPChannel?, error: Error?) {
        opening = false
        guard let ch else { openPSM = nil; sync.say("bluetooth stream failed \((error as NSError?)?.code ?? 0)"); return reopen() }
        tries = 0; piped(BluePipe(ch))
    }
    override func streamClosed() { openPSM = nil; reopen() }
    /// Still connected but no stream (it failed or broke): try again in a second, with the last address the iPhone gave.
    /// A few tries, further apart each time. An address that keeps failing is stale (the iPhone app restarted): its next "info" brings a new one.
    private func reopen() {
        tries += 1; guard tries <= 3 else { return sync.say("bluetooth stream: waiting for the iPhone's new address") }
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(tries * tries)) { [weak self] in
            guard let self, self.pipe == nil, !self.opening, self.phone?.state == .connected, let s = self.lastPSM else { return }
            self.openPSM = nil; self.open(s)
        }
    }

    override func start() {
        if useBluetooth, cm == nil { cm = CBCentralManager(delegate: self, queue: .main) }
        if useWifi, listener == nil { listen() }
    }
    override func stop() {
        if let phone { cm?.cancelPeripheralConnection(phone) }
        cm?.stopScan(); cm = nil; phone = nil; down = nil; out = []; writing = false; openPSM = nil; opening = false; tries = 0; pipe?.close()
        listener?.cancel(); listener = nil; line?.cancel(); line = nil; super.stop()
    }
    private func listen() {
        guard let l = try? NWListener(using: Near.params(wifiOnly: false)) else { return sync.say("wifi listener couldn't start") }
        l.service = .init(name: name, type: Near.bonjour)
        l.newConnectionHandler = { [weak self] c in c.start(queue: self?.net ?? .main); self?.serve(c) }
        l.stateUpdateHandler = { [weak self] s in DispatchQueue.main.async { guard let self else { return }; self.sync.say("wifi listener \(s)"); self.noLocal(s); if case .failed = s { self.listener = nil; DispatchQueue.main.asyncAfter(deadline: .now() + 3) { if self.sync.on { self.listen() } } } } }
        l.start(queue: net); listener = l
    }
    /// Local Network denied shows as a DNS policy error (kDNSServiceErr_PolicyDenied) while the listener waits or fails.
    private func noLocal(_ s: NWListener.State) {
        var denied = localNetworkDenied
        switch s {
        case .ready: denied = false
        case .waiting(let e), .failed(let e): if case .dns(let code) = e { denied = code == -65570 }
        default: break
        }
        if denied != localNetworkDenied { localNetworkDenied = denied; sync.objectWillChange.send() }
    }
    /// M: messages. G + id: hand over a file. P + length + description: take a file.
    private func serve(_ c: NWConnection) {
        c.take(1) { h in
            switch h?.first {
            case UInt8(ascii: "M"):
                DispatchQueue.main.async {
                    self.line?.cancel(); self.line = c; let w = Near.wired(c); if self.sync.wired != w { self.sync.wired = w }; self.linked.insert(.wifi); self.push(self.hello())
                    c.stateUpdateHandler = { s in if case .failed = s { self.lost(c) } else if case .cancelled = s { self.lost(c) } }
                }
                self.read(c, Joiner())
            case UInt8(ascii: "G"):
                c.take(16) { d in
                    guard let d, let id = d.withUnsafeBytes({ $0.count == 16 ? UUID(uuid: $0.loadUnaligned(as: uuid_t.self)) : nil }) else { return c.cancel() }
                    DispatchQueue.main.async {
                        guard let u = self.files[id] else { return c.cancel() }
                        self.sync.routing(id, .wifi)
                        self.net.async { guard let d = try? Data(contentsOf: u, options: .alwaysMapped) else { return c.cancel() }; c.send(content: d, contentContext: .finalMessage, isComplete: true, completion: .contentProcessed { _ in }) }
                    }
                }
            case UInt8(ascii: "P"):
                c.take(8) { n in
                    guard let n = n.map(Near.int), n < 1 << 16 else { return c.cancel() }
                    c.take(n) { j in
                        guard let j, let k = try? JSONDecoder().decode(Copy.self, from: j), k.size >= 0, k.size < Near.limit else { return c.cancel() }
                        c.take(k.size) { d in
                            guard let d else { return c.cancel() }
                            // The byte count says "taken": 0 if it wasn't, so the iPhone tries another way.
                            DispatchQueue.main.async { let ok = self.sync.arrived(k, d, .wifi) == .taken; c.send(content: Near.bytes(ok ? d.count : 0), completion: .contentProcessed { _ in c.cancel() }) }
                        }
                    }
                }
            default: c.cancel()
            }
        }
    }
    private func read(_ c: NWConnection, _ j: Joiner) {
        c.receive(minimumIncompleteLength: 1, maximumLength: 1 << 16) { d, _, end, e in
            var j = j
            if let d { let ms = j.add(d); DispatchQueue.main.async { ms.forEach { self.got($0, .wifi) } } }
            if end || e != nil { c.cancel(); self.lost(c) } else { self.read(c, j) }
        }
    }
    private func lost(_ c: NWConnection) { DispatchQueue.main.async { if self.line === c { self.line = nil; self.linked.remove(.wifi); if self.sync.wired { self.sync.wired = false } } } }
    override func introduce() { push(hello()) }
    private func hello() -> Msg { var m = intro("hello"); m.hosts = hosts(); m.port = listener?.port?.rawValue; return m }

    @discardableResult override func push(_ m: Msg) -> Bool {
        let f = m.frame(); var any = false
        if let line { line.send(content: f, completion: .contentProcessed { _ in }); any = true }
        if pipeMessage(m) { any = true }
        if let p = phone, down != nil, p.state == .connected {
            let n = max(20, p.maximumWriteValueLength(for: .withoutResponse)); var rest = f
            while !rest.isEmpty { out.append(Data(rest.prefix(n))); rest = Data(rest.dropFirst(n)) }
            pump(); any = true
        }
        return any
    }
    override func offer(_ c: Copy, _ d: Data) -> Bool {
        var m = hello(); m.t = "copy"; m.copy = c
        if d.count <= Near.inline { m.data = d } else { files[c.id] = sync.file(c); if files.count > 20 { files = files.filter { k, _ in sync.rows.contains { $0.id == k } } } }
        // A small file with no Wi-Fi line: in one message on the Bluetooth stream, ahead of any big file already on it.
        if d.count > Near.inline, d.count <= Sync.instant, line == nil, pipeOpen {
            var b = m; b.data = d
            if pipeMessage(b) {
                sync.routing(c.id, .bluetooth); moving.insert(c.id)
                DispatchQueue.main.asyncAfter(deadline: .now() + sync.expect(.bluetooth, d.count * 4 / 3) * 3 + 5) { [weak self] in
                    guard let self, self.moving.contains(c.id), self.sync.known(c.id) == .sending else { return }
                    self.moving.remove(c.id); self.sync.say("bluetooth: no answer for \(c.id.short)"); _ = self.push(m)
                }
                return true
            }
        }
        return push(m)
    }

    // MARK: Bluetooth
    func centralManagerDidUpdateState(_ c: CBCentralManager) {
        sync.say("bluetooth \(c.state == .poweredOn ? "on" : c.state == .unauthorized ? "not allowed" : "off")")
        bluetooth = c.state == .poweredOn ? "On" : c.state == .unauthorized ? "Not Allowed" : c.state == .poweredOff ? "Off" : ""; sync.objectWillChange.send()
        if c.state != .poweredOn { opening = false; openPSM = nil; tries = 0; pipe?.close() }
        if c.state == .poweredOn { c.scanForPeripherals(withServices: [Near.service]) } else { down = nil; linked.remove(.bluetooth) }
    }
    func centralManager(_ c: CBCentralManager, didDiscover p: CBPeripheral, advertisementData a: [String: Any], rssi: NSNumber) {
        guard phone == nil || phone!.state == .disconnected else { return }
        phone = p; p.delegate = self; c.connect(p)
    }
    func centralManager(_ c: CBCentralManager, didConnect p: CBPeripheral) { tries = 0; c.stopScan(); join.reset(); out = []; writing = false; p.discoverServices([Near.service]) }
    func centralManager(_ c: CBCentralManager, didFailToConnect p: CBPeripheral, error: Error?) { c.connect(p) }
    func centralManager(_ c: CBCentralManager, didDisconnectPeripheral p: CBPeripheral, error: Error?) {
        guard cm != nil else { return }
        down = nil; linked.remove(.bluetooth); openPSM = nil; opening = false; pipe?.close(); c.connect(p); c.scanForPeripherals(withServices: [Near.service])
    }
    func peripheral(_ p: CBPeripheral, didModifyServices s: [CBService]) { down = nil; linked.remove(.bluetooth); p.discoverServices([Near.service]) }
    func peripheral(_ p: CBPeripheral, didDiscoverServices e: Error?) {
        guard let s = p.services?.first(where: { $0.uuid == Near.service }) else { DispatchQueue.main.asyncAfter(deadline: .now() + 2) { if p.state == .connected { p.discoverServices([Near.service]) } }; return }
        p.discoverCharacteristics([Near.down, Near.up], for: s)
    }
    func peripheral(_ p: CBPeripheral, didDiscoverCharacteristicsFor s: CBService, error: Error?) {
        for c in s.characteristics ?? [] { if c.uuid == Near.down { down = c }; if c.uuid == Near.up { p.setNotifyValue(true, for: c) } }
    }
    func peripheral(_ p: CBPeripheral, didUpdateNotificationStateFor c: CBCharacteristic, error: Error?) {
        guard c.isNotifying else { return sync.say("bluetooth listen failed") }
        linked.insert(.bluetooth); push(hello())
    }
    func peripheral(_ p: CBPeripheral, didUpdateValueFor c: CBCharacteristic, error: Error?) { for m in join.add(c.value ?? Data()) { got(m, .bluetooth) } }
    func peripheral(_ p: CBPeripheral, didWriteValueFor c: CBCharacteristic, error: Error?) { writing = false; if let error { sync.say("bluetooth write failed \((error as NSError).code)") }; pump() }
    private func pump() { guard !writing, let p = phone, let down, let f = out.first else { return }; writing = true; out.removeFirst(); p.writeValue(f, for: down, type: .withResponse) }
}
/// This Mac's addresses on its network cards.
func hosts() -> [String] {
    var out: [String] = [], p: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&p) == 0 else { return [] }
    defer { freeifaddrs(p) }
    var i = p
    while let a = i { defer { i = a.pointee.ifa_next }
        guard String(cString: a.pointee.ifa_name).hasPrefix("en"), let s = a.pointee.ifa_addr, s.pointee.sa_family == UInt8(AF_INET) else { continue }
        var b = [CChar](repeating: 0, count: 64); getnameinfo(s, socklen_t(s.pointee.sa_len), &b, 64, nil, 0, NI_NUMERICHOST); out.append(String(cString: b))
    }
    return out
}
#endif
