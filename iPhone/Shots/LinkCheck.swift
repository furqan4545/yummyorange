import XCTest

/// The reason in Settings › Mac (no pair code), and setup's paste screen never holding someone in place.
/// Run: xcodebuild test -scheme Shots -only-testing:Shots/LinkCheck with TEST_RUNNER_SHOTS_DIR set. Never on a real iPhone.
final class LinkCheck: XCTestCase {
    private let out = ProcessInfo.processInfo.environment["SHOTS_DIR"] ?? NSTemporaryDirectory()
    private func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 0.8)
        let s = XCUIScreen.main.screenshot()
        let a = XCTAttachment(screenshot: s); a.name = name; a.lifetime = .keepAlways; add(a)
        try? s.pngRepresentation.write(to: URL(fileURLWithPath: out).appendingPathComponent("\(name).png"))
    }

    /// Settings › Mac shows no pair code (people found it meaningless), only a plain line saying why it isn't linked.
    func testReasonNoCode() {
        let app = XCUIApplication(); app.launchArguments = ["-setupDone", "YES"]; app.launch()
        let gear = app.buttons["Settings"]
        XCTAssert(gear.waitForExistence(timeout: 6), "no Settings button")
        gear.tap()
        XCTAssert(app.staticTexts["Mac"].waitForExistence(timeout: 4) || app.staticTexts["MAC"].exists, "no Mac section\n\(app.debugDescription)")
        XCTAssertFalse(app.staticTexts["Pair Code"].exists, "the pair code still shows")
        // The simulator has no iCloud, so the reason is that one; a phone shows the first thing that is really wrong.
        let why = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'iCloud'")).firstMatch
        XCTAssert(why.waitForExistence(timeout: 4), "no reason under the Mac section")
        XCTAssertFalse(why.label.lowercased().contains("pair code") || why.label.lowercased().contains("pairing key"), "jargon in the reason: \(why.label)")
        print("link: reason \(why.label)")
        shot("link-reason")
    }

    /// The customer's case: iOS asks about paste and Settings opens, nothing is changed there, and back in the app
    /// Continue still moves on to the last screen (before, it asked again and opened Settings again, forever).
    func testPasteNeverStuck() {
        XCUIApplication(bundleIdentifier: "com.apple.Preferences").terminate()
        UIPasteboard.general.string = "Gate B12 · Boarding 6:10"
        let app = XCUIApplication(); app.launchArguments = ["-freshSetup", "YES", "-setupDone", "NO", "-allowed", "NO"]; app.launch()
        let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let ask = NSPredicate(format: "label IN {'Allow Paste', 'Allow'}")
        func answer() { for _ in 0..<3 { let b = sb.buttons.matching(ask).firstMatch; if b.waitForExistence(timeout: 1.5) { b.tap() } else { break } } }
        app.buttons["Continue"].tap(); app.buttons["Continue"].tap(); Thread.sleep(forTimeInterval: 2); answer()
        guard app.staticTexts["Allow paste"].waitForExistence(timeout: 4) else { return XCTFail("not on the paste screen\n\(app.debugDescription)") }
        UIPasteboard.general.string = "Gate B12 · Boarding 6:10"
        app.buttons["Continue"].tap(); answer()
        // iOS asked: the app stays and says what's left, instead of jumping to Settings.
        XCTAssert(app.staticTexts["One more step"].waitForExistence(timeout: 4), "no One more step screen\n\(app.debugDescription)")
        let s = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCTAssert(s.state != .runningForeground, "Settings opened without the person tapping Open Settings")
        shot("link-paste-one-more-step")
        app.buttons["Open Settings"].tap()
        XCTAssert(s.wait(for: .runningForeground, timeout: 6), "Settings didn't open")
        shot("link-paste-settings")
        app.activate(); Thread.sleep(forTimeInterval: 1.5); answer()      // back without changing anything; iOS may ask again: Allow
        shot("link-paste-back")
        XCTAssert(app.buttons["Not Now"].isHittable, "no way on without allowing")
        app.buttons["Not Now"].tap()
        XCTAssert(app.staticTexts["Keep it open"].waitForExistence(timeout: 4), "Not Now didn't move on after Settings\n\(app.debugDescription)")
        shot("link-paste-moved-on")
    }

    /// The owner's report: Settings › Paste from Other Apps › Allow, and iOS quits the app (it does that when a privacy setting
    /// changes). Opened again, setup must carry on at the paste screen, saying Paste allowed, not start over at the first screen.
    func testAllowSurvivesRestart() {
        XCUIApplication(bundleIdentifier: "com.apple.Preferences").terminate()
        UIPasteboard.general.string = "Gate B12 · Boarding 6:10"
        let app = XCUIApplication(); app.launchArguments = ["-freshSetup", "YES", "-setupDone", "NO"]; app.launch()
        let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let ask = NSPredicate(format: "label IN {'Allow Paste', 'Allow'}")
        func answer() { for _ in 0..<3 { let b = sb.buttons.matching(ask).firstMatch; if b.waitForExistence(timeout: 1.5) { b.tap() } else { break } } }
        XCTAssert(app.buttons["Continue"].waitForExistence(timeout: 6))
        app.buttons["Continue"].tap(); app.buttons["Continue"].tap(); Thread.sleep(forTimeInterval: 2); answer()
        guard app.staticTexts["Allow paste"].waitForExistence(timeout: 4) else { return XCTFail("not on the paste screen\n\(app.debugDescription)") }
        UIPasteboard.general.string = "Gate B12 · Boarding 6:10"
        app.buttons["Continue"].tap(); answer()
        XCTAssert(app.buttons["Open Settings"].waitForExistence(timeout: 4), "no Open Settings after iOS asked")
        app.buttons["Open Settings"].tap()
        let s = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCTAssert(s.wait(for: .runningForeground, timeout: 6), "Settings didn't open")
        let paste = s.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Paste from Other Apps'")).firstMatch
        if !paste.waitForExistence(timeout: 4) {
            let apps = s.buttons["Apps"].exists ? s.buttons["Apps"] : s.staticTexts["Apps"]
            for _ in 0..<4 where !apps.isHittable { s.swipeUp() }
            apps.tap()
            let yo = s.descendants(matching: .any).matching(NSPredicate(format: "label == 'YummyOrange'")).firstMatch
            for _ in 0..<8 where !(yo.exists && yo.isHittable) { s.swipeUp() }
            if yo.exists { yo.tap() }
        }
        XCTAssert(paste.waitForExistence(timeout: 6), "no Paste from Other Apps row")
        paste.tap()
        let allow = s.descendants(matching: .any).matching(NSPredicate(format: "label == 'Allow'")).firstMatch
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        Thread.sleep(forTimeInterval: 1.5)
        print("restart: app state right after Allow \(app.state.rawValue) (1 = iOS quit it)")
        shot("restart-1-allowed-in-settings")
        // What a phone does: the app is quit, and the person opens it again from the icon.
        app.terminate()
        let again = XCUIApplication(); again.launchArguments = []; again.launchEnvironment = [:]; again.launch()
        print("restart: relaunched with \(again.launchArguments)")
        Thread.sleep(forTimeInterval: 2); answer()
        shot("restart-2-opened-again")
        XCTAssertFalse(again.staticTexts["One clipboard"].exists, "setup started over at the first screen")
        XCTAssert(again.staticTexts["Paste allowed"].waitForExistence(timeout: 6), "not back on the paste screen saying Paste allowed\n\(again.debugDescription)")
        again.buttons["Continue"].tap()
        XCTAssert(again.staticTexts["Keep it open"].waitForExistence(timeout: 4), "Continue didn't move on")
        again.buttons["Start"].tap()
        XCTAssert(again.buttons["Settings"].waitForExistence(timeout: 6), "setup didn't finish into the chat")
        shot("restart-3-done")
    }

    /// The crash in the owner's report: a Mac copy (Universal Clipboard) on the iPhone's clipboard. Reading it gave an empty list
    /// and the paste check fell over. Now the paste screen asks for a copy made on the iPhone, and coming back doesn't crash.
    func testMacCopyNoCrash() {
        UIPasteboard.general.items = [["com.apple.is-remote-clipboard": Data(), "public.utf8-plain-text": "from the Mac"]]
        let app = XCUIApplication(); app.launchArguments = ["-freshSetup", "YES", "-setupDone", "NO"]; app.launch()
        let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let ask = NSPredicate(format: "label IN {'Allow Paste', 'Allow'}")
        func answer() { for _ in 0..<3 { let b = sb.buttons.matching(ask).firstMatch; if b.waitForExistence(timeout: 1.5) { b.tap() } else { break } } }
        XCTAssert(app.buttons["Continue"].waitForExistence(timeout: 6))
        app.buttons["Continue"].tap(); app.buttons["Continue"].tap(); Thread.sleep(forTimeInterval: 2); answer()
        XCTAssert(app.staticTexts["Allow paste"].waitForExistence(timeout: 4), "not on the paste screen")
        UIPasteboard.general.items = [["com.apple.is-remote-clipboard": Data(), "public.utf8-plain-text": "from the Mac"]]
        app.buttons["Continue"].tap(); Thread.sleep(forTimeInterval: 1.5)
        XCTAssert(app.state == .runningForeground, "the app crashed on the paste check")
        XCTAssert(app.staticTexts["Copy a word in another app first, then tap Continue."].exists, "no copy-first note for a Mac copy")
        shot("mac-copy-1")
        // Away and back (the check that runs on return): still alive.
        XCUIDevice.shared.press(.home); Thread.sleep(forTimeInterval: 1); app.activate(); Thread.sleep(forTimeInterval: 2)
        XCTAssert(app.wait(for: .runningForeground, timeout: 4), "the app isn't back")
        XCTAssert(app.staticTexts["Allow paste"].waitForExistence(timeout: 4), "not on the paste screen after coming back")
        shot("mac-copy-2")
    }
}
