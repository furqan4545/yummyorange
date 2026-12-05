import AVFoundation
import Combine
import Foundation
import PDFKit
import UniformTypeIdentifiers
import Vision

/// One thing that went between this iPhone and the Mac: what a chat bubble shows and what search looks through.
struct Item: Codable, Identifiable, Equatable {
    var id: UUID
    var fromMac: Bool
    var date: Date
    /// "Text", "Link", "Photo", "Video", "File", or "3 Photos".
    var kind: String
    /// The words of a text or link copy.
    var text: String?
    var name: String?
    var size: Int
    /// The things it holds, as files under History/<id>/ (none for plain text).
    var files: [String] = []
    /// Words read inside its photos and documents, on this iPhone, for search. Nil until read.
    var found: String?
    var end: End
    var isText: Bool { kind == "Text" || kind == "Link" }
    var isPhoto: Bool { kind.hasSuffix("Photo") || kind.hasSuffix("Photos") }
    var isVideo: Bool { kind.hasSuffix("Video") || kind.hasSuffix("Videos") }
}

/// Everything sent either way, kept on this iPhone until the person deletes it (or chooses to keep less).
/// Sync keeps only its own working copies for a day; this keeps the things themselves, beside the list.
@MainActor final class History: ObservableObject {
    static let shared = History()
    @Published private(set) var items: [Item] = []
    enum Keep: String, CaseIterable, Identifiable { case forever = "Forever", year = "1 Year", month = "30 Days", week = "7 Days"; var id: String { rawValue }
        var days: Double? { switch self { case .forever: nil; case .year: 365; case .month: 30; case .week: 7 } } }
    @Published var keep: Keep = Keep(rawValue: UserDefaults.standard.string(forKey: "keep") ?? "") ?? .forever {
        didSet { UserDefaults.standard.set(keep.rawValue, forKey: "keep"); prune() }
    }

    let folder: URL = {
        let u = URL.applicationSupportDirectory.appending(path: "History", directoryHint: .isDirectory)
        var v = u; try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        // A clipboard history can hold passwords: it stays on this iPhone, out of backups.
        var r = URLResourceValues(); r.isExcludedFromBackup = true; try? v.setResourceValues(r)
        return u
    }()
    private var list: URL { folder.appending(path: "items.json") }
    private var watching: AnyCancellable?, saving: DispatchWorkItem?
    /// Deleted by the person: never brought back by Sync's live rows, which still list recent copies.
    private var gone: Set<UUID> = Set((UserDefaults.standard.stringArray(forKey: "historyGone") ?? []).compactMap(UUID.init(uuidString:))) {
        didSet { UserDefaults.standard.set(Array(gone.map(\.uuidString).prefix(5000)), forKey: "historyGone") }
    }
    /// Deleted a moment ago: their entries, and their files in a bin, until the Undo note goes.
    private var binned: [Item] = []
    private var bin: URL { FileManager.default.temporaryDirectory.appending(path: "Deleted", directoryHint: .isDirectory) }
    /// Copies made by copying inside the app that have reached the Mac (their note was told once).
    private var landed: Set<UUID> = []
    /// Copies being archived or read right now, so each is done once.
    private var busy: Set<UUID> = []

    private init() {
        items = (try? JSONDecoder().decode([Item].self, from: Data(contentsOf: list))) ?? []
        try? FileManager.default.removeItem(at: bin)
        prune()
        for i in items where i.found == nil && !i.files.isEmpty { read(i) }
    }

    /// Follows Sync's live rows: a new copy gets a bubble at once; its things are kept once they're whole here.
    func follow(_ sync: Sync) {
        watching = sync.$rows.receive(on: DispatchQueue.main).sink { [weak self] rows in self?.update(rows, sync) }
    }

    private func update(_ rows: [Row], _ sync: Sync) {
        var changed = false, landedNow = false, stillGoing = false
        for r in rows where !gone.contains(r.id) {
            // Copied again inside the app: already in the chat, so no new bubble. Its note says when all of them are on the Mac.
            if sync.echoes.contains(r.id) {
                if r.end == .sending, r.copy.date > Date().addingTimeInterval(-120) { stillGoing = true }
                if [.arrived, .waiting, .older].contains(r.end), !landed.contains(r.id) { landed.insert(r.id); landedNow = true }
                if r.end != .sending { gone.insert(r.id) }
                continue
            }
            let mine = r.copy.origin == sync.me
            if let k = items.firstIndex(where: { $0.id == r.id }) {
                if items[k].end != r.end { items[k].end = r.end; changed = true }
            } else {
                items.append(Item(id: r.id, fromMac: !mine, date: r.copy.date, kind: r.copy.kind, text: nil, name: r.copy.name, size: r.copy.size, end: r.end))
                items.sort { $0.date < $1.date }; changed = true
            }
            // Ours is whole from the start; one from the Mac once it has arrived.
            let whole = mine || [.arrived, .waiting, .older].contains(r.end)
            if whole, sync.kept(r.copy), let i = items.first(where: { $0.id == r.id }), i.files.isEmpty, i.text == nil, !busy.contains(r.id) { archive(r.copy, sync) }
        }
        if landedNow, !stillGoing { Note.shared.onMac() }
        if changed { save() }
    }

