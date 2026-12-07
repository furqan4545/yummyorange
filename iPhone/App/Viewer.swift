import AVKit
import PDFKit
import Photos
import QuickLook
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Copy, save and delete: what a bubble's actions, Select and the viewer do. One thing or many.
@MainActor enum Actions {
    /// On this iPhone's clipboard: the words (several texts, one under the other), or the files as they are.
    /// Quietly: it's already in the chat, so it doesn't come back as a new bubble at the bottom.
    static func copy(_ items: [Item]) {
        let all = items.sorted { $0.date < $1.date }
        let words = all.compactMap(\.text).joined(separator: "\n\n")
        let urls = all.filter { $0.text == nil }.flatMap { History.shared.urls($0) }
        guard !words.isEmpty || !urls.isEmpty else { return }
        // On this iPhone's clipboard, all of them together, and to the Mac like any copy (YummyOrange carries it, not Universal Clipboard).
        // One thing: read back from the clipboard and sent. Several (Select): each sent as its own copy, so the Mac lists every one.
        func write() {
            let pb = UIPasteboard.general
            if urls.isEmpty { pb.setItems([[UTType.utf8PlainText.identifier: words]], options: [.localOnly: true]); return }
            var providers: [NSItemProvider] = words.isEmpty ? [] : [NSItemProvider(object: words as NSString)]
            // The things themselves (the photo, the film), never a link to this app's file: other apps can paste them, and the Mac gets them.
            providers += urls.map { u in
                let p = NSItemProvider(), t = UTType(filenameExtension: u.pathExtension) ?? .data
                p.suggestedName = u.deletingPathExtension().lastPathComponent
                p.registerDataRepresentation(forTypeIdentifier: t.identifier, visibility: .all) { done in done(try? Data(contentsOf: u, options: .alwaysMapped), nil); return nil }
                return p
            }
            pb.setItemProviders(providers, localOnly: true, expirationDate: nil)
        }
        if all.count == 1 { sync.echo(write) }
        else { sync.echo(each: all.compactMap { i in i.text.map { .text($0) } ?? (History.shared.urls(i).isEmpty ? nil : .files(History.shared.urls(i))) }, write: write) }
        sync.say("copied in the app: " + all.map { $0.name ?? String(($0.text ?? $0.kind).prefix(30)) }.joined(separator: ", "))
        Haptic.done()
        Note.shared.show(items.count == 1 ? "Copied" : "\(items.count) Items Copied", "checkmark.circle.fill")
    }
    /// Photos asks once whether YummyOrange may add to the library; nothing is read from it.
    static func save(_ items: [Item]) {
        let urls = items.filter { $0.isPhoto || $0.isVideo }.flatMap { History.shared.urls($0) }
        guard !urls.isEmpty else { return }
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { s in
            guard s == .authorized || s == .limited else {
                return DispatchQueue.main.async { Note.shared.show("Allow YummyOrange to add to Photos in Settings", "exclamationmark.circle.fill") }
            }
            PHPhotoLibrary.shared().performChanges {
                for u in urls {
                    let t = UTType(filenameExtension: u.pathExtension) ?? .data
                    if t.conforms(to: .movie) { PHAssetCreationRequest.creationRequestForAssetFromVideo(atFileURL: u) }
                    else if t.conforms(to: .image) { PHAssetCreationRequest.creationRequestForAssetFromImage(atFileURL: u) }
                }
            } completionHandler: { ok, _ in
                DispatchQueue.main.async {
                    if ok { Haptic.done(); Note.shared.show(urls.count == 1 ? "Saved to Photos" : "\(urls.count) Saved to Photos", "checkmark.circle.fill") }
                    else { Note.shared.show("Couldn’t Save to Photos", "exclamationmark.circle.fill") }
                }
            }
        }
    }
    /// Into a folder of the person's choosing in Files (On My iPhone › Downloads, iCloud Drive, …), with Apple's own picker,
    /// which starts in the folder used last. Any file, exactly as it came; a text is saved as a .txt file.
    static func saveToFiles(_ items: [Item]) { saveToFiles(urls: items.sorted { $0.date < $1.date }.flatMap(files)) }
    static func saveToFiles(urls: [URL]) {
        let urls = urls.filter { FileManager.default.fileExists(atPath: $0.path) }
        guard !urls.isEmpty, var top = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow?.rootViewController else {
            return Note.shared.show("Couldn’t Save to Files", "exclamationmark.circle.fill")
        }
        while let p = top.presentedViewController { top = p }
        let picker = UIDocumentPickerViewController(forExporting: urls, asCopy: true)
        picker.delegate = Saver.shared
        top.present(picker, animated: true)
    }
    /// What Save to Files saves of one bubble: its files, or its words as a .txt file. Nothing while its files are still on the way.
    static func files(_ i: Item) -> [URL] {
        if let t = i.text { return textFile(t, i).map { [$0] } ?? [] }
        return History.shared.urls(i)
    }
    /// A text as a file: named after the file it came from (notes.txt), or after its first words.
    private static func textFile(_ t: String, _ i: Item) -> URL? {
        func clean(_ s: String) -> String {
            String(s.map { "/:\\".contains($0) ? "-" : $0 }).trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".")))
        }
        let came = clean(i.name ?? ""), ext = (came as NSString).pathExtension
        var name: String
        if !came.isEmpty, !ext.isEmpty, !ext.contains(" ") { name = came }
        else {
            let words = clean(String(String(t.split(whereSeparator: \.isNewline).first ?? "").prefix(40)))
            name = (words.isEmpty ? "Text" : words) + ".txt"
        }
        let dir = FileManager.default.temporaryDirectory.appending(path: "Save to Files/\(i.id.uuidString)", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let u = dir.appending(path: name)
        return (try? t.write(to: u, atomically: true, encoding: .utf8)) != nil ? u : nil
    }
    /// The picker's answer: a short note once the files are saved; nothing if the person cancels.
    @MainActor final class Saver: NSObject, UIDocumentPickerDelegate {
        static let shared = Saver()
        func documentPicker(_ c: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            sync.say("saved to files: " + urls.map { "\($0.deletingLastPathComponent().lastPathComponent)/\($0.lastPathComponent)" }.joined(separator: ", "))
            Haptic.done()
            Note.shared.show(urls.count == 1 ? "Saved to Files" : "\(urls.count) Saved to Files", "checkmark.circle.fill")
            tidy()
        }
        func documentPickerWasCancelled(_ c: UIDocumentPickerViewController) { sync.say("save to files cancelled"); tidy() }
        /// Texts written out for the picker aren't kept.
        private func tidy() { try? FileManager.default.removeItem(at: FileManager.default.temporaryDirectory.appending(path: "Save to Files")) }
    }
    /// Gone at once, with Undo for a few seconds instead of a question first.
    static func delete(_ items: [Item]) {
        guard !items.isEmpty else { return }
        Note.shared.settle()      // an earlier delete becomes final before this one goes in the bin
        History.shared.delete(Set(items.map(\.id)))
        Haptic.light()
        Note.shared.show(items.count == 1 ? "Deleted" : "\(items.count) Deleted", "trash.fill", undo: { History.shared.undoDelete() }, end: { History.shared.empty() })
    }
}

