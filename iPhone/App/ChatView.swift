import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// The one screen: like texting yourself. What came from the Mac on the left, what this iPhone sent on the right, newest at the bottom.
struct ChatView: View {
    @ObservedObject var sync: Sync
    @ObservedObject private var history = History.shared
    @State private var query = ""
    @State private var scope = History.Scope.all
    @State private var settings = false
    @State private var guide = false
    @State private var picking = false
    @State private var gathering: Double?
    /// Select: tick as many as you like, then copy, save or delete them together.
    @State private var selecting = false
    @State private var chosen: Set<UUID> = []
    @State private var landed = false
    /// Allow Paste, come up by itself right after iOS's first paste question.
    @State private var allowing = false
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var calm
    private var spring: Animation { calm ? .easeOut(duration: 0.18) : .spring(response: 0.34, dampingFraction: 0.86) }

    var body: some View {
        NavigationStack {
            Group {
                if query.isEmpty && scope == .all { chat } else { SearchResults(items: history.search(query, scope), query: query) { open($0) } }
            }
            .background(Color(.systemBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if selecting {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(allChosen ? "Deselect All" : "Select All") { withAnimation(spring) { chosen = allChosen ? [] : Set(history.items.map(\.id)) } }
                    }
                    ToolbarItem(placement: .principal) {
                        Text(chosen.isEmpty ? "Select Items" : chosen.count == 1 ? "1 Selected" : "\(chosen.count) Selected").font(.headline).monospacedDigit()
                    }
                    ToolbarItem(placement: .navigationBarTrailing) { Button("Done") { endSelecting() }.fontWeight(.semibold) }
                } else {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button { minimize() } label: { Image(systemName: "pip") }.accessibilityLabel("Minimize to Floating Window")
                    }
                    ToolbarItem(placement: .principal) { MacPill(sync: sync) }
                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        if !history.items.isEmpty { Button("Select") { beginSelecting() } }
                        Button { guide = true } label: { Image(systemName: "questionmark.circle") }.accessibilityLabel("Guide")
                        // Red until Paste from Other Apps is Allow: the way to it is Settings › Allow Paste.
                        Button { settings = true } label: {
                            Image(systemName: "gearshape").overlay(alignment: .topTrailing) { if !sync.allowed { AlertDot().offset(x: 5, y: -4) } }
                        }
                        .accessibilityLabel("Settings").accessibilityValue(sync.allowed ? "" : "Paste not allowed")
                    }
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
            .searchScopes($scope) { ForEach(History.Scope.allCases) { Text($0.rawValue).tag($0) } }
        }
        .tint(Color("BrandText"))
        .sheet(isPresented: $settings) { SettingsView(sync: sync) }
        .sheet(isPresented: $guide) { NavigationStack { HowToUse().toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { guide = false } } } }.tint(Color("BrandText")) }
        .sheet(isPresented: $picking) { PhotoPicker { pick($0) }.ignoresSafeArea() }
        .sheet(isPresented: $allowing) {
            NavigationStack {
                AllowPasteView(sync: sync).toolbar {
                    if sync.allowed { ToolbarItem(placement: .confirmationAction) { Button("Done") { allowing = false } } }
                    else { ToolbarItem(placement: .cancellationAction) { Button("Not Now") { allowing = false } } }
                }
            }
            .tint(Color("BrandText"))
        }
        .onAppear { nudge() }
        .onChange(of: sync.pasteAsked) { _ in nudge() }
        .onChange(of: sync.allowed) { ok in if ok { Setup.nudged = false } else { nudge() } }
        .onChange(of: phase) { p in if p == .active { nudge() } }
        .onChange(of: settings) { open in if !open { nudge() } }
        .onChange(of: guide) { open in if !open { nudge() } }
    }

    /// iOS has just put its paste question for the first time (or again, after paste looked allowed): Allow Paste comes up by
    /// itself, once, so the question doesn't keep coming back with every copy while nothing says how to stop it.
    private func nudge() {
        guard sync.asks, sync.pasteAsked, !sync.allowed, !Setup.nudged else { return }
        // A moment after coming to the front (the floating window is still being put away then, and a sheet shown in that
        // moment never appears). Not over a photo or video that is open, nor another sheet: next time instead.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            guard sync.pasteAsked, !sync.allowed, !Setup.nudged, !allowing else { return }
            let front = UIApplication.shared.applicationState == .active
            let covered = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.keyWindow?.rootViewController?.presentedViewController != nil
            guard front, !settings, !guide, !picking, !covered else {
                return sync.say("allow paste: later (\(front ? "in front" : "away")\(settings ? ", gear open" : "")\(guide ? ", guide open" : "")\(picking ? ", picking" : "")\(covered ? ", something open" : ""))")
            }
            Setup.nudged = true; allowing = true; sync.say("allow paste: came up by itself, iOS asked")
        }
    }

    /// Puts the app away to the Home Screen; the floating window then comes up by itself, as when the person swipes up.
    /// iOS has no public call for this: "suspend" is what the Home gesture does. If it ever goes, the window still opens on leaving.
    private func minimize() {
        LittleWindow.shared.arm(true)
        let home = NSSelectorFromString("suspend")
        let can = UIApplication.shared.responds(to: home)
        sync.say("minimize: suspend \(can ? "available" : "missing"), window \(LittleWindow.shared.showing ? "showing" : "hidden")")
        if can { _ = UIApplication.shared.perform(home) } else { LittleWindow.shared.open() }
    }

    private var chat: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 6) {
                    if history.items.isEmpty { EmptyChat() }
                    ForEach(Array(history.items.enumerated()), id: \.element.id) { k, i in
                        if k == 0 || i.date.timeIntervalSince(history.items[k - 1].date) > 15 * 60 {
                            Text(stamp(i.date)).font(.caption.weight(.medium)).foregroundStyle(.secondary).padding(.top, 10).padding(.bottom, 2)
                        }
                        line(i)
                            .id(i.id)
                            .transition(calm ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 10)
            }
            .scrollDismissesKeyboard(.interactively)
            .pinnedToBottom()
            // The newest, once, when the app first shows the chat. Not again when a video or photo closes: the chat stays where it was.
            .onAppear { if !landed { landed = true; proxy.scrollTo(history.items.last?.id, anchor: .bottom) } }
            .onChange(of: history.items.last?.id) { id in
                withAnimation(calm ? nil : .spring(response: 0.35, dampingFraction: 1)) { proxy.scrollTo(id, anchor: .bottom) }
            }
            .onChange(of: history.items.map(\.id)) { ids in
                chosen.formIntersection(ids); if ids.isEmpty { selecting = false }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    if selecting { selectBar.transition(calm ? .opacity : .move(edge: .bottom).combined(with: .opacity)) }
                    else { sendButton.transition(.opacity) }
                }
                // Floats just above the bottom bar, without pushing the chat up.
                .overlay(alignment: .top) { NoteView().offset(y: -54) }
            }
        }
    }

    /// One bubble in the chat. Tap: opens it (a video plays). Hold: Copy, Save to Photos, Save to Files, Delete. Swipe left and let go: copied.
    /// No Share inside the app: copying already puts it on this iPhone and the Mac, and "Photos & Videos" sends from the library.
    /// While selecting: a tick on the left, and a tap ticks it.
    private func line(_ i: Item) -> some View {
        let on = chosen.contains(i.id)
        // Nothing changes size when Select starts: the ticks sit in the empty left margin and the Mac's bubbles slide over to make
        // room, so no text re-wraps and the chat never jumps under the finger.
        // Several things in one bubble scroll sideways, so they copy by pulling the row past its end instead (see FileRow).
        return SwipeCopy(item: i, enabled: !selecting && i.files.count < 2) {
            Bubble(item: i, row: sync.rows.first { $0.id == i.id }, last: i.id == lastSent, selecting: selecting) { open(i, at: $0) }
                .gesture(TapGesture().onEnded { open(i) }, including: selecting ? .subviews : .all)
                .contextMenu { if !selecting { ItemActions(item: i) } }
        }
        .offset(x: selecting && i.fromMac ? 38 : 0)
        .overlay(alignment: .leading) {
            if selecting {
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundStyle(on ? Color.white : Color(.tertiaryLabel), on ? Color("Brand") : Color(.tertiaryLabel))
                    .symbolRenderingMode(.palette)
                    .frame(width: 28, height: 44)
                    .accessibilityHidden(true)
                    .transition(calm ? .opacity : .move(edge: .leading).combined(with: .opacity))
            }
        }
        .background { if selecting { Color.black.opacity(0.001) } }
        .onTapGesture { if selecting { toggle(i.id) } }
        .accessibilityAddTraits(selecting && on ? [.isButton, .isSelected] : .isButton)
        .accessibilityHint(selecting ? "Selects it" : "Opens it")
        .accessibilityAction(named: "Copy") { Actions.copy([i]) }
        .accessibilityAction(named: "Save to Files") { Actions.saveToFiles([i]) }
        .accessibilityAction(named: "Delete") { Actions.delete([i]) }
    }
    /// A video plays in Apple's own player; anything else opens in the viewer.
    private func open(_ i: Item) { if i.isVideo { Player.play(History.shared.urls(i)) } else { Opener.show(i) } }
    /// One of several: a photo opens among the item's other photos, a video plays by itself, a document opens by itself.
    private func open(_ i: Item, at k: Int) {
        let urls = History.shared.urls(i)
        guard urls.indices.contains(k) else { return open(i) }
        let u = urls[k], type = { (x: URL) in UTType(filenameExtension: x.pathExtension) ?? .data }
        if type(u).conforms(to: .movie) { Player.play([u]) }
        else if type(u).conforms(to: .image) { let photos = urls.filter { type($0).conforms(to: .image) }; Opener.show(i, urls: photos, start: photos.firstIndex(of: u) ?? 0) }
        else { Opener.show(i, urls: [u]) }
    }

    private var allChosen: Bool { !history.items.isEmpty && chosen.count == history.items.count }
    private var picked: [Item] { history.items.filter { chosen.contains($0.id) } }
    private func beginSelecting() { Haptic.light(); withAnimation(spring) { selecting = true; chosen = [] } }
    private func endSelecting() { withAnimation(spring) { selecting = false; chosen = [] } }
    private func toggle(_ id: UUID) {
        Haptic.light()
        withAnimation(calm ? nil : .spring(response: 0.25, dampingFraction: 0.8)) { if chosen.contains(id) { chosen.remove(id) } else { chosen.insert(id) } }
    }

    /// While selecting, the bottom holds what can be done with the ticked ones.
    private var selectBar: some View {
        let p = picked, media = p.contains { $0.isPhoto || $0.isVideo }
        return HStack(spacing: 0) {
            tool("doc.on.doc", "Copy", p.isEmpty) { Actions.copy(p); endSelecting() }
            tool("square.and.arrow.down", "Save to Photos", !media) { Actions.save(p); endSelecting() }
            tool("folder", "Save to Files", !p.contains { $0.text != nil || !$0.files.isEmpty }) { Actions.saveToFiles(p); endSelecting() }
            tool("trash", "Delete", p.isEmpty, red: true) { withAnimation(spring) { Actions.delete(p) }; endSelecting() }
        }
        .padding(.horizontal, 6).frame(height: 52)
        .floating(Capsule())
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 4)
    }
    private func tool(_ symbol: String, _ name: String, _ off: Bool, red: Bool = false, _ act: @escaping () -> Void) -> some View {
        Button(action: act) {
            VStack(spacing: 3) {
                Image(systemName: symbol).font(.system(size: 19, weight: .medium)).accessibilityHidden(true)
                Text(name).font(.caption2.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.75)
            }
            .foregroundStyle(off ? Color(.tertiaryLabel) : red ? Color.red : Color.primary)
            .frame(maxWidth: .infinity, minHeight: 50).contentShape(Rectangle())
        }
        .buttonStyle(Pressable()).disabled(off)
    }
    /// The newest thing this iPhone sent that reached the Mac: "On Mac" shows under it only, as Messages says "Delivered" once.
    private var lastSent: UUID? { history.items.last { !$0.fromMac && [.arrived, .waiting, .older].contains($0.end) }?.id }

    private var sendButton: some View {
        Button { picking = true } label: {
            HStack(spacing: 9) {
                if let g = gathering { ProgressView(value: g).progressViewStyle(.circular).tint(.white) } else { Image(systemName: "photo.on.rectangle.angled") }
                Text(gathering == nil ? "Photos & Videos" : "Getting Them from Photos")
            }
            .font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 52)
            .background(Color("Brand"), in: Capsule())
        }
        .buttonStyle(Pressable())
        .disabled(gathering != nil)
        .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 4)
    }

    private func stamp(_ d: Date) -> String {
        Calendar.current.isDateInToday(d) ? "Today " + d.formatted(date: .omitted, time: .shortened)
            : Calendar.current.isDateInYesterday(d) ? "Yesterday " + d.formatted(date: .omitted, time: .shortened)
            : d.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute())
    }

    /// Picked photos and videos, as they are (no conversion): their files, then a copy that goes out like any other.
    private func pick(_ ps: [NSItemProvider]) {
        guard !ps.isEmpty else { return }
        gathering = 0
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("picked-\(UUID().uuidString)")
        Gather.files(Array(ps.prefix(Picker.most)), into: dir, progress: { gathering = $0 }) { fs, missing in
            gathering = nil
            if !fs.isEmpty, !sync.send(files: fs, sent: { Done.watch($0) }) {
                if let c = Copy.of(files: fs, origin: sync.me), Shelf.hand(c, fs) {} else { sync.notSent([(name: "\(fs.count) picked", why: "Not sent: couldn’t be kept")]) }
            }
            if missing > 0 { sync.notSent([(name: "\(missing) from Photos", why: "Photos couldn’t hand them over")]) }
            try? FileManager.default.removeItem(at: dir)
        }
    }
}

