#if DEBUG
// Self-tests: built into debug builds only (Tests/test.sh); the shipped app leaves them out.
import AppKit
import CoreImage
import SwiftUI

/// `--selftest phone-sync`: Sync with iPhone without the real clipboard, Bluetooth, network, iCloud or preferences
/// (in-memory settings, a private pasteboard, a stand-in for the iPhone, temporary folders).
enum PhoneSyncTests {
    static func run() -> String {
        var failures: [String] = [], checks = 0
        func check(_ ok: Bool, _ what: String) { checks += 1; if !ok { failures.append(what) } }
        let savedDefaults = Settings.defaults, savedPresent = PhoneSync.present, watched = Sync.watchNet
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("YummyOrange phone-sync \(UUID().uuidString)", isDirectory: true)
        defer {
            Settings.defaults = savedDefaults; PhoneSync.present = savedPresent; Sync.watchNet = watched
            try? FileManager.default.removeItem(at: tmp)
        }
        Settings.defaults = SelfTestDefaults.scratch(["resultsDestination": ResultsDestination.clothesline.rawValue])
        Sync.watchNet = false

        offAndOn(check, tmp)
        arrivals(check, tmp)
        history(check, tmp)
        menu(check, tmp)
        offer(check)
        pairCode(check)

        return failures.isEmpty ? "PASS phone-sync: \(checks) checks (off by default, engine on and off, arrivals, history, menu, offer, pair code)"
                                : "FAIL phone-sync:\n  " + failures.joined(separator: "\n  ")
    }

    /// The pair code: four characters both devices make the same way from the key, none that reads like another.
    /// NAHU and KCJN were worked out separately (SHA-256 of "yummyorange pair code" + the key, first four bytes).
    private static func pairCode(_ check: (Bool, String) -> Void) {
        let a = Data(repeating: 7, count: 32), b = Data(repeating: 8, count: 32), code = Pairing.code(for: a)
        check(code.count == 4 && code.allSatisfy { "ACDEFHJKMNPRTUVWXY3479".contains($0) }, "the pair code is four plain characters")
        check(code == "NAHU" && Pairing.code(for: b) == "KCJN", "the pair code is made the way the iPhone makes it")
    }

    /// A Sync like the Mac's, on a private pasteboard, with nothing nearby and no iCloud.
    private static func engine(_ folder: URL, _ board: NSPasteboard) -> Sync {
        Sync(me: "Mac", board: MacBoard(board), near: Near(), cloud: nil, defaults: SelfTestDefaults.scratch(),
             folder: folder.appendingPathComponent("Copies", isDirectory: true))
    }

    private static func wait(_ seconds: Double, until done: () -> Bool) {
        let end = Date().addingTimeInterval(seconds)
        while !done(), Date() < end { RunLoop.current.run(until: Date().addingTimeInterval(0.02)) }
    }

    // MARK: Off until turned on

    private static func offAndOn(_ check: (Bool, String) -> Void, _ tmp: URL) {
        check(!Settings.syncWithIPhone, "Sync with iPhone is off by default")
        check(!Settings.iPhoneOfferAnswered, "the Clothesline hasn't asked by default")
        let phone = PhoneSync(), board = NSPasteboard.withUniqueName()
        defer { board.releaseGlobally() }
        var made = 0
        phone.engine = { made += 1; return engine(tmp.appendingPathComponent("onoff"), board) }
        phone.history = PhoneHistory(folder: tmp.appendingPathComponent("onoff-history"))
        phone.follow()
        check(made == 0 && phone.sync == nil, "off: no engine is made (no clipboard reads, Bluetooth or network)")
        check(phone.status == "Off", "off: the status says Off")

        Settings.syncWithIPhone = true
        phone.follow()
        check(made == 1 && phone.sync?.on == true, "turned on: the engine is made and runs")
        check(!Pairing.useCloud, "a test engine never touches iCloud")
        check(phone.status == "Looking…", "on, with no iPhone: Looking…")
        check(phone.why?.text.contains("can’t use iCloud") == true, "on without iCloud: Settings › iPhone says it can't pair, not \"open the iPhone app\"")
        phone.follow()
        check(made == 1, "following again makes no second engine")

        Settings.syncWithIPhone = false
        phone.follow()
        check(phone.sync?.on == false, "turned off: the engine stops")
        Settings.syncWithIPhone = true
        phone.follow()
        check(made == 1 && phone.sync?.on == true, "turned on again: the same engine runs again")
        Settings.syncWithIPhone = false
        phone.follow()
    }