/// Videos play in Apple's own full-screen player: its own buttons, its own close button, nothing of ours on top.
@MainActor enum Player {
    static func play(_ urls: [URL]) {
        guard !urls.isEmpty, var top = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow?.rootViewController else { return }
        while let p = top.presentedViewController { top = p }
        let player: AVPlayer = urls.count == 1 ? AVPlayer(url: urls[0]) : AVQueuePlayer(items: urls.map { AVPlayerItem(url: $0) })
        let v = AVPlayerViewController()
        v.player = player
        // Leaving the app opens YummyOrange's own small window, not a second one for the video.
        v.allowsPictureInPicturePlayback = false
        // Over the chat rather than instead of it, so closing the video finds the chat exactly where it was.
        v.modalPresentationStyle = .overFullScreen
        top.present(v, animated: true) { player.play() }
    }
}

enum Haptic {
    static func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func done() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    static func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
}

/// A short note at the bottom after an action: "Copied", "Saved to Photos", or "Deleted" with Undo.
@MainActor final class Note: ObservableObject {
    static let shared = Note()
    struct Shown: Equatable {
        var id = UUID()
        var text: String, symbol: String, undo: Bool
    }
    @Published private(set) var shown: Shown?
    private var undoing: (() -> Void)? = nil
    private var ending: (() -> Void)? = nil
    private var timer: Task<Void, Never>? = nil
    func show(_ text: String, _ symbol: String, undo: (() -> Void)? = nil, end: (() -> Void)? = nil) {
        let before = ending; ending = nil; before?()
        undoing = undo; ending = end
        let s = Shown(text: text, symbol: symbol, undo: undo != nil); shown = s
        timer?.cancel()
        timer = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64((undo == nil ? 1.8 : 5) * 1_000_000_000))
            guard !Task.isCancelled, self?.shown?.id == s.id else { return }
            self?.hide()
        }
    }
    /// Whatever the note on show would do when it goes (empty the bin) happens now; it can't be undone after this.
    func settle() { let e = ending; ending = nil; undoing = nil; if shown?.undo == true { shown = nil }; e?() }
    /// The copy just made also reached the Mac: the note on show says so, a little longer.
    func onMac() {
        guard var s = shown, !s.undo, s.text.hasSuffix("Copied") else { return }
        s.text += " · On Mac"; shown = s
        timer?.cancel()
        timer = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            guard !Task.isCancelled, self?.shown?.id == s.id else { return }
            self?.hide()
        }
    }
    func undo() { let u = undoing; undoing = nil; ending = nil; shown = nil; Haptic.light(); u?() }
    func hide() { let e = ending; ending = nil; undoing = nil; shown = nil; e?() }
}

