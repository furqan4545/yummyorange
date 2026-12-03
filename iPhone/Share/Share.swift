import CloudKit
import CryptoKit
import Network
import QuickLookThumbnailing
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// YummyOrange in the share sheet: what was shared goes straight to the Mac's clipboard. Nearby first (the same network, or the direct link AirDrop uses), else iCloud.
@objc(ShareController) final class ShareController: UIViewController {
    private let job = Job()
    override func viewDidLoad() {
        super.viewDidLoad()
        // Nothing is drawn unless this add-on has to send it itself (YummyOrange isn't running): handing it to the app and closing takes a moment.
        view.backgroundColor = .clear
        isModalInPresentation = true      // only Cancel or OK ends it: a swipe can't drop a send half way
        NotificationCenter.default.addObserver(forName: .NSExtensionHostDidEnterBackground, object: nil, queue: .main) { [weak self] _ in self?.job.leaving() }
        job.needsScreen = { [weak self] in
            guard let self, self.children.isEmpty else { return }
            let v = UIHostingController(rootView: ShareView(job: self.job, context: self.extensionContext))
            self.addChild(v); self.view.addSubview(v.view); v.view.frame = self.view.bounds; v.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]; v.didMove(toParent: self)
        }
        job.close = { [weak self] sent in
            if sent { self?.extensionContext?.completeRequest(returningItems: nil) } else { self?.extensionContext?.cancelRequest(withError: CocoaError(.userCancelled)) }
        }
        job.start((extensionContext?.inputItems as? [NSExtensionItem] ?? []).flatMap { $0.attachments ?? [] })
    }
}

/// One share: gather the files, then send them as one copy.
final class Job: ObservableObject {
    enum Stage: Equatable { case gathering, checking, looking, sending(Way), sent(Way), handed, failed(String) }
    @Published var stage = Stage.gathering
    @Published var progress = 0.0
    @Published var title = ""
    @Published var detail = ""
    /// A second line under the status: what was left out, or why iCloud is waiting.
    @Published var note = ""
    /// The app's live word on a handed-over copy, and whether it's over (on the Mac, or failed).
    @Published var status = ""
    @Published var finished = false
    @Published var thumb: CGImage?
    var close: (Bool) -> Void = { _ in }
    /// Asked for only when this add-on does the sending itself, or has something to say.
    var needsScreen: () -> Void = {}
    private struct File { var url: URL, type: String, name: String, size: Int }
    private var files: [File] = [], copy: Copy?, route: Way?, over = false
    /// Items Photos couldn't hand over; which iCloud attempt is the current one (a superseded seal never uploads).
    private var left = 0, attempt = 0, sealedOut: URL?
    private var browser: NWBrowser?, line: NWConnection?, op: CKOperation?
    private let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    private func main(_ w: @escaping () -> Void) { DispatchQueue.main.async(execute: w) }
    /// Seconds Photos took to hand the files over, and the fingerprint after it: they go to the app's log.
    private var photosTook = 0.0, checkTook = 0.0, watch: Timer?