/// The chat before anything was copied: what to do, in one line. Before, sample bubbles and screenshots stood here, looking
/// like real copies that couldn't be copied; the Guide (?) keeps the ways to send.
private struct EmptyChat: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.on.clipboard").font(.system(size: 40, weight: .light)).foregroundStyle(.tertiary).accessibilityHidden(true)
            Text("Copy on your iPhone or your Mac.\nIt shows up here.").font(.body).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.top, 150).padding(.horizontal, 24)
    }
}

extension View {
    /// Opens at the newest, at the bottom. Only at first: pinning it there on every size change made the chat jump while scrolled up.
    @ViewBuilder func pinnedToBottom() -> some View {
        if #available(iOS 18, *) { self.defaultScrollAnchor(.bottom, for: .initialOffset) } else { self }
    }
}

/// Feedback on press, not on release.
struct Pressable: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var calm
    func makeBody(configuration c: Configuration) -> some View {
        c.label.scaleEffect(c.isPressed && !calm ? 0.97 : 1).opacity(c.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 1), value: c.isPressed)
    }
}

/// The Mac in the middle of the bar, and the way copies go now, in words (never colour alone).
struct MacPill: View {
    @ObservedObject var sync: Sync
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "laptopcomputer").font(.system(size: 15, weight: .medium)).foregroundStyle(.secondary)
                .frame(width: 30, height: 30).background(Color(.tertiarySystemFill), in: Circle())
            VStack(alignment: .leading, spacing: 0) {
                Text(sync.otherDevice ?? "Your Mac").font(.subheadline.weight(.semibold)).lineLimit(1)
                HStack(spacing: 3) { Image(systemName: route.symbol); Text(route.word) }
                    .font(.caption2.weight(.medium)).foregroundStyle(route.live ? Color(red: 0.075, green: 0.478, blue: 0.212) : .secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
    var routeWord: String { route.word }
    var routeSymbol: String { route.symbol }
    var routeLive: Bool { route.live }
    private var route: (word: String, symbol: String, live: Bool) {
        switch sync.reach.0 {
        case "Connected": sync.ways.contains(.wifi) ? (sync.wired ? "Cable" : "Wi-Fi", sync.wired ? "cable.connector" : "wifi", true) : ("Bluetooth", "dot.radiowaves.left.and.right", true)
        case "Through iCloud": ("iCloud", "icloud", true)
        case "Off": ("Off", "pause.circle", false)
        default: ("Looking", "magnifyingglass", false)
        }
    }
}

/// One thing in the chat.
struct Bubble: View {
    let item: Item, row: Row?, last: Bool
    var selecting = false
    /// Tapped one of several (its place in the row).
    var openAt: (Int) -> Void = { _ in }
    private var mine: Bool { !item.fromMac }
    var body: some View {
        VStack(alignment: mine ? .trailing : .leading, spacing: 3) {
            content
            if let s = status { Text(s).font(.caption2.weight(.medium)).foregroundStyle(item.end == .failed ? Color.red : .secondary).padding(.horizontal, 6) }
        }
        .background(GeometryReader { g in Color.clear.preference(key: BubbleWidth.self, value: g.size.width) })
        .frame(maxWidth: .infinity, alignment: mine ? .trailing : .leading)
        .padding(mine ? .leading : .trailing, 56)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("\(mine ? "From iPhone" : "From Mac"), \(item.text ?? item.name ?? item.kind)"))
    }
    @ViewBuilder private var content: some View {
        if item.isText { textBubble }
        else if item.files.count > 1 { FileRow(item: item, urls: History.shared.urls(item), selecting: selecting, open: openAt) }
        else if item.isPhoto || item.isVideo { media }
        else { fileCard }
    }
    private var words: String { item.text ?? row?.peek?.text ?? item.name ?? item.kind }
    private var textBubble: some View {
        Text(words).font(.body).lineLimit(16)
            .underline(item.kind == "Link")
            .foregroundStyle(mine ? Color.white : item.kind == "Link" ? Color.blue : Color.primary)
            .padding(.horizontal, 14).padding(.vertical, 9)
            .background(mine ? Color("Brand") : Color(.systemGray5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    private var media: some View {
        let urls = History.shared.urls(item)
        return ZStack(alignment: .bottomLeading) {
            if let u = urls.first { Thumb(url: u) }
            else if let p = row?.peek?.image { Image(decorative: p, scale: 1).resizable().scaledToFill() }
            else { Color(.secondarySystemFill) }
            HStack(spacing: 4) {
                if item.isVideo { Image(systemName: "play.fill").font(.system(size: 9)) }
                Text(item.files.count > 1 ? item.kind : item.isVideo ? (length ?? "") : ByteCountFormatter.string(fromByteCount: Int64(item.size), countStyle: .file))
            }
            .font(.caption.weight(.semibold)).foregroundStyle(.white)
            .padding(.horizontal, 8).padding(.vertical, 3).background(.black.opacity(0.5), in: Capsule()).padding(8)
            if let d = row?.done, row?.end == .sending { Ring(value: d).frame(width: 46, height: 46).frame(maxWidth: .infinity, maxHeight: .infinity) }
        }
        .frame(width: 226, height: 164)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 20, style: .continuous))
        .task(id: item.files.first) { if item.isVideo, let u = urls.first { length = await Thumbs.duration(u) } }
    }
    @State private var length: String?
    private var fileCard: some View {
        HStack(spacing: 10) {
            Group { if let u = History.shared.urls(item).first { Thumb(url: u, side: 120) } else { Image(systemName: "doc").foregroundStyle(.secondary) } }
                .frame(width: 38, height: 46).clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Color(.separator), lineWidth: 0.5))
            VStack(alignment: .leading, spacing: 1) {
                Text(item.name ?? item.kind).font(.subheadline.weight(.semibold)).lineLimit(2)
                Text(ByteCountFormatter.string(fromByteCount: Int64(item.size), countStyle: .file)).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(10).padding(.trailing, 4)
        .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    /// Under what this iPhone sent: where it is. Under what the Mac sent: only while it's still coming.
    private var status: String? {
        let pct = row?.done.map { " · \(Int($0 * 100))%" } ?? ""
        switch item.end {
        case .sending:
            if row?.parked == true { return "Waiting · No internet" }
            if row == nil { return mine ? "Waiting to send" : nil }
            let way = row?.way.map { $0 == .wifi && row?.cable == true ? "Cable" : $0.rawValue }
            return mine ? (way.map { "Sending over \($0)" } ?? "Sending") + pct : "Receiving" + pct
        case .failed: return mine ? "Not sent" : "Couldn’t be saved"
        default: return mine && last ? "On Mac" : nil
        }
    }
}

struct Ring: View {
    let value: Double
    var body: some View {
        ZStack {
            Circle().fill(.black.opacity(0.35))
            Circle().stroke(.white.opacity(0.3), lineWidth: 4)
            Circle().trim(from: 0, to: value).stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round)).rotationEffect(.degrees(-90))
            Image(systemName: "arrow.up").font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
        }
        .animation(.spring(response: 0.3, dampingFraction: 1), value: value)
    }
}

