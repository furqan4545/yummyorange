import XCTest

/// Walks through the app in the simulator and saves a picture of each screen (for checking against the design, the
/// in-app guide and the App Store). Run: xcodebuild test -scheme Shots with TEST_RUNNER_SHOTS_DIR set. Never on a real iPhone.
final class Shots: XCTestCase {
    private let out = ProcessInfo.processInfo.environment["SHOTS_DIR"] ?? NSTemporaryDirectory()
    private func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 0.8)
        let s = XCUIScreen.main.screenshot()
        // On a phone the picture rides in the test results (attachments); in the simulator it's also written to SHOTS_DIR.
        let a = XCTAttachment(screenshot: s); a.name = name; a.lifetime = .keepAlways; add(a)
        try? s.pngRepresentation.write(to: URL(fileURLWithPath: out).appendingPathComponent("\(name).png"))
    }
    func testApp() {
        let app = XCUIApplication(); app.launch()
        shot("1-chat")
        let search = app.searchFields.firstMatch
        if search.waitForExistence(timeout: 5) { search.tap(); search.typeText("invoice"); shot("2-search"); app.buttons.matching(NSPredicate(format: "label IN {'Cancel', 'Close'}")).firstMatch.tap() }
        let photo = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'From iPhone, IMG_2041'")).firstMatch
        if photo.waitForExistence(timeout: 3) { photo.tap(); shot("3-open"); app.buttons["Close"].tap() }
        let gear = app.buttons["Settings"]
        if gear.waitForExistence(timeout: 3) {
            gear.tap(); shot("4-settings")
            app.buttons["How to Use"].firstMatch.tap(); shot("5-how-to-use")
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Photos'")).firstMatch.tap(); shot("6-card")
        }
    }
}

extension Shots {
    /// First launch: the four setup screens (the saved "done" flag is overridden for this launch only).
    func testSetup() {
        let app = XCUIApplication(); app.launchArguments = ["-setupDone", "NO"]; app.launch()
        let go = app.buttons["Continue"]
        shot("s1-welcome"); go.tap()
        shot("s2-find"); go.tap()
        Thread.sleep(forTimeInterval: 1.5)
        // iOS may ask about the local network here.
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for b in ["Allow", "OK"] where springboard.buttons[b].exists { springboard.buttons[b].tap() }
        shot("s3-paste")
        app.buttons["Open Settings"].tap(); Thread.sleep(forTimeInterval: 2); app.activate()
        if app.buttons["Not Now"].waitForExistence(timeout: 3) { app.buttons["Not Now"].tap() } else if go.exists { go.tap() }
        shot("s4-window")
    }

    /// Real screenshots for the in-app guide, from Photos in the simulator (photos added with simctl addmedia first).
    /// Prints where Copy, YummyOrange and Send to Mac sit, so the tap marks can be drawn on.
    func testGuide() {
        let photos = XCUIApplication(bundleIdentifier: "com.apple.mobileslideshow"); photos.launch()
        if photos.buttons["Continue"].waitForExistence(timeout: 3) { photos.buttons["Continue"].tap() }
        for (pred, name) in [("label BEGINSWITH 'Photo, December'", "g-photo"), ("label BEGINSWITH 'Video, eleven'", "g-video")] {
            let cell = photos.images.matching(NSPredicate(format: pred)).firstMatch
            guard cell.waitForExistence(timeout: 5) else { print("guide: no \(name) cell"); continue }
            cell.tap(); Thread.sleep(forTimeInterval: 1.5)
            let share = photos.buttons["Share"]
            guard share.waitForExistence(timeout: 4) else { print("guide: no share\n\(photos.debugDescription)"); return }
            share.tap(); Thread.sleep(forTimeInterval: 3)
            shot(name)
            for e in photos.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] 'copy' OR label CONTAINS[c] 'yummy' OR label CONTAINS[c] 'send to mac' OR label CONTAINS[c] 'options'")).allElementsBoundByIndex {
                print("guide mark \(name): \(e.elementType.rawValue) '\(e.label)' \(e.frame)")
            }
            let close = photos.buttons.matching(NSPredicate(format: "label IN {'Close', 'Cancel'}")).firstMatch
            if close.exists { close.tap() } else { photos.swipeDown() }
            Thread.sleep(forTimeInterval: 1)
            let back = photos.buttons.matching(NSPredicate(format: "label IN {'Back', 'All Photos', 'Library', 'Close'}")).firstMatch
            if back.exists { back.tap() }
            Thread.sleep(forTimeInterval: 1)
        }
    }
}

extension Shots {
    /// Simulator only: setup screen 3's Open Settings, then Paste from Other Apps › Allow (what people are asked to do).
    func testAllowPaste() {
        let app = XCUIApplication(); app.launchArguments = ["-setupDone", "NO"]; app.launch()
        app.buttons["Continue"].tap(); app.buttons["Continue"].tap(); Thread.sleep(forTimeInterval: 2)
        shot("allow-0")
        guard app.buttons["Open Settings"].exists else { return }      // already allowed: screen 3 shows its tick
        app.buttons["Open Settings"].tap()
        let s = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        let paste = s.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Paste from Other Apps'")).firstMatch
        if !paste.waitForExistence(timeout: 4) {
            // Settings opened at its first page: Apps › YummyOrange.
            let apps = s.buttons["Apps"].exists ? s.buttons["Apps"] : s.staticTexts["Apps"]
            for _ in 0..<4 where !apps.isHittable { s.swipeUp() }
            apps.tap()
            let yo = s.descendants(matching: .any).matching(NSPredicate(format: "label == 'YummyOrange'")).firstMatch
            for _ in 0..<8 where !(yo.exists && yo.isHittable) { s.swipeUp() }
            if yo.exists { yo.tap() }
        }
        guard paste.waitForExistence(timeout: 6) else { print("allow: no paste row\n\(s.debugDescription)"); return }
        shot("allow-1"); paste.tap()
        let allow = s.descendants(matching: .any).matching(NSPredicate(format: "label == 'Allow'")).firstMatch
        if allow.waitForExistence(timeout: 3) { allow.tap() }
        shot("allow-2")
        app.activate(); Thread.sleep(forTimeInterval: 2); shot("allow-3")
    }
}

