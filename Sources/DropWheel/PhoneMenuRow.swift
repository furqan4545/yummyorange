import AppKit

/// One copy in the menu's iPhone list, as a row that is dragged out. A menu's own rows can't be dragged, so this view
/// draws the row the way macOS draws its two-line rows (measured on macOS 27: 36 pt tall, the system's highlight inset 5 pt,
/// a 28 pt picture 15 pt in, a 13 pt name from 50.5 pt, where it went in 11 pt under it). No submenu (the user, 4 Dec 2026:
/// "I want to just drag it out"; tried again 5 Dec: with a submenu macOS hands the pulls to the wrong row and nothing
/// drags): pressed and pulled a few points, it drags its files (or its words) onto the desktop, a Finder window or any app,
/// always as a copy so the list keeps its own; a click opens it (a text is copied); a right-click (or Control-click) shows
/// the rest under the row, inside the list: Open, Quick Look, Copy, Show in Finder, Share…. Not a menu of its own: macOS
/// 27 opens no menu on top of an open one, and closing the list to show one lost the user's place.
final class PhoneMenuRow: NSView, NSDraggingSource {
    static let height: CGFloat = 36
    private static let inset: CGFloat = 5, radius: CGFloat = 6, pictureX: CGFloat = 15, side: CGFloat = 28, textX: CGFloat = 50.5
    private static let titleBaseline: CGFloat = 15.75, detailBaseline: CGFloat = 29.5
    private static let titleFont = NSFont.menuFont(ofSize: 13), detailFont = NSFont.menuFont(ofSize: 11)
    /// Past this many points with the button down, it's a drag (less is a click).
    private static let threshold: CGFloat = 4
    /// The widest a row asks the list to be. A longer name is shortened with "…" (a file's in the middle, so its
    /// extension shows) instead of widening the list: a long file name once made it nearly as wide as the screen.
    static let widest: CGFloat = 380

    let id: UUID
    private let title: String, detail: String, isFile: Bool
    /// What a drag carries: the copy's files as they are kept, or its words.
    private let payload: () -> (urls: [URL], text: String?)
    /// A click: open it (or copy a text). The menu closes after, as after any choice.
    var click: () -> Void = {}
    /// A right-click: the list shows Open, Quick Look, Copy, Show in Finder, Share… under the row (again: hides them).
    var rightClick: () -> Void = {}
    var image: NSImage? { didSet { content.needsDisplay = true } }
    private(set) var highlighted = false {
        didSet { guard highlighted != oldValue else { return }; selection.isHidden = !highlighted; content.needsDisplay = true }
    }
    private let selection = NSVisualEffectView(), content = Content()
    private var downAt: NSPoint?, dragging = false, area: NSTrackingArea?

    init(id: UUID, title: String, detail: String, image: NSImage?, isFile: Bool, payload: @escaping () -> (urls: [URL], text: String?)) {
        self.id = id; self.title = title; self.detail = detail; self.image = image; self.isFile = isFile; self.payload = payload
        let width = min(Self.widest, Self.textX + max(Self.width(title, Self.titleFont), Self.width(detail, Self.detailFont)) + 24)
        super.init(frame: CGRect(x: 0, y: 0, width: ceil(width), height: Self.height))
        autoresizingMask = [.width]
        // The menu's own selection: the accent colour, emphasized, as on every other row.
        selection.material = .selection
        selection.isEmphasized = true
        selection.state = .active
        selection.maskImage = Self.rounded
        selection.isHidden = true
        selection.frame = bounds.insetBy(dx: Self.inset, dy: 0)
        selection.autoresizingMask = [.width, .height]
        addSubview(selection)
        content.row = self
        content.frame = bounds
        content.autoresizingMask = [.width, .height]
        addSubview(content)
        setAccessibilityElement(true)
        setAccessibilityRole(.menuItem)
        setAccessibilityLabel("\(title), \(detail)")
    }

    required init?(coder: NSCoder) { fatalError() }

    private static func width(_ s: String, _ font: NSFont) -> CGFloat { ceil((s as NSString).size(withAttributes: [.font: font]).width) }

    private static let rounded: NSImage = {
        let r = radius, image = NSImage(size: CGSize(width: r * 2 + 1, height: r * 2 + 1), flipped: false) { rect in
            NSColor.black.setFill(); NSBezierPath(roundedRect: rect, xRadius: r, yRadius: r).fill(); return true
        }
        image.capInsets = NSEdgeInsets(top: r, left: r, bottom: r, right: r)
        image.resizingMode = .stretch
        return image
    }()

    // MARK: Highlight

    override func draw(_ dirtyRect: NSRect) {}

    /// Told by the list (NSMenuDelegate willHighlight) as the arrow keys move, and by the row itself as the pointer comes.
    func setHighlighted(_ on: Bool) { highlighted = on }

