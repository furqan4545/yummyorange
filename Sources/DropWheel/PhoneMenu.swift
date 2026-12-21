import AppKit
import QuickLookThumbnailing
import UniformTypeIdentifiers

/// The menu's iPhone row. Hidden while Sync with iPhone is off, so the menu is exactly as it was. On, it heads the menu
/// as "iPhone 17 Pro Max ›", and its submenu holds a search field and what went either way (PhoneHistory), newest first.
/// No line about how the iPhone is linked (the user, 5 Dec 2026: "we don't need to tell stupid info to user"); Settings ›
/// iPhone says why, when something is wrong. Each copy drags straight out of the list (PhoneMenuRow), opens on a click (a text is
/// copied), and a right-click shows Open, Copy and Show in Finder (a text: Copy) under its row, in the list, which stays
/// open. Nothing more (the user, 5 Dec 2026: "only open, copy and show in finder").
///
/// The row comes and goes only while the menu is closed (as UpdateMenu's does), so no row moves under the pointer.
final class PhoneMenu: NSObject, NSMenuDelegate, NSTextFieldDelegate {
    static let shared = PhoneMenu()
    static let rowTag = 4811, separatorTag = 4812, optionTag = 4813
    /// Rows listed with no search, and at most with one.
    static let recent = 10, found = 20

    private weak var row: NSMenuItem?, separator: NSMenuItem?
    private var field: NSTextField?
    /// The field's place at the top of the list (its menu item's view). Kept here: a view doesn't keep its superview.
    private var well: SearchWell?
    /// The open submenu, while it is open.
    private weak var list: NSMenu?
    /// The list as last filled (a thumbnail that comes later finds its row there).
    private weak var filled: NSMenu?
    private var thumbs: [UUID: NSImage] = [:]
    /// The copy whose options show under its row (right-clicked), while the list is open.
    private var expanded: UUID?
    /// What the open list shows, as last filled: a change notice that changes none of it leaves the list alone.
    private var shown: [String] = []
    private var observers: [NSObjectProtocol] = []

    private override init() {
        super.init()
        observers = [PhoneSync.changed, Settings.didChange].map {
            NotificationCenter.default.addObserver(forName: $0, object: nil, queue: .main) { [weak self] _ in self?.follow() }
        }
    }

    /// The row and the separator under it, for the top of the menu (AppDelegate.makeMenu).
    func topItems() -> [NSMenuItem] {
        let item = NSMenuItem(title: "iPhone", action: nil, keyEquivalent: "")
        item.tag = Self.rowTag
        item.image = NSImage(systemSymbolName: "iphone", accessibilityDescription: nil)
        let sub = NSMenu(title: "iPhone")
        sub.delegate = self
        item.submenu = sub
        let line = NSMenuItem.separator()
        line.tag = Self.separatorTag
        row = item; separator = line
        refresh(force: true)
        return [item, line]
    }

    /// Sync or the switch changed: the row's name follows at once (it moves nothing), its showing or hiding waits for
    /// the menu to close; an open list follows too, but only when what it shows changed. Sync says "changed" every few
    /// seconds while its links are busy, and rebuilding the list each time threw away the highlight under the pointer:
    /// rows didn't light until the pointer had rested (the user, 21 Dec 2026: "it should update instantly").
    private func follow() {
        refresh(force: false)
        if let list, contents() != shown { fill(list) }
    }

    /// What the list would show now: the search, the copies on their way and kept, and the options showing.
    private func contents() -> [String] {
        let sync = PhoneSync.shared, query = field?.stringValue ?? ""
        let moving = query.isEmpty ? sync.moving : []
        let kept = sync.history.search(query).prefix(query.isEmpty ? Self.recent - min(moving.count, Self.recent) : Self.found)
        return [query, expanded?.uuidString ?? "", "\(sync.history.items.isEmpty)"]
            + moving.prefix(Self.recent).map { "\($0.id) \($0.end)" }
            + kept.map { "\($0.id) \(Self.title($0)) \(Self.detail($0))" }
    }

    /// The menu closed: the row catches up (AppDelegate.didClose).
    func menuClosed() { refresh(force: true) }

    private func refresh(force: Bool) {
        guard let row else { return }
        // Only a new name is set: setting the same one still has the open menu lay itself out again.
        if row.title != PhoneSync.shared.phoneName { row.title = PhoneSync.shared.phoneName }
        let hidden = !PhoneSync.shared.isOn
        guard row.isHidden != hidden else { return }
        if !force, let menu = row.menu, UpdateMenu.isOpen(menu) { return }
        row.isHidden = hidden
        separator?.isHidden = hidden
    }

