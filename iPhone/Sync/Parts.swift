import CryptoKit
import Foundation
import QuickLookThumbnailing
import UniformTypeIdentifiers
#if os(macOS)
import SystemConfiguration
#endif

/// One copy can be several things (three photos), and one thing can have several forms (plain text and the same text with formatting).
struct Part: Codable, Equatable { var item: Int, type: String, name: String?, size: Int }
struct Piece {
    var item = 0
    var type: String
    var name: String?
    var data: Data
    var ut: UTType { UTType(type) ?? .data }
}

extension Copy {
    static func kind(_ u: UTType) -> String { u.conforms(to: .image) ? "Photo" : u.conforms(to: .movie) ? "Video" : u.conforms(to: .url) ? "Link" : u.conforms(to: .text) ? "Text" : "File" }
    /// How the pieces travel: one after another in one block.
    init(origin: String, date: Date, pieces q: [Piece]) {
        // Never from an empty list in practice (readers return nil instead); a placeholder rather than a crash if one slips through.
        guard !q.isEmpty else { self.init(origin: origin, date: date, type: "public.data", name: nil, size: 0, sum: Copy.sum(Data()), parts: nil); return }
        var order: [Int: Int] = [:]
        let p = q.map { x -> Piece in var x = x; if order[x.item] == nil { order[x.item] = order.count }; x.item = order[x.item]!; return x }
        let d = p.count == 1 ? p[0].data : p.reduce(into: Data()) { $0.append($1.data) }
        self.init(origin: origin, date: date, type: p[0].type, name: p.count == 1 ? p[0].name : nil, size: d.count, sum: Copy.sum(d), parts: p.count == 1 ? nil : p.map { Part(item: $0.item, type: $0.type, name: $0.name, size: $0.data.count) })
    }
    /// Takes the block apart again. Nil when the sizes don't add up; they come from the other device.
    func pieces(_ d: Data) -> [Piece]? {
        guard let parts else { return [Piece(type: type, name: name, data: d)] }
        guard !parts.isEmpty, parts.count <= Picker.most * 3, parts.allSatisfy({ $0.size >= 0 && $0.size <= d.count }), parts.reduce(0, { $0 + $1.size }) == d.count else { return nil }
        var at = d.startIndex
        return parts.map { p in defer { at += p.size }; return Piece(item: p.item, type: p.type, name: p.name, data: d[at..<at + p.size]) }
    }
    var items: Int { parts.map { Set($0.map(\.item)).count } ?? 1 }
    /// "Photo", "3 Photos" or "2 Files".
    var kind: String {
        guard let parts, items > 1 else { return Copy.kind(ut) }
        var seen: Set<Int> = []; let kinds = Set(parts.filter { seen.insert($0.item).inserted }.map { Copy.kind(UTType($0.type) ?? .data) })
        return "\(items) \(kinds.count == 1 ? kinds.first! : "File")s"
    }
    /// One copy from files on disk (picked in the app, or shared from Photos): fingerprinted a megabyte at a time, nothing held whole.
    static func of(files: [URL], origin: String, date: Date = Date()) -> Copy? {
        guard !files.isEmpty else { return nil }
        var h = SHA256(), parts: [Part] = []
        for (i, u) in files.enumerated() {
            guard let r = try? FileHandle(forReadingFrom: u) else { return nil }
            var n = 0
            while autoreleasepool(invoking: { () -> Bool in guard let d = try? r.read(upToCount: 1 << 20), !d.isEmpty else { return false }; h.update(data: d); n += d.count; return true }) {}
            try? r.close()
            parts.append(Part(item: i, type: UTType(filenameExtension: u.pathExtension)?.identifier ?? "public.data", name: u.lastPathComponent, size: n))
        }
        let sum = h.finalize().map { String(format: "%02x", $0) }.joined(), one = parts.count == 1
        return Copy(origin: origin, date: date, type: parts[0].type, name: one ? parts[0].name : nil, size: parts.reduce(0) { $0 + $1.size }, sum: sum, parts: one ? nil : parts)
    }
    var symbol: String { items > 1 ? "square.on.square" : ["Photo": "photo", "Video": "film", "Link": "link", "Text": "text.alignleft"][kind] ?? "doc" }
}