/// Several things copied together (eight photos; a PDF and two pictures): a row of them that scrolls sideways, about four and a half
/// across so the cut one shows there are more. Tap one: a photo opens among the others, a video plays, a document opens.
/// Pulled on past its end and let go: all of them are copied, with the same sign as a swiped bubble (iOS 18; before that, hold it).
struct FileRow: View {
    let item: Item, urls: [URL], selecting: Bool
    let open: (Int) -> Void
    /// The width a bubble may take here.
    @State private var room: CGFloat = 0
    /// How far the row is pulled past its end (`fromEnd`: the same, negative while short of it).
    @State private var over: CGFloat = 0
    @State private var fromEnd: CGFloat = 0
    @State private var touching = false
    /// Only a pull that starts with the row resting at its end copies: scrolling through to the end and on doesn't.
    @State private var startedAtEnd = false
    @State private var armed = false
    /// Where the sign was when it copied: the page lifts off there.
    @State private var leftAt: CGFloat?
    @State private var lift: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var calm
    private static let gap: CGFloat = 6, pad: CGFloat = 6, at: CGFloat = 44
    private var mine: Bool { !item.fromMac }
    /// Four and a half across (three and a half on a small iPhone).
    private var side: CGFloat {
        let inner = (room > 0 ? room : 320) - Self.pad * 2, k: CGFloat = inner >= 290 ? 4.5 : 3.5
        return max(56, ((inner - Self.gap * k.rounded(.down)) / k).rounded(.down))
    }
    private var whole: CGFloat { CGFloat(urls.count) * (side + Self.gap) - Self.gap + Self.pad * 2 }
    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 20, style: .continuous) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            strip
            Text(item.kind).font(.footnote.weight(.medium)).foregroundStyle(.secondary)
                .padding(.horizontal, 11).padding(.bottom, 8)
        }
        .frame(width: room > 0 ? min(room, whole) : nil, alignment: .leading)
        .background(Color(.systemGray6))
        .clipShape(shape)
        .overlay(alignment: .topTrailing) {
            if let x = leftAt { CopyPage(lift: lift).offset(x: 20 - (Self.pad + x) / 2, y: Self.pad + side / 2 - 20).allowsHitTesting(false).accessibilityHidden(true) }
        }
        .contentShape(shape)
        .contentShape(.contextMenuPreview, shape)
        .frame(maxWidth: .infinity, alignment: mine ? .trailing : .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { room = $0 }
    }
    private var strip: some View {
        scroller
            .frame(height: side + Self.pad * 2)
            // The sign grows in from the row's end as it's pulled, inside the bubble's corners.
            .overlay(alignment: .trailing) {
                if over > 0.5, startedAtEnd || leftAt != nil {
                    CopySign(shown: min(1, over / Self.at), on: armed || leftAt != nil, bounce: armed)
                        .offset(x: 20 - (Self.pad + over) / 2).allowsHitTesting(false).accessibilityHidden(true)
                }
            }
            .allowsHitTesting(!selecting)
    }
    @ViewBuilder private var scroller: some View {
        let s = ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: Self.gap) {
                ForEach(Array(urls.enumerated()), id: \.offset) { k, u in Tile(url: u, side: side).onTapGesture { open(k) } }
            }
            .padding(Self.pad)
        }
        if #available(iOS 18, *) {
            s.scrollBounceBehavior(.always, axes: .horizontal)
                .onScrollGeometryChange(for: CGFloat.self) { g in g.contentOffset.x - max(0, g.contentSize.width - g.containerSize.width) } action: { _, v in pulled(v) }
                .onScrollPhaseChange { old, new in phase(old == .interacting, new == .interacting) }
        } else if #available(iOS 16.4, *) { s.scrollBounceBehavior(.always, axes: .horizontal) } else { s }
    }
    private func pulled(_ v: CGFloat) {
        fromEnd = v; over = max(0, v)
        let now = touching && startedAtEnd && over >= Self.at
        if now != armed { armed = now; Haptic.light() }
    }
    /// Let go while far enough past the end: copied, and the row springs back by itself.
    private func phase(_ was: Bool, _ now: Bool) {
        if now, !was { startedAtEnd = fromEnd > -4 }
        touching = now
        guard was, !now, armed else { return }
        armed = false
        Actions.copy([item])
        leftAt = over; lift = 0
        withAnimation(calm ? .easeOut(duration: 0.2) : .timingCurve(0.2, 0.7, 0.3, 1, duration: 0.55)) { lift = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { leftAt = nil; lift = 0 }
    }
}