struct NoteView: View {
    @ObservedObject private var note = Note.shared
    @Environment(\.accessibilityReduceMotion) private var calm
    var body: some View {
        ZStack {
            if let s = note.shown {
                HStack(spacing: 10) {
                    Image(systemName: s.symbol).font(.body.weight(.semibold)).foregroundStyle(s.symbol.hasPrefix("checkmark") ? Color.green : .secondary)
                    Text(s.text).font(.subheadline.weight(.semibold)).lineLimit(2)
                    if s.undo {
                        Button("Undo") { note.undo() }.font(.subheadline.weight(.bold)).foregroundStyle(Color("BrandText"))
                            .padding(.leading, 6).frame(minHeight: 44)
                    }
                }
                .padding(.horizontal, 18).frame(minHeight: 48)
                .floating(Capsule())
                .id(s.id)
                .transition(calm ? .opacity : .move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.9, anchor: .bottom)))
                .accessibilityElement(children: .contain)
                .onAppear { UIAccessibility.post(notification: .announcement, argument: s.text) }
            }
        }
        .animation(calm ? .easeOut(duration: 0.2) : .spring(response: 0.38, dampingFraction: 0.9), value: note.shown)
    }
}

extension View {
    /// The floating layer: Liquid Glass from iOS 26, frosted material before it.
    @ViewBuilder func floating<S: Shape>(_ shape: S) -> some View {
        if #available(iOS 26, *) { self.glassEffect(.regular.interactive(), in: shape) }
        else {
            self.background(.regularMaterial, in: shape)
                .overlay(shape.stroke(Color.white.opacity(0.18), lineWidth: 0.5))
                .shadow(color: .black.opacity(0.16), radius: 18, y: 8)
        }
    }
}