    /// The pointer lights the row the moment it enters, by the row's own tracking area: nothing waits for the menu's
    /// own highlight to catch up. The rows beside it go dark.
    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let area { removeTrackingArea(area) }
        let a = NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self)
        addTrackingArea(a)
        area = a
    }

    override func mouseEntered(with event: NSEvent) {
        guard let menu = enclosingMenuItem?.menu else { return setHighlighted(true) }
        for i in menu.items { (i.view as? PhoneMenuRow)?.setHighlighted(i.view === self) }
    }

    override func mouseExited(with event: NSEvent) { setHighlighted(false) }

    // MARK: Drawing

    fileprivate func drawContent(_ b: NSRect) {
        let on = highlighted
        if let image {
            image.draw(in: CGRect(x: Self.pictureX, y: (b.height - Self.side) / 2, width: Self.side, height: Self.side),
                       from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        }
        let ink: NSColor = on ? .selectedMenuItemTextColor : .labelColor
        let dim: NSColor = on ? .selectedMenuItemTextColor : .secondaryLabelColor
        let room = b.width - Self.textX - 16
        func line(_ s: String, _ font: NSFont, _ color: NSColor, _ baseline: CGFloat) {
            let p = NSMutableParagraphStyle(); p.lineBreakMode = isFile && font == Self.titleFont ? .byTruncatingMiddle : .byTruncatingTail
            // No line-fragment option: the rect's origin is the baseline of the line.
            (s as NSString).draw(with: CGRect(x: Self.textX, y: baseline, width: room, height: font.pointSize * 1.4), options: [.truncatesLastVisibleLine],
                                 attributes: [.font: font, .foregroundColor: color, .paragraphStyle: p])
        }
        line(title, Self.titleFont, ink, Self.titleBaseline)
        line(detail, Self.detailFont, dim, Self.detailBaseline)
    }

    /// Draws above the selection; never takes the mouse (the row does).
    private final class Content: NSView {
        weak var row: PhoneMenuRow?
        override var isFlipped: Bool { true }
        override var allowsVibrancy: Bool { !(row?.highlighted ?? false) }
        override func draw(_ dirtyRect: NSRect) { row?.drawContent(bounds) }
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }

    override func hitTest(_ point: NSPoint) -> NSView? { frame.contains(point) ? self : nil }

    // MARK: Dragging out

    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.control) { return rightClick() }
        downAt = event.locationInWindow
    }
    override func mouseUp(with event: NSEvent) {
        guard downAt != nil, !dragging else { return }
        downAt = nil
        closeMenu()
        click()
    }
    override func rightMouseDown(with event: NSEvent) { rightClick() }
    /// Never a choice: the list stays open with the options showing.
    override func rightMouseUp(with event: NSEvent) {}
    /// VoiceOver's Show Menu (VO-Shift-M) does what a right-click does.
    override func accessibilityPerformShowMenu() -> Bool { rightClick(); return true }

    private func closeMenu() {
        var menu = enclosingMenuItem?.menu
        while let up = menu?.supermenu { menu = up }
        menu?.cancelTracking()
    }

    override func mouseDragged(with event: NSEvent) {
        guard let a = downAt, !dragging else { return }
        let p = event.locationInWindow
        guard hypot(p.x - a.x, p.y - a.y) >= Self.threshold else { return }
        downAt = nil
        let (urls, text) = payload()
        // The file comes away under the pointer, wherever on the row it was pressed (not from the picture at the row's start).
        let grab = convert(a, from: nil)
        let start = CGRect(x: grab.x - Self.side / 2, y: grab.y - Self.side / 2, width: Self.side, height: Self.side)
        var items: [NSDraggingItem] = []
        if !urls.isEmpty {
            items = urls.enumerated().map { n, url in
                let item = NSDraggingItem(pasteboardWriter: url as NSURL)
                // The first one shows the row's picture; a few more show Finder's icon; the rest travel along unseen.
                let picture = n == 0 ? image : n < 6 ? NSWorkspace.shared.icon(forFile: url.path) : nil
                item.setDraggingFrame(start, contents: picture)
                return item
            }
        } else if let text, !text.isEmpty {
            let board = NSPasteboardItem()
            board.setString(text, forType: .string)
            if let url = URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines)), url.scheme?.hasPrefix("http") == true {
                board.setString(url.absoluteString, forType: .URL)
            }
            let item = NSDraggingItem(pasteboardWriter: board)
            item.setDraggingFrame(start, contents: image)
            items = [item]
        }
        guard !items.isEmpty else { return }
        dragging = true
        let session = beginDraggingSession(with: items, event: event, source: self)
        session.animatesToStartingPositionsOnCancelOrFail = true
        session.draggingFormation = items.count > 1 ? .pile : .none
    }

    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        // A copy, never a move: the file stays in the list (and Finder on the same disk would otherwise move it).
        .copy
    }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        dragging = false
        // Dropped somewhere: the menu's job is done, it closes as after any choice. Let go nowhere: it stays open.
        if operation != [] { closeMenu() }
    }
}