/// One of several in a row: its picture; a video marked with its length, a document with its kind, a text with its first words.
private struct Tile: View {
    let url: URL, side: CGFloat
    @State private var length: String?
    @State private var words: String?
    private var type: UTType { UTType(filenameExtension: url.pathExtension) ?? .data }
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        Group {
            if type.conforms(to: .plainText) {
                Text(words ?? "").font(.caption2).foregroundStyle(.primary).lineLimit(5)
                    .padding(7).frame(width: side, height: side, alignment: .topLeading).background(Color(.systemBackground))
            } else { Thumb(url: url, side: 200).frame(width: side, height: side) }
        }
        .clipShape(shape)
        .overlay(alignment: .bottomLeading) {
            if type.conforms(to: .movie) { tag("play.fill", length) }
            else if !type.conforms(to: .image), !type.conforms(to: .plainText) { tag(nil, url.pathExtension.uppercased()) }
        }
        .contentShape(shape)
        .task(id: url) {
            if type.conforms(to: .movie) { length = await Thumbs.duration(url) }
            else if type.conforms(to: .plainText) {
                let u = url
                words = await Task.detached(priority: .utility) { String(((try? String(contentsOf: u, encoding: .utf8)) ?? "").prefix(240)) }.value
            }
        }
    }
    private func tag(_ symbol: String?, _ text: String?) -> some View {
        HStack(spacing: 3) {
            if let symbol { Image(systemName: symbol).font(.system(size: 8)) }
            if let text { Text(text) }
        }
        .font(.caption2.weight(.semibold)).foregroundStyle(.white)
        .padding(.horizontal, 6).padding(.vertical, 2).background(.black.opacity(0.5), in: Capsule()).padding(5)
    }
}