/// Photos, documents and long texts open over the chat, like a video: the chat stays exactly where it was underneath,
/// and shows through while a photo is swiped down to close.
@MainActor enum Opener {
    /// `urls`: only these of the item's things (the photos of a row), opening at `start`.
    static func show(_ item: Item, urls: [URL]? = nil, start: Int = 0) {
        guard var top = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow?.rootViewController else { return }
        while let p = top.presentedViewController { top = p }
        weak var host: UIViewController?
        // The screen's own margins (status bar, Home indicator), measured now: the viewer lays itself out full screen from the very
        // first frame and keeps its buttons clear of them. Left to the window, the margins arrived a moment late, so a photo first
        // showed inside them and then snapped to full screen.
        let edges = top.view.window?.safeAreaInsets ?? .zero
        let h = UIHostingController(rootView: Viewer(item: item, urls: urls, start: start, edges: edges) { host?.dismiss(animated: false) }.tint(Color("BrandText")))
        if #available(iOS 16.4, *) { h.safeAreaRegions = [] }
        host = h
        h.view.backgroundColor = .clear
        h.modalPresentationStyle = .overFullScreen
        top.present(h, animated: false)
    }
}

/// Opening a bubble: photos zoom, videos play, documents and long text read. Swipe between several photos.
/// A photo or video swiped down follows the finger, shrinks a little and lets the chat show through; let go far enough
/// (or flick) and it goes, otherwise it springs back. Zoomed in, a drag moves around the photo instead.
struct Viewer: View {
    let item: Item
    /// Only these of its things (nil: all of them), opening at `start`.
    var urls: [URL]? = nil
    var start = 0
    /// The screen's margins, kept clear by the buttons (the window gives the viewer none, see Opener).
    var edges: UIEdgeInsets = .zero
    let close: () -> Void
    @State private var shown = false
    @State private var leaving = false
    @State private var drag: CGSize = .zero
    @State private var dragging = false
    @State private var zoomed = false
    @Environment(\.accessibilityReduceMotion) private var calm
    private var pages: [URL] { urls ?? History.shared.urls(item) }
    private var swipes: Bool { item.isPhoto || item.isVideo || (!pages.isEmpty && pages.allSatisfy { (UTType(filenameExtension: $0.pathExtension) ?? .data).conforms(to: .image) }) }
    private var down: CGFloat { max(0, drag.height) }
    private var height: CGFloat { (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.screen.bounds.height ?? 900 }

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
                .opacity(leaving || !shown ? 0 : 1 - min(1, Double(down) / 360))
            Group {
                if let t = item.text {
                    ScrollView { Text(t).font(.body).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(20).padding(.top, 60).padding(.top, margins ? edges.top : 0).padding(.bottom, margins ? edges.bottom + 70 : 70) }
                } else {
                    Pages(urls: pages, start: start, edges: edges) { zoomed = $0 }
                }
            }
            .scaleEffect((shown ? 1 : 0.97) * (1 - min(0.3, down / 1300)))
            .offset(drag)
            .opacity(shown ? 1 : 0)
            .modifier(DownPanModifier(enabled: swipes && !zoomed && !leaving, began: { dragging = true }, changed: moved, ended: let_go))
            bars.opacity(shown && !leaving && !dragging && drag == .zero ? 1 : 0)
        }
        .onAppear { withAnimation(calm ? .easeOut(duration: 0.2) : .spring(response: 0.32, dampingFraction: 1)) { shown = true } }
        .accessibilityAction(.escape) { leave() }
    }

    private var bars: some View {
        VStack {
            HStack {
                Button { leave() } label: { Image(systemName: "xmark").font(.body.weight(.semibold)).frame(width: 44, height: 44) }
                    .background(.regularMaterial, in: Circle()).accessibilityLabel("Close")
                Spacer()
                VStack(spacing: 1) {
                    Text(item.name ?? item.kind).font(.subheadline.weight(.semibold)).lineLimit(1)
                    Text("\(item.fromMac ? "From Mac" : "From iPhone") · \(item.date.formatted(date: .abbreviated, time: .shortened))").font(.caption).foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12).padding(.vertical, 6).background(.regularMaterial, in: Capsule())
                Spacer(); Color.clear.frame(width: 44, height: 44)
            }
            .padding(.horizontal, 16)
            .padding(.top, margins ? edges.top : 0)
            Spacer()
            HStack {
                bar("doc.on.doc", "Copy") { Actions.copy([item]) }
                if item.isPhoto || item.isVideo { bar("square.and.arrow.down", "Save to Photos") { Actions.save([item]) } }
                // What this viewer holds: the bubble's files, or the one document opened from a row of them.
                bar("folder", "Save to Files") { if item.text != nil { Actions.saveToFiles([item]) } else { Actions.saveToFiles(urls: pages) } }
                bar("trash", "Delete") { leave(); Actions.delete([item]) }
            }
            .frame(height: 60).background(.regularMaterial, in: Capsule()).padding(.horizontal, 16).padding(.bottom, 8)
            .padding(.bottom, margins ? edges.bottom : 0)
            .overlay(alignment: .top) { NoteView().offset(y: -64) }
        }
    }
    /// From iOS 16.4 the window gives this view no margins of its own, so the buttons keep clear of the screen's edges themselves.
    private var margins: Bool { if #available(iOS 16.4, *) { return true } else { return false } }
    private func bar(_ symbol: String, _ name: String, _ act: @escaping () -> Void) -> some View {
        Button(action: act) { Image(systemName: symbol).font(.title3).frame(maxWidth: .infinity, minHeight: 44) }.accessibilityLabel(name)
    }

    /// Under the finger, both ways; pushed up instead of down, it resists like a rubber band.
    private func moved(_ t: CGSize) {
        drag = CGSize(width: t.width, height: t.height >= 0 ? t.height : -(-t.height * 60 * 0.55 / (60 + 0.55 * -t.height)))
    }
    private func let_go(_ t: CGSize, _ v: CGSize) {
        // Where the flick would carry it, not only where the finger let go.
        let landing = drag.height + v.height / 1000 * 0.99 / (1 - 0.99)
        if landing > 130 {
            // Away down, carrying on at the finger's speed, as the chat comes back.
            let to = height, rel = max(0, min(30, v.height / max(1, to - drag.height)))
            withAnimation(calm ? .easeOut(duration: 0.2) : .interpolatingSpring(stiffness: pow(2 * .pi / 0.35, 2), damping: 4 * .pi / 0.35, initialVelocity: rel)) {
                leaving = true; dragging = false; drag = CGSize(width: drag.width, height: to)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { close() }
        } else {
            let rel = drag.height == 0 ? 0 : max(-30, min(30, -v.height / -drag.height))
            withAnimation(calm ? .easeOut(duration: 0.2) : .interpolatingSpring(stiffness: pow(2 * .pi / 0.3, 2), damping: 4 * .pi / 0.3, initialVelocity: rel)) { dragging = false; drag = .zero }
        }
    }
    /// The close button (or Delete): it fades and shrinks a little back into the chat.
    private func leave() {
        guard !leaving else { return }
        withAnimation(calm ? .easeOut(duration: 0.18) : .easeOut(duration: 0.2)) { leaving = true; shown = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { close() }
    }
}

/// A downward pan that leaves sideways swipes (between photos) and zoomed-in panning alone.
struct DownPanModifier: ViewModifier {
    let enabled: Bool
    let began: () -> Void, changed: (CGSize) -> Void, ended: (CGSize, CGSize) -> Void
    @State private var t0: CGSize?
    func body(content: Content) -> some View {
        if #available(iOS 18, *) {
            content.gesture(DownPan(enabled: enabled, began: began, changed: changed, ended: ended))
        } else {
            content.simultaneousGesture(DragGesture(minimumDistance: 12, coordinateSpace: .global).onChanged { g in
                let t = g.translation
                if t0 == nil { guard enabled, t.height > 0, t.height > abs(t.width) * 1.2 else { return }; t0 = t; began() }
                changed(CGSize(width: t.width - t0!.width, height: t.height - t0!.height))
            }.onEnded { g in
                guard let s = t0 else { return }
                t0 = nil
                ended(CGSize(width: g.translation.width - s.width, height: g.translation.height - s.height),
                      CGSize(width: (g.predictedEndTranslation.width - g.translation.width) * 4, height: (g.predictedEndTranslation.height - g.translation.height) * 4))
            })
        }
    }
}

@available(iOS 18, *)
struct DownPan: UIGestureRecognizerRepresentable {
    let enabled: Bool
    let began: () -> Void, changed: (CGSize) -> Void, ended: (CGSize, CGSize) -> Void
    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }
    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let g = UIPanGestureRecognizer(); g.maximumNumberOfTouches = 1; g.delegate = context.coordinator; return g
    }
    func updateUIGestureRecognizer(_ g: UIPanGestureRecognizer, context: Context) { g.isEnabled = enabled }
    func handleUIGestureRecognizerAction(_ g: UIPanGestureRecognizer, context: Context) {
        let p = g.translation(in: nil), t = CGSize(width: p.x - context.coordinator.t0.x, height: p.y - context.coordinator.t0.y)
        switch g.state {
        case .began: context.coordinator.t0 = p; began(); changed(.zero)
        case .changed: changed(t)
        case .ended: let v = g.velocity(in: nil); ended(t, CGSize(width: v.x, height: v.y))
        case .cancelled, .failed: ended(t, .zero)
        default: break
        }
    }
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var t0: CGPoint = .zero
        /// Only a pull mostly downward starts it.
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let p = g as? UIPanGestureRecognizer else { return false }
            let v = p.velocity(in: nil)
            return v.y > 0 && v.y > abs(v.x) * 1.2
        }
    }
}