    /// The person left Photos while this add-on was still sending: it is about to be suspended, so the app takes over.
    func leaving() {
        guard !over, let c = copy, !files.isEmpty else { return }
        attempt += 1; let o = op; op = nil; o?.cancel(); line?.cancel(); line = nil; browser?.cancel(); browser = nil
        if Shelf.hand(c, files.map(\.url), left: left) { over = true; stage = .handed; try? FileManager.default.removeItem(at: dir) }
    }
    func start(_ ps: [NSItemProvider]) {
        // Left over from add-on runs that were stopped: older than an hour, never needed again.
        let tmp = FileManager.default.temporaryDirectory
        for u in (try? FileManager.default.contentsOfDirectory(at: tmp, includingPropertiesForKeys: [.contentModificationDateKey])) ?? [] {
            if let d = try? u.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate, d < Date().addingTimeInterval(-3600) { try? FileManager.default.removeItem(at: u) }
        }
        // Before setup there is no Mac to send to, and no key it could open.
        guard Pairing.settled else { return fail("Open YummyOrange and finish setup first.") }
        guard ps.count <= Picker.most else { return fail("YummyOrange sends up to \(Picker.most) items at a time. Share fewer and try again.") }
        let began = Date()
        // Photos may first fetch the original from iCloud Photos or render edits: its own progress shows how far it is.
        Gather.files(ps, into: dir, progress: { [weak self] p in if self?.stage == .gathering { self?.progress = p } }) { fs, missing in
            self.photosTook = Date().timeIntervalSince(began); self.left = missing; self.stage = .checking; self.progress = 0
            DispatchQueue.global(qos: .userInitiated).async { self.prepare(fs) }
        }
    }
    /// Off the main thread: the fingerprint the Mac checks, the description, a small picture.
    /// With the YummyOrange app running, it takes the files and does the sending, and this sheet closes at once.
    private func prepare(_ urls: [URL]) {
        guard !urls.isEmpty else { return main { self.fail(self.left > 0 ? "Photos couldn’t hand any of it over. If it’s in iCloud Photos, try again when the iPhone is online." : "Nothing here can be sent.") } }
        let t = Date()
        guard let c = Copy.of(files: urls, origin: "iPhone") else { return main { self.fail("Couldn’t read what Photos handed over.") } }
        checkTook = Date().timeIntervalSince(t)
        guard c.size < Near.limit else { return main { self.fail("That’s too big. YummyOrange sends up to 1 GB at a time.") } }
        let fs = urls.enumerated().map { i, u in File(url: u, type: c.parts?[i].type ?? c.type, name: u.lastPathComponent, size: c.parts?[i].size ?? c.size) }
        // Cancelled meanwhile: nothing is handed over or sent.
        guard !over else { return }
        if Shelf.appAlive, Shelf.hand(c, urls, left: left) {
            // The app claims it within a moment. If it doesn't (it was just paused), the add-on takes it back and sends it itself.
            for _ in 0..<10 { if Shelf.claimed(c.id) { return main { self.handedOff(c) } }; Thread.sleep(forTimeInterval: 0.2) }
            if !Shelf.reclaim(c, urls) { return main { self.handedOff(c) } }
        }
        guard !over else { return }
        main { self.files = fs; self.copy = c; self.title = fs.count == 1 ? fs[0].name : c.kind; self.detail = c.size.formatted(.byteCount(style: .file)); self.needsScreen(); self.nearby() }
        let r = QLThumbnailGenerator.Request(fileAt: urls[0], size: CGSize(width: 96, height: 96), scale: 3, representationTypes: .thumbnail)
        QLThumbnailGenerator.shared.generateBestRepresentation(for: r) { t, _ in self.main { self.thumb = t?.cgImage } }
    }
    /// The app has it now: it sends nearby or through iCloud, and shows it in Recent. Nothing left to wait for here.
    private func handedOff(_ c: Copy) {
        guard !over else { return }
        over = true; watch?.invalidate(); copy = c; title = c.kind; detail = c.size.formatted(.byteCount(style: .file)); progress = 1
        stage = .handed; note = left > 0 ? "\(left) couldn’t be read from Photos and weren’t sent." : ""; status = "Sending to your Mac…"
        try? FileManager.default.removeItem(at: dir)
        // The app sends it and its small window shows how it goes: nothing here to look at, unless something was left out.
        guard left > 0 else { return close(true) }
        needsScreen()
        // The app's word on it, while this sheet stays open.
        watch = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] t in
            guard let self, let s = Shelf.status(c.id) else { return }
            self.status = s.text; if let d = s.done { self.progress = d }; if s.over { self.finished = true; t.invalidate() }
        }
    }

    // MARK: Nearby
    /// The Mac's listener, found by Bonjour: on the network, over a cable, or over the direct link. Not reached within 3 seconds: iCloud.
    /// The look goes on while iCloud carries it (only while this sheet is open): when the Mac turns up, the rest goes the quick way.
    private func nearby() {
        guard !over else { return }
        stage = .looking
        let b = NWBrowser(for: .bonjour(type: Near.bonjour, domain: nil), using: Near.finder())
        b.browseResultsChangedHandler = { [weak self] r, _ in self?.main { if let e = r.first(where: Near.ours)?.endpoint { self?.connect(e) } } }
        b.start(queue: .main); browser = b
        // The Mac said its Wi-Fi is off: start through iCloud right away, and keep looking (a cable still reaches it, and its Wi-Fi may come back).
        if Shelf.macNet?.wifi == false { return cloud() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in if self?.route == nil { self?.cloud() } }
    }
    private func connect(_ e: NWEndpoint) {
        guard line == nil, route != .wifi, !over else { return }
        let c = NWConnection(to: e, using: Near.params(wifiOnly: true)); line = c
        c.stateUpdateHandler = { [weak self] s in
            self?.main {
                guard let self, self.line === c else { return }
                switch s {
                case .ready: if self.route != .wifi { self.attempt += 1; if self.route == .icloud { self.leaveCloud() }; self.route = .wifi; self.stage = .sending(.wifi); self.progress = 0; self.send(c) }
                case .failed, .waiting: self.lost(c)
                default: break
                }
            }
        }
        c.start(queue: .main)
    }
    /// The nearby line broke: start again through iCloud.
    private func lost(_ c: NWConnection) { c.cancel(); if line === c { line = nil }; guard !over, route == .wifi else { return }; route = nil; cloud() }
    /// "P", the description, then the files a megabyte at a time. The Mac answers with the byte count once it has them all.
    private func send(_ c: NWConnection) {
        guard let copy, let j = try? JSONEncoder().encode(copy) else { return lost(c) }
        c.send(content: Data([UInt8(ascii: "P")]) + Near.bytes(j.count) + j, completion: .contentProcessed { _ in })
        var left = files.map(\.url), r: FileHandle?, sent = 0
        func answer() {
            c.receive(minimumIncompleteLength: 8, maximumLength: 8) { d, _, _, _ in
                self.main { if let d, d.count == 8, Near.int(d) == copy.size { c.cancel(); self.line = nil; self.done(.wifi) } else { self.lost(c) } }
            }
        }
        func next() {
            guard line === c, !over else { return }
            while true {
                if r == nil { guard !left.isEmpty else { return answer() }; r = try? FileHandle(forReadingFrom: left.removeFirst()); if r == nil { return lost(c) } }
                if let d = try? r?.read(upToCount: 1 << 20), !d.isEmpty {
                    return c.send(content: d, completion: .contentProcessed { e in self.main { guard e == nil else { return self.lost(c) }; sent += d.count; self.progress = Double(sent) / Double(max(copy.size, 1)); next() } })
                }
                try? r?.close(); r = nil
            }
        }
        next()
    }

    // MARK: iCloud
    /// Away from the Mac: through iCloud, sealed like every copy, a megabyte at a time so nothing big sits in memory.
    private func cloud() {
        guard route == nil, !over, let copy else { return }
        route = .icloud; line?.cancel(); line = nil; stage = .sending(.icloud); progress = 0
        attempt += 1; let mine = attempt, out = dir.appendingPathComponent("Sealed-\(mine)"), urls = files.map(\.url)
        if let old = sealedOut { try? FileManager.default.removeItem(at: old) }; sealedOut = out
        DispatchQueue.global(qos: .userInitiated).async {
            do { try Near.seal(urls, to: out) } catch { return self.main { if self.attempt == mine { self.cloudFailed("couldn’t get it ready") } } }
            self.main { guard self.attempt == mine else { try? FileManager.default.removeItem(at: out); return }; self.upload(copy, out) }
        }
    }
    /// iCloud didn't take it: keep looking for the Mac (a cable or its Wi-Fi coming back still reaches it), and try iCloud again shortly.
    private func cloudFailed(_ why: String) {
        guard !over else { return }
        guard browser != nil else { return fail("Couldn’t send through iCloud: \(why).") }
        route = nil; op = nil; stage = .looking; note = "iCloud: \(why). Still looking for your Mac."
        if let old = sealedOut { try? FileManager.default.removeItem(at: old); sealedOut = nil }
        DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self] in if let self, self.route == nil, !self.over { self.cloud() } }
    }
    /// The Mac turned up nearby: iCloud stops, the quick way carries it. If that breaks, iCloud starts again.
    private func leaveCloud() { attempt += 1; let o = op; op = nil; o?.cancel() }
    private func upload(_ c: Copy, _ f: URL) {
        guard !over, route == .icloud else { return }
        let r = CKRecord(recordType: "Copy", recordID: .init(recordName: c.id.uuidString, zoneID: .init(zoneName: Pairing.zone)))
        r.encryptedValues["meta"] = try? JSONEncoder().encode(c); r["file"] = CKAsset(fileURL: f); r["pieces"] = 1 as NSNumber
        let o = CKModifyRecordsOperation(recordsToSave: [r]); o.savePolicy = .allKeys; o.qualityOfService = .userInitiated
        o.perRecordProgressBlock = { [weak self, weak o] _, p in self?.main { if let o, self?.op === o { self?.progress = p } } }
        o.modifyRecordsResultBlock = { [weak self, weak o] res in self?.main { guard let self, let o, self.op === o else { return }; if case .failure(let e) = res { self.cloudFailed(Self.why(e)) } else { self.done(.icloud) } } }
        CKContainer(identifier: "iCloud.com.yummyorange.app").privateCloudDatabase.add(o); op = o
    }
    private static func why(_ e: Error) -> String {
        switch (e as? CKError)?.code {
        case .notAuthenticated: "this iPhone isn’t signed in"
        case .networkUnavailable, .networkFailure: "this iPhone is offline"
        case .quotaExceeded: "storage is full"
        default: "it didn’t take it (\(Cloud.short(e)))"
        }
    }

    // MARK: End
    private func done(_ w: Way) {
        guard !over, let copy else { return }
        over = true; stage = .sent(w); progress = 1; note = left > 0 ? "\(left) of \(left + files.count) couldn’t be read from Photos and weren’t sent." : ""
        Shelf.add(.init(copy: copy, way: w, took: Date().timeIntervalSince(copy.date), thumb: thumb.flatMap { UIImage(cgImage: $0).jpegData(compressionQuality: 0.7) }, photos: photosTook, check: checkTook))
        try? FileManager.default.removeItem(at: dir)
        if left == 0 { DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { self.close(true) } }
    }
    private func fail(_ s: String) { guard !over else { return }; stop(); stage = .failed(s); needsScreen() }
    private func stop() { over = true; watch?.invalidate(); op?.cancel(); line?.cancel(); browser?.cancel(); line = nil; browser = nil; try? FileManager.default.removeItem(at: dir) }
    func cancel() { if !over { stop() }; close(false) }
}

