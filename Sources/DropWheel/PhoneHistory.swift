import Foundation
import UniformTypeIdentifiers

/// What went between this Mac and the iPhone, for the menu's list and its search (PhoneMenu): the things themselves as
/// files in a folder per copy, beside `items.json`. Sync keeps its own working copies for a day only, so each finished
/// copy is linked in here (a hard link: no second copy of a big video on disk). Text is kept as its words, no file.
///
/// The newest 200 copies, for 30 days (pruned at every launch, sync on or off). A clipboard history can hold passwords,
/// so the folder stays out of Time Machine backups.
final class PhoneHistory {
    struct Item: Codable, Identifiable, Equatable {
        var id: UUID
        var fromIPhone: Bool
        var date: Date
        /// "Text", "Link", "Photo", "Video", "File" or "3 Photos" (Copy.kind).
        var kind: String
        /// The words of a text or link copy.
        var text: String?
        var name: String?
        var size: Int
        /// Its files, by name, in the item's own folder.
        var files: [String] = []
        var isText: Bool { kind == "Text" || kind == "Link" }
    }

    static let most = 200, days = 30.0
    let folder: URL
    /// Newest first.
    private(set) var items: [Item] = []
    /// Being linked in now, so a row that finishes twice is kept once.
    private var busy: Set<UUID> = []
    /// Cleared with Clear All: a row that finishes again later (waiting, then arrived) doesn't come back.
    private var cleared: Set<UUID> = []
    private var list: URL { folder.appendingPathComponent("items.json") }

    init(folder: URL) {
        self.folder = folder
        let fm = FileManager.default
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        var v = folder, r = URLResourceValues(); r.isExcludedFromBackup = true; try? v.setResourceValues(r)
        items = (try? Data(contentsOf: list)).flatMap { try? JSONDecoder().decode([Item].self, from: $0) } ?? []
        prune()
    }

    func has(_ id: UUID) -> Bool { busy.contains(id) || cleared.contains(id) || items.contains { $0.id == id } }

    /// Keeps a finished copy: its files linked in off the main thread, then the item on the main thread.
    /// `then` gets the item once it is kept (not for a copy already kept, or one with nothing left to keep).
    func keep(_ r: Row, from sync: Sync, then: @escaping (Item) -> Void = { _ in }) {
        guard !has(r.id) else { return }
        busy.insert(r.id)
        let c = r.copy, fromIPhone = c.origin != sync.me, dir = folder.appendingPathComponent(c.id.uuidString), s = sync
        DispatchQueue.global(qos: .utility).async { [weak self] in
            var item = Item(id: c.id, fromIPhone: fromIPhone, date: c.date, kind: c.kind, name: c.name, size: c.size)
            if item.isText, c.items == 1 {
                item.text = Self.words(c, s)
            } else {
                let fm = FileManager.default
                try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
                var taken: Set<String> = []
                for u in s.openable(c) {
                    var n = u.lastPathComponent
                    while !taken.insert(n.lowercased()).inserted { n = "\(taken.count) \(n)" }
                    let to = dir.appendingPathComponent(n)
                    if (try? fm.linkItem(at: u, to: to)) != nil || (try? fm.copyItem(at: u, to: to)) != nil { item.files.append(n) }
                }
                if item.files.isEmpty { try? fm.removeItem(at: dir) }
            }
            DispatchQueue.main.async {
                guard let self else { return }
                self.busy.remove(c.id)
                guard item.text != nil || !item.files.isEmpty else { return }
                self.record(item)
                then(item)
            }
        }
    }

    /// Puts an item in the list, in date order, its files already in its folder (`folder(for:)`).
    func record(_ item: Item) {
        items.removeAll { $0.id == item.id }
        items.insert(item, at: items.firstIndex { $0.date < item.date } ?? items.count)
        prune(); save()
    }

    func folder(for id: UUID) -> URL { folder.appendingPathComponent(id.uuidString, isDirectory: true) }

    /// The words of a one-thing text or link copy, from Sync's working file.
    private static func words(_ c: Copy, _ sync: Sync) -> String? {
        guard let d = try? Data(contentsOf: sync.file(c), options: .alwaysMapped), let ps = c.pieces(d),
              let t = ps.first(where: { $0.name == nil && $0.ut.conforms(to: .plainText) }) else { return nil }
        let s = String(decoding: t.data, as: UTF8.self)
        return s.isEmpty ? nil : s
    }

    func urls(_ i: Item) -> [URL] {
        let dir = folder.appendingPathComponent(i.id.uuidString)
        return i.files.map { dir.appendingPathComponent($0) }.filter { FileManager.default.fileExists(atPath: $0.path) }
    }

    /// Items whose words, name or file names hold every word of `query` (case and accents ignored). Empty: all.
    func search(_ query: String) -> [Item] {
        let words = query.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return items }
        return items.filter { i in
            let hay = ([i.text, i.name] + i.files.map(Optional.some)).compactMap { $0 }.joined(separator: "\n")
            return words.allSatisfy { hay.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        }
    }

    /// Clear All: every copy goes from the list at once, its files right after, off the main thread, except files
    /// something else still shows (`held`: the Clothesline's cards and the shelves' files point at them where they are,
    /// and a card whose file is gone falls off the line).
    func removeAll(keeping held: Set<String> = []) {
        cleared.formUnion(items.map(\.id))
        let gone = items.filter { i in !urls(i).contains { held.contains($0.standardizedFileURL.path) } }
            .map { folder.appendingPathComponent($0.id.uuidString) }
        items = []
        save()
        DispatchQueue.global(qos: .utility).async { gone.forEach { try? FileManager.default.removeItem(at: $0) } }
    }

    /// Over 200, or older than 30 days: gone, with their files.
    private func prune() {
        let cut = Date().addingTimeInterval(-Self.days * 86400)
        var keep: [Item] = [], gone: [Item] = []
        for i in items { if keep.count < Self.most, i.date > cut { keep.append(i) } else { gone.append(i) } }
        guard !gone.isEmpty else { return }
        items = keep
        for i in gone { try? FileManager.default.removeItem(at: folder.appendingPathComponent(i.id.uuidString)) }
        save()
    }

    private func save() { try? JSONEncoder().encode(items).write(to: list, options: .atomic) }
}