/// Holding a bubble: Copy, Save to Photos, Save to Files, Delete. The same as the viewer's bar.
struct ItemActions: View {
    let item: Item
    var body: some View {
        Button { Actions.copy([item]) } label: { Label("Copy", systemImage: "doc.on.doc") }
        if item.isPhoto || item.isVideo { Button { Actions.save([item]) } label: { Label("Save to Photos", systemImage: "square.and.arrow.down") } }
        // Any bubble with something in it: a PDF, a Word file, a zip, a photo, or a text (as a .txt file).
        if item.text != nil || !item.files.isEmpty { Button { Actions.saveToFiles([item]) } label: { Label("Save to Files", systemImage: "folder") } }
        Divider()
        Button(role: .destructive) { Actions.delete([item]) } label: { Label("Delete", systemImage: "trash") }
    }
}

/// Swipe a bubble left and let go: it's copied. The bubble follows the finger, then resists like a rubber band; a copy sign grows
/// beside it and fills in, with a tap of the Taptic Engine, once letting go will copy. Not that far: it springs back, nothing happens.
struct SwipeCopy<Content: View>: View {
    let item: Item
    let enabled: Bool
    @ViewBuilder let content: Content
    /// How far the finger has pulled left.
    @State private var pull: CGFloat = 0
    @State private var armed = false
    @State private var dragging = false
    /// Where the sign was when it copied: it finishes its lift there while the bubble springs back.
    @State private var leftAt: CGFloat?
    @State private var lift: CGFloat = 0
    /// Just let go: the sign stays drawn while it shrinks back with the bubble.
    @State private var settling = false
    /// The row's width, and the bubble's own width inside it (the sign sits just right of the bubble).
    @State private var rowW: CGFloat = 0
    @State private var bubbleW: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var calm
    /// Finger travel that copies.
    private static var at: CGFloat { 64 }
    private var mine: Bool { !item.fromMac }
    private var shift: CGFloat { pull <= 0 ? 0 : -(min(pull, 36) + rubber(max(0, pull - 36), 90)) }
    private var shown: CGFloat { min(1, max(0, pull / Self.at)) }