/// Apple's own viewer for other documents, without its bars (ours sit on top). Held in a navigation controller with its bar
/// hidden: on its own inside SwiftUI it stayed blank.
struct Look: UIViewControllerRepresentable {
    let urls: [URL]
    func makeUIViewController(context: Context) -> UINavigationController {
        let q = QLPreviewController(); q.dataSource = context.coordinator
        return Bare(rootViewController: q)
    }
    func updateUIViewController(_ n: UINavigationController, context: Context) {}
    /// The preview's own bars (share, markup) stay hidden, even when it brings them back as it appears.
    final class Bare: UINavigationController {
        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            if !isNavigationBarHidden { setNavigationBarHidden(true, animated: false) }
            if !isToolbarHidden { setToolbarHidden(true, animated: false) }
        }
    }
    func makeCoordinator() -> Source { Source(urls) }
    final class Source: NSObject, QLPreviewControllerDataSource {
        let urls: [URL]
        init(_ u: [URL]) { urls = u }
        func numberOfPreviewItems(in c: QLPreviewController) -> Int { urls.count }
        func previewController(_ c: QLPreviewController, previewItemAt i: Int) -> QLPreviewItem { urls[i] as NSURL }
    }
}

/// Several things: swipe between them. One thing is shown as it is (the page view settles its layout a frame late,
/// which showed a photo inset and then snapping to full screen). Photos zoom with a pinch, videos play, the rest open in Apple's viewer.
struct Pages: View {
    let urls: [URL]
    var start = 0
    /// The screen's margins, for a text page's words to keep clear of the viewer's buttons.
    var edges: UIEdgeInsets = .zero
    var zoomed: (Bool) -> Void = { _ in }
    @State private var at: Int?
    var body: some View {
        if urls.count == 1, let u = urls.first { page(u).ignoresSafeArea() }
        else {
            TabView(selection: Binding(get: { at ?? start }, set: { at = $0 })) { ForEach(Array(urls.enumerated()), id: \.offset) { k, u in page(u).tag(k) } }
                .tabViewStyle(.page(indexDisplayMode: urls.count > 1 ? .automatic : .never))
                .ignoresSafeArea()
        }
    }
    @ViewBuilder private func page(_ u: URL) -> some View {
        let t = UTType(filenameExtension: u.pathExtension) ?? .data
        Group {
            if t.conforms(to: .image) { Zoom(url: u, zoomed: zoomed) }
            else if t.conforms(to: .movie) { VideoPlayer(player: AVPlayer(url: u)) }
            else if t.conforms(to: .plainText) { TextPage(url: u, edges: edges) }
            else if t.conforms(to: .pdf) { PDFPage(url: u).padding(.top, 60 + edges.top).padding(.bottom, 70 + edges.bottom).background(Color(.systemBackground)) }
            else { Look(urls: [u]) }
        }
        .ignoresSafeArea()
    }
}

