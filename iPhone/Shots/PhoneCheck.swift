import XCTest

/// On the person's own iPhone, at their word (5 Dec 2026): everything end to end, through iOS's own questions and the Settings
/// app, a screenshot at every step. Each test expects YummyOrange freshly installed (`devicectl device uninstall app` first, so
/// iOS has never asked it about paste). A runner on a real iPhone can't write to the clipboard, so a test asks the Mac for a copy
/// "in another app" by printing `PHONECHECK COPY <text>`: phonetest.sh sees the line and puts the text on the iPhone's clipboard
/// with `devicectl device pasteboard copy` (iOS treats that as another app's copy). One at a time: -only-testing:Shots/PhoneCheck/<test>.
final class PhoneCheck: XCTestCase {
    let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
    let board = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    var step = 0
    override func setUp() { continueAfterFailure = false }

    private func shot(_ name: String) {
        step += 1
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = String(format: "%02d-%@", step, name); a.lifetime = .keepAlways; add(a)
    }
    private func note(_ text: String) { print("PHONECHECK \(text)"); let a = XCTAttachment(string: text); a.name = "note"; a.lifetime = .keepAlways; add(a) }
    /// iOS's own questions when sync starts: the local network and Bluetooth.
    private func systemAlerts(for seconds: Double = 6) {
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            var tapped = false
            for b in ["Allow", "OK"] where board.buttons[b].exists { shot("ios asks"); board.buttons[b].tap(); tapped = true; Thread.sleep(forTimeInterval: 1) }
            if !tapped { Thread.sleep(forTimeInterval: 0.5) }
        }
    }
    private func tap(_ e: XCUIElement, _ what: String, timeout: Double = 8) {
        XCTAssert(e.waitForExistence(timeout: timeout), "\(what) not found"); e.tap()
    }
    private func row(_ label: String) -> XCUIElement {
        settings.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", label)).firstMatch
    }
    private func label(_ app: XCUIApplication, _ format: String, _ text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: format, text)).firstMatch
    }
    /// The chat's bubble for a text ("From iPhone, …").
    private func bubble(_ app: XCUIApplication, _ text: String) -> XCUIElement { label(app, "label CONTAINS %@", text) }
    /// In Settings on this app's page: Paste from Other Apps › Allow.
    private func allowInSettings() {
        XCTAssert(settings.wait(for: .runningForeground, timeout: 10), "Settings didn't open")
        Thread.sleep(forTimeInterval: 1.5); shot("settings opens")
        let paste = row("Paste from Other Apps")
        // iOS sometimes opens Settings on its Apps list instead of the app's page: then, as a person would, YummyOrange there.
        if !paste.waitForExistence(timeout: 4), settings.navigationBars["Apps"].exists {
            note("SETTINGS OPENED ON THE APPS LIST")
            let search = settings.searchFields.firstMatch
            tap(search, "Search Apps"); search.typeText("YummyOrange"); Thread.sleep(forTimeInterval: 1)
            tap(settings.cells.staticTexts["YummyOrange"].firstMatch, "YummyOrange in Apps"); Thread.sleep(forTimeInterval: 1.5); shot("yummyorange in settings")
        }
        XCTAssert(paste.waitForExistence(timeout: 5), "no Paste from Other Apps row in Settings")
        paste.tap(); Thread.sleep(forTimeInterval: 1); shot("paste choices")
        let allow = settings.cells.staticTexts["Allow"].exists ? settings.cells.staticTexts["Allow"] : settings.staticTexts["Allow"]
        tap(allow, "Allow in Settings"); Thread.sleep(forTimeInterval: 1); shot("allow chosen")
    }
    /// Back to the app, as the "◀ YummyOrange" corner does. Notes whether iOS quit the app when the setting changed.
    private func back(_ app: XCUIApplication) {
        note("app state after changing the setting: \(app.state.rawValue) (1 not running, 3 background)")
        app.activate(); Thread.sleep(forTimeInterval: 2); shot("back in app")
    }
    /// Setup's first two screens, with iOS's local network and Bluetooth questions.
    private func firstScreens(_ app: XCUIApplication) {
        tap(app.buttons["Continue"], "Continue on 1"); Thread.sleep(forTimeInterval: 0.8); shot("setup 2")
        tap(app.buttons["Continue"], "Continue on 2"); systemAlerts()
        XCTAssert(app.staticTexts["Copy this photo"].waitForExistence(timeout: 5), "not on Copy this photo"); Thread.sleep(forTimeInterval: 1); shot("setup 3 copy this photo")
    }
    /// A real copy made in another app: a word copied in Settings' own search field, as a person would (not the Mac's
    /// devicectl copy). `close`: Settings is quit afterwards.
    private func copyInSettings(_ word: String, close: Bool = true) {
        settings.terminate(); settings.launch(); Thread.sleep(forTimeInterval: 1.5)
        let find = settings.searchFields.firstMatch
        tap(find, "Settings search"); find.typeText(word); Thread.sleep(forTimeInterval: 1)
        find.doubleTap(); Thread.sleep(forTimeInterval: 1); shot("word selected in Settings")
        let copy = settings.menuItems["Copy"].exists ? settings.menuItems["Copy"] : settings.buttons["Copy"]
        tap(copy, "Copy in Settings"); Thread.sleep(forTimeInterval: 1)
        if close { settings.terminate() }
    }
    /// Copy this photo's Copy Photo: the photo comes up over setup in Apple's Safari view, with one Copy button under it.
    /// `copy`: Copy is tapped (the view closes by itself once it's copied); otherwise it's closed with nothing copied.
    private func copyPhoto(_ app: XCUIApplication, copy: Bool = true) {
        tap(app.buttons["Copy Photo"], "Copy Photo")
        let button = app.webViews.buttons["Copy"]
        XCTAssert(button.waitForExistence(timeout: 15), "the photo's Copy button didn't come up"); Thread.sleep(forTimeInterval: 1); shot("photo to copy")
        if copy {
            // By place: the view is gone straight after, and a tap on the element itself fails looking for it again.
            let f = button.frame; app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.midX, dy: f.midY)).tap()
        } else {
            let close = app.buttons.matching(NSPredicate(format: "label IN %@ OR identifier IN %@", ["Close", "Done"], ["Close", "Done"])).firstMatch
            if close.waitForExistence(timeout: 3) { close.tap() } else { app.swipeDown(velocity: .fast) }
        }
    }
    /// Setup's paste screen the whole way: Copy this photo (no way past it, and iOS asked nothing before the copy), Copy Photo,
    /// Copy under the photo, inside the app: iOS asks. One more step (no way past it either), Settings › Allow (the row there
    /// at the first visit, the app never closed), back: Copy it once more, the proof copy, no question: Paste allowed, Continue.
    /// `deny`: Don't Allow Paste to iOS's question; One more step comes all the same.
    private func pasteStep(_ app: XCUIApplication, deny: Bool = false) {
        XCTAssert(app.staticTexts["Copy this photo"].waitForExistence(timeout: 5), "no Copy this photo")
        XCTAssert(!app.buttons["Not Now"].exists, "a way past Copy this photo")
        XCTAssert(!board.buttons["Allow Paste"].exists, "iOS asked before anything was copied")
        copyPhoto(app)
        let yes = board.buttons["Allow Paste"]
        XCTAssert(yes.waitForExistence(timeout: 10), "iOS didn't ask about the photo copied in the app")
        note("iOS asks: " + board.alerts.firstMatch.label); shot("ios asks")
        if deny {
            note("iOS's paste question: " + board.alerts.firstMatch.buttons.allElementsBoundByIndex.map(\.label).joined(separator: " | "))
            tap(board.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Don'")).firstMatch, "Don't Allow Paste")
        } else { yes.tap() }
        XCTAssert(app.staticTexts["One more step"].waitForExistence(timeout: 6), "no One more step after iOS asked"); Thread.sleep(forTimeInterval: 0.6); shot("one more step")
        XCTAssert(!app.buttons["Not Now"].exists, "a way past One more step")
        tap(app.buttons["Open Settings"], "Open Settings")
        allowInSettings()
        back(app)
        proof(app)
        tap(app.buttons["Continue"], "Continue after allowed"); Thread.sleep(forTimeInterval: 1); shot("keep it open")
    }
    /// Back from Settings with Allow chosen: Copy it once more (nothing read on the way back, so no question), the proof copy,
    /// no question from iOS: Paste allowed.
    private func proof(_ app: XCUIApplication) {
        XCTAssert(app.staticTexts["Copy it once more"].waitForExistence(timeout: 6), "no Copy it once more after Settings"); shot("copy it once more")
        XCTAssert(!app.staticTexts["Paste allowed"].exists, "Paste allowed before the proof copy")
        XCTAssert(!board.buttons["Allow Paste"].exists, "iOS asked on coming back from Settings")
        copyPhoto(app)
        XCTAssert(app.staticTexts["Paste allowed"].waitForExistence(timeout: 8), "not Paste allowed after the proof copy")
        XCTAssert(!board.buttons["Allow Paste"].exists, "iOS asked about the proof copy after Allow in Settings"); shot("paste allowed")
    }
    /// Something copied in another app: the Mac puts it on this iPhone's clipboard.
    private func copyElsewhere(_ text: String) { note("COPY \(text)") }
    /// Paste allowed: a copy from another app comes into the chat without iOS asking (the app in front).
    private func comesInWithoutAsking(_ app: XCUIApplication, _ text: String, timeout: Double = 75) {
        copyElsewhere(text)
        let end = Date().addingTimeInterval(timeout)
        while Date() < end {
            if board.buttons["Allow Paste"].exists { shot("ios asked again"); XCTFail("iOS asked about paste after it was allowed"); return }
            if bubble(app, text).exists { Thread.sleep(forTimeInterval: 1.5); shot("came in, no question"); return }
            Thread.sleep(forTimeInterval: 0.5)
        }
        shot("never came in"); XCTFail("“\(text)” never showed in the chat")
    }
    /// The same while the app is away with its floating window up: no question from iOS, and it's in the chat on coming back.
    private func comesInWhileAway(_ app: XCUIApplication, _ text: String) {
        XCUIDevice.shared.press(.home); Thread.sleep(forTimeInterval: 3); shot("away, floating window")
        copyElsewhere(text)
        let end = Date().addingTimeInterval(35)
        while Date() < end {
            if board.buttons["Allow Paste"].exists { shot("ios asked while away"); XCTFail("iOS asked about paste while away, after it was allowed"); return }
            Thread.sleep(forTimeInterval: 0.5)
        }
        shot("away, no question"); app.activate(); Thread.sleep(forTimeInterval: 2)
        XCTAssert(bubble(app, text).waitForExistence(timeout: 10), "“\(text)” copied while away never showed in the chat"); shot("copied while away, in the chat")
    }

    /// The Files picker (Apple's, shown over the app; it opens where the last save went, at first On My iPhone): Save there.
    /// A file of that name already there: Replace. `cancel`: swiped away instead (iOS 27's picker has no Cancel button).
    private func saveInPicker(_ app: XCUIApplication, _ what: String, cancel: Bool = false) {
        Thread.sleep(forTimeInterval: 2.5); shot("\(what): files picker")
        if cancel {
            if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }
            else { app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.07)).press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95))) }
            Thread.sleep(forTimeInterval: 1.5); return
        }
        tap(app.buttons["Save"], "picker Save")
        // The note shows for under two seconds: looked for at once, by its exact words (a search of the whole chat is slow).
        let saved = app.staticTexts["Saved to Files"]
        var ok = saved.waitForExistence(timeout: 3)
        if !ok {
            // "Replace Existing Item" (Replace, Keep Both, Stop) comes from the picker's own process, out of the test's reach: Replace by place.
            shot("\(what): already there")
            if board.buttons["Replace"].exists { board.buttons["Replace"].tap() } else { app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.525)).tap() }
            ok = saved.waitForExistence(timeout: 5)
        }
        XCTAssert(ok, "no Saved to Files note after \(what)"); shot("\(what): saved")
        Thread.sleep(forTimeInterval: 2)
    }
    /// Save to Files (7 Dec 2026), on the person's own chat, deleting nothing: a PDF from the Mac by holding it and from its viewer,
    /// a text as a .txt, two files at once from Select (swiped away: nothing saved), and the files in Files › On My iPhone.
    func testSaveToFiles() {
        let pdf = ProcessInfo.processInfo.environment["SAVE_FILE"] ?? "high.live-SEO-Audit-Epoxlab.pdf"
        let other = ProcessInfo.processInfo.environment["SAVE_OTHER"] ?? "high.live-SEO_short.pdf"
        let app = XCUIApplication(); app.launch()
        Thread.sleep(forTimeInterval: 3); shot("chat")
        func file(_ n: String) -> XCUIElement { label(app, "label == %@", "From Mac, \(n)") }
        let b = file(pdf)
        XCTAssert(b.waitForExistence(timeout: 8), "no bubble for \(pdf)")
        // Hold › Save to Files.
        b.press(forDuration: 1.2); Thread.sleep(forTimeInterval: 1); shot("hold menu")
        tap(app.buttons["Save to Files"], "Save to Files in the hold menu")
        saveInPicker(app, "hold")
        // Open it › Save to Files in the viewer's bar.
        b.tap(); Thread.sleep(forTimeInterval: 2.5); shot("pdf open")
        tap(app.buttons["Save to Files"], "Save to Files in the viewer")
        saveInPicker(app, "viewer")
        tap(app.buttons["Close"], "viewer Close"); Thread.sleep(forTimeInterval: 1.5)
        // A text: saved as a .txt.
        let text = label(app, "label BEGINSWITH %@", "From Mac, Host your own Meta Webhook")
        XCTAssert(text.waitForExistence(timeout: 5), "no text bubble"); text.press(forDuration: 1.2); Thread.sleep(forTimeInterval: 1); shot("text hold menu")
        tap(app.buttons["Save to Files"], "Save to Files for a text")
        saveInPicker(app, "text")
        // Select two files › Save to Files › Cancel: nothing saved, no note.
        tap(app.buttons["Select"], "Select"); Thread.sleep(forTimeInterval: 1)
        b.tap(); if file(other).exists { file(other).tap() }; Thread.sleep(forTimeInterval: 0.8); shot("two ticked")
        tap(app.buttons["Save to Files"], "Save to Files in the Select bar")
        saveInPicker(app, "select", cancel: true)
        XCTAssert(!app.staticTexts.matching(NSPredicate(format: "label ENDSWITH 'Saved to Files'")).firstMatch.exists, "a Saved note after Cancel"); shot("cancelled")
        if app.buttons["Done"].exists { app.buttons["Done"].tap() }
        // In Files: On My iPhone › Downloads.
        let files = XCUIApplication(bundleIdentifier: "com.apple.DocumentsApp"); files.activate(); Thread.sleep(forTimeInterval: 2.5); shot("files app")
        func there(_ l: String) -> XCUIElement { files.descendants(matching: .any).matching(NSPredicate(format: "label == %@", l)).firstMatch }
        if !there("On My iPhone").exists, files.buttons["Browse"].exists { files.buttons["Browse"].tap(); Thread.sleep(forTimeInterval: 1.5) }
        while !there("On My iPhone").exists, files.navigationBars.buttons.firstMatch.exists, files.navigationBars.buttons.firstMatch.label != "Select" {
            files.navigationBars.buttons.firstMatch.tap(); Thread.sleep(forTimeInterval: 1)
        }
        if there("On My iPhone").waitForExistence(timeout: 3) { there("On My iPhone").tap(); Thread.sleep(forTimeInterval: 2) }
        shot("files: on my iphone")
        note("in On My iPhone: " + files.cells.allElementsBoundByIndex.prefix(30).map { $0.label }.joined(separator: " | "))
        XCTAssert(files.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'high.live-SEO-Audit-Epoxlab'")).firstMatch.waitForExistence(timeout: 4), "the PDF isn't in On My iPhone")
        app.activate(); Thread.sleep(forTimeInterval: 1.5); shot("back in the app")
    }

    /// What makes iOS put Paste from Other Apps on a fresh app's page (ROW_TEST = none, own or detect).
    func testRow() {
        let t = ProcessInfo.processInfo.environment["ROW_TEST"] ?? "none"
        settings.terminate()
        let app = XCUIApplication(); app.launchArguments = ["-rowTest", t]; app.launch()
        XCTAssert(settings.wait(for: .runningForeground, timeout: 10), "Settings didn't open")
        Thread.sleep(forTimeInterval: 2.5)
        shot("row-\(t)")
        note("ROW \(t): Paste from Other Apps row \(row("Paste from Other Apps").exists)")
    }

    /// Setup: Copy this photo. The photo closed with nothing copied: iOS has nothing to ask about (the copy from before setup
    /// is never read) and the screen says how. Then Copy under the photo: iOS asks, One more step, Settings, Allow,
    /// Paste allowed, Start. Then the chat (no sample bubbles), copies from another app coming in with no question from iOS (in
    /// front and away), and copying from the chat three ways (swipe, hold › Copy, Select › Copy), none of which makes iOS ask.
    func testSetupAllow() {
        settings.terminate()
        let app = XCUIApplication(); app.launch()
        Thread.sleep(forTimeInterval: 1.5); shot("setup 1")
        firstScreens(app)
        copyPhoto(app, copy: false)
        XCTAssert(label(app, "label CONTAINS %@", "Not copied yet").waitForExistence(timeout: 5), "nothing said after closing the photo with nothing copied"); shot("not copied yet")
        XCTAssert(!board.buttons["Allow Paste"].exists, "iOS asked about the copy from before setup")
        pasteStep(app)
        tap(app.buttons["Start"], "Start"); Thread.sleep(forTimeInterval: 2.5); shot("chat")
        XCTAssert(!label(app, "label CONTAINS %@", "Share › Copy Photo").exists, "sample bubbles still in the chat")
        XCTAssert(!app.navigationBars["Allow Paste"].exists, "Allow Paste came up although paste is allowed")
        comesInWithoutAsking(app, "Test one, copied after Allow")
        comesInWithoutAsking(app, "Test two, copied after Allow")
        comesInWhileAway(app, "Test three, copied while away")
        // Copying from the chat.
        let one = bubble(app, "Test one, copied after Allow")
        one.swipeLeft()
        XCTAssert(label(app, "label BEGINSWITH %@", "Copied").waitForExistence(timeout: 3), "swipe didn't copy"); shot("swiped to copy")
        Thread.sleep(forTimeInterval: 3)
        one.press(forDuration: 1.2); Thread.sleep(forTimeInterval: 0.8); shot("hold menu")
        tap(app.buttons["Copy"], "Copy in the menu")
        XCTAssert(label(app, "label BEGINSWITH %@", "Copied").waitForExistence(timeout: 3), "menu Copy didn't copy"); shot("copied from the menu")
        Thread.sleep(forTimeInterval: 3)
        tap(app.buttons["Select"], "Select"); Thread.sleep(forTimeInterval: 0.8)
        bubble(app, "Test two, copied after Allow").tap(); bubble(app, "Test three, copied while away").tap(); Thread.sleep(forTimeInterval: 0.5); shot("two ticked")
        tap(app.buttons["Copy"], "Copy in the select bar")
        XCTAssert(label(app, "label BEGINSWITH %@", "2 Items Copied").waitForExistence(timeout: 3), "Select › Copy didn't copy"); shot("two copied")
        Thread.sleep(forTimeInterval: 3)
        XCTAssert(!board.buttons["Allow Paste"].exists, "iOS asked about the app's own copies"); shot("chat at the end")
    }

    /// Setup the whole way (paste allowed there), then every button: the gear's page and its Allow Paste (allowed, nothing to
    /// open), the Guide and each of its cards, Photos & Videos, Search, the floating window button.
    func testEveryButton() {
        settings.terminate()
        let app = XCUIApplication(); app.launch()
        firstScreens(app)
        pasteStep(app)
        tap(app.buttons["Start"], "Start"); Thread.sleep(forTimeInterval: 2.5); shot("chat")
        XCTAssert(!app.navigationBars["Allow Paste"].exists, "Allow Paste came up although paste is allowed")
        tap(app.buttons["Settings"], "gear"); Thread.sleep(forTimeInterval: 1); shot("gear")
        tap(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Allow Paste'")).firstMatch, "Allow Paste row"); Thread.sleep(forTimeInterval: 1.5); shot("allow paste screen")
        XCTAssert(app.staticTexts["Paste is allowed"].waitForExistence(timeout: 3), "the gear's Allow Paste says not allowed")
        XCTAssert(!app.buttons["Open Settings"].exists, "Open Settings although paste is allowed")
        app.navigationBars.buttons.element(boundBy: 0).tap(); Thread.sleep(forTimeInterval: 1); shot("gear again")
        let window = app.switches["Floating Window"]
        if window.waitForExistence(timeout: 3) {
            let was = window.value as? String
            window.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 0.8); shot("floating window switched")
            note("Floating Window \(was ?? "?") then \(window.value as? String ?? "?")")
            window.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 0.8); shot("floating window back")
        } else { XCTFail("no Floating Window switch") }
        let keep = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Keep'")).firstMatch
        tap(keep, "Keep picker"); Thread.sleep(forTimeInterval: 0.8); shot("keep menu"); tap(app.buttons["Forever"], "Forever"); Thread.sleep(forTimeInterval: 0.5)
        tap(app.buttons["Delete History…"], "Delete History…"); Thread.sleep(forTimeInterval: 0.8); shot("delete dialog")
        tap(app.buttons["Delete History"], "Delete History in the dialog"); Thread.sleep(forTimeInterval: 1); shot("history deleted")
        let zero = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Zero KB' OR value CONTAINS 'Zero KB'")).firstMatch
        XCTAssert(zero.waitForExistence(timeout: 3), "On This iPhone isn't Zero KB after Delete History")
        tap(app.collectionViews.buttons["Guide"], "Guide row"); Thread.sleep(forTimeInterval: 1.5); shot("guide from the gear")
        app.navigationBars.buttons.element(boundBy: 0).tap(); Thread.sleep(forTimeInterval: 1)
        tap(app.collectionViews.descendants(matching: .any).matching(NSPredicate(format: "label == 'Privacy Policy'")).firstMatch, "Privacy Policy"); Thread.sleep(forTimeInterval: 4); shot("privacy policy")
        app.activate(); Thread.sleep(forTimeInterval: 1.5); shot("back from privacy policy")
        XCTAssert(zero.exists, "On This iPhone grew from Zero KB with nothing kept")
        tap(app.buttons["Done"], "Done"); Thread.sleep(forTimeInterval: 1); shot("chat after done")
        // The chat's ? Guide, and every card in it.
        tap(app.navigationBars.buttons["Guide"], "? Guide"); Thread.sleep(forTimeInterval: 1.5); shot("guide")
        for (name, line) in [("allow paste", "So iPhone doesn’t ask each time"), ("copy from the chat", "Swipe a bubble left"), ("more for a bubble", "Hold it: Copy, Save, Delete"),
                             ("copy several", "Select, tick them, Copy"), ("open and close", "Tap to open, swipe down to close"), ("text", "Copy anything. It’s on your Mac."),
                             ("photos", "Share › Copy Photo"), ("videos", "Share › YummyOrange"), ("many at once", "The Photos & Videos button"), ("from your mac", "⌘C on the Mac. It’s here.")] {
            let card = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", line)).firstMatch
            tap(card, "Guide card \(name)"); Thread.sleep(forTimeInterval: 2); shot("card \(name)")
            app.navigationBars.buttons.element(boundBy: 0).tap(); Thread.sleep(forTimeInterval: 0.8)
        }
        tap(app.buttons["Done"], "Done on the Guide"); Thread.sleep(forTimeInterval: 1)
        // Photos & Videos: Apple's picker opens, and closes again.
        tap(app.buttons["Photos & Videos"], "Photos & Videos"); Thread.sleep(forTimeInterval: 2.5); shot("photo picker")
        if app.buttons["Cancel"].waitForExistence(timeout: 3) { app.buttons["Cancel"].tap() } else { app.swipeDown(velocity: .fast) }
        Thread.sleep(forTimeInterval: 1.5); shot("picker closed")
        // Search.
        let search = app.searchFields.firstMatch
        tap(search, "Search field"); search.typeText("zzzz"); Thread.sleep(forTimeInterval: 1); shot("search")
        XCTAssert(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'No results'")).firstMatch.exists, "search shows no 'No results'")
        // iOS 27 draws the search's way out as an × button next to the field.
        let close = app.buttons.matching(NSPredicate(format: "label IN %@ OR identifier IN %@", ["Cancel", "Close"], ["Cancel", "Close"])).firstMatch
        if close.waitForExistence(timeout: 2) { close.tap() } else {
            note("search buttons: " + app.buttons.allElementsBoundByIndex.map { "\($0.label)/\($0.identifier)" }.joined(separator: " | "))
            XCTFail("no way out of search found")
        }
        Thread.sleep(forTimeInterval: 1); shot("search closed")
        XCTAssert(app.buttons["Minimize to Floating Window"].waitForExistence(timeout: 3), "toolbar didn't come back after search")
        // The floating window button, top left: the app goes away and its window takes over.
        tap(app.buttons["Minimize to Floating Window"], "floating window button"); Thread.sleep(forTimeInterval: 3); shot("minimized")
        app.activate(); Thread.sleep(forTimeInterval: 2); shot("back from minimized")
        XCUIDevice.shared.press(.home); Thread.sleep(forTimeInterval: 3); shot("left the app: floating window")
        app.activate(); Thread.sleep(forTimeInterval: 2); shot("back: window put away")
    }

    /// The text phonetest.sh puts on the clipboard before these tests: copied in another app before YummyOrange was installed.
    private let old = "Copied in another app before setup"
    /// Everything that moves the clipboard's change number without a copy, or might: Search and its keyboard (three times, once
    /// typing), the photo picker, leaving and coming back. After each: the old copy isn't in the chat, and iOS didn't ask.
    private func touchClipboard(_ app: XCUIApplication) {
        func stillOut(_ when: String) {
            Thread.sleep(forTimeInterval: 2.5); shot(when)
            XCTAssert(!bubble(app, old).exists, "the copy from before setup came into the chat after \(when)")
            XCTAssert(!board.buttons["Allow Paste"].exists, "iOS asked about paste after \(when)")
        }
        stillOut("chat")
        for i in 1...3 {
            let search = app.searchFields.firstMatch
            tap(search, "Search field"); Thread.sleep(forTimeInterval: 1.5)
            if i == 2 { search.typeText("zz"); Thread.sleep(forTimeInterval: 1) }
            tap(app.buttons.matching(NSPredicate(format: "label IN %@ OR identifier IN %@", ["Cancel", "Close"], ["Cancel", "Close"])).firstMatch, "search ×")
            stillOut("search \(i)")
        }
        tap(app.buttons["Photos & Videos"], "Photos & Videos"); Thread.sleep(forTimeInterval: 2.5)
        if app.buttons["Cancel"].waitForExistence(timeout: 3) { app.buttons["Cancel"].tap() } else { app.swipeDown(velocity: .fast) }
        stillOut("photo picker")
        XCUIDevice.shared.press(.home); Thread.sleep(forTimeInterval: 3); app.activate()
        stillOut("away and back")
    }

    /// Copied in another app before YummyOrange was installed: setup never reads it. Setup's own copy gets Don't Allow Paste
    /// (One more step all the same), then Allow in Settings. The old copy never comes into the chat by itself afterwards, and
    /// iOS never asks again. A real copy after all that still comes in.
    func testOldClipboardStaysOut() {
        settings.terminate()
        let app = XCUIApplication(); app.launch()
        firstScreens(app)
        pasteStep(app, deny: true)
        tap(app.buttons["Start"], "Start")
        touchClipboard(app)
        comesInWithoutAsking(app, "A real copy after all that")
        XCTAssert(!bubble(app, old).exists, "the copy from before setup came in with the real copy"); shot("end")
    }

    /// One more step, Open Settings, but nothing changed there (left at Ask), and back: Copy it once more, and iOS asks again
    /// about the proof copy, so Not allowed yet (no way past it), with what to do. Settings › Allow, back: Copy it once more,
    /// no question: Paste allowed. Then a copy from another app comes into the chat with no question.
    func testSettingsLeftAsAsk() {
        settings.terminate()
        let app = XCUIApplication(); app.launch()
        firstScreens(app)
        copyPhoto(app)
        let yes = board.buttons["Allow Paste"]
        XCTAssert(yes.waitForExistence(timeout: 10), "iOS didn't ask about the photo"); yes.tap()
        XCTAssert(app.staticTexts["One more step"].waitForExistence(timeout: 6), "no One more step"); shot("one more step")
        tap(app.buttons["Open Settings"], "Open Settings")
        XCTAssert(settings.wait(for: .runningForeground, timeout: 10), "Settings didn't open")
        Thread.sleep(forTimeInterval: 2.5); shot("settings, nothing changed")
        XCTAssert(row("Paste from Other Apps").exists, "no Paste from Other Apps row in Settings")
        app.activate(); Thread.sleep(forTimeInterval: 1.5)
        XCTAssert(app.staticTexts["Copy it once more"].waitForExistence(timeout: 6), "no Copy it once more after Settings"); shot("copy it once more")
        XCTAssert(!app.staticTexts["Paste allowed"].exists, "Paste allowed with Settings left at Ask")
        copyPhoto(app)
        XCTAssert(yes.waitForExistence(timeout: 10), "iOS didn't ask about the proof copy with Settings at Ask"); shot("ios asks again"); yes.tap()
        XCTAssert(app.staticTexts["Not allowed yet"].waitForExistence(timeout: 6), "no Not allowed yet after iOS asked again"); Thread.sleep(forTimeInterval: 0.6); shot("not allowed yet")
        XCTAssert(!app.buttons["Continue"].exists && !app.buttons["Not Now"].exists, "a way past Not allowed yet")
        tap(app.buttons["Open Settings"], "Open Settings from Not allowed yet")
        allowInSettings(); back(app)
        proof(app)
        tap(app.buttons["Continue"], "Continue"); Thread.sleep(forTimeInterval: 1)
        tap(app.buttons["Start"], "Start"); Thread.sleep(forTimeInterval: 2.5); shot("chat")
        comesInWithoutAsking(app, "Copied after Allow")
    }

    /// The website's page can't load (an address that doesn't exist, as with no internet): the same page comes from the app
    /// itself, and copying there makes iOS ask all the same.
    func testPhotoPageOffline() {
        settings.terminate()
        let app = XCUIApplication(); app.launchArguments = ["-photoPage", "https://yummyorange.invalid/copy-photo"]; app.launch()
        firstScreens(app)
        copyPhoto(app)
        let yes = board.buttons["Allow Paste"]
        XCTAssert(yes.waitForExistence(timeout: 10), "iOS didn't ask about the photo from the app's own page"); shot("ios asks"); yes.tap()
        XCTAssert(app.staticTexts["One more step"].waitForExistence(timeout: 6), "no One more step"); shot("one more step")
    }

    /// A real copy made in another app (a word copied in Settings' own search field    /// A real copy made in another app (a word copied in Settings' own search field, as a person would), not the Mac's
    /// devicectl copy), made before setup, paste allowed at setup's Copy this photo. Then: tapping into Search here, and with the floating window up, tapping
    /// into Settings' search. Screenshots every half second after each tap catch iOS's "YummyOrange pasted from …" banner if the
    /// app reads the clipboard; the app's log says whether the clipboard's change number moved.
    func testRealCopyNoBanner() {
        settings.terminate()
        let app = XCUIApplication(); app.launch()
        firstScreens(app)
        pasteStep(app)
        tap(app.buttons["Start"], "Start"); Thread.sleep(forTimeInterval: 3); shot("chat")
        // Setup's photo stays out of the chat, now and after.
        let words = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'From '"))
        let before = words.count; note("bubbles in the chat: \(before)")
        for round in 1...2 {
            note("SEARCH TAP \(round)")
            tap(app.searchFields.firstMatch, "Search field")
            for i in 1...4 { Thread.sleep(forTimeInterval: 0.5); shot("search tap \(round) +\(Double(i) / 2) s") }
            tap(app.buttons.matching(NSPredicate(format: "label IN %@ OR identifier IN %@", ["Cancel", "Close"], ["Cancel", "Close"])).firstMatch, "search ×")
            Thread.sleep(forTimeInterval: 2)
        }
        XCTAssert(words.count == before, "setup's photo came into the chat after tapping Search")
        // Away, the floating window up: tapping into another app's search field.
        XCUIDevice.shared.press(.home); Thread.sleep(forTimeInterval: 3)
        settings.launch(); Thread.sleep(forTimeInterval: 1.5)
        note("SETTINGS SEARCH TAP")
        tap(settings.searchFields.firstMatch, "Settings search, app away")
        for i in 1...4 { Thread.sleep(forTimeInterval: 0.5); shot("settings search tap +\(Double(i) / 2) s") }
        settings.terminate()
        app.activate(); Thread.sleep(forTimeInterval: 2.5); shot("back in the app")
        XCTAssert(words.count == before, "setup's photo came into the chat")
        XCTAssert(!board.buttons["Allow Paste"].exists, "iOS asked about paste")
    }
}