    var body: some View {
        ZStack(alignment: .leading) {
            content
                .offset(x: shift)
                .modifier(SidePanModifier(enabled: enabled, isOpen: false, began: { dragging = true }, changed: changed, ended: ended))
            // The sign rides at the bubble's edge, out and back (kept while it shrinks away, so it never pops out);
            // once it copied, the page lifts off from where the finger let go.
            if pull > 0.5 || settling { sign.offset(x: (mine ? rowW : bubbleW) + shift + 10) }
            if let x = leftAt { CopyPage(lift: lift).offset(x: x).allowsHitTesting(false).accessibilityHidden(true) }
        }
        .background(GeometryReader { g in Color.clear.preference(key: RowWidth.self, value: g.size.width) })
        .onPreferenceChange(RowWidth.self) { rowW = $0 }
        .onPreferenceChange(BubbleWidth.self) { bubbleW = $0 }
    }
    private var sign: some View {
        CopySign(shown: shown, on: armed || leftAt != nil, bounce: armed)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
    private func changed(_ t: CGFloat) {
        pull = max(0, -t)
        let now = pull >= Self.at
        if now != armed { armed = now; Haptic.light() }
    }
    private func ended(_ t: CGFloat, _ v: CGFloat) {
        // Far enough, or a quick flick most of the way: copied.
        let copy = armed || (pull > Self.at * 0.6 && v < -700)
        settling = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { if !dragging { settling = false } }
        if copy {
            Actions.copy([item])
            // The sign stays where it is, filled, and a page lifts off it; then it's gone.
            leftAt = (mine ? rowW : bubbleW) + shift + 10; lift = 0
            withAnimation(calm ? .easeOut(duration: 0.2) : .timingCurve(0.2, 0.7, 0.3, 1, duration: 0.55)) { lift = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { leftAt = nil; lift = 0 }
        }
        armed = false
        // Back from where it is, carrying on at the finger's speed.
        let rel = pull == 0 ? 0 : max(-30, min(30, v / pull))
        withAnimation(calm ? .easeOut(duration: 0.2) : .interpolatingSpring(stiffness: pow(2 * .pi / 0.3, 2), damping: 4 * .pi / 0.3, initialVelocity: rel)) { dragging = false; pull = 0 }
    }
    /// The further it goes, the less it follows.
    private func rubber(_ over: CGFloat, _ size: CGFloat) -> CGFloat { over * size * 0.55 / (size + 0.55 * abs(over)) }
}
/// The copy sign beside a swiped bubble. `shown` 0...1: how far it has grown in (and shrinks back). `on`: filled, letting go will copy.
struct CopySign: View {
    var shown: CGFloat, on: Bool, bounce: Bool
    @Environment(\.accessibilityReduceMotion) private var calm
    var body: some View {
        ZStack {
            Circle().fill(on ? Color("Brand") : Color(.tertiarySystemFill))
            CopyGlyph(filled: on, bounce: bounce).foregroundStyle(on ? Color.white : Color("BrandText"))
        }
        .frame(width: 40, height: 40)
        .scaleEffect(0.5 + 0.5 * shown)
        .opacity(Double(shown))
        .animation(calm ? nil : .spring(response: 0.28, dampingFraction: 1), value: on)
    }
}

/// The copy itself, after letting go: a sheet of paper lifting off the sign, up and a little right, fading as it goes. `lift` 0...1.
struct CopyPage: View, Animatable {
    var lift: CGFloat
    var animatableData: CGFloat { get { lift } set { lift = newValue } }
    @Environment(\.accessibilityReduceMotion) private var calm
    var body: some View {
        let l = lift
        ZStack {
            Image(systemName: "doc.fill").foregroundStyle(.white)
            Image(systemName: "doc").foregroundStyle(Color("Brand"))
        }
        .font(.system(size: 17, weight: .semibold))
        .shadow(color: .black.opacity(0.15 * (1 - l)), radius: 3, y: 1)
        .offset(x: calm ? 0 : 3 + 8 * l, y: calm ? 0 : -2 - 34 * l)
        .scaleEffect(calm ? 1 : 1 + 0.15 * l)
        .opacity(Double(l < 0.12 ? l / 0.12 : 1 - (l - 0.12) / 0.88))
        .frame(width: 40, height: 40)
    }
}

/// The copy symbol: outline while pulling, filled once letting go will copy (morphing between them where iOS can), with one small bounce.
struct CopyGlyph: View {
    let filled: Bool, bounce: Bool
    var body: some View {
        let i = Image(systemName: filled ? "doc.on.doc.fill" : "doc.on.doc").font(.system(size: 16, weight: .semibold))
        if #available(iOS 17, *) { i.contentTransition(.symbolEffect(.replace)).symbolEffect(.bounce, value: bounce) } else { i }
    }
}
struct RowWidth: PreferenceKey { static var defaultValue: CGFloat = 0; static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) } }
struct BubbleWidth: PreferenceKey { static var defaultValue: CGFloat = 0; static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) } }

