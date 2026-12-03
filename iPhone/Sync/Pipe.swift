import CoreBluetooth
import Foundation

/// A Bluetooth stream (L2CAP) for files: far quicker than the small messages that wake the app, far slower than Wi-Fi.
/// Frames as everywhere else here: a 4-byte length, then sealed bytes. The first byte inside says what it is:
/// M a message, P a copy's description, D a piece of its contents, K "this much has arrived", A "all of it" (id, byte count),
/// G "send me this one", X "drop that one", C "stop sending that one" (id).
/// Messages go ahead of file pieces, and only one small piece is ever waiting behind them, so a message isn't stuck behind a photo.
final class Pipe: NSObject, StreamDelegate {
    static let piece = 16 << 10
    var got: (UInt8, Data) -> Void = { _, _ in }
    var closed: () -> Void = {}
    private let input: InputStream, output: OutputStream, keep: AnyObject?
    private var out = Data(), sent = 0, inn = Data(), over = false, urgent: [Data] = []
    private var files: [(id: UUID, head: Data, data: Data, at: Int)] = []

    convenience init(_ c: CBL2CAPChannel) { self.init(c.inputStream, c.outputStream, keep: c) }
    init(_ i: InputStream, _ o: OutputStream, keep: AnyObject? = nil) {
        input = i; output = o; self.keep = keep; super.init()
        for s in [i as Stream, o] { s.delegate = self; s.schedule(in: .main, forMode: .common); s.open() }
    }
    func close() {
        guard !over else { return }; over = true
        for s in [input as Stream, output] { s.close(); s.remove(from: .main, forMode: .common) }
        closed()
    }
    /// A message or a short reply: ahead of any file.
    func send(_ kind: Character, _ body: Data = Data()) { if let f = frame(kind, body) { urgent.append(f) }; pump() }
    /// A copy's description and contents, after whatever is already going. Sealed a piece at a time, as room frees up.
    func send(file id: UUID, _ head: Data, _ data: Data) { files.append((id, head, data, -1)); pump() }
    /// Stops a file that hasn't gone through yet. True if it was still here; the other side drops what it has of it.
    func cancel(_ id: UUID) -> Bool {
        guard let i = files.firstIndex(where: { $0.id == id }) else { return false }
        if files[i].at >= 0, let f = frame("X", Near.bytes(id)) { urgent.append(f) }
        files.remove(at: i); pump(); return true
    }
    private func frame(_ kind: Character, _ body: Data) -> Data? {
        guard let b = try? Near.seal(Data([kind.asciiValue!]) + body) else { return nil }
        return withUnsafeBytes(of: UInt32(b.count).bigEndian) { Data($0) } + b
    }
    /// Whole frames only: messages first, then the next piece of the file at the front.
    private func refill() {
        urgent.forEach { out.append($0) }; urgent = []
        guard !files.isEmpty else { return }
        var f = files[0]
        if f.at < 0, let p = frame("P", f.head) { out.append(p); f.at = 0 }
        if f.at < f.data.count { let e = min(f.at + Pipe.piece, f.data.count); if let d = frame("D", f.data.subdata(in: f.data.startIndex + f.at ..< f.data.startIndex + e)) { out.append(d) }; f.at = e }
        if f.at >= f.data.count { files.removeFirst() } else { files[0] = f }
    }
    private func pump() {
        while !over {
            if sent >= out.count { out.removeAll(keepingCapacity: true); sent = 0; refill(); if out.isEmpty { break } }
            guard output.hasSpaceAvailable else { break }
            let n = out.withUnsafeBytes { p in output.write(p.baseAddress!.assumingMemoryBound(to: UInt8.self) + sent, maxLength: out.count - sent) }
            guard n > 0 else { break }
            sent += n
        }
    }
    private func read() {
        var buf = [UInt8](repeating: 0, count: 64 << 10)
        while input.hasBytesAvailable { let n = input.read(&buf, maxLength: buf.count); if n <= 0 { break }; inn.append(contentsOf: buf[0..<n]) }
        var at = 0
        while inn.count - at >= 4 {
            let b = inn.startIndex + at, n = Int(inn[b]) << 24 | Int(inn[b + 1]) << 16 | Int(inn[b + 2]) << 8 | Int(inn[b + 3])
            guard n > 0, n < 1 << 21 else { return close() }
            guard inn.count - at - 4 >= n else { break }
            let body = inn.subdata(in: b + 4 ..< b + 4 + n); at += 4 + n
            guard let p = Near.open(body), let k = p.first else { return close() }
            got(k, p.subdata(in: p.startIndex + 1 ..< p.endIndex))
            if over { return }
        }
        if at > 0 { inn = inn.subdata(in: inn.startIndex + at ..< inn.endIndex) }
    }
    func stream(_ s: Stream, handle e: Stream.Event) {
        switch e {
        case .hasBytesAvailable: read()
        case .hasSpaceAvailable: pump()
        case .errorOccurred, .endEncountered: close()
        default: break
        }
    }
}