/// What to take of what an app put on the clipboard. The same on both devices.
enum Picker {
    static let most = 200
    /// Left alone: only Universal Clipboard's stand-in for another device's copy. Passwords and other marked copies go like any other (user, 2 Dec 2026).
    static let secret: Set<String> = ["com.apple.is-remote-clipboard"]
    static let pictures = ["public.heic", "public.jpeg", "public.png", "com.compuserve.gif"]
    static let others = ["public.mpeg-4", "com.apple.quicktime-movie", "com.adobe.pdf"]
    static let formats = ["public.rtf", "public.html"], plain = "public.utf8-plain-text"
    /// A web picture is often copied together with its address; then the picture is what was meant.
    static func onlyLink(_ s: String) -> Bool {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.rangeOfCharacter(from: .whitespacesAndNewlines) == nil && (URL(string: t)?.scheme.map { ["http", "https", "file", "data", "blob"].contains($0.lowercased()) } ?? false)
    }
    /// One item: its pieces, best first.
    static func pick(_ item: Int, _ types: [String], text: () -> String?, picture: () -> (String, Data)?, data: (String) -> Data?) -> [Piece] {
        let s = text().flatMap { $0.isEmpty ? nil : $0 }
        if s == nil || onlyLink(s!) {
            if let p = picture() { return [Piece(item: item, type: p.0, name: nil, data: p.1)] }
            // A film or document copied with a link to its file beside it: the file is what was meant, not the link.
            for t in others where types.contains(t) { if let d = data(t), !d.isEmpty { return [Piece(item: item, type: t, name: nil, data: d)] } }
        }
        if let s {
            let rich = formats.compactMap { f in types.contains(f) ? data(f).flatMap { $0.isEmpty || $0.count > 2 << 20 ? nil : Piece(item: item, type: f, name: nil, data: $0) } : nil }
            return [Piece(item: item, type: plain, name: nil, data: Data(s.utf8))] + (onlyLink(s) ? [] : rich)
        }
        for t in others where types.contains(t) { if let d = data(t), !d.isEmpty { return [Piece(item: item, type: t, name: nil, data: d)] } }
        return []
    }
}

/// This device as people know it: the iPhone's model, or the Mac's name.
enum Device {
    static let name: String = {
        #if os(iOS)
        var u = utsname(); uname(&u)
        let id = withUnsafeBytes(of: u.machine) { String(decoding: $0.prefix(while: { b in b != 0 }), as: UTF8.self) }
        return models[ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? id] ?? "iPhone"
        #else
        return UserDefaults.standard.string(forKey: "deviceName") ?? SCDynamicStoreCopyComputerName(nil, nil).map { $0 as String } ?? "Mac"
        #endif
    }()
    #if os(iOS)
    private static let models = [
        "iPhone12,1": "iPhone 11", "iPhone12,3": "iPhone 11 Pro", "iPhone12,5": "iPhone 11 Pro Max", "iPhone12,8": "iPhone SE",
        "iPhone13,1": "iPhone 12 mini", "iPhone13,2": "iPhone 12", "iPhone13,3": "iPhone 12 Pro", "iPhone13,4": "iPhone 12 Pro Max",
        "iPhone14,4": "iPhone 13 mini", "iPhone14,5": "iPhone 13", "iPhone14,2": "iPhone 13 Pro", "iPhone14,3": "iPhone 13 Pro Max", "iPhone14,6": "iPhone SE",
        "iPhone14,7": "iPhone 14", "iPhone14,8": "iPhone 14 Plus", "iPhone15,2": "iPhone 14 Pro", "iPhone15,3": "iPhone 14 Pro Max",
        "iPhone15,4": "iPhone 15", "iPhone15,5": "iPhone 15 Plus", "iPhone16,1": "iPhone 15 Pro", "iPhone16,2": "iPhone 15 Pro Max",
        "iPhone17,3": "iPhone 16", "iPhone17,4": "iPhone 16 Plus", "iPhone17,1": "iPhone 16 Pro", "iPhone17,2": "iPhone 16 Pro Max", "iPhone17,5": "iPhone 16e",
        "iPhone18,3": "iPhone 17", "iPhone18,4": "iPhone Air", "iPhone18,1": "iPhone 17 Pro", "iPhone18,2": "iPhone 17 Pro Max", "iPhone18,5": "iPhone 17e",
        "iPhone19,2": "iPhone 18 Pro", "iPhone19,3": "iPhone 18 Pro Max",
    ]
    #endif
}

/// What a copy looks like in Recent: its first words, or a small picture of it. Shown on this device only, never logged or sent.
struct Peek {
    var text: String?, name: String?, image: CGImage?
    static func make(_ c: Copy, _ d: Data, _ file: URL) async -> Peek {
        let ps = c.pieces(d) ?? []
        var p = Peek(name: ps.compactMap(\.name).first.map { ($0 as NSString).lastPathComponent })
        if let t = ps.first(where: { $0.name == nil && $0.ut.conforms(to: .plainText) }) {
            let s = String(decoding: t.data.prefix(4000), as: UTF8.self).split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " ")
            if !s.isEmpty { p.text = String(s.prefix(300)); return p }
        }
        guard let v = ps.first(where: { $0.name != nil || !$0.ut.conforms(to: .text) }) else { return p }
        var u = file
        if c.parts != nil {
            u = file.deletingLastPathComponent().appendingPathComponent("Look." + (v.ut.preferredFilenameExtension ?? "data"))
            guard (try? v.data.write(to: u)) != nil else { return p }
        }
        let r = QLThumbnailGenerator.Request(fileAt: u, size: CGSize(width: 48, height: 48), scale: 3, representationTypes: .thumbnail)
        p.image = try? await QLThumbnailGenerator.shared.generateBestRepresentation(for: r).cgImage
        return p
    }
}
