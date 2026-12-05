import XCTest

/// Tap opens, swipe left shows Copy and Delete, a long pull copies, hold shows the menu, scrolling still works from a bubble.
/// Simulator with the demo history; pictures go to SHOTS_DIR. Never on a real iPhone.
final class ActionsCheck: XCTestCase {
    private let out = ProcessInfo.processInfo.environment["SHOTS_DIR"] ?? NSTemporaryDirectory()
    private func shot(_ name: String, wait: Double = 0.7) {
        Thread.sleep(forTimeInterval: wait)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: out).appendingPathComponent("\(name).png"))
    }
    private func bubbles(_ app: XCUIApplication) -> Int {
        app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'From iPhone,' OR label BEGINSWITH 'From Mac,'")).count
    }
    private func bubble(_ app: XCUIApplication, _ start: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", start)).firstMatch
    }
    /// Scrolls until the bubble is in the middle of the screen (a long chat only builds the bubbles near the screen).
    @discardableResult private func reveal(_ app: XCUIApplication, _ start: String) -> XCUIElement {
        let e = bubble(app, start), h = app.frame.height, mid = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
        for _ in 0..<16 where !(e.exists && e.frame.minY > 230 && e.frame.maxY < h - 170) {
            let above = !e.exists || e.frame.minY < 230
            mid.press(forDuration: 0.05, thenDragTo: mid.withOffset(CGVector(dx: 0, dy: above ? 160 : -160)), withVelocity: .slow, thenHoldForDuration: 0.3); Thread.sleep(forTimeInterval: 0.5)
        }
        return e
    }
    /// Copies inside the app never add a bubble: a second bubble with the same words or name would be one.
    private func once(_ app: XCUIApplication, _ words: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'From iPhone, ' AND label CONTAINS %@", words)).count <= (words == "IMG_2041" ? 1 : 0)
    }
    /// Drags a bubble left by `by` points, starting at `dx` across it (where the bubble itself is, not the empty side).
    private func pull(_ e: XCUIElement, dx: CGFloat, by: CGFloat) {
        let s = e.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: 0.5))
        s.press(forDuration: 0.05, thenDragTo: s.withOffset(CGVector(dx: -by, dy: 0)), withVelocity: .slow, thenHoldForDuration: 0.05)
    }
    func testSwipe() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        // Tap opens, as before.
        reveal(app, "From Mac, Send the invoice").tap(); Thread.sleep(forTimeInterval: 1)
        XCTAssertTrue(app.buttons["Close"].exists, "a tap opens the bubble"); app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1)
        let copied = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Copied'")).firstMatch
        // A short swipe does nothing.
        pull(reveal(app, "From iPhone, Meet at the north gate"), dx: 0.8, by: 25); Thread.sleep(forTimeInterval: 0.8)
        XCTAssertFalse(copied.exists, "a short swipe copies nothing")
        // Swipe and let go: copied. No buttons, no new bubble.
        pull(reveal(app, "From Mac, Send the invoice"), dx: 0.25, by: 110); shot("s1-swipe-copied", wait: 0.3)
        XCTAssertTrue(copied.exists, "the swipe copied it")
        XCTAssertFalse(app.buttons["Copy"].exists || app.buttons["Delete"].exists, "no buttons come out")
        Thread.sleep(forTimeInterval: 2.5)
        XCTAssertTrue(once(app, "Send the invoice"), "copy adds no bubble")
        // A photo too.
        pull(reveal(app, "From iPhone, IMG_2041"), dx: 0.85, by: 110); Thread.sleep(forTimeInterval: 0.3)
        XCTAssertTrue(copied.exists, "swiping a photo copies it"); Thread.sleep(forTimeInterval: 2.5)
        XCTAssertTrue(once(app, "IMG_2041"), "copy adds no bubble")
        // Hold: the menu, as before.
        reveal(app, "From Mac, Invoice-114").coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5)).press(forDuration: 1.2); shot("s5-hold-menu", wait: 0.8)
        XCTAssertTrue(app.buttons["Copy"].exists && app.buttons["Delete"].exists, "holding shows the menu")
        app.buttons["Copy"].tap(); Thread.sleep(forTimeInterval: 2.5)
        // A video: Apple's player only, with its own close button; none of our buttons on top.
        reveal(app, "From iPhone, IMG_2043").coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 1.5); shot("s6-video", wait: 0)
        XCTAssertFalse(app.buttons["Share"].exists || app.buttons["Delete"].exists, "none of our buttons over the video")
        XCTAssertTrue(closePlayer(app), "the player has its own close button"); Thread.sleep(forTimeInterval: 1.2)
        XCTAssertTrue(app.buttons["Select"].exists, "closed, back in the chat")
    }
    /// Swiping the upper of two pictures copies the upper one (the tall one under it used to take the touch).
    func testTallPictureSwipe() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        pull(bubble(app, "From iPhone, Wide A"), dx: 0.85, by: 110); Thread.sleep(forTimeInterval: 0.5)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Copied'")).firstMatch.exists)
    }
    /// Scrolling still works when the finger starts on a bubble (big text, so the chat is taller than the screen).
    func testScrollFromBubble() {
        let app = XCUIApplication()
        app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]
        app.launch(); Thread.sleep(forTimeInterval: 3)
        let low = bubble(app, "From iPhone, Tall B"), y0 = low.frame.minY
        // The finger goes down on the picture itself (right side, where the bubble is), then drags down.
        low.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.3))
            .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.95)), withVelocity: .default, thenHoldForDuration: 0.3)
        Thread.sleep(forTimeInterval: 1)
        print("CHECK scroll from a photo moved \(low.frame.minY - y0)")
        shot("s7-scrolled")
        XCTAssertGreaterThan(low.frame.minY, y0 + 40, "a vertical drag that starts on a bubble scrolls")
        XCTAssertFalse(app.buttons["Copy"].exists, "and doesn't open the swipe buttons")
    }

    /// Select still ticks bubbles and copies them together.
    func testSelect() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let before = bubbles(app)
        app.buttons["Select"].tap(); Thread.sleep(forTimeInterval: 0.6)
        bubble(app, "From Mac, Send the invoice").tap()
        bubble(app, "From iPhone, Meet at the north gate").tap(); shot("s8-select", wait: 0.5)
        XCTAssertTrue(app.staticTexts["2 Selected"].exists)
        app.buttons["Copy"].tap(); Thread.sleep(forTimeInterval: 2.5)
        XCTAssertEqual(bubbles(app), before)
        XCTAssertTrue(app.buttons["Select"].exists, "back to the chat")
    }

    /// A long chat (like a real phone's): in Select, a finger tap on a bubble ticks that bubble, not the one under it.
    func testSelectPicksTapped() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        app.buttons["Select"].tap(); Thread.sleep(forTimeInterval: 1.2)
        let h = app.frame.height
        let all = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'From iPhone,' OR label BEGINSWITH 'From Mac,'")).allElementsBoundByIndex
        let seen = all.filter { $0.frame.minY > 190 && $0.frame.maxY < h - 110 && $0.frame.height > 20 }
        print("CHECK visible: \(seen.map { "\($0.label.prefix(26)) \(Int($0.frame.minY))-\(Int($0.frame.maxY))" })")
        shot("p0-select")
        for (n, e) in seen.enumerated() {
            let f = e.frame, label = e.label
            // Where a finger goes: on the bubble itself (right side for this iPhone's, left side for the Mac's).
            let x = label.hasPrefix("From iPhone") ? f.maxX - 30 : f.minX + 30
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: f.midY)).tap(); Thread.sleep(forTimeInterval: 0.6)
            let picked = all.filter { $0.isSelected }.map { String($0.label.prefix(26)) }
            print("CHECK tapped \(label.prefix(26)) at y \(Int(f.midY)) -> selected \(picked)")
            if n == seen.count / 2 { shot("p1-middle-tapped") }
            XCTAssertEqual(picked, [String(label.prefix(26))], "tapping a bubble ticks that bubble")
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: f.midY)).tap(); Thread.sleep(forTimeInterval: 0.5)
        }
    }

    /// Scrolled up into the middle of a long chat, then Select: the bubbles stay put, and a tap where one was ticks that one.
    func testSelectFromMiddle() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35))
        for _ in 0..<3 { start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: 420)), withVelocity: .default, thenHoldForDuration: 0.4); Thread.sleep(forTimeInterval: 0.6) }
        Thread.sleep(forTimeInterval: 1)
        let h = app.frame.height
        let all = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'From iPhone,' OR label BEGINSWITH 'From Mac,'")).allElementsBoundByIndex
        let seen = all.filter { $0.frame.minY > 250 && $0.frame.maxY < h - 150 && $0.frame.height > 20 }
        guard let target = seen.first(where: { $0.label.contains("Photo") }) ?? seen.first else { return XCTFail("nothing visible") }
        let label = target.label, f0 = target.frame
        shot("m0-middle")
        app.buttons["Select"].tap(); Thread.sleep(forTimeInterval: 0.35)
        let f1 = target.frame
        print("CHECK \(label.prefix(26)) before Select y \(Int(f0.minY)), after \(Int(f1.minY)) (moved \(Int(f1.minY - f0.minY)))")
        // A finger aims where it saw the bubble, a moment after tapping Select.
        let x = label.hasPrefix("From iPhone") ? f0.maxX - 40 : f0.minX + 40
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: f0.midY)).tap(); Thread.sleep(forTimeInterval: 0.8)
        let picked = all.filter { $0.isSelected }.map { String($0.label.prefix(26)) }
        print("CHECK aimed at \(label.prefix(26)) -> selected \(picked)")
        shot("m1-picked")
        XCTAssertLessThan(abs(f1.minY - f0.minY), 4, "Select doesn't move the chat")
        XCTAssertEqual(picked, [String(label.prefix(26))])
    }

    /// A tall picture right under another one: a touch on the upper picture must reach the upper picture.
    func testTallPictureTouch() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let a = bubble(app, "From iPhone, Wide A"), b = bubble(app, "From iPhone, Tall B")
        print("CHECK A \(a.frame) B \(b.frame)")
        shot("t0-tall")
        app.buttons["Select"].tap(); Thread.sleep(forTimeInterval: 1)
        let f = a.frame
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.maxX - 60, dy: f.midY)).tap(); Thread.sleep(forTimeInterval: 0.8)
        let picked = [a, b].filter { $0.isSelected }.map(\.label)
        print("CHECK tapped the middle of Wide A -> selected \(picked)")
        shot("t1-picked")
        XCTAssertEqual(picked.count, 1); XCTAssertTrue(picked.first?.contains("Wide A") == true, "the upper picture gets the touch")
    }

    /// Copying inside the app reaches the Mac (a test Mac app on a private clipboard), and adds no bubble. Needs that Mac app running.
    func testEchoToMac() {
        let app = XCUIApplication(); app.launch()
        XCTAssertTrue(app.staticTexts["Wi-Fi"].waitForExistence(timeout: 25), "linked to the test Mac"); Thread.sleep(forTimeInterval: 1)
        let onMac = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'On Mac'")).firstMatch
        pull(reveal(app, "From Mac, Send the invoice"), dx: 0.25, by: 110); Thread.sleep(forTimeInterval: 0.25)
        XCTAssertTrue(onMac.waitForExistence(timeout: 4), "the note says it's on the Mac"); shot("e1-on-mac", wait: 0)
        Thread.sleep(forTimeInterval: 3)
        XCTAssertTrue(once(app, "Send the invoice"), "no new bubble for it")
        // The same text again, straight after: it still goes (the Mac might have something else by now).
        pull(reveal(app, "From Mac, Send the invoice"), dx: 0.25, by: 110)
        XCTAssertTrue(onMac.waitForExistence(timeout: 4), "copied again, on the Mac again")
        Thread.sleep(forTimeInterval: 2)
        // Relaunch: the chat opens at the newest, and no bubble for the copies is there.
        app.terminate(); app.launch(); Thread.sleep(forTimeInterval: 4)
        XCTAssertTrue(once(app, "Send the invoice"), "no bubble for it after a relaunch either")
    }
    /// A photo and a video copied inside the app reach the Mac too.
    func testEchoMediaToMac() {
        let app = XCUIApplication(); app.launch()
        XCTAssertTrue(app.staticTexts["Wi-Fi"].waitForExistence(timeout: 25), "linked to the test Mac"); Thread.sleep(forTimeInterval: 1)
        let mid = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        for _ in 0..<4 { mid.press(forDuration: 0.05, thenDragTo: mid.withOffset(CGVector(dx: 0, dy: 400)), withVelocity: .fast, thenHoldForDuration: 0.2) }
        Thread.sleep(forTimeInterval: 1)
        let onMac = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'On Mac'")).firstMatch
        pull(bubble(app, "From iPhone, IMG_2041"), dx: 0.85, by: 110)
        XCTAssertTrue(onMac.waitForExistence(timeout: 6), "the photo is on the Mac"); Thread.sleep(forTimeInterval: 2.5)
        let video = bubble(app, "From iPhone, IMG_2043")
        if !video.isHittable { mid.press(forDuration: 0.05, thenDragTo: mid.withOffset(CGVector(dx: 0, dy: -250)), withVelocity: .slow, thenHoldForDuration: 0.3); Thread.sleep(forTimeInterval: 0.8) }
        pull(video, dx: 0.85, by: 110)
        XCTAssertTrue(onMac.waitForExistence(timeout: 10), "the video is on the Mac")
    }

    /// Taps the video player's own X. Its buttons hide after a few seconds; a tap on the dark area brings them back.
    private func closePlayer(_ app: XCUIApplication) -> Bool {
        let close = app.buttons.matching(NSPredicate(format: "label == 'Close' OR identifier == 'Close Button'")).firstMatch
        for _ in 0..<4 {
            if close.exists && close.isHittable { close.tap(); return true }
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.22)).tap(); Thread.sleep(forTimeInterval: 0.7)
        }
        return false
    }
    /// A video (or photo) in the middle of a long chat: after it closes, the chat is still exactly where it was.
    func testPositionKeptAfterVideo() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let video = bubble(app, "From iPhone, IMG_2043"), h = app.frame.height
        let mid = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
        for _ in 0..<12 where !(video.exists && video.frame.minY > 260 && video.frame.maxY < h - 200) {
            // Above the middle (or not built yet, further up): the finger drags down to bring it down; below: up.
            let above = !video.exists || video.frame.minY < 260
            mid.press(forDuration: 0.05, thenDragTo: mid.withOffset(CGVector(dx: 0, dy: above ? 150 : -150)), withVelocity: .slow, thenHoldForDuration: 0.3); Thread.sleep(forTimeInterval: 0.6)
        }
        let y0 = video.frame.minY; print("CHECK video at \(Int(y0)) of \(Int(h))")
        XCTAssertTrue(y0 > 200 && y0 < h - 300, "the video is in the middle")
        shot("v0-before")
        // Play, then the player's own Close.
        video.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 1.2)
        XCTAssertTrue(closePlayer(app), "the player's own close button")
        Thread.sleep(forTimeInterval: 1.5)
        print("CHECK after Close: \(Int(video.frame.minY))"); shot("v1-after-close")
        XCTAssertEqual(video.frame.minY, y0, accuracy: 2, "Close leaves the chat where it was")
        // Play, then swipe the player down to close it.
        video.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 2)
        let c = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        c.press(forDuration: 0.05, thenDragTo: c.withOffset(CGVector(dx: 0, dy: 450)), withVelocity: .fast, thenHoldForDuration: 0); Thread.sleep(forTimeInterval: 1.5)
        print("CHECK after swipe down: \(Int(video.frame.minY)) select=\(app.buttons["Select"].exists)"); shot("v2-after-swipe")
        XCTAssertTrue(app.buttons["Select"].exists, "swiping down closed the player")
        XCTAssertEqual(video.frame.minY, y0, accuracy: 2, "swipe-down close leaves the chat where it was")
        // A photo's viewer too.
        let photo = bubble(app, "From iPhone, IMG_2041")
        if photo.exists && photo.isHittable {
            let p0 = photo.frame.minY
            photo.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 1.2)
            app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1.2)
            print("CHECK photo \(Int(p0)) -> \(Int(photo.frame.minY))")
            XCTAssertEqual(photo.frame.minY, p0, accuracy: 2, "closing a photo leaves the chat where it was")
        }
    }

    /// A photo in the middle of a long chat: closing its viewer leaves the chat where it was.
    func testPositionKeptAfterPhoto() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let photo = bubble(app, "From iPhone, IMG_2041"), h = app.frame.height
        let mid = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
        for _ in 0..<14 where !(photo.exists && photo.frame.minY > 260 && photo.frame.maxY < h - 200) {
            let above = !photo.exists || photo.frame.minY < 260
            mid.press(forDuration: 0.05, thenDragTo: mid.withOffset(CGVector(dx: 0, dy: above ? 150 : -150)), withVelocity: .slow, thenHoldForDuration: 0.3); Thread.sleep(forTimeInterval: 0.6)
        }
        let p0 = photo.frame.minY; print("CHECK photo at \(Int(p0)) of \(Int(h))")
        XCTAssertTrue(p0 > 200 && p0 < h - 300, "the photo is in the middle")
        photo.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 1.2)
        XCTAssertTrue(app.buttons["Close"].waitForExistence(timeout: 3)); app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1.5)
        print("CHECK photo after Close: \(Int(photo.frame.minY))")
        XCTAssertEqual(photo.frame.minY, p0, accuracy: 2, "closing a photo leaves the chat where it was")
    }

    /// No Share anywhere inside the app: hold menu (photo and text), photo viewer, Select bar.
    func testNoShare() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let share = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Share'")).firstMatch
        // Hold a photo.
        reveal(app, "From iPhone, IMG_2041").coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).press(forDuration: 1.2); shot("n1-photo-menu", wait: 0.8)
        XCTAssertTrue(app.buttons["Copy"].exists && app.buttons["Save to Photos"].exists && app.buttons["Delete"].exists, "photo menu: Copy, Save to Photos, Delete")
        XCTAssertFalse(share.exists, "no Share in the photo menu")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap(); Thread.sleep(forTimeInterval: 1)
        // Hold a text.
        reveal(app, "From Mac, Send the invoice").coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.5)).press(forDuration: 1.2); shot("n2-text-menu", wait: 0.8)
        XCTAssertTrue(app.buttons["Copy"].exists && app.buttons["Delete"].exists, "text menu: Copy, Delete")
        XCTAssertFalse(share.exists || app.buttons["Save to Photos"].exists, "no Share (or Save) in the text menu")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.06)).tap(); Thread.sleep(forTimeInterval: 1)
        // The photo viewer's bar.
        reveal(app, "From iPhone, IMG_2041").coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 1.2); shot("n3-viewer", wait: 0)
        XCTAssertTrue(app.buttons["Copy"].exists && app.buttons["Save to Photos"].exists && app.buttons["Delete"].exists, "viewer: Copy, Save to Photos, Delete")
        XCTAssertFalse(share.exists, "no Share in the viewer")
        app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1.2)
        // The Select bar.
        app.buttons["Select"].tap(); Thread.sleep(forTimeInterval: 0.8)
        reveal(app, "From iPhone, IMG_2041").coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap(); shot("n4-select", wait: 0.6)
        XCTAssertTrue(app.buttons["Copy"].exists && app.buttons["Save"].exists && app.buttons["Delete"].exists, "Select bar: Copy, Save, Delete")
        XCTAssertFalse(share.exists, "no Share in the Select bar")
        app.buttons["Done"].tap()
    }

    /// A photo swipes down to close, like a video; a short pull springs back; zoomed in, a pull doesn't close it; the chat stays put.
    func testPhotoSwipeClose() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let photo = reveal(app, "From iPhone, IMG_2041"), p0 = photo.frame.minY
        print("CHECK photo at \(Int(p0))")
        let close = app.buttons["Close"], centre = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        func open() { photo.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 1) }
        func pullDown(_ by: CGFloat, _ speed: XCUIGestureVelocity) { centre.press(forDuration: 0.05, thenDragTo: centre.withOffset(CGVector(dx: 0, dy: by)), withVelocity: speed, thenHoldForDuration: speed == .slow ? 0.25 : 0) }

        // A short pull: springs back, still open.
        open(); XCTAssertTrue(close.exists, "the photo opened")
        pullDown(60, .slow); Thread.sleep(forTimeInterval: 1)
        XCTAssertTrue(close.exists, "a short pull springs back"); shot("w1-sprang-back", wait: 0)
        // A long pull: closes; the chat is where it was.
        pullDown(380, .slow); Thread.sleep(forTimeInterval: 1.2)
        XCTAssertFalse(close.exists, "a long pull down closes it"); XCTAssertTrue(app.buttons["Select"].exists)
        print("CHECK after swipe close: \(Int(photo.frame.minY))"); shot("w2-closed", wait: 0)
        XCTAssertEqual(photo.frame.minY, p0, accuracy: 2, "the chat stays where it was")
        // A quick flick: closes too.
        open(); pullDown(140, .fast); Thread.sleep(forTimeInterval: 1.2)
        XCTAssertFalse(close.exists, "a flick closes it"); XCTAssertEqual(photo.frame.minY, p0, accuracy: 2)
        // Zoomed in: a pull moves around the photo instead of closing it.
        open(); centre.doubleTap(); Thread.sleep(forTimeInterval: 0.8)
        pullDown(380, .slow); Thread.sleep(forTimeInterval: 1)
        XCTAssertTrue(close.exists, "zoomed in, a pull doesn't close it"); shot("w3-zoomed", wait: 0)
        // The close button still works.
        close.tap(); Thread.sleep(forTimeInterval: 1)
        XCTAssertFalse(close.exists, "the X closes it"); XCTAssertEqual(photo.frame.minY, p0, accuracy: 2, "the chat stays where it was")
        // A text still opens and closes with its X.
        reveal(app, "From Mac, Send the invoice").tap(); Thread.sleep(forTimeInterval: 1)
        XCTAssertTrue(close.exists); close.tap(); Thread.sleep(forTimeInterval: 1); XCTAssertFalse(close.exists)
    }

    /// Select a text, a photo, a text and a PDF, Copy: the Mac gets four copies of their own (needs the test Mac app), no bubble here.
    func testSelectEachToMac() {
        let app = XCUIApplication(); app.launch()
        XCTAssertTrue(app.staticTexts["Wi-Fi"].waitForExistence(timeout: 25), "linked to the test Mac"); Thread.sleep(forTimeInterval: 1)
        app.buttons["Select"].tap(); Thread.sleep(forTimeInterval: 0.8)
        reveal(app, "From Mac, Send the invoice").tap(); Thread.sleep(forTimeInterval: 0.4)
        reveal(app, "From iPhone, Meet at the north gate").tap(); Thread.sleep(forTimeInterval: 0.4)
        reveal(app, "From iPhone, IMG_2041").coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 0.4)
        reveal(app, "From Mac, Invoice-114").coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 0.4)
        XCTAssertTrue(app.staticTexts["4 Selected"].exists, "four ticked"); shot("x1-four", wait: 0)
        let mine = { (w: String) in app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'From iPhone, ' AND label CONTAINS %@", w)).count }
        let before = ["Send the invoice", "Meet at the north gate", "IMG_2041", "Invoice-114"].map(mine)
        app.buttons["Copy"].tap()
        let onMac = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'On Mac'")).firstMatch
        XCTAssertTrue(onMac.waitForExistence(timeout: 8), "all four on the Mac"); shot("x2-on-mac", wait: 0)
        Thread.sleep(forTimeInterval: 2)
        XCTAssertEqual(["Send the invoice", "Meet at the north gate", "IMG_2041", "Invoice-114"].map(mine), before, "no new bubbles")
    }

    /// A bubble holding two photos, copied inside the app: the Mac gets one copy of two things (needs the test Mac app).
    func testCopyTwoPhotos() {
        let app = XCUIApplication(); app.launch()
        XCTAssertTrue(app.staticTexts["Wi-Fi"].waitForExistence(timeout: 25), "linked to the test Mac"); Thread.sleep(forTimeInterval: 1)
        pull(reveal(app, "From iPhone, 2 Photos"), dx: 0.85, by: 110)
        let onMac = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'On Mac'")).firstMatch
        XCTAssertTrue(onMac.waitForExistence(timeout: 8), "on the Mac")
    }

    /// Opens a tall photo and a wide one and closes them, slowly, for a screen recording of the opening.
    func testOpenPhotoForRecording() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let tall = reveal(app, "From iPhone, Tall B"); Thread.sleep(forTimeInterval: 1.5)
        print("CHECK open tall at \(Date().timeIntervalSince1970)")
        tall.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 2.5)
        app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1.5)
        let wide = reveal(app, "From iPhone, Wide A"); Thread.sleep(forTimeInterval: 1.5)
        print("CHECK open wide at \(Date().timeIntervalSince1970)")
        wide.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)).tap(); Thread.sleep(forTimeInterval: 2.5)
        app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1)
    }

    /// A slow swipe that pauses past the copy point before letting go, on a Mac bubble and an iPhone bubble, for a recording.
    func testSwipeForRecording() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        for (label, dx) in [("From Mac, Send the invoice", 0.25), ("From iPhone, Meet at the north gate", 0.8)] {
            let e = reveal(app, label); Thread.sleep(forTimeInterval: 1.2)
            print("CHECK swipe \(label.prefix(12)) at \(Date().timeIntervalSince1970)")
            let s = e.coordinate(withNormalizedOffset: CGVector(dx: dx, dy: 0.5))
            s.press(forDuration: 0.05, thenDragTo: s.withOffset(CGVector(dx: -110, dy: 0)), withVelocity: .slow, thenHoldForDuration: 0.8)
            Thread.sleep(forTimeInterval: 2.5)
        }
    }

    /// The copy sign's steps, side by side, for a look (test-only screen).
    func testCopySignGallery() {
        let app = XCUIApplication(); app.launchArguments = ["-copySignGallery", "YES"]; app.launch(); Thread.sleep(forTimeInterval: 2)
        shot("g1-copy-sign", wait: 0.3)
    }
    /// The lift-off after letting go, caught by screenshots in quick succession.
    func testCopyLiftBurst() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let e = reveal(app, "From iPhone, Meet at the north gate"); Thread.sleep(forTimeInterval: 1)
        let s = e.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5))
        s.press(forDuration: 0.05, thenDragTo: s.withOffset(CGVector(dx: -150, dy: 0)), withVelocity: .default, thenHoldForDuration: 0.05)
        for k in 0..<8 { try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: out).appendingPathComponent("b\(k).png")) }
    }

    /// Another app copies a text and a picture together; YummyOrange sends that copy of two things to the Mac (needs the test Mac app).
    func testMixedClipboardToMac() {
        let app = XCUIApplication(); app.launch()
        XCTAssertTrue(app.staticTexts["Wi-Fi"].waitForExistence(timeout: 25), "linked to the test Mac"); Thread.sleep(forTimeInterval: 1)
        let png = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).pngData { c in UIColor.systemPink.setFill(); c.fill(CGRect(x: 0, y: 0, width: 40, height: 40)) }
        UIPasteboard.general.items = [["public.utf8-plain-text": "mixed copy \(Int(Date().timeIntervalSince1970))"], ["public.png": png]]
        let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for _ in 0..<8 {
            for b in ["Allow Paste", "Allow"] where sb.buttons[b].exists { sb.buttons[b].tap() }
            for b in ["Allow Paste", "Allow"] where app.alerts.buttons[b].exists { app.alerts.buttons[b].tap() }
            Thread.sleep(forTimeInterval: 0.5)
        }
        Thread.sleep(forTimeInterval: 2)
    }

    /// Settings › Allow Paste and the Guide's moving pictures, each left playing for a full loop (for a screen recording).
    func testGuideTour() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        app.buttons["Settings"].tap(); Thread.sleep(forTimeInterval: 1.2); shot("t1-settings", wait: 0)
        app.staticTexts["Allow Paste"].tap()
        print("CHECK seg allow \(Date().timeIntervalSince1970)"); Thread.sleep(forTimeInterval: 7); shot("t2-allow-paste", wait: 0)
        app.navigationBars.buttons.element(boundBy: 0).tap(); Thread.sleep(forTimeInterval: 0.8)
        app.buttons["Done"].tap(); Thread.sleep(forTimeInterval: 1)
        app.buttons["Guide"].tap(); Thread.sleep(forTimeInterval: 1.2); shot("t3-guide", wait: 0)
        for (k, title) in ["Copy from the Chat", "More for a Bubble", "Copy Several", "Open and Close"].enumerated() {
            let row = app.staticTexts[title]
            if !row.isHittable { app.swipeUp(); Thread.sleep(forTimeInterval: 0.6) }
            row.tap()
            print("CHECK seg \(k) \(Date().timeIntervalSince1970)"); Thread.sleep(forTimeInterval: 5.8); shot("t4-demo-\(k)", wait: 0)
            app.navigationBars.buttons.element(boundBy: 0).tap(); Thread.sleep(forTimeInterval: 0.8)
        }
        shot("t5-guide-bottom", wait: 0)
    }

    /// Each demo's storyboard, for a look at every step.
    func testDemoStoryboards() {
        for name in (ProcessInfo.processInfo.environment["STORYBOARDS"] ?? "paste,swipe,hold,select,open").split(separator: ",").map(String.init) {
            let app = XCUIApplication(); app.launchArguments = ["-demoStoryboard", name]; app.launch(); Thread.sleep(forTimeInterval: 2)
            shot("sb-\(name)", wait: 0.3); app.terminate()
        }
    }

    /// The setup screen about paste, and the Guide list (a look at both).
    func testSetupPasteAndGuide() {
        let app = XCUIApplication(); app.launchArguments = ["-freshSetup", "YES", "-setupDone", "NO"]; app.launch(); Thread.sleep(forTimeInterval: 2)
        app.buttons["Continue"].tap(); Thread.sleep(forTimeInterval: 1); app.buttons["Continue"].tap(); Thread.sleep(forTimeInterval: 2.2)
        shot("u1-setup-paste", wait: 0)
        app.terminate()
        let b = XCUIApplication(); b.launch(); Thread.sleep(forTimeInterval: 3)
        b.buttons["Guide"].tap(); Thread.sleep(forTimeInterval: 1.2); shot("u2-guide-top", wait: 0)
        b.swipeUp(); Thread.sleep(forTimeInterval: 1); shot("u3-guide-bottom", wait: 0)
    }

    // MARK: Several things in one bubble, and the Allow Paste badge

    /// Several things in one bubble scroll sideways: scrolling copies nothing, a tap opens that one, pulled on past the end copies them all.
    func testFileRows() {
        let app = XCUIApplication(); app.launchArguments = ["-allowed", "YES"]; app.launch(); Thread.sleep(forTimeInterval: 3)
        shot("r1-bottom")
        let copied = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Copied'")).firstMatch
        let row = reveal(app, "From Mac, 8 Photos"); Thread.sleep(forTimeInterval: 0.8); shot("r2-eight")
        print("CHECK row frame \(row.frame)")
        let s = row.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.4))
        // Scrolled: the row moves, nothing is copied.
        s.press(forDuration: 0.05, thenDragTo: s.withOffset(CGVector(dx: -140, dy: 0)), withVelocity: .slow, thenHoldForDuration: 0.1)
        shot("r3-scrolled", wait: 1.0)
        XCTAssertFalse(copied.exists, "scrolling the row copies nothing")
        // A tap on a picture opens that picture.
        row.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4)).tap(); Thread.sleep(forTimeInterval: 1.4); shot("r4-opened", wait: 0)
        XCTAssertTrue(app.buttons["Close"].exists, "a tap opens the picture")
        app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1)
        XCTAssertTrue(row.exists, "closed, the row is still there")
        // Dragged on past the end in one go (scrolling, not meant as a copy): nothing. It comes to rest at its end.
        s.press(forDuration: 0.05, thenDragTo: s.withOffset(CGVector(dx: -300, dy: 0)), withVelocity: .default, thenHoldForDuration: 0.2)
        shot("r5-at-end", wait: 1.2)
        XCTAssertFalse(copied.exists, "scrolling on past the end copies nothing")
        let dir = out
        DispatchQueue.global().async {
            Thread.sleep(forTimeInterval: 1.0)
            for k in 0..<4 { try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("r6-pull-\(k).png")); Thread.sleep(forTimeInterval: 0.25) }
        }
        s.press(forDuration: 0.05, thenDragTo: s.withOffset(CGVector(dx: -170, dy: 0)), withVelocity: .slow, thenHoldForDuration: 1.8)
        for k in 0..<3 { try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: out).appendingPathComponent("r7-let-go-\(k).png")) }
        XCTAssertTrue(copied.waitForExistence(timeout: 1.5), "pulled past its end: copied")
        Thread.sleep(forTimeInterval: 2.5)
        // Select: a tap on the row ticks it, it doesn't open.
        app.buttons["Select"].tap(); Thread.sleep(forTimeInterval: 1.2)
        row.coordinate(withNormalizedOffset: CGVector(dx: 0.4, dy: 0.4)).tap(); Thread.sleep(forTimeInterval: 0.8); shot("r8-select")
        XCTAssertFalse(app.buttons["Close"].exists, "selecting doesn't open")
        XCTAssertTrue(app.staticTexts["1 Selected"].exists, "the row is ticked")
        app.buttons["Done"].tap(); Thread.sleep(forTimeInterval: 1)
        // Hold: the menu, for all of them.
        row.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.4)).press(forDuration: 1.2); shot("r9-hold", wait: 0.8)
        XCTAssertTrue(app.buttons["Copy"].exists && app.buttons["Delete"].exists, "holding shows the menu")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap(); Thread.sleep(forTimeInterval: 1)
        // A video in a row plays in Apple's player.
        let videos = reveal(app, "From Mac, 2 Videos"); Thread.sleep(forTimeInterval: 0.6); shot("r10-videos")
        videos.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.4)).tap(); Thread.sleep(forTimeInterval: 1.6); shot("r11-video", wait: 0)
        XCTAssertTrue(closePlayer(app), "the player has its own close button"); Thread.sleep(forTimeInterval: 1.2)
        // A mixed row (photo, PDF, text, RTF): each document opens by itself, showing what it holds.
        for (name, back) in [("r13-text-open", 118.0), ("r14-pdf-open", 195.0), ("r16-rtf-open", 42.0)] {
            let f = reveal(app, "From iPhone, 4 Files").frame; Thread.sleep(forTimeInterval: 0.6)
            if name == "r13-text-open" { shot("r12-mixed") }
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.maxX - back, dy: f.minY + 40)).tap(); Thread.sleep(forTimeInterval: 2.5); shot(name, wait: 0)
            XCTAssertTrue(app.buttons["Close"].exists, "\(name): it opens"); app.buttons["Close"].tap(); Thread.sleep(forTimeInterval: 1)
        }
        // A row that fits: a plain pull copies it, like a single bubble.
        let two = reveal(app, "From iPhone, 2 Photos"); Thread.sleep(forTimeInterval: 0.6)
        let q = two.frame, p0 = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: q.maxX - 40, dy: q.minY + 40))
        p0.press(forDuration: 0.05, thenDragTo: p0.withOffset(CGVector(dx: -170, dy: 0)), withVelocity: .slow, thenHoldForDuration: 0.6)
        XCTAssertTrue(copied.waitForExistence(timeout: 1.5), "a short row copies with one pull"); shot("r15-two-copied", wait: 0)
    }

    /// Red until paste is allowed: a dot on the gear and the Guide's row, "Not Allowed" in Settings; green only once allowed.
    func testPasteBadge() {
        for allowed in [false, true] {
            let tag = allowed ? "on" : "off"
            let app = XCUIApplication(); app.launchArguments = ["-allowed", allowed ? "YES" : "NO"]; app.launch(); Thread.sleep(forTimeInterval: 2.5)
            let gear = app.buttons["Settings"]
            print("CHECK \(tag): gear value '\(gear.value as? String ?? "")'")
            XCTAssertEqual(gear.value as? String ?? "", allowed ? "" : "Paste not allowed")
            shot("pb-\(tag)-1-chat")
            gear.tap(); Thread.sleep(forTimeInterval: 1.2); shot("pb-\(tag)-2-settings")
            XCTAssertTrue(app.staticTexts[allowed ? "Allowed" : "Not Allowed"].exists, "Settings says so")
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Allow Paste'")).firstMatch.tap(); Thread.sleep(forTimeInterval: 1.5); shot("pb-\(tag)-3-page")
            app.navigationBars.buttons.firstMatch.tap(); Thread.sleep(forTimeInterval: 0.8)
            app.buttons["Done"].tap(); Thread.sleep(forTimeInterval: 0.8)
            app.buttons["Guide"].tap(); Thread.sleep(forTimeInterval: 1.2); shot("pb-\(tag)-4-guide")
            app.terminate()
        }
    }

    func testRTFPage() {
        let app = XCUIApplication(); app.launchArguments = ["-allowed", "YES"]; app.launch(); Thread.sleep(forTimeInterval: 3)
        let f = reveal(app, "From iPhone, 4 Files").frame; Thread.sleep(forTimeInterval: 0.6)
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.maxX - 42, dy: f.minY + 40)).tap(); Thread.sleep(forTimeInterval: 2.5); shot("r16-rtf-open", wait: 0)
        XCTAssertTrue(app.buttons["Close"].exists)
    }
}