/// A small sheet: what is going, and how far it got. It closes by itself once the Mac has it.
struct ShareView: View {
    @ObservedObject var job: Job
    let context: NSExtensionContext?
    @ScaledMetric(relativeTo: .largeTitle) private var side = 96.0
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Group {
                    if let t = job.thumb { Image(decorative: t, scale: 1).resizable().scaledToFill() }
                    else { Image(systemName: "doc").font(.largeTitle).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity).background(.quaternary) }
                }
                .frame(width: side, height: side).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).accessibilityHidden(true)
                VStack(spacing: 4) {
                    Text(job.title).font(.headline).lineLimit(2).multilineTextAlignment(.center)
                    Text(job.detail).font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                }
                status.frame(maxWidth: 320)
                if !job.note.isEmpty { Text(job.note).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center).frame(maxWidth: 320) }
            }
            .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("YummyOrange").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { if !sent { Button(failed ? "Done" : "Cancel") { job.cancel() } } else if !job.note.isEmpty, job.stage != .handed { Button("Done") { job.close(true) } } } }
        }
    }
    private var sent: Bool { if case .sent = job.stage { return true }; return job.stage == .handed }
    /// The add-on's context, for opening the app.
    private var failed: Bool { if case .failed = job.stage { return true }; return false }
    @ViewBuilder private var status: some View {
        switch job.stage {
        case .gathering:
            if job.progress > 0 { ProgressView(value: job.progress) { Text("Getting It from Photos") } } else { ProgressView { Text("Getting It from Photos") } }
        case .checking: ProgressView { Text("Checking It") }
        case .looking: ProgressView { Text("Looking for Your Mac") }
        case .sending(let w):
            ProgressView(value: job.progress) { Text(w == .icloud ? "Sending Through iCloud" : "Sending to Your Mac") }
                .accessibilityValue(Text(job.progress.formatted(.percent.precision(.fractionLength(0)))))
        case .handed:
            VStack(spacing: 12) {
                Text(job.finished ? "Done" : "Sending in the Background").font(.headline)
                Text("YummyOrange sends it to your Mac: over Wi-Fi when it’s near, or through iCloud. You can close this; it keeps going.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                if job.finished { Label(job.status, systemImage: "checkmark.circle.fill").symbolRenderingMode(.multicolor).multilineTextAlignment(.center) }
                else { ProgressView(value: job.progress) { Text(job.status) }.accessibilityValue(Text(job.progress.formatted(.percent.precision(.fractionLength(0))))) }
                VStack(spacing: 8) {
                    Button { job.close(true) } label: { Text("OK").frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).controlSize(.large)
                }.padding(.top, 8)
            }
        case .sent(let w):
            Label(w == .icloud ? "In iCloud. Your Mac picks it up in a few seconds." : "On your Mac. Paste with ⌘V.", systemImage: "checkmark.circle.fill")
                .symbolRenderingMode(.multicolor).multilineTextAlignment(.center)
        case .failed(let s):
            Label { Text(s) } icon: { Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange) }.multilineTextAlignment(.center)
        }
    }
}
