import XCTest

/// The real iOS Settings screens a person goes through to allow paste, for the moving guide in the app:
/// YummyOrange's page, then Paste from Other Apps set to Ask, then to Allow. Each picture comes with where the tapped rows are.
/// Simulator only (SHOTS_DIR); leaves the setting on Allow.
final class SettingsShots: XCTestCase {
    private let out = ProcessInfo.processInfo.environment["SHOTS_DIR"] ?? NSTemporaryDirectory()
    private var frames: [String: [Double]] = [:]
    private func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 1)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: out).appendingPathComponent("\(name).png"))
    }
    private func keep(_ name: String, _ e: XCUIElement) { let f = e.frame; frames[name] = [f.minX, f.minY, f.width, f.height] }
    func testCapture() {
        let mode = ProcessInfo.processInfo.environment["SHOTS_MODE"] ?? "light"
        // The way a person gets there: YummyOrange opens Settings on its own page.
        let s = XCUIApplication(bundleIdentifier: "com.apple.Preferences"); s.terminate()
        let yo = XCUIApplication(); yo.launchArguments = ["-openSettingsNow", "YES"]; yo.launch()
        XCTAssertTrue(s.wait(for: .runningForeground, timeout: 10), "Settings opened"); Thread.sleep(forTimeInterval: 2)
        // In the Simulator Settings opens on its home page: Apps (further down), then YummyOrange (near the end of the list).
        if !s.staticTexts["Paste from Other Apps"].exists {
            let apps = s.staticTexts["Apps"].firstMatch
            for _ in 0..<10 where !(apps.exists && apps.isHittable) { s.swipeUp(); Thread.sleep(forTimeInterval: 0.5) }
            XCTAssertTrue(apps.isHittable, "Apps in Settings"); apps.tap(); Thread.sleep(forTimeInterval: 1.5)
            let me = s.staticTexts["YummyOrange"].firstMatch
            for _ in 0..<14 where !(me.exists && me.isHittable) { s.swipeUp(); Thread.sleep(forTimeInterval: 0.5) }
            XCTAssertTrue(me.isHittable, "YummyOrange in Apps"); me.tap(); Thread.sleep(forTimeInterval: 1.5)
        }
        let paste = s.staticTexts["Paste from Other Apps"].firstMatch
        XCTAssertTrue(paste.waitForExistence(timeout: 5))
        // The pictures start from Ask, whatever an earlier run left it on.
        paste.tap(); Thread.sleep(forTimeInterval: 2)
        let first = s.cells.matching(NSPredicate(format: "label == 'Ask'")).firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 8)); first.tap(); Thread.sleep(forTimeInterval: 0.6)
        s.navigationBars.buttons.element(boundBy: 0).tap(); Thread.sleep(forTimeInterval: 1.5)
        XCTAssertTrue(paste.waitForExistence(timeout: 5)); keep("pasteText", paste)
        keep("pasteRow", s.cells.containing(.staticText, identifier: "Paste from Other Apps").firstMatch)
        shot("settings-app-\(mode)")
        paste.tap(); Thread.sleep(forTimeInterval: 2)
        let ask = s.cells.matching(NSPredicate(format: "label == 'Ask'")).firstMatch, allow = s.cells.matching(NSPredicate(format: "label == 'Allow'")).firstMatch
        XCTAssertTrue(ask.waitForExistence(timeout: 8)); ask.tap(); Thread.sleep(forTimeInterval: 0.8)
        keep("askRow", ask); keep("allowRow", allow)
        shot("settings-paste-ask-\(mode)")
        allow.tap(); Thread.sleep(forTimeInterval: 0.8)
        shot("settings-paste-allow-\(mode)")
        frames["screen"] = [0, 0, s.frame.width, s.frame.height]
        let d = try! JSONSerialization.data(withJSONObject: frames, options: [.prettyPrinted, .sortedKeys])
        try? d.write(to: URL(fileURLWithPath: out).appendingPathComponent("settings-frames-\(mode).json"))
        s.terminate()
    }
}
