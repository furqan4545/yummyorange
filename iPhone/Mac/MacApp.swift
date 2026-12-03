import AppKit
import CloudKit
import QuickLook
import SwiftUI
import UniformTypeIdentifiers

final class MacBoard: Board {
    let pb: NSPasteboard
    init(_ pb: NSPasteboard) { self.pb = pb }
    var count: Int { pb.changeCount }
    var any: Bool { !(pb.types ?? []).isEmpty }
    var remote: Bool { (pb.types ?? []).contains(.init("com.apple.is-remote-clipboard")) }
    var shape: String { "\(pb.changeCount) " + (pb.pasteboardItems ?? []).map { $0.types.map(\.rawValue).joined(separator: ",") }.joined(separator: "|") }
    private(set) var skipped: [(name: String, why: String)] = []
    func read(_ done: @escaping ([Piece]?) -> Void) {
        skipped = []
        let items = pb.pasteboardItems ?? [], types = (pb.types ?? []) + items.flatMap(\.types)
        let marks = Set(types.map(\.rawValue)).intersection(Picker.secret)
        guard marks.isEmpty else { sync.say("marked \(marks.sorted())"); return done([]) }
        // Cleared but not filled yet: give the app that is copying a moment.
        if types.isEmpty { return DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { (self.pb.types ?? []).isEmpty ? done(nil) : self.read(done) } }
        let every = (pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL]) ?? [], urls = every.prefix(Picker.most)
        if !urls.isEmpty {
            return DispatchQueue.global(qos: .userInitiated).async {
                var out: [Piece] = [], room = Near.limit, left: [(name: String, why: String)] = []
                for u in urls { if let p = Self.file(u, out.count, room) { out.append(p); room -= p.data.count } else { left.append((u.lastPathComponent, Self.why(u, room))) } }
                if every.count > urls.count { left.append(("\(every.count - urls.count) more files", "More than \(Picker.most) at once")) }
                DispatchQueue.main.async { self.skipped = left; done(out.isEmpty ? nil : out) }
            }
        }
        let out = items.prefix(Picker.most).enumerated().flatMap { i, it in
            Picker.pick(i, it.types.map(\.rawValue), text: { it.string(forType: .string) }, picture: {
                for t in Picker.pictures { if let d = it.data(forType: .init(t)), !d.isEmpty { return (t, d) } }
                return it.data(forType: .tiff).flatMap { NSBitmapImageRep(data: $0)?.representation(using: .png, properties: [:]) }.map { ("public.png", $0) }
            }, data: { it.data(forType: .init($0)) })
        }
        done(out.isEmpty ? nil : out)
    }
    /// Why a file was left out: it doesn't fit what one copy may carry, or it couldn't be read (permissions, or an iCloud Drive file not downloaded).
    private static func why(_ u: URL, _ room: Int) -> String {
        let v = try? u.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey])
        return v?.isDirectory == true || (v?.fileSize ?? 0) >= room ? "Not sent: over the 1 GB a copy can carry" : "Not sent: couldn’t be read"
    }
    /// A file, or a folder packed into a zip file.
    private static func file(_ u: URL, _ item: Int, _ room: Int) -> Piece? {
        let v = try? u.resourceValues(forKeys: [.isRegularFileKey, .isDirectoryKey, .isPackageKey, .fileSizeKey])
        if v?.isRegularFile == true { return (v?.fileSize ?? .max) < room ? (try? Data(contentsOf: u)).map { Piece(item: item, type: (UTType(filenameExtension: u.pathExtension) ?? .data).identifier, name: u.lastPathComponent, data: $0) } : nil }
        guard v?.isDirectory == true else { return nil }
        var total = 0
        for case let f as URL in FileManager.default.enumerator(at: u, includingPropertiesForKeys: [.fileSizeKey]) ?? .init() { total += (try? f.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0; if total >= room { return nil } }
        var d: Data?, e: NSError?
        NSFileCoordinator().coordinate(readingItemAt: u, options: .forUploading, error: &e) { d = try? Data(contentsOf: $0) }
        return d.map { Piece(item: item, type: "public.zip-archive", name: u.lastPathComponent + ".zip", data: $0) }
    }
    private func split(_ c: Copy, _ d: Data) -> [[Piece]] { var out: [[Piece]] = []; for p in c.pieces(d) ?? [] { if let l = out.last?.first, l.item == p.item { out[out.count - 1].append(p) } else { out.append([p]) } }; return out }
    /// For this Mac only, so Apple's Universal Clipboard doesn't send it back.
    func write(_ c: Copy, _ d: Data, _ file: URL) -> Bool {
        let groups = split(c, d); guard !groups.isEmpty else { return false }
        var taken: Set<String> = [], all: [NSPasteboardItem] = []
        for g in groups {
            let it = NSPasteboardItem(), p = g[0]; all.append(it)
            if p.ut.conforms(to: .text), p.name == nil { for q in g { if q.type == Picker.plain || q.ut.conforms(to: .plainText) { it.setString(String(decoding: q.data, as: UTF8.self), forType: .string) } else { it.setData(q.data, forType: .init(q.type)) } }; continue }
            let picture = p.ut.conforms(to: .image)
            if picture { it.setData(p.data, forType: .init(p.type)); if p.data.count < 20 << 20, groups.count == 1, let t = NSImage(data: p.data)?.tiffRepresentation { it.setData(t, forType: .tiff) } }
            guard !picture || p.name != nil || groups.count > 1 else { continue }
            var u = file
            if c.parts != nil {
                var n = ((p.name ?? "") as NSString).lastPathComponent; if n.isEmpty || n == "." || n == ".." || n == "/" { n = "\(Copy.kind(p.ut)) \(p.item + 1).\(p.ut.preferredFilenameExtension ?? "data")" }
                let dir = taken.insert(n).inserted ? file.deletingLastPathComponent() : file.deletingLastPathComponent().appendingPathComponent("\(p.item)")
                try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true); u = dir.appendingPathComponent(n)
                guard (try? p.data.write(to: u)) != nil else { return false }
            }
            it.setString(u.absoluteString, forType: .fileURL)
        }
        pb.prepareForNewContents(with: .currentHostOnly)
        return pb.writeObjects(all)
    }
    func holds(_ c: Copy, _ d: Data) -> Bool {
        let items = pb.pasteboardItems ?? [], groups = split(c, d); guard items.count == groups.count else { return false }
        return zip(items, groups).allSatisfy { it, g in
            g.allSatisfy { p in
                if p.ut.conforms(to: .plainText), p.name == nil { return it.string(forType: .string).map { Data($0.utf8) == p.data } ?? false }
                if let s = it.string(forType: .fileURL), let u = URL(string: s) { return (try? Data(contentsOf: u)) == p.data && (p.name == nil || u.lastPathComponent == p.name) }
                return it.data(forType: .init(p.type)) == p.data
            }
        }
    }
}