/// A sideways pan that never takes a vertical scroll: it only starts when the finger moves more sideways than up or down.
struct SidePanModifier: ViewModifier {
    let enabled: Bool, isOpen: Bool
    let began: () -> Void, changed: (CGFloat) -> Void, ended: (CGFloat, CGFloat) -> Void
    @State private var t0: CGFloat?
    func body(content: Content) -> some View {
        if #available(iOS 18, *) {
            content.gesture(SidePan(enabled: enabled, isOpen: isOpen, began: began, changed: changed, ended: ended))
        } else {
            content.simultaneousGesture(DragGesture(minimumDistance: 14, coordinateSpace: .global).onChanged { g in
                let w = g.translation.width, h = g.translation.height
                if t0 == nil {
                    guard enabled, abs(w) > abs(h) * 1.2, w < 0 || isOpen else { return }
                    t0 = w; began()
                }
                changed(w - (t0 ?? 0))
            }.onEnded { g in
                guard let s = t0 else { return }
                t0 = nil; ended(g.translation.width - s, (g.predictedEndTranslation.width - g.translation.width) * 4)
            })
        }
    }
}

@available(iOS 18, *)
struct SidePan: UIGestureRecognizerRepresentable {
    let enabled: Bool, isOpen: Bool
    let began: () -> Void, changed: (CGFloat) -> Void, ended: (CGFloat, CGFloat) -> Void
    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }
    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let g = UIPanGestureRecognizer(); g.maximumNumberOfTouches = 1; g.delegate = context.coordinator; return g
    }
    func updateUIGestureRecognizer(_ g: UIPanGestureRecognizer, context: Context) { g.isEnabled = enabled; context.coordinator.isOpen = isOpen }
    func handleUIGestureRecognizerAction(_ g: UIPanGestureRecognizer, context: Context) {
        let t = g.translation(in: nil).x
        switch g.state {
        case .began: context.coordinator.t0 = t; began()
        case .changed: changed(t - context.coordinator.t0)
        case .ended: ended(t - context.coordinator.t0, g.velocity(in: nil).x)
        case .cancelled, .failed: ended(t - context.coordinator.t0, 0)
        default: break
        }
    }
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isOpen = false, t0: CGFloat = 0
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let p = g as? UIPanGestureRecognizer else { return false }
            let v = p.velocity(in: nil)
            return abs(v.x) > abs(v.y) * 1.2 && (v.x < 0 || isOpen)
        }
    }
}