/// A PDF: its pages, scrolling down, fitted to the screen.
struct PDFPage: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> PDFView {
        let v = PDFView(); v.autoScales = true; v.displayMode = .singlePageContinuous; v.displayDirection = .vertical
        v.backgroundColor = .systemBackground; v.document = PDFDocument(url: url)
        return v
    }
    func updateUIView(_ v: PDFView, context: Context) {}
}

/// A text that came as a file (one of several copied together): its words, the way a copied text opens.
struct TextPage: View {
    let url: URL, edges: UIEdgeInsets
    @State private var words: String?
    var body: some View {
        ScrollView {
            Text(words ?? "").font(.body).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                .padding(20).padding(.top, 60 + edges.top).padding(.bottom, 70 + edges.bottom)
        }
        .background(Color(.systemBackground))
        .task(id: url) { let u = url; words = await Task.detached(priority: .userInitiated) { try? String(contentsOf: u, encoding: .utf8) }.value }
    }
}

/// A photo that zooms with a pinch or a double tap, like Photos. It shows at once from the small picture the chat already made,
/// and the full one is decoded away from the screen's work and swapped in, so a big photo never stalls the opening.
struct Zoom: UIViewRepresentable {
    let url: URL
    var zoomed: (Bool) -> Void = { _ in }
    func makeUIView(context: Context) -> ZoomView {
        let s = ZoomView(); s.delegate = context.coordinator; s.maximumZoomScale = 5; s.showsVerticalScrollIndicator = false; s.showsHorizontalScrollIndicator = false
        s.contentInsetAdjustmentBehavior = .never
        s.photo.image = Thumbs.shared.cached(url)
        context.coordinator.view = s.photo
        let d = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.double(_:))); d.numberOfTapsRequired = 2; s.addGestureRecognizer(d)
        let u = url
        Task.detached(priority: .userInitiated) {
            let full = UIImage(contentsOfFile: u.path)?.preparingForDisplay()
            await MainActor.run { if let full { s.photo.image = full } }
        }
        return s
    }
    func updateUIView(_ s: ZoomView, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(zoomed) }
    /// Keeps the photo exactly the size of the screen whenever it isn't zoomed, from the very first layout.
    final class ZoomView: UIScrollView {
        let photo: UIImageView = { let v = UIImageView(); v.contentMode = .scaleAspectFit; return v }()
        override init(frame: CGRect) { super.init(frame: frame); addSubview(photo) }
        required init?(coder: NSCoder) { fatalError() }
        override func layoutSubviews() {
            super.layoutSubviews()
            if zoomScale <= 1.001, !isZooming { photo.frame = CGRect(origin: .zero, size: bounds.size); contentSize = bounds.size }
        }
    }
    final class Coordinator: NSObject, UIScrollViewDelegate {
        var view: UIView?
        let zoomed: (Bool) -> Void
        private var was = false
        init(_ z: @escaping (Bool) -> Void) { zoomed = z }
        func viewForZooming(in s: UIScrollView) -> UIView? { view }
        func scrollViewDidZoom(_ s: UIScrollView) { let now = s.zoomScale > 1.01; if now != was { was = now; zoomed(now) } }
        @objc func double(_ g: UITapGestureRecognizer) {
            guard let s = g.view as? UIScrollView else { return }
            if s.zoomScale > 1 { s.setZoomScale(1, animated: true) } else { let p = g.location(in: view); s.zoom(to: CGRect(x: p.x - 60, y: p.y - 60, width: 120, height: 120), animated: true) }
        }
    }
}