    // MARK: Copies from the iPhone

    private static func arrivals(_ check: (Bool, String) -> Void, _ tmp: URL) {
        let phone = PhoneSync(), board = NSPasteboard.withUniqueName()
        defer { board.releaseGlobally() }
        var presented: [[URL]] = []
        PhoneSync.present = { presented.append($0) }
        phone.history = PhoneHistory(folder: tmp.appendingPathComponent("arrivals-history"))
        phone.engine = { engine(tmp.appendingPathComponent("arrivals"), board) }
        Settings.syncWithIPhone = true
        phone.follow()
        defer { Settings.syncWithIPhone = false; phone.follow() }
        guard let sync = phone.sync else { return check(false, "the engine for arrivals") }

        // Text: on the clipboard and in the history, never on the Clothesline.
        let words = "Meet at the north gate at 7:30."
        let text = Copy(origin: "iPhone", date: Date(), pieces: [Piece(type: "public.utf8-plain-text", data: Data(words.utf8))])
        check(sync.arrived(text, Data(words.utf8), .wifi) == .taken, "a text from the iPhone is taken")
        check(board.string(forType: .string) == words, "the text is on this Mac's clipboard")
        wait(5) { phone.history.has(text.id) && !phone.history.items.isEmpty }
        check(phone.history.items.first?.text == words && phone.history.items.first?.fromIPhone == true, "the text is kept, from the iPhone")
        check(presented.isEmpty, "copied text doesn't hang on the Clothesline")

        // A photo: on the clipboard, kept as a file, and put on the line quietly.
        guard let png = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 8, pixelsHigh: 8, bitsPerSample: 8, samplesPerPixel: 4,
                                         hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)?
            .representation(using: .png, properties: [:]) else { return check(false, "a test picture") }
        let photo = Copy(origin: "iPhone", date: Date().addingTimeInterval(1), pieces: [Piece(type: "public.png", name: "IMG_0001.png", data: png)])
        check(sync.arrived(photo, png, .wifi) == .taken, "a photo from the iPhone is taken")
        check(board.data(forType: .png) == png, "the photo is on this Mac's clipboard")
        wait(5) { presented.count == 1 }
        let shown = presented.first ?? []
        check(shown.count == 1 && shown.first?.lastPathComponent == "IMG_0001.png", "the photo goes where new files go, under its own name")
        check(shown.first.map { $0.path.hasPrefix(phone.history.folder.path) } == true, "from the history's folder, which outlives Sync's day-old copies")
        check(shown.first.flatMap { try? Data(contentsOf: $0) } == png, "the kept file is the photo")
        check(phone.history.items.first?.kind == "Photo", "newest first: the photo")

        // Older than what is on the clipboard: kept, not shown.
        let late = Copy(origin: "iPhone", date: Date().addingTimeInterval(-60), pieces: [Piece(type: "public.png", name: "Old.png", data: png)])
        _ = sync.arrived(late, png, .icloud)
        wait(2) { phone.history.has(late.id) && phone.history.items.contains { $0.id == late.id } }
        check(phone.history.items.contains { $0.id == late.id }, "an older copy is kept")
        check(presented.count == 1, "an older copy doesn't hang")
        check(board.data(forType: .png) == png && phone.history.items.first?.id == photo.id, "the older copy doesn't replace the clipboard or the newest row")