extension Shots {
    /// On the person's own iPhone (they asked for it): setup from the first screen to the chat, answering iOS's questions.
    func testDeviceSetup() {
        let app = XCUIApplication(); app.launch()
        let sb = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        func answer() {
            for _ in 0..<5 {
                var hit = false
                for b in ["Allow", "OK", "Allow Paste"] where sb.buttons[b].exists { sb.buttons[b].tap(); hit = true; Thread.sleep(forTimeInterval: 1) }
                for b in ["Allow Paste", "Allow"] where app.alerts.buttons[b].exists { app.alerts.buttons[b].tap(); hit = true; Thread.sleep(forTimeInterval: 1) }
                if !hit { break }
            }
        }
        let go = app.buttons["Continue"]
        if go.waitForExistence(timeout: 10) { shot("d1"); go.tap() }
        if go.waitForExistence(timeout: 5) { go.tap() }
        Thread.sleep(forTimeInterval: 2); answer(); Thread.sleep(forTimeInterval: 2); answer()
        shot("d3")
        if app.buttons["Open Settings"].exists {
            app.buttons["Open Settings"].tap()
            let s = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
            let paste = s.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Paste from Other Apps'")).firstMatch
            if !paste.waitForExistence(timeout: 5) {
                let apps = s.buttons["Apps"].exists ? s.buttons["Apps"] : s.staticTexts["Apps"]
                for _ in 0..<4 where !apps.isHittable { s.swipeUp() }
                apps.tap()
                let yo = s.descendants(matching: .any).matching(NSPredicate(format: "label == 'YummyOrange'")).firstMatch
                for _ in 0..<10 where !(yo.exists && yo.isHittable) { s.swipeUp() }
                if yo.exists { yo.tap() }
            }
            if paste.waitForExistence(timeout: 6) {
                paste.tap()
                let allow = s.descendants(matching: .any).matching(NSPredicate(format: "label == 'Allow'")).firstMatch
                if allow.waitForExistence(timeout: 3) { allow.tap() }
                shot("d-settings")
            } else { print("device: no paste row\n\(s.debugDescription)") }
            app.activate(); Thread.sleep(forTimeInterval: 2); answer()
        }
        shot("d3b")
        if go.waitForExistence(timeout: 4) { go.tap() } else if app.buttons["Not Now"].exists { app.buttons["Not Now"].tap() }
        if app.buttons["Start"].waitForExistence(timeout: 4) { app.buttons["Start"].tap() }
        Thread.sleep(forTimeInterval: 3); answer(); shot("d-chat")
    }
}

extension Shots {
    /// App Store pictures (6.9-inch simulator, demo history, a demo Mac linked over Wi-Fi).
    func testStore() {
        let app = XCUIApplication(); app.launchArguments = ["-allowed", "YES"]; app.launch(); Thread.sleep(forTimeInterval: 4)
        shot("store-1-chat")
        let search = app.searchFields.firstMatch
        if search.waitForExistence(timeout: 5) {
            search.tap(); Thread.sleep(forTimeInterval: 1.5); app.typeText("invoice"); Thread.sleep(forTimeInterval: 0.5)
            let go = app.keyboards.buttons.matching(NSPredicate(format: "label IN[c] {'search', 'Search'}")).firstMatch
            if go.exists { go.tap() }
            Thread.sleep(forTimeInterval: 1); shot("store-2-search")
            app.buttons.matching(NSPredicate(format: "label IN {'Cancel', 'Close'}")).firstMatch.tap()
        }
        app.buttons["Guide"].tap(); Thread.sleep(forTimeInterval: 1); shot("store-4-guide"); app.buttons["Done"].tap()
        app.buttons["Settings"].tap(); Thread.sleep(forTimeInterval: 1); shot("store-5-settings"); app.buttons["Done"].tap()
    }
    func testStoreWelcome() {
        let app = XCUIApplication(); app.launchArguments = ["-setupDone", "NO"]; app.launch(); Thread.sleep(forTimeInterval: 2)
        shot("store-0-welcome")
    }
    func testStoreTips() {
        let app = XCUIApplication(); app.launchArguments = ["-allowed", "YES"]; app.launch(); Thread.sleep(forTimeInterval: 3)
        shot("store-3-tips")
    }
}

extension Shots {
    func testStoreSearch() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        let search = app.searchFields.firstMatch
        guard search.waitForExistence(timeout: 5) else { return }
        search.tap(); Thread.sleep(forTimeInterval: 2)
        for c in "invoice" { app.typeText(String(c)); Thread.sleep(forTimeInterval: 0.25) }
        Thread.sleep(forTimeInterval: 0.5)
        let go = app.keyboards.buttons.matching(NSPredicate(format: "label IN[c] {'search', 'Search'}")).firstMatch
        if go.exists { go.tap() }
        Thread.sleep(forTimeInterval: 1); shot("store-2-search")
    }
}

extension Shots {
    func testMinimize() {
        let app = XCUIApplication(); app.launch(); Thread.sleep(forTimeInterval: 3)
        app.buttons["Minimize to Floating Window"].tap(); Thread.sleep(forTimeInterval: 3)
        print("minimize state: \(app.state.rawValue)")   // 4 = foreground, 3 = background, 2 = suspended
    }
}