    /// Text is kept in the list; files are copied out of Sync's working folder (a clone on APFS, so no extra space at first).
    private func archive(_ c: Copy, _ sync: Sync) {
        busy.insert(c.id)
        let dir = folder.appending(path: c.id.uuidString, directoryHint: .isDirectory)
        Task.detached(priority: .utility) {
            var text: String?, names: [String] = []
            if ["Text", "Link"].contains(c.kind), let d = try? Data(contentsOf: sync.file(c), options: .alwaysMapped), let p = c.pieces(d),
               let t = p.first(where: { $0.ut.conforms(to: .plainText) }) {
                text = String(data: t.data, encoding: .utf8) ?? String(data: t.data, encoding: .utf16)
            } else {
                let fm = FileManager.default; try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
                for u in sync.openable(c) {
                    let to = dir.appending(path: u.lastPathComponent)
                    if fm.fileExists(atPath: to.path) || (try? fm.copyItem(at: u, to: to)) != nil { names.append(u.lastPathComponent) }
                }
            }
            await MainActor.run {
                self.busy.remove(c.id)
                guard let k = self.items.firstIndex(where: { $0.id == c.id }) else { return }
                if let text { self.items[k].text = text; self.items[k].found = "" }
                if !names.isEmpty { self.items[k].files = names; self.read(self.items[k]) }
                self.save()
            }
        }
    }

    /// Reads the words inside photos (Live Text's engine, on this iPhone) and documents, so search finds them.
    private func read(_ i: Item) {
        guard !busy.contains(i.id) else { return }
        busy.insert(i.id)
        let urls = urls(i)
        Task.detached(priority: .background) {
            var words: [String] = []
            for u in urls {
                let t = UTType(filenameExtension: u.pathExtension) ?? .data
                if t.conforms(to: .image) { words.append(Self.textIn(image: u)) }
                else if t.conforms(to: .pdf), let d = PDFDocument(url: u) { words.append(String((d.string ?? "").prefix(20_000))) }
                else if t.conforms(to: .plainText) { words.append(String(((try? String(contentsOf: u, encoding: .utf8)) ?? "").prefix(20_000))) }
            }
            let found = words.joined(separator: "\n")
            await MainActor.run {
                self.busy.remove(i.id)
                if let k = self.items.firstIndex(where: { $0.id == i.id }) { self.items[k].found = found; self.save() }
            }
        }
    }
    nonisolated private static func textIn(image u: URL) -> String {
        let r = VNRecognizeTextRequest(); r.recognitionLevel = .accurate; r.usesLanguageCorrection = true
        if #available(iOS 16, *) { r.automaticallyDetectsLanguage = true }
        guard (try? VNImageRequestHandler(url: u).perform([r])) != nil else { return "" }
        return (r.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
    }

    func urls(_ i: Item) -> [URL] { i.files.map { folder.appending(path: i.id.uuidString).appending(path: $0) } }

    /// Out of the list at once. Their files wait in a bin until `empty()`, so Undo can put everything back.
    func delete(_ ids: Set<UUID>) {
        empty()
        let fm = FileManager.default; try? fm.createDirectory(at: bin, withIntermediateDirectories: true)
        binned = items.filter { ids.contains($0.id) }
        for i in binned { try? fm.moveItem(at: folder.appending(path: i.id.uuidString), to: bin.appending(path: i.id.uuidString)) }
        gone.formUnion(ids); items.removeAll { ids.contains($0.id) }; save()
    }
    func undoDelete() {
        let fm = FileManager.default
        for i in binned { try? fm.moveItem(at: bin.appending(path: i.id.uuidString), to: folder.appending(path: i.id.uuidString)) }
        gone.subtract(binned.map(\.id)); items.append(contentsOf: binned); items.sort { $0.date < $1.date }; binned = []; save()
    }
    /// The deleted files go for good.
    func empty() { try? FileManager.default.removeItem(at: bin); binned = [] }
    func deleteAll() {
        empty()
        for i in items { try? FileManager.default.removeItem(at: folder.appending(path: i.id.uuidString)) }
        gone.formUnion(items.map(\.id)); items = []; save()
    }
    private func prune() {
        guard let days = keep.days else { return }
        let cut = Date().addingTimeInterval(-days * 86400)
        for i in items where i.date < cut { try? FileManager.default.removeItem(at: folder.appending(path: i.id.uuidString)) }
        items.removeAll { $0.date < cut }; save()
    }
    /// Bytes kept on this iPhone: the copies' own files, each in its folder. The list of them beside those folders isn't
    /// counted: with nothing kept it is still one disk block, and Settings said "4 KB" right after Delete History.
    func bytes() async -> Int64 {
        let f = folder
        return await Task.detached(priority: .utility) {
            var n: Int64 = 0
            guard let e = FileManager.default.enumerator(at: f, includingPropertiesForKeys: [.totalFileAllocatedSizeKey]) else { return 0 }
            while let u = e.nextObject() as? URL {
                guard e.level > 1 else { continue }
                n += Int64((try? u.resourceValues(forKeys: [.totalFileAllocatedSizeKey]).totalFileAllocatedSize) ?? 0)
            }
            return n
        }.value
    }
    private func save() {
        saving?.cancel()
        let snapshot = items, to = list
        let w = DispatchWorkItem { if let d = try? JSONEncoder().encode(snapshot) { try? d.write(to: to, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication]) } }
        saving = w; DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 0.4, execute: w)
    }

    /// Search: words in texts and links, file names, and words read inside photos and documents.
    enum Scope: String, CaseIterable, Identifiable { case all = "All", photos = "Photos", videos = "Videos", text = "Text", files = "Files"; var id: String { rawValue } }
    func search(_ q: String, _ scope: Scope) -> [Item] {
        let q = q.trimmingCharacters(in: .whitespaces)
        return items.reversed().filter { i in
            switch scope {
            case .all: break
            case .photos: guard i.isPhoto else { return false }
            case .videos: guard i.isVideo else { return false }
            case .text: guard i.isText else { return false }
            case .files: guard !i.isText, !i.isPhoto, !i.isVideo else { return false }
            }
            guard !q.isEmpty else { return true }
            return [i.text, i.name, i.found, i.files.joined(separator: " ")].contains { $0?.localizedStandardContains(q) == true }
        }
    }
}