        if let item = phone.history.items.first(where: { $0.id == text.id }) {
            check(PhoneMenu.title(item) == words, "a text's row is its first line")
        }
    }

    // MARK: History

    private static func history(_ check: (Bool, String) -> Void, _ tmp: URL) {
        let h = PhoneHistory(folder: tmp.appendingPathComponent("history"))
        PhoneSamples.fill(h)
        check(h.items.count == 4, "four sample copies are kept")
        check(h.search("invoice").map(\.name) == ["Invoice-114.pdf"], "search finds a file by name")
        check(h.search("NORTH gate").count == 1, "search finds words in a text, any case")
        check(h.search("img heic").count == 1, "every word must match")
        check(h.search("").count == 4, "no words: everything")
        check(h.search("zebra").isEmpty, "nothing matches: nothing")
        let again = PhoneHistory(folder: h.folder)
        check(again.items == h.items, "the list survives a restart")
        if let pdf = h.items.first(where: { $0.kind == "File" }) {
            check(h.urls(pdf).count == 1, "a kept file is found")
            try? FileManager.default.removeItem(at: h.urls(pdf)[0])
            check(h.urls(pdf).isEmpty, "a file moved away is no longer offered")
        }
        // The newest 200, for 30 days.
        let old = PhoneHistory.Item(id: UUID(), fromIPhone: true, date: Date().addingTimeInterval(-31 * 86400), kind: "Text", text: "old", size: 3)
        h.record(old)
        check(!h.items.contains { $0.id == old.id }, "a copy over 30 days old goes")
        for n in 0..<205 { h.record(.init(id: UUID(), fromIPhone: n % 2 == 0, date: Date().addingTimeInterval(Double(-n)), kind: "Text", text: "\(n)", size: 1)) }
        check(h.items.count == PhoneHistory.most, "at most 200 are kept")
        check(h.items.first?.text == "0", "the newest stay")
        var excluded = (try? h.folder.resourceValues(forKeys: [.isExcludedFromBackupKey]))?.isExcludedFromBackup
        if excluded == nil { excluded = false }
        check(excluded == true, "the history stays out of Time Machine")
    }

    // MARK: The menu

    private static func menu(_ check: (Bool, String) -> Void, _ tmp: URL) {
        let phone = PhoneSync.shared, savedHistory = phone.history
        defer { phone.history = savedHistory; phone.stand = nil; Settings.syncWithIPhone = false }

        Settings.syncWithIPhone = false
        let off = AppDelegate.makeMenu(target: nil)
        check(off.item(withTag: PhoneMenu.rowTag)?.isHidden == true && off.item(withTag: PhoneMenu.separatorTag)?.isHidden == true,
              "off: the iPhone row and its line are hidden, so the menu is as it was")

        Settings.syncWithIPhone = true
        phone.stand = ("iPhone 17 Pro Max", "Wi-Fi", true)
        phone.history = PhoneHistory(folder: tmp.appendingPathComponent("menu-history"))
        PhoneSamples.fill(phone.history)
        let on = AppDelegate.makeMenu(target: nil)
        guard let row = on.item(withTag: PhoneMenu.rowTag), let list = row.submenu else { return check(false, "the iPhone row") }
        check(!row.isHidden && on.items.first { !$0.isHidden } === row, "on: the iPhone row heads the menu")
        check(row.title == "iPhone 17 Pro Max", "the row is named after the iPhone")
        list.delegate?.menuNeedsUpdate?(list)
        check(list.items.first?.view is SearchWell, "the list starts with the search field (no line about how it is linked)")
        check(!list.items.contains { $0.title.contains("In Sync") || $0.title.contains("Wi-Fi") }, "nothing says how the iPhone is linked")
        let rows = list.items.dropFirst()
        check(rows.count == 4 && rows.allSatisfy { $0.view is PhoneMenuRow && $0.submenu == nil },
              "then the four copies, each a row that drags out, with no submenu")
        check(rows.first?.title.hasPrefix("Meet at the north gate") == true && rows.first?.title.hasSuffix("…") == true,
              "newest first, a long text shortened")
        if #available(macOS 14.4, *) { check(rows.first?.subtitle?.hasPrefix("From iPhone · ") == true, "a row says where it came from") }

        func id(_ item: NSMenuItem?) -> UUID? { item?.representedObject as? UUID }
        if let pdfRow = rows.first(where: { $0.title == "Invoice-114.pdf" }), let pdf = id(pdfRow) {
            let titles = PhoneMenu.shared.optionItems(pdf).map(\.title)
            check(titles == ["Open", "Copy", "Show in Finder"], "a file's options: Open, Copy, Show in Finder, nothing more")
            (pdfRow.view as? PhoneMenuRow)?.rightClick()
            let at = list.index(of: pdfRow)
            check(list.items.dropFirst(at + 1).prefix(titles.count).map(\.title) == titles && list.items[at + 1].indentationLevel == 1,
                  "a right-click shows them under its row, indented, in the open list")
            (pdfRow.view as? PhoneMenuRow)?.rightClick()
            check(list.items.allSatisfy { $0.tag != PhoneMenu.optionTag }, "a second right-click hides them")
        } else { check(false, "the PDF's row") }
        if let text = id(rows.first) {
            check(PhoneMenu.shared.optionItems(text).map(\.title) == ["Copy"], "a text's options: Copy")
        } else { check(false, "the text's row") }

        PhoneMenu.shared.search("invoice", in: list)
        check(list.items.dropFirst().map(\.title) == ["Invoice-114.pdf"], "searching narrows the list")
        PhoneMenu.shared.search("zebra", in: list)
        check(list.items.last?.title == "No Results", "no match says so")
        PhoneMenu.shared.search("", in: list)
        check(list.items.count == 5, "clearing the search brings everything back")

        // Sync says "changed" every few seconds while its links are busy: an open list that would show the same stays as
        // it is (rebuilding it threw away the highlight under the pointer, 21 Dec 2026).
        list.delegate?.menuWillOpen?(list)
        let before = list.items
        NotificationCenter.default.post(name: PhoneSync.changed, object: nil)
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))   // the notice reaches the menu on the main queue
        check(list.items.count == before.count && zip(list.items, before).allSatisfy { $0 === $1 },
              "a change notice that changes nothing leaves the open list's rows as they are")

        // The pointer lights a row itself, the moment it enters; the others go dark.
        let views = list.items.compactMap { $0.view as? PhoneMenuRow }
        if views.count >= 2 {
            views[1].mouseEntered(with: NSEvent())
            check(views[1].highlighted && !views[0].highlighted, "a row lights the moment the pointer enters it")
            views[0].mouseEntered(with: NSEvent())
            check(views[0].highlighted && !views[1].highlighted, "the next row takes the highlight at once")
            views[0].mouseExited(with: NSEvent())
            check(!views.contains { $0.highlighted }, "leaving the rows leaves none lit")
        }

        // A very long file name is shortened, not given the width.
        PhoneSamples.longName(phone.history)
        list.delegate?.menuNeedsUpdate?(list)
        let long = list.items.first { ($0.view as? PhoneMenuRow) != nil && $0.title.count > 60 }
        check(long != nil && (long?.view?.frame.width ?? 999) <= PhoneMenuRow.widest, "a long name doesn't widen the list past \(Int(PhoneMenuRow.widest)) pt")

        // The list opens again after a search: the field's clear button is gone with the words.
        if let well = list.items.first?.view as? SearchWell {
            PhoneMenu.shared.search("pdf", in: list)
            list.delegate?.menuNeedsUpdate?(list)
            well.layoutSubtreeIfNeeded()
            check(well.field.stringValue.isEmpty && well.subviews.contains { ($0 as? NSButton)?.image?.accessibilityDescription == "Clear Search" && $0.isHidden },
                  "reopened, the search is empty and its clear button hidden")
        }

        // A right-click shows the options in place; the next notice that changes nothing leaves the list alone.
        list.delegate?.menuWillOpen?(list)
        if let rowView = list.items.compactMap({ $0.view as? PhoneMenuRow }).first {
            rowView.rightClick()
            let shownNow = list.items
            NotificationCenter.default.post(name: PhoneSync.changed, object: nil)
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
            check(zip(list.items, shownNow).allSatisfy { $0 === $1 } && list.items.count == shownNow.count,
                  "after a right-click, a change notice that changes nothing still leaves the rows as they are")
            rowView.rightClick()
        }

        // Clear All, beside the search field.
        if let well = list.items.first?.view as? SearchWell {
            well.setFrameSize(CGSize(width: 380, height: SearchWell.height)); well.layoutSubtreeIfNeeded()
            check(well.clear.title == "Clear All" && well.clear.isEnabled, "Clear All sits in the search row")
            check(well.clear.frame.minX > well.field.frame.maxX && abs(well.clear.frame.midY - well.shape.midY) <= 1
                  && well.clear.frame.maxX == 380 - SearchWell.inset, "to the right of the field, at the rows' edge, centred with it")
        }
        let files = phone.history.items.flatMap { phone.history.urls($0) }
        // A file still on the Clothesline (or a shelf) stays: its card points at it where it is.
        let onLine = phone.history.items.first { !phone.history.urls($0).isEmpty }.flatMap { phone.history.urls($0).first }
        let savedHeld = PhoneMenu.held
        PhoneMenu.held = { Set([onLine?.standardizedFileURL.path].compactMap { $0 }) }
        defer { PhoneMenu.held = savedHeld }
        let keptIDs = phone.history.items.map(\.id)
        PhoneMenu.shared.clearConfirmed()
        check(keptIDs.allSatisfy { phone.history.has($0) } && phone.history.items.isEmpty,
              "a cleared copy that finishes again later (waiting, then arrived) doesn't come back")
        check(phone.history.items.isEmpty && list.items.last?.title == "Nothing Copied Yet", "Clear All empties the list")
        check((list.items.first?.view as? SearchWell)?.clear.isEnabled == false, "with nothing left, Clear All rests")
        let deadline = Date().addingTimeInterval(3)
        while files.contains(where: { FileManager.default.fileExists(atPath: $0.path) }), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        let others = files.filter { $0 != onLine }
        check(!others.isEmpty && !others.contains { FileManager.default.fileExists(atPath: $0.path) }, "and deletes its files")
        check(onLine.map { FileManager.default.fileExists(atPath: $0.path) } == true, "except a file still on the Clothesline or a shelf")
        list.delegate?.menuDidClose?(list)

        phone.history = PhoneHistory(folder: tmp.appendingPathComponent("empty-history"))
        list.delegate?.menuNeedsUpdate?(list)
        check(list.items.last?.title == "Nothing Copied Yet", "an empty list says so")
        phone.stand = ("iPhone", "Looking…", false)
        list.delegate?.menuNeedsUpdate?(list)
        check(list.items.first?.view is SearchWell && !list.items.contains { $0.title.hasPrefix("Looking for") },
              "not linked: still the search field first, and no line about looking")
        if let well = list.items.first?.view as? SearchWell {
            well.setFrameSize(CGSize(width: 400, height: SearchWell.height)); well.layoutSubtreeIfNeeded()
            check(well.autoresizingMask.contains(.width), "the search field's row takes the list's full width")
            check(well.shape.minX == 5 && well.shape.maxX == well.buttonShape.minX - SearchWell.gap && well.shape.height == 28
                  && well.buttonShape.maxX == 395, "its shapes line up with the rows' highlight, 5 pt in on both sides, 28 pt tall")
            check(well.field.frame.minX >= well.shape.minX && well.field.frame.maxX <= well.shape.maxX
                  && abs(well.field.frame.midY - well.shape.midY) <= 1, "the field sits inside the shape, centred")
            check(!well.field.isBezeled && !well.field.isBordered && !well.field.drawsBackground,
                  "no bezel line around the field, and no background of its own (it came out as a black bar on other Macs)")
            let editor = NSTextView()
            check(well.field.cell?.setUpFieldEditorAttributes(editor).drawsBackground == false,
                  "while typing, its editor draws no background either (a white box showed inside the grey shape)")
            // In a menu macOS turns the editor's background on again after the field takes the keyboard.
            let window = NSWindow(contentRect: well.frame, styleMask: [.borderless], backing: .buffered, defer: false)
            let host = NSView(frame: well.frame); window.contentView = host
            let parent = well.superview; host.addSubview(well)
            window.makeFirstResponder(well.field)
            (well.field.currentEditor() as? NSTextView)?.drawsBackground = true
            well.field.viewWillDraw()
            check((well.field.currentEditor() as? NSTextView)?.drawsBackground == false,
                  "turned back on while typing, the editor's background is off again before it draws")
            window.makeFirstResponder(nil)
            well.removeFromSuperview(); if let parent { parent.addSubview(well) }
        }
    }

    // MARK: The one question, and Settings

    private static func offer(_ check: (Bool, String) -> Void) {
        Settings.syncWithIPhone = false; Settings.iPhoneOfferAnswered = false
        PhoneOffer.answer(false)
        check(Settings.iPhoneOfferAnswered && !Settings.syncWithIPhone, "Not Now: never asked again, sync stays off")
        Settings.iPhoneOfferAnswered = false
        PhoneOffer.answer(true)
        check(Settings.iPhoneOfferAnswered && Settings.syncWithIPhone, "Turn On: sync is on and it never asks again")
        Settings.syncWithIPhone = false; Settings.iPhoneOfferAnswered = false
        SettingsModel.shared.syncWithIPhone.wrappedValue = true
        check(Settings.syncWithIPhone && Settings.iPhoneOfferAnswered, "turned on in Settings: the Clothesline never asks")
        Settings.syncWithIPhone = false

        check(SettingsSection.iphone.title == "iPhone" && NSImage(systemSymbolName: SettingsSection.iphone.symbol, accessibilityDescription: nil) != nil,
              "Settings has an iPhone tab with its symbol")
        check(SettingsSection.allCases.map(\.title) == ["General", "Wheels", "Look", "iPhone", "About"], "iPhone sits between Look and About")

        // The App Store code reads back as the App Store address.
        if let image = QRCode.image(PhoneSettingsPane.appStore), let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
            let big = CIImage(cgImage: cg).transformed(by: CGAffineTransform(scaleX: 8, y: 8))
            let found = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: nil)?.features(in: big)
                .compactMap { ($0 as? CIQRCodeFeature)?.messageString }
            check(found == [PhoneSettingsPane.appStore.absoluteString], "the QR code opens YummyOrange's App Store page")
        } else { check(false, "the QR code is drawn") }

        // Turn On's white words on YummyOrange's colour read at 4.5:1 or better.
        func luminance(_ c: NSColor) -> Double {
            guard let s = c.usingColorSpace(.sRGB) else { return 0 }
            func lin(_ v: CGFloat) -> Double { let v = Double(v); return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
            return 0.2126 * lin(s.redComponent) + 0.7152 * lin(s.greenComponent) + 0.0722 * lin(s.blueComponent)
        }
        let ratio = 1.05 / (luminance(OfferCard.OfferButton.fill) + 0.05)
        check(ratio >= 4.5, String(format: "Turn On's words are readable (%.2f:1)", ratio))

        // The two pins sit evenly either side of the card's middle, where the line's sag was measured.
        let state = OfferState(); state.out = true
        let host = NSHostingView(rootView: OfferCard(state: state, answer: { _ in }))
        host.frame = CGRect(origin: .zero, size: OfferCard.size)
        host.layoutSubtreeIfNeeded()
        func pins(in v: NSView) -> [NSView] { (v is OfferCard.Pin.PinView ? [v] : []) + v.subviews.flatMap(pins) }
        let mids = pins(in: host).map { $0.convert($0.bounds, to: host).midX - OfferCard.size.width / 2 }.sorted()
        check(mids.count == 2 && mids.allSatisfy { abs(abs($0) - OfferCard.pinSpread) < 0.5 } && pins(in: host).allSatisfy { $0.bounds.width == OfferCard.Pin.size.width },
              "the pins hang \(Int(OfferCard.pinSpread)) pt either side of the card's middle (\(mids.map { Int($0.rounded()) }))")
    }
}
#endif