/// The Mac side for testing the iPhone app before YummyOrange itself has it (App Review uses this). Same sync, same pairing.
/// Quiet launch options for local tests only: -board <name> (a private clipboard), -suite <name>, -noCloud YES, -noBluetooth YES, -headless YES.
let args = UserDefaults.standard
let me = "Mac"
let store = args.string(forKey: "suite").flatMap { UserDefaults(suiteName: $0) } ?? .standard
let home = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(args.string(forKey: "suite") ?? "com.yummyorange.mactest")
let sync: Sync = {
    Pairing.store = store; Pairing.useCloud = !args.bool(forKey: "noCloud")
    let n = MacNear(); n.name = Pairing.tag; n.useBluetooth = !args.bool(forKey: "noBluetooth")
    let c = args.bool(forKey: "noCloud") ? nil : Cloud(Pairing.container, zone: Pairing.zone, defaults: store)
    return Sync(me: me, board: MacBoard(args.string(forKey: "board").map { NSPasteboard(name: .init($0)) } ?? .general), near: n, cloud: c, defaults: store, folder: home.appendingPathComponent("Copies"))
}()

@main enum Main {
    static func main() {
        _ = sync     // first: it reads the launch options (no iCloud in a local test build)
        Pairing.settle(log: { sync.say($0) })
        NotificationCenter.default.addObserver(forName: Pairing.changed, object: nil, queue: .main) { _ in
            (sync.near as? MacNear)?.name = Pairing.tag; if sync.on { sync.on = false; sync.on = true }
        }
        guard args.bool(forKey: "headless") else { return ClipApp.main() }
        precondition(args.string(forKey: "board") != nil, "tests never use the real clipboard")
        // Starts the way the app does (resume: the launch look at the clipboard included), so tests see what a person's Mac does.
        NSApplication.shared.setActivationPolicy(.prohibited); if sync.on { sync.resume() } else { sync.on = true }
        NSApplication.shared.run()
    }
}
struct ClipApp: App {
    @StateObject private var s = sync
    @NSApplicationDelegateAdaptor(Keeper.self) var keeper
    var body: some Scene {
        Window("YummyOrange Sync Test", id: "main") { MacScreen(sync: s) }.defaultSize(width: 440, height: 640)
    }
}
final class Keeper: NSObject, NSApplicationDelegate {
    private var awake: NSObjectProtocol?
    func applicationDidFinishLaunching(_ n: Notification) {
        awake = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Syncs the clipboard"); sync.resume()
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in sync.cloud?.nudge() }
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ a: NSApplication) -> Bool { false }
}
struct MacScreen: View {
    @ObservedObject var sync: Sync
    @Environment(\.accessibilityReduceMotion) private var calm
    /// The copy in Quick Look, and the files it is (the arrows step through three photos).
    @State private var looking: URL?
    @State private var files: [URL] = []
    /// A text copy being read: its words in a window of their own, never a file.
    @State private var reading: Reading?
    struct Reading: Identifiable { let id: UUID, text: String, row: Row }
    /// The words of a text copy (one thing, plain text), or nil for photos, videos, files and several things at once.
    private func words(_ r: Row) -> String? {
        guard r.copy.items == 1, ["Text", "Link"].contains(r.copy.kind),
              let d = try? Data(contentsOf: sync.file(r.copy), options: .alwaysMapped), let ps = r.copy.pieces(d),
              let t = ps.first(where: { $0.name == nil && $0.ut.conforms(to: .plainText) }) else { return nil }
        return String(decoding: t.data, as: UTF8.self)
    }
    private func read(_ r: Row) { if let w = words(r) { reading = Reading(id: r.id, text: w, row: r) } else { look(r) } }
    /// The files of a copy, cut out of its block if it holds several things: off the main thread, a big video can take a moment.
    private func withFiles(_ r: Row, _ then: @escaping ([URL]) -> Void) {
        let c = r.copy, s = sync
        Task.detached(priority: .userInitiated) { let u = s.openable(c); await MainActor.run { if u.isEmpty { s.say("open: \(c.id.short) has no file here") } else { then(u) } } }
    }
    private func look(_ r: Row) { withFiles(r) { u in files = u; looking = u[0] } }
    private func open(_ r: Row) { withFiles(r) { u in u.forEach { NSWorkspace.shared.open($0) } } }
    private func reveal(_ r: Row) { withFiles(r) { NSWorkspace.shared.activateFileViewerSelecting($0) } }
    /// Into Downloads, under a name not already taken there, then shown in Finder.
    private func save(_ r: Row) {
        withFiles(r) { u in
            let fm = FileManager.default, down = fm.urls(for: .downloadsDirectory, in: .userDomainMask)[0]; var saved: [URL] = []
            for f in u {
                var d = down.appendingPathComponent(f.lastPathComponent), n = 2
                while fm.fileExists(atPath: d.path) { d = down.appendingPathComponent("\(f.deletingPathExtension().lastPathComponent) \(n)").appendingPathExtension(f.pathExtension); n += 1 }
                if (try? fm.copyItem(at: f, to: d)) != nil { saved.append(d) }
            }
            if !saved.isEmpty { NSWorkspace.shared.activateFileViewerSelecting(saved) }
        }
    }
    /// The share menu (AirDrop, Messages, Mail, Photos, Notes), under the pointer.
    private func share(_ r: Row) {
        withFiles(r) { u in
            guard let w = NSApp.keyWindow, let v = w.contentView else { return }
            let p = v.convert(w.mouseLocationOutsideOfEventStream, from: nil)
            NSSharingServicePicker(items: u).show(relativeTo: NSRect(origin: p, size: CGSize(width: 1, height: 1)), of: v, preferredEdge: .minY)
        }
    }
    /// Dragged out to Finder, Mail, Messages or any app: the file itself (several things: their folder). Cut out right here if it has to be.
    private func drag(_ r: Row) -> NSItemProvider {
        if let w = words(r) { return NSItemProvider(object: w as NSString) }
        let u = sync.openable(r.copy)
        guard let f = u.first else { return NSItemProvider() }
        return NSItemProvider(contentsOf: u.count == 1 ? f : f.deletingLastPathComponent()) ?? NSItemProvider()
    }
    var body: some View {
        Form {
            Section { Toggle("Sync Clipboard", isOn: $sync.on) }
            LinkSection(sync: sync, bluetooth: sync.ways.contains(.bluetooth) ? "Connected" : sync.on ? "Looking" : "Off")
            Section {
                if sync.rows.isEmpty { Text(sync.on ? "Copy something on either device." : "Turn on sync to start.").foregroundStyle(.secondary) }
                ForEach(sync.rows) { r in
                    Group {
                        if sync.kept(r.copy) {
                            // Click: a text shows its words; anything else opens in Quick Look (videos play, photos and documents show).
                            // Right-click: everything else. Drag: the text itself, or the file.
                            let text = ["Text", "Link"].contains(r.copy.kind) && r.copy.items == 1
                            RowView(row: r, me: sync.me).contentShape(Rectangle())
                                .onTapGesture { read(r) }
                                .onDrag { drag(r) }
                                .help(text ? "Click to read it, drag it out, or right-click for more" : "Click to look at it, drag it out, or right-click for more")
                                .contextMenu {
                                    if text {
                                        Button("Show Text") { read(r) }
                                        Button("Copy Again") { sync.again(r) }
                                    } else {
                                        Button("Quick Look") { look(r) }
                                        Button("Open") { open(r) }
                                        Button("Show in Finder") { reveal(r) }
                                        Divider()
                                        Button("Copy Again") { sync.again(r) }
                                        Button("Save to Downloads") { save(r) }
                                        Button("Share…") { share(r) }
                                    }
                                }
                                .accessibilityAddTraits(.isButton)
                                .accessibilityAction { read(r) }
                                .accessibilityAction(named: "Open") { open(r) }
                                .accessibilityAction(named: "Show in Finder") { reveal(r) }
                                .accessibilityAction(named: "Copy Again") { sync.again(r) }
                        } else { RowView(row: r, me: sync.me) }
                    }
                    .transition(calm ? .opacity : .move(edge: .top).combined(with: .opacity))
                }
            } header: { Text("Recent") } footer: {
                if let r = sync.rows.first, r.end == .waiting, r.copy.origin == sync.me { Text("The iPhone has it. It goes on the iPhone’s clipboard when YummyOrange is open there, or its small window is showing.") }
            }
        }
        .formStyle(.grouped).frame(minWidth: 320, minHeight: 320)
        .quickLookPreview($looking, in: files)
        .sheet(item: $reading) { t in
            VStack(alignment: .leading, spacing: 12) {
                ScrollView { Text(t.text).font(.body).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(4) }
                HStack {
                    Text("From \(t.row.copy.origin) · \(t.row.copy.date.formatted(date: .abbreviated, time: .shortened))").font(.subheadline).foregroundStyle(.secondary)
                    Spacer()
                    Button("Copy Again") { sync.again(t.row); reading = nil }
                    Button("Done") { reading = nil }.keyboardShortcut(.defaultAction)
                }
            }
            .padding(20).frame(minWidth: 460, idealWidth: 520, minHeight: 280, idealHeight: 380)
        }
    }
}