    // MARK: The list

    func menuNeedsUpdate(_ menu: NSMenu) {
        if field == nil {
            let w = SearchWell()
            w.field.delegate = self
            w.clear.target = self
            w.clear.action = #selector(clearAll(_:))
            well = w; field = w.field
        }
        field?.stringValue = ""
        well?.reset()
        expanded = nil
        fill(menu)
    }

    func menuWillOpen(_ menu: NSMenu) {
        list = menu
        // Typing goes into the search field, not to the menu's own type-to-select.
        DispatchQueue.main.async { [weak self] in
            guard let field = self?.field else { return }
            field.window?.makeFirstResponder(field)
        }
    }

    func menuDidClose(_ menu: NSMenu) { if menu === list { list = nil } }

    /// The copies' rows draw their own highlight: told here as the arrow keys move (the pointer lights a row itself, the
    /// moment it enters: PhoneMenuRow).
    func menu(_ menu: NSMenu, willHighlight item: NSMenuItem?) {
        for i in menu.items { (i.view as? PhoneMenuRow)?.setHighlighted(i === item) }
    }

    func controlTextDidChange(_ note: Notification) {
        well?.textChanged()
        if let list { fill(list) }
    }

    /// Esc in the search field empties it first; with nothing typed it closes the menu, as Esc does in any menu.
    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        guard selector == #selector(NSResponder.cancelOperation(_:)), let field, !field.stringValue.isEmpty else { return false }
        field.stringValue = ""
        well?.textChanged()
        if let list { fill(list) }
        return true
    }

    /// Types into the search field (`--snapshot phone-menu --opt search=…`, self-tests).
    func search(_ words: String, in menu: NSMenu) {
        field?.stringValue = words
        well?.textChanged()
        fill(menu)
    }

    /// The search field, then the copies (or why there are none).
    private func fill(_ menu: NSMenu) {
        filled = menu
        shown = contents()
        well?.clear.isEnabled = !PhoneSync.shared.history.items.isEmpty
        let sync = PhoneSync.shared, query = field?.stringValue ?? ""
        var items: [NSMenuItem] = []

        // The field's row stays as it is (it holds the typing); everything around it is replaced.
        let search = menu.items.first { $0.view != nil && $0.view === well } ?? {
            let item = NSMenuItem(); item.view = well; return item
        }()
        items.append(search)

        let moving = query.isEmpty ? sync.moving : []
        let kept = sync.history.search(query).prefix(query.isEmpty ? Self.recent - min(moving.count, Self.recent) : Self.found)
        for r in moving.prefix(Self.recent) { items.append(movingItem(r)) }
        for i in kept {
            items.append(keptItem(i))
            if i.id == expanded { items += optionItems(i.id) }
        }
        if moving.isEmpty, kept.isEmpty {
            let none = NSMenuItem(title: query.isEmpty ? "Nothing Copied Yet" : "No Results", action: nil, keyEquivalent: "")
            none.isEnabled = false
            items.append(none)
        }
        for item in menu.items where item !== search { menu.removeItem(item) }
        if search.menu == nil { menu.addItem(search) }
        for (n, item) in items.enumerated() where item !== search { menu.insertItem(item, at: n) }
    }

    /// A copy still on its way (or that didn't go): shown, not chosen.
    private func movingItem(_ r: Row) -> NSMenuItem {
        let to = r.copy.origin == "Mac"
        let item = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        Self.label(item, Self.short(r.copy.name ?? r.copy.kind), r.end == .failed ? "Not Sent" : (to ? "Sending to iPhone…" : "Coming from iPhone…"))
        item.image = NSImage(systemSymbolName: r.copy.symbol, accessibilityDescription: nil)
        item.isEnabled = false
        return item
    }

    private func keptItem(_ i: PhoneHistory.Item) -> NSMenuItem {
        let item = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        let detail = Self.detail(i)
        Self.label(item, Self.title(i), detail)
        item.image = thumbs[i.id] ?? Self.placeholder(i)
        // Drawn by a view of its own so it can be dragged out (a menu's own rows can't). No submenu: press and pull to drag it
        // out, click to open it (a text is copied), right-click for the rest.
        let id = i.id
        let row = PhoneMenuRow(id: id, title: Self.title(i), detail: detail, image: item.image, isFile: !i.isText) {
            guard let i = PhoneSync.shared.history.items.first(where: { $0.id == id }) else { return ([], nil) }
            return (PhoneSync.shared.history.urls(i), i.text)
        }
        row.click = { [weak self] in self?.choose(id) }
        row.rightClick = { [weak self] in self?.toggleOptions(id) }
        item.view = row
        // Return on a row chosen with the arrow keys does what a click does.
        item.target = self
        item.action = #selector(chosen(_:))
        if thumbs[i.id] == nil, !i.isText { thumbnail(i) }
        item.representedObject = i.id
        return item
    }

    /// A right-click on a copy's row: its options show under it (another's close), or hide if they showed. Only those
    /// items move; the rows stay as they are under the pointer.
    private func toggleOptions(_ id: UUID) {
        guard let menu = list ?? filled else { return }
        for item in menu.items where item.tag == Self.optionTag { menu.removeItem(item) }
        if expanded == id { expanded = nil; shown = contents(); return }
        expanded = id
        guard let at = menu.items.firstIndex(where: { $0.view is PhoneMenuRow && ($0.representedObject as? UUID) == id }) else { return }
        for (n, item) in optionItems(id).enumerated() { menu.insertItem(item, at: at + 1 + n) }
        shown = contents()   // the list is as it should be: the next notice that changes nothing leaves it alone
    }

    /// A copy's options as rows of the list: indented under it, each with its symbol.
    func optionItems(_ id: UUID) -> [NSMenuItem] {
        let m = NSMenu(title: "")
        actions(m, id)
        let items = m.items
        m.removeAllItems()
        let symbols: [Selector: String] = [#selector(open(_:)): "arrow.up.forward.app", #selector(copy(_:)): "doc.on.doc",
                                           #selector(reveal(_:)): "folder"]
        for item in items {
            item.tag = Self.optionTag
            item.indentationLevel = 1
            item.image = item.action.flatMap { symbols[$0] }.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: nil) }
        }
        return items
    }

    /// The first line of a text, the name of a file, or "3 Photos".
    static func title(_ i: PhoneHistory.Item) -> String {
        if let t = i.text {
            let line = t.split(whereSeparator: \.isNewline).first.map { $0.trimmingCharacters(in: .whitespaces) } ?? ""
            return line.count > 48 ? String(line.prefix(47)) + "…" : (line.isEmpty ? i.kind : line)
        }
        return i.files.count == 1 ? i.files[0] : (i.name ?? i.kind)
    }

    /// Where it went, and its time (a text) or size (a file).
    static func detail(_ i: PhoneHistory.Item) -> String {
        let way = i.fromIPhone ? "From iPhone" : "To iPhone"
        return i.isText ? "\(way) · \(when(i.date))" : "\(way) · \(ByteCountFormatter.string(fromByteCount: Int64(i.size), countStyle: .file))"
    }

    /// A name for a menu's own row, which can't shorten itself: at most 44 characters, cut in the middle so a file's
    /// extension shows.
    static func short(_ s: String, _ most: Int = 44) -> String {
        guard s.count > most else { return s }
        let half = (most - 1) / 2
        return String(s.prefix(half)) + "…" + String(s.suffix(most - 1 - half))
    }

    static func when(_ d: Date) -> String {
        Calendar.current.isDateInToday(d) ? d.formatted(date: .omitted, time: .shortened) : d.formatted(.dateTime.day().month(.abbreviated))
    }

    /// Two lines: the name, and where it went with its time or size under it.
    static func label(_ item: NSMenuItem, _ title: String, _ detail: String) {
        if #available(macOS 14.4, *) {
            item.title = title
            item.subtitle = detail
        } else {
            let s = NSMutableAttributedString(string: title, attributes: [.font: NSFont.menuFont(ofSize: 0)])
            s.append(NSAttributedString(string: "\n" + detail, attributes: [.font: NSFont.menuFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor]))
            item.attributedTitle = s
            item.title = title
        }
        item.setAccessibilityLabel("\(title), \(detail)")
    }

    /// Finder's icon for its kind, until Quick Look's picture comes (and for text, for good).
    private static func placeholder(_ i: PhoneHistory.Item) -> NSImage? {
        let type: UTType = i.kind == "Link" ? .url : i.isText ? .plainText
            : i.files.first.flatMap { UTType(filenameExtension: ($0 as NSString).pathExtension) } ?? .data
        let image = NSWorkspace.shared.icon(for: type)
        image.size = CGSize(width: 28, height: 28)
        return image
    }

    /// Quick Look's small picture of its first file, made once and kept; the row takes it when it comes.
    private func thumbnail(_ i: PhoneHistory.Item) {
        guard let url = PhoneSync.shared.history.urls(i).first else { return }
        let r = QLThumbnailGenerator.Request(fileAt: url, size: CGSize(width: 28, height: 28), scale: 2, representationTypes: .thumbnail)
        QLThumbnailGenerator.shared.generateBestRepresentation(for: r) { [weak self] rep, _ in
            guard let rep else { return }
            let image = Self.square(rep.nsImage, fill: i.kind.contains("Photo") || i.kind.contains("Video"))
            DispatchQueue.main.async {
                guard let self else { return }
                self.thumbs[i.id] = image
                // Only the row's own view takes it: a new image on the menu item has the open menu lay itself out again.
                let row = self.filled?.items.first { $0.representedObject as? UUID == i.id }
                (row?.view as? PhoneMenuRow)?.image = image
            }
        }
    }

    /// 28 pt with rounded corners: a photo or video fills the square, a document's page fits in it.
    static func square(_ image: NSImage, fill: Bool) -> NSImage {
        let side: CGFloat = 28, w = max(image.size.width, 1), h = max(image.size.height, 1)
        let k = fill ? max(side / w, side / h) : min(side / w, side / h)
        let size = CGSize(width: w * k, height: h * k)
        return NSImage(size: CGSize(width: side, height: side), flipped: false) { rect in
            let box = CGRect(x: (side - size.width) / 2, y: (side - size.height) / 2, width: size.width, height: size.height)
            NSBezierPath(roundedRect: fill ? rect : box, xRadius: 5, yRadius: 5).addClip()
            image.draw(in: box)
            return true
        }
    }

    // MARK: One copy

    private func actions(_ menu: NSMenu, _ id: UUID) {
        menu.removeAllItems()
        guard let i = PhoneSync.shared.history.items.first(where: { $0.id == id }) else { return }
        let urls = PhoneSync.shared.history.urls(i)
        func add(_ title: String, _ action: Selector) {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
            item.target = self
            item.representedObject = id
            menu.addItem(item)
        }
        if !urls.isEmpty { add("Open", #selector(open(_:))) }
        if i.text != nil || !urls.isEmpty { add("Copy", #selector(copy(_:))) }
        if !urls.isEmpty { add("Show in Finder", #selector(reveal(_:))) }
        if menu.items.isEmpty {
            let gone = NSMenuItem(title: "File Is Gone", action: nil, keyEquivalent: "")
            gone.isEnabled = false
            menu.addItem(gone)
        }
    }

    private func item(_ sender: NSMenuItem) -> PhoneHistory.Item? {
        guard let id = sender.representedObject as? UUID else { return nil }
        return PhoneSync.shared.history.items.first { $0.id == id }
    }

    /// A row clicked (or chosen with Return): a file opens, a text is copied.
    private func choose(_ id: UUID) {
        guard let i = PhoneSync.shared.history.items.first(where: { $0.id == id }) else { return }
        if i.text != nil { PhoneSync.shared.copyAgain(i) } else { PhoneSync.shared.history.urls(i).forEach { NSWorkspace.shared.open($0) } }
    }
    @objc private func chosen(_ sender: NSMenuItem) { if let id = sender.representedObject as? UUID { choose(id) } }


    @objc private func open(_ sender: NSMenuItem) {
        guard let i = item(sender) else { return }
        PhoneSync.shared.history.urls(i).forEach { NSWorkspace.shared.open($0) }
    }

    @objc private func copy(_ sender: NSMenuItem) {
        guard let i = item(sender) else { return }
        PhoneSync.shared.copyAgain(i)
    }

    @objc private func reveal(_ sender: NSMenuItem) {
        guard let i = item(sender) else { return }
        NSWorkspace.shared.activateFileViewerSelecting(PhoneSync.shared.history.urls(i))
    }

    // MARK: Clear All

    /// Beside the search field. It deletes every copy kept on this Mac, which can't be undone, so it asks first: the menu
    /// closes (macOS shows no window over an open menu) and the question comes up.
    @objc private func clearAll(_ sender: Any?) {
        guard !PhoneSync.shared.history.items.isEmpty else { return }
        var menu = list ?? filled
        while let up = menu?.supermenu { menu = up }
        menu?.cancelTracking()
        DispatchQueue.main.async { [weak self] in self?.askToClear() }
    }

    private func askToClear() {
        let n = PhoneSync.shared.history.items.count
        guard n > 0 else { return }
        let alert = NSAlert()
        alert.messageText = "Clear All Copies?"
        alert.informativeText = n == 1 ? "The copy in the iPhone list is deleted from this Mac." : "The \(n) copies in the iPhone list are deleted from this Mac."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Clear All").hasDestructiveAction = true
        alert.addButton(withTitle: "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn { clearConfirmed() }
    }

    /// The files the Clothesline and the shelves show now, by path. Self-tests swap it.
    static var held: () -> Set<String> = {
        Set((Clothesline.shared.files + ShelfManager.shared.savedFiles + ShelfManager.shared.shelves.flatMap(\.model.urls))
            .map(\.standardizedFileURL.path))
    }

    /// Clear All, once confirmed: the list goes, and its files, except those still on the Clothesline or a shelf.
    func clearConfirmed() {
        PhoneSync.shared.history.removeAll(keeping: Self.held())
        thumbs = [:]
        expanded = nil
        if let menu = list ?? filled { fill(menu) }
    }
}

/// The top of the iPhone list: the search field and, beside it, Clear All. Both are quiet filled shapes whose edges line
/// up with the rows' highlight (5 pt in on the sides, 6 pt corners, 28 pt tall like the rows' pictures), in a row as tall
/// as theirs, and the row takes the list's full width.
///
/// The field is drawn here, not by NSSearchField: a search field without its bezel drew its own background, and on other
/// Macs that came out as a black bar across the menu (the user, 21 Dec 2026: "ugly"). So: a plain text field with no
/// border or background, the system's magnifier in grey before it, and a clear button after it while there is text.
/// System fills follow light, dark and Increase Contrast, which adds an outline.
final class SearchWell: NSView {
    static let height: CGFloat = 36, inset: CGFloat = 5, side: CGFloat = 28, radius: CGFloat = 6, gap: CGFloat = 6
    let field = PlainField(string: "")
    let clear = WellButton(title: "Clear All")
    private let magnifier = NSImageView()
    private let erase = NSButton()
    private var observer: NSObjectProtocol?

    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 300, height: Self.height))
        autoresizingMask = [.width]
        field.isBezeled = false
        field.isBordered = false
        field.drawsBackground = false
        field.focusRingType = .none   // the caret shows where typing goes; a ring round a fill looked boxed in
        field.font = .menuFont(ofSize: 13)
        field.placeholderString = "Search"
        field.lineBreakMode = .byTruncatingTail
        field.cell?.isScrollable = true
        field.cell?.wraps = false
        field.setAccessibilityLabel("Search copies")
        magnifier.image = NSImage(systemSymbolName: "magnifyingglass", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 12, weight: .medium))
        magnifier.contentTintColor = .secondaryLabelColor
        erase.image = NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: "Clear Search")?
            .withSymbolConfiguration(.init(pointSize: 12, weight: .regular))
        erase.isBordered = false
        erase.contentTintColor = .tertiaryLabelColor
        erase.target = self
        erase.action = #selector(eraseText)
        erase.isHidden = true
        for v in [magnifier, field, erase, clear] as [NSView] { addSubview(v) }
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.needsDisplay = true
            self?.clear.needsDisplay = true
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    deinit { observer.map(NSWorkspace.shared.notificationCenter.removeObserver) }

    /// The typing changed: the clear button shows only while there is something to clear.
    func textChanged() { erase.isHidden = field.stringValue.isEmpty }

    /// The list opens again: nothing typed, no clear button, Clear All not lit (the pointer may have left it as the
    /// menu closed, which no tracking area hears).
    func reset() {
        textChanged()
        clear.resetHover()
    }

    @objc private func eraseText() {
        field.stringValue = ""
        textChanged()
        // As typing would: the list follows.
        field.delegate?.controlTextDidChange?(Notification(name: NSControl.textDidChangeNotification, object: field))
        window?.makeFirstResponder(field)
    }

    /// Clear All's shape, at the right end of the row.
    var buttonShape: CGRect {
        let w = clear.fittingWidth
        return CGRect(x: bounds.width - Self.inset - w, y: ((bounds.height - Self.side) / 2).rounded(), width: w, height: Self.side)
    }

    /// The search field's filled shape: from the rows' highlight edge to just before Clear All.
    var shape: CGRect {
        let b = buttonShape
        return CGRect(x: Self.inset, y: b.minY, width: b.minX - Self.gap - Self.inset, height: Self.side)
    }

    override func layout() {
        super.layout()
        let s = shape
        clear.frame = buttonShape
        magnifier.frame = CGRect(x: s.minX + 7, y: s.midY - 8, width: 16, height: 16)
        erase.frame = CGRect(x: s.maxX - 22, y: s.midY - 8, width: 16, height: 16)
        // The field at its own height, centred in the shape, so its text sits on the shape's middle.
        let h = ceil(field.intrinsicContentSize.height), x = magnifier.frame.maxX + 4
        field.frame = CGRect(x: x, y: (s.midY - h / 2).rounded(), width: erase.frame.minX - 4 - x, height: h)
    }

    override func draw(_ dirtyRect: NSRect) { WellButton.fillShape(shape, pressed: false, hovered: false) }
}

/// The search field's text field: while typing, macOS edits it in a shared text view that draws its own white
/// background (black in dark mode), which showed as a box inside the grey shape. In a menu macOS turns that background
/// on again after the field takes the keyboard, so it is turned off whenever the field is about to draw, and as it
/// takes the keyboard.
final class PlainField: NSTextField {
    override class var cellClass: AnyClass? { get { PlainFieldCell.self } set {} }

    override func becomeFirstResponder() -> Bool {
        let took = super.becomeFirstResponder()
        clearEditor()
        return took
    }

    override func viewWillDraw() {
        clearEditor()
        super.viewWillDraw()
    }

    /// The editor's background off, if it is on.
    func clearEditor() {
        guard let editor = currentEditor() as? NSTextView, editor.drawsBackground else { return }
        editor.drawsBackground = false
        editor.backgroundColor = .clear
    }
}

final class PlainFieldCell: NSTextFieldCell {
    override func setUpFieldEditorAttributes(_ textObj: NSText) -> NSText {
        let editor = super.setUpFieldEditorAttributes(textObj)
        editor.drawsBackground = false
        editor.backgroundColor = .clear
        return editor
    }
}

/// Clear All: a button drawn as the search field's shape is, its words in the menu's font. It darkens a little under the
/// pointer and a little more while pressed; with nothing to clear it rests, its words dimmed.
final class WellButton: NSButton {
    private var hovered = false { didSet { if hovered != oldValue { needsDisplay = true } } }
    private var area: NSTrackingArea?

    convenience init(title: String) {
        self.init(frame: .zero)
        self.title = title
        isBordered = false
        setButtonType(.momentaryChange)
        font = .menuFont(ofSize: 13)
        setAccessibilityLabel(title)
    }

    /// The words and 10 pt either side.
    var fittingWidth: CGFloat {
        ceil((title as NSString).size(withAttributes: [.font: font ?? .menuFont(ofSize: 13)]).width) + 20
    }

    override var isEnabled: Bool { didSet { needsDisplay = true } }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let area { removeTrackingArea(area) }
        let a = NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self)
        addTrackingArea(a)
        area = a
    }
    override func mouseEntered(with event: NSEvent) { hovered = true }
    override func mouseExited(with event: NSEvent) { hovered = false }
    func resetHover() { hovered = false }

    override func draw(_ dirtyRect: NSRect) {
        Self.fillShape(bounds, pressed: isHighlighted && isEnabled, hovered: hovered && isEnabled)
        let ink: NSColor = isEnabled ? .labelColor : .tertiaryLabelColor
        let s = title as NSString, attrs: [NSAttributedString.Key: Any] = [.font: font ?? .menuFont(ofSize: 13), .foregroundColor: ink]
        let size = s.size(withAttributes: attrs)
        s.draw(at: CGPoint(x: (bounds.width - size.width) / 2, y: (bounds.height - size.height) / 2), withAttributes: attrs)
    }

    /// The quiet filled shape the search field and Clear All share (an outline too with Increase Contrast).
    static func fillShape(_ rect: CGRect, pressed: Bool, hovered: Bool) {
        let r = SearchWell.radius, path = NSBezierPath(roundedRect: rect, xRadius: r, yRadius: r)
        if #available(macOS 14, *) {
            (pressed ? NSColor.systemFill : hovered ? NSColor.secondarySystemFill : NSColor.tertiarySystemFill).setFill()
        } else {
            NSColor.labelColor.withAlphaComponent(pressed ? 0.2 : hovered ? 0.14 : 0.08).setFill()
        }
        path.fill()
        if NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast {
            let line = NSBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), xRadius: r - 0.5, yRadius: r - 0.5)
            line.lineWidth = 1
            NSColor.separatorColor.setStroke()
            line.stroke()
        }
    }
}