/// Search: newest first, the word marked where it was found.
struct SearchResults: View {
    let items: [Item], query: String
    let open: (Item) -> Void
    var body: some View {
        List {
            let pics = items.filter { $0.isPhoto || $0.isVideo }
            if !pics.isEmpty {
                Section("Photos and Videos") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 3), spacing: 3) {
                        ForEach(pics) { i in
                            Group { if let u = History.shared.urls(i).first { Thumb(url: u, side: 300) } else { Color(.secondarySystemFill) } }
                                .aspectRatio(1, contentMode: .fill).clipped()
                                .overlay(alignment: .bottomLeading) { if i.isVideo { Image(systemName: "play.fill").font(.caption).foregroundStyle(.white).padding(6) } }
                                .contentShape(Rectangle()).onTapGesture { open(i) }
                                .accessibilityLabel(i.name ?? i.kind).accessibilityAddTraits(.isButton)
                        }
                    }
                    .listRowInsets(EdgeInsets()).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            let texts = items.filter(\.isText)
            if !texts.isEmpty {
                Section("Text") { ForEach(texts) { i in row(i, marked(i.text ?? "", 160)) } }
            }
            let files = items.filter { !$0.isText && !$0.isPhoto && !$0.isVideo }
            if !files.isEmpty {
                Section("Files") { ForEach(files) { i in row(i, marked(i.name ?? i.kind, 80)) } }
            }
            if items.isEmpty { Text("No results for “\(query)”").foregroundStyle(.secondary) }
        }
        .listStyle(.insetGrouped)
    }
    private func row(_ i: Item, _ title: AttributedString) -> some View {
        Button { open(i) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).lineLimit(2).foregroundStyle(.primary)
                Text("\(i.fromMac ? "From Mac" : "From iPhone") · \(i.date.formatted(date: .abbreviated, time: .omitted))").font(.footnote).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    /// The found words get a highlighter mark; a long text is cut to show them.
    private func marked(_ s: String, _ most: Int) -> AttributedString {
        var t = s.replacingOccurrences(of: "\n", with: " ")
        if let r = t.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]), t.distance(from: t.startIndex, to: r.lowerBound) > most / 2 {
            t = "…" + t[t.index(r.lowerBound, offsetBy: -min(20, t.distance(from: t.startIndex, to: r.lowerBound)))...]
        }
        var a = AttributedString(String(t.prefix(most)))
        if !query.isEmpty, let r = a.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) { a[r].backgroundColor = Color.yellow.opacity(0.55) }
        return a
    }
}
