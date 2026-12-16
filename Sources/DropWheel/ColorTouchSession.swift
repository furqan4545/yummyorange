// Color Touch: hold something flat against the top of a MacBook's screen and it reads its color, with the camera off.
//
// The screen lights the object with bright white, goes black for a moment, then lights it again, while the light
// sensor beside the camera reads each step. The difference between the white and black readings is the screen's light
// bounced back off the object, so the room's own light cancels out. That bounced light becomes a color, which fills
// the screen and is copied.
//
// One session is one full-screen page on the MacBook's own screen. `ColorTouchSession.open()` starts one and
// `onClose` says when it's gone, so the app around it (the test app's main.swift, or YummyOrange) decides the rest.
//
// Keys (shown along the bottom, and clickable):
//   esc    close                  D  your colors             C  copy as hex, rgb or oklch
//   W      set white              ?  how it works            M  sound on or off
//   space  measure now
//   In your colors: click or use the arrow keys to choose, return copies, delete removes.
//
// Based on nocamera by Cody Collier (https://github.com/os6/nocamera), MIT License, Copyright (c) 2026 Cody Collier.
// Changed for YummyOrange: a class rather than a script, so it can open and close inside an app; every sensor setting
// put back on close; your colors kept between sessions; Reduce Motion respected; YummyOrange's name in the corner.
import AppKit

/// A panel that takes the keyboard without needing the app to come forward: YummyOrange lives in the menu bar, and
/// macOS may keep the app that was in front active, which would leave the page deaf to esc and not measuring.
private final class CTWindow: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class ColorTouchSession: NSObject {
    enum OpenError: Error {
        case lidClosed, notLaptop, noSensor
        var title: String {
            switch self {
            case .lidClosed: return "Open your MacBook's lid"
            case .notLaptop: return "Detect Colors needs a MacBook"
            case .noSensor: return "This Mac has no light sensor Detect Colors can read"
            }
        }
        var detail: String {
            switch self {
            case .lidClosed: return "Detect Colors reads the light sensor next to the camera, so it needs the MacBook's own screen."
            case .notLaptop: return "It reads the light sensor beside a MacBook's camera, so it can't run on this Mac."
            case .noSensor: return "It needs a MacBook with True Tone: a MacBook Pro from 2018 on, or a MacBook Air from 2019 on."
            }
        }
    }

    /// Called once the session has closed. `true`: the built-in screen changed size, so open a new one laid out for it.
    var onClose: (_ reopen: Bool) -> Void = { _ in }

    /// Opens Color Touch on the MacBook's own screen.
    static func open() -> Result<ColorTouchSession, OpenError> {
        guard let screen = NSScreen.ctBuiltIn else { return .failure(CTPower.isLaptop ? .lidClosed : .notLaptop) }
        let sensor = CTLightSensor()
        guard sensor.find() else { return .failure(.noSensor) }
        let s = ColorTouchSession(screen: screen, sensor: sensor)
        s.show()
        return .success(s)
    }

    // MARK: state

    private enum S { case watching, hold, scan, pour }
    private enum Lock { case rise, cover, probe, tint }           // how it knew something was there

    private let screen: NSScreen
    private let displayID: CGDirectDisplayID
    private let W: CGFloat, H: CGFloat
    private let promptY: CGFloat
    private let sensor: CTLightSensor
    private let motion = CTMotion()
    private let sfx = CTSound()
    private let win: CTWindow
    private let root: NSView
    private let light: CTLightView
    private var closed = false
    private var timer: Timer?
    private var keyMonitor: Any?
    private var observers: [(NotificationCenter, NSObjectProtocol)] = []
    private var savedPresentation: NSApplication.PresentationOptions = []
    private let started = Date()

    private let store = ColorTouchStore.shared
    private var picks: [CTPick] { store.picks }
    private var fmt = 0
    private var ref: CTV3 = CTColor.factoryWhite
    private var sawColor = false, noColorShown = false
    private var lastBounce: CTV3?
    private var setting = -1.0, dimBlocked = false, brightNow = -1.0, lastBrightCheck = Date.distantPast, holdBright = 0.7

    // The steps: watching → hold (something is close and still) → scan (bright white, one black blink, white again)
    // → pour (the color fills the screen) → watching again, over the new color.
    //
    // How it knows something is there. `room` is what the sensor reads with nothing close. It's learned only while
    // nothing is close and kept until the screen or the room changes.
    //
    // In a dim room the screen is the main light, so a thing held to the glass reads well above the room: the screen's
    // light bounces back off it. "There" is far above the room and "gone" is back near it, with a gap between the two
    // lines, so a reading that wobbles near one of them can't flip back and forth. A reading that falls is the room
    // getting darker (or the screen, once a color fills it), so the room level follows it down.
    //
    // In a lit room the room's light is most of the reading. A thing pressed flat blocks that light and bounces back
    // the screen's, and the two can come out about even, so the level alone can miss it. Two more signs are used there:
    //   - a deep fall below the room (something covering the sensor), and
    //   - a probe: every 1.3 seconds the glow brightens for a moment. Room light doesn't change with the glow, but light
    //     bounced off something against the glass does. If the reading rises with the glow, something is there.
    //
    // After a measurement it waits for the thing to be taken away before it will measure again.
    private var state = S.watching, t0 = Date(), near = 0, settingWhite = false, measureNow = false, lockKind = Lock.rise, byKey = false
    private var bg: CTV3 = (1, 1, 1), chip: CTV3?, newC: CTV3 = (1, 1, 1), prox = 0.0, lastSensorText = Date.distantPast
    private var recent: [Double] = [], samples: [[CTV3]] = [[], [], []], scanPeak = 1.0, edr = 1.0, live: CTV3 = (0, 0, 0)
    private var room = -1.0, armed = true, awayFrames = 0, fails = 0, liftHintAt = Date.distantFuture, lastCancel = Date.distantPast
    /// The room's light as X, Y, Z, learned alongside `room`: its color tells a screen held up from the room (a screen's
    /// light is colored, a room's is white).
    private var roomXYZ: CTV3 = (0, 0, 0)
    private var newScreen = false                                  // the color being poured came from a screen's own light
    private func follow(_ k: Double, _ v: CTV3) {
        room += k * (v.1 - room)
        roomXYZ = (roomXYZ.0 + k * (v.0 - roomXYZ.0), roomXYZ.1 + k * (v.1 - roomXYZ.1), roomXYZ.2 + k * (v.2 - roomXYZ.2))
    }
    private func learnRoom(_ v: CTV3) { room = v.1; roomXYZ = v; recent = [v.1] }
    private var cooldownUntil = Date().addingTimeInterval(0.6), msgUntil: Date?, wasMoving = false, nextFind = Date().addingTimeInterval(1)
    private let LIT = 25.0                                        // a room this bright (with the white page) counts as lit
    private func lit() -> Bool { room >= LIT }
    private func presentLine() -> Double { max(room * 1.8, room + 10) }
    private func awayLine() -> Double { max(room * 1.35, room + 5) }
    private func coverLine() -> Double { lit() ? room * 0.45 : -1 }

    // The probe (lit rooms only) compares the reading just before the glow brightens with the reading at its peak. What
    // a probe adds with nothing there (the glow's own light reaching the sensor) is learned as it goes: it's taken as
    // the second smallest of the last eight. Until a scan has confirmed one, it's assumed to be at most 10%.
    private let PROBE = 0.6
    private var probeAt = Date(), probePre: [Double] = [], probeTop: [Double] = [], probeDeltas: [Double] = []
    private var probeCalibrated = false, probeLast = 0.0, probeBase = 0.0, probeStrong = false
    private var hits = 0, nopes = 0, lastProbe: Bool?, probeSaysThere = false

    // The scan's three steps: white (rising from the page's white), black (the blink), then white again. The last TAIL
    // seconds of each step are read.
    private let STEPS: [Double] = [0.55, 0.45, 0.45], RAMP = 0.12, TAIL = 0.2, HOLD = 0.45
    private var POUR: Double { reduceMotion ? 0.6 : 1.25 }
    private var TOTAL: Double { HOLD + STEPS.reduce(0, +) }       // about two seconds from "Hold still" to the color
    private var hintNow = "", lastStep = -1, flashID = 0, hoverSince: Date?, hoverScan = false, hoverQuietUntil = Date.distantPast
    private var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

    private static let PROMPT = "Hold something over the camera"
    private static let SUB = "Right where it glows, touching or just above it.\nThe screen blinks once, then shows its color."
    private static let whiteKey = "colortouch.white"

    // MARK: the page

    private let prompt = ColorTouchSession.label(24, .medium), copied = ColorTouchSession.label(14, .medium)
    private let name = ColorTouchSession.label(56, .semibold), meta = ColorTouchSession.label(15, mono: true)
    private let sensorL = ColorTouchSession.label(11, mono: true), brand = ColorTouchSession.label(13)
    private let sub = ColorTouchSession.label(15)
    private let arrow = NSImageView()
    private let pill = NSView()
    private let hintBar = NSStackView()
    private var hintButtons: [(CTKeyButton, String, String)] = []
    private let PW: CGFloat
    private let progWrap: NSView
    private let progLabel = ColorTouchSession.label(14, .medium)
    private let track = CALayer(), fill = CALayer()
    private let deck: CTDeckView
    private let how: CTHowView

    private static func label(_ size: CGFloat, _ w: NSFont.Weight = .regular, mono: Bool = false) -> NSTextField {
        let l = NSTextField(labelWithString: "")
        l.font = mono ? NSFont.monospacedSystemFont(ofSize: size, weight: w) : NSFont.systemFont(ofSize: size, weight: w)
        l.textColor = NSColor(white: 0.07, alpha: 1); l.alphaValue = 0
        return l
    }

    private init(screen: NSScreen, sensor: CTLightSensor) {
        self.screen = screen
        self.sensor = sensor
        displayID = screen.ctDisplayID ?? CGMainDisplayID()
        W = screen.frame.width; H = screen.frame.height
        // Everything it says while you hold something up sits in the lower half, since the top is covered.
        promptY = round(H * 0.36)
        win = CTWindow(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        win.hidesOnDeactivate = false; win.becomesKeyOnlyIfNeeded = false
        root = NSView(frame: NSRect(x: 0, y: 0, width: W, height: H))
        light = CTLightView(frame: root.bounds)
        PW = round(min(560, W * 0.4))
        progWrap = NSView(frame: NSRect(x: W / 2 - PW / 2, y: promptY - 40, width: PW, height: 44))
        deck = CTDeckView(frame: root.bounds)
        how = CTHowView(frame: root.bounds, notchDepth: screen.safeAreaInsets.top)
        super.init()
        if let a = UserDefaults.standard.array(forKey: Self.whiteKey) as? [Double], a.count == 3 { ref = (a[0], a[1], a[2]) }
        build()
    }

    private func build() {
        win.backgroundColor = .white; win.isReleasedWhenClosed = false
        // Above the menu bar: YummyOrange is a menu-bar app, so hiding the menu bar (presentationOptions) only works
        // while it is the active app, and the menu bar would cover the strip that lights the object. On the Space
        // in use, a full-screen app's included.
        win.level = .screenSaver
        win.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        win.title = "Detect Colors"
        win.contentView = root
        root.addSubview(light)
        prompt.alignment = .center; copied.alignment = .center; sensorL.alignment = .right
        prompt.frame = NSRect(x: 0, y: promptY, width: W, height: 58)
        pill.frame = NSRect(x: W / 2 - 52, y: promptY + 96, width: 104, height: 30)
        pill.wantsLayer = true; pill.layer?.cornerRadius = 15; pill.alphaValue = 0
        copied.frame = NSRect(x: 0, y: 6, width: 104, height: 18); copied.alphaValue = 1
        pill.addSubview(copied)
        name.frame = NSRect(x: 53, y: 104 + 28, width: W * 0.6, height: 68)
        meta.frame = NSRect(x: 56, y: 104, width: W / 2, height: 22)
        sensorL.frame = NSRect(x: W / 2, y: 66, width: W / 2 - 40, height: 16)   // above the keys, so they never overlap
        brand.frame = NSRect(x: 56, y: 33, width: 260, height: 20)
        for v in [prompt, pill, name, meta, sensorL, brand] as [NSView] { root.addSubview(v) }
        sub.alignment = .center; sub.frame = NSRect(x: W / 2 - 340, y: promptY - 88, width: 680, height: 84)
        sub.maximumNumberOfLines = 3; sub.lineBreakMode = .byWordWrapping
        arrow.image = NSImage(systemSymbolName: "arrow.up", accessibilityDescription: nil)
        arrow.symbolConfiguration = .init(pointSize: 20, weight: .regular)
        arrow.frame = NSRect(x: W / 2 - 14, y: promptY + 62, width: 28, height: 28); arrow.alphaValue = 0
        root.addSubview(sub); root.addSubview(arrow)

        hintBar.orientation = .horizontal; hintBar.spacing = 22; hintBar.alphaValue = 0
        addHint("esc", "Close") { [weak self] in self?.escape() }
        addHint("D", "Your colors") { [weak self] in self?.sfx.play("tick"); self?.toggleDeck() }
        addHint("C", "Copy as hex, rgb or oklch") { [weak self] in self?.cycleFormat() }
        addHint("W", "Set white") { [weak self] in self?.setWhite() }
        addHint("?", "How it works") { [weak self] in self?.toggleHow() }
        addHint("M", "Sound on") { [weak self] in self?.toggleSound() }
        root.addSubview(hintBar)

        // Progress while you hold it up: one long line just under the word, from the moment it finds something to the
        // color. It stays on screen through the black blink, since the sensor only sees the light at the top.
        progWrap.alphaValue = 0
        progLabel.alphaValue = 1; progLabel.alignment = .center
        progLabel.textColor = NSColor(white: 0.45, alpha: 1); progLabel.frame = NSRect(x: 0, y: 14, width: PW, height: 20)
        progWrap.wantsLayer = true; progWrap.addSubview(progLabel)
        track.frame = CGRect(x: 0, y: 0, width: PW, height: 4); track.cornerRadius = 2; track.backgroundColor = NSColor(white: 0.5, alpha: 0.28).cgColor
        fill.frame = CGRect(x: 0, y: 0, width: 0, height: 4); fill.cornerRadius = 2; fill.backgroundColor = NSColor(white: 0.5, alpha: 1).cgColor
        progWrap.layer?.addSublayer(track); progWrap.layer?.addSublayer(fill)
        root.addSubview(progWrap)

        deck.cardsShown = max(1, min(7, Int(W - 68) / 228))
        deck.isHidden = true
        deck.picks = { [weak self] in self?.picks ?? [] }
        deck.format = { [weak self] in self?.fmt ?? 0 }
        deck.onCopy = { [weak self] in self?.deckCopy() }
        root.addSubview(deck)
        how.isHidden = true
        how.onBack = { [weak self] in self?.toggleHow() }
        root.addSubview(how)
        paintChrome(); sayIdle(); chrome(true, 0.8)
    }

    private func show() {
        holdBright = CTBrightness.hold(displayID)   // brightness held while it's open; the user's level comes back on close
        win.setFrame(screen.frame, display: true)
        savedPresentation = NSApp.presentationOptions
        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)
        NSApp.presentationOptions = [.hideDock, .hideMenuBar]
        NSCursor.setHiddenUntilMouseMoves(true)
        sfx.start()
        motion.start()
        log("open: \(Self.machine()), brightness \(CTBrightness.setting(displayID).map { String(format: "%.0f%%", $0 * 100) } ?? "?"), white \(ref == CTColor.factoryWhite ? "factory" : "your own")")

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] e in
            guard let self, !self.closed, e.window === self.win else { return e }
            self.key(e)
            return nil
        }
        let nc = NotificationCenter.default, ws = NSWorkspace.shared.notificationCenter
        func on(_ c: NotificationCenter, _ n: Notification.Name, object: AnyObject? = nil, _ f: @escaping (ColorTouchSession) -> Void) {
            observers.append((c, c.addObserver(forName: n, object: object, queue: .main) { [weak self] _ in if let self, !self.closed { f(self) } }))
        }
        // Another window or app in front (Cmd-Tab, another YummyOrange window): the screen light it was using is gone,
        // so stop cleanly, and give back the menu bar and the Dock. Clicking the page brings it all back.
        on(nc, NSWindow.didResignKeyNotification, object: win) { s in
            if s.state == .hold || s.state == .scan { s.backToWatching(cool: 0.6); s.sfx.stopRise() }
            NSApp.presentationOptions = s.savedPresentation
        }
        on(nc, NSWindow.didBecomeKeyNotification, object: win) { s in
            NSApp.presentationOptions = [.hideDock, .hideMenuBar]
            s.cooldownUntil = Date().addingTimeInterval(0.6); if s.state == .hold { s.backToWatching(cool: 0.6) }
        }
        // YummyOrange quitting with the page open: put the sensors back first
        on(nc, NSApplication.willTerminateNotification) { s in s.close() }
        // after the Mac sleeps or the display wakes, the room may have changed: learn it again
        for n in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification] {
            on(ws, n) { s in s.room = -1; s.cooldownUntil = Date().addingTimeInterval(1); if s.state == .hold { s.backToWatching(cool: 1) } }
        }
        // The lid closed with a display plugged in, a display came or went, or the resolution changed. Checked again a
        // second later, since screens can disappear for a moment while macOS rearranges them. This also fires whenever
        // the screen's HDR range changes, which every scan causes, so it acts only when the screen is really gone or
        // has changed size.
        on(nc, NSApplication.didChangeScreenParametersNotification) { s in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak s] in s?.screensChanged() }
        }
        let t = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    /// Detect Colors chosen again while the page is open: bring it back to the front.
    func bringToFront() {
        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)
    }

    /// Closes the page and puts back everything it changed.
    func close(reopen: Bool = false) {
        guard !closed else { return }
        closed = true
        timer?.invalidate(); timer = nil
        if let m = keyMonitor { NSEvent.removeMonitor(m); keyMonitor = nil }
        for (c, o) in observers { c.removeObserver(o) }
        observers = []
        sfx.stop(); motion.stop(); sensor.stop()
        CTBrightness.release(displayID)
        NSApp.presentationOptions = savedPresentation
        win.orderOut(nil); win.close()
        log("close: \(picks.count) colors kept")
        onClose(reopen)
    }

    private func screensChanged() {
        guard !closed else { return }
        guard let s = NSScreen.ctBuiltIn else { close(); return }
        if s.frame.size != screen.frame.size { close(reopen: true) }
        else if s.frame != win.frame { win.setFrame(s.frame, display: true) }
    }

    // MARK: words

    private func fade(_ v: NSView, _ a: CGFloat, _ d: Double = 0.45) {
        NSAnimationContext.runAnimationGroup { c in
            c.duration = d; c.timingFunction = CAMediaTimingFunction(controlPoints: 0.23, 1, 0.32, 1)   // a strong ease-out
            v.animator().alphaValue = a
        }
    }
    private func overlayOpen() -> Bool { !deck.isHidden || !how.isHidden }

    private func inkNow(gray: Bool = false) -> NSColor {
        if let c = chip { return CTColor.ns(CTColor.ink(c), gray ? 0.82 : 1) }
        return NSColor(white: gray ? 0.36 : 0.07, alpha: 1)
    }
    /// The prompt: one large centered line, with up to three lines of plain instructions under it.
    private func say(_ s: String, gray: Bool = false, sub subText: String = "") {
        let center = NSMutableParagraphStyle(); center.alignment = .center
        prompt.attributedStringValue = NSAttributedString(string: s, attributes: [
            .font: NSFont.systemFont(ofSize: 46, weight: .semibold), .kern: -1.3, .foregroundColor: inkNow(gray: gray), .paragraphStyle: center])
        fade(prompt, 1)
        let lines = NSMutableParagraphStyle(); lines.alignment = .center; lines.lineHeightMultiple = 1.3
        let subInk: NSColor = chip.map { CTColor.ns(CTColor.smallInk($0)) } ?? NSColor(white: 0.27, alpha: 1)
        sub.attributedStringValue = NSAttributedString(string: subText, attributes: [
            .font: NSFont.systemFont(ofSize: 18), .foregroundColor: subInk, .paragraphStyle: lines])
        fade(sub, subText.isEmpty ? 0 : 1)
    }
    private func scanWord(_ s: String, onBlack: Bool) {
        let center = NSMutableParagraphStyle(); center.alignment = .center
        prompt.attributedStringValue = NSAttributedString(string: s, attributes: [
            .font: NSFont.systemFont(ofSize: 46, weight: .semibold), .kern: -1.3,
            .foregroundColor: NSColor(white: onBlack ? 0.5 : 0.3, alpha: 1), .paragraphStyle: center])
        prompt.alphaValue = 1
    }
    private func sayIdle() {
        if chip == nil { say(Self.PROMPT, sub: Self.SUB); fade(arrow, 1) }
        else { say("Hold up the next thing", gray: true); fade(arrow, 0) }
    }
    private func sayWhite() {
        say("Hold something white over the camera", sub: "Paper, a white shirt, a napkin. Every color is then measured against it.")
    }

    // MARK: the corner pieces and the keys, in the chip's text color or gray on the white page

    private func addHint(_ key: String, _ what: String, _ run: @escaping () -> Void) {
        let b = CTKeyButton { [weak self] in if (self?.hintBar.alphaValue ?? 0) > 0.5 { run() } }   // hidden while measuring
        b.setAccessibilityLabel(what)
        hintBar.addArrangedSubview(b); hintButtons.append((b, key, what))
    }
    private func paintHints(_ ink: NSColor) {
        for (b, key, label) in hintButtons {
            let what = key == "esc" && overlayOpen() ? "Back" : label
            let a = NSMutableAttributedString(string: key + "  ", attributes: [.font: NSFont.monospacedSystemFont(ofSize: 12, weight: .semibold), .foregroundColor: ink])
            a.append(NSAttributedString(string: what, attributes: [.font: NSFont.systemFont(ofSize: 13), .foregroundColor: chip == nil ? ink.withAlphaComponent(0.8) : ink]))
            b.attributedTitle = a
            b.setAccessibilityLabel(what)
        }
    }
    private func paintBrand(_ ink: NSColor) {
        let t = NSMutableAttributedString(string: "YummyOrange", attributes: [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: ink])
        t.append(NSAttributedString(string: "   Detect Colors", attributes: [.font: NSFont.systemFont(ofSize: 13), .foregroundColor: chip == nil ? ink.withAlphaComponent(0.7) : ink]))
        brand.attributedStringValue = t
        brand.frame.size.width = ceil(t.size().width) + 4
        layoutHints()
    }
    /// Centered, unless that would run into the name on a narrow screen (or one set to larger text).
    private func layoutHints() {
        let w = hintBar.fittingSize.width
        hintBar.frame = NSRect(x: max(W / 2 - w / 2, brand.frame.maxX + 28), y: 30, width: w, height: 24)
    }
    private func hintInk() -> NSColor { deck.isHidden ? (chip.map { CTColor.ns(CTColor.smallInk($0)) } ?? NSColor(white: 0.2, alpha: 1)) : NSColor(white: 0.2, alpha: 1) }
    /// The progress line and the brightness meter: the page's small-text color, so they read on any color.
    private var progressInk: NSColor { chip.map { CTColor.ns(CTColor.smallInk($0)) } ?? NSColor(white: 0.45, alpha: 1) }
    private func paintChrome() {
        let k: NSColor = chip.map { CTColor.ns(CTColor.smallInk($0)) } ?? NSColor(white: 0.07, alpha: 1)
        paintHints(chip == nil ? NSColor(white: 0.2, alpha: 1) : k)
        paintBrand(chip == nil ? NSColor(white: 0.12, alpha: 1) : k)
        sensorL.textColor = chip == nil ? NSColor(white: 0.4, alpha: 1) : k
        arrow.contentTintColor = chip == nil ? NSColor(white: 0.07, alpha: 0.5) : k.withAlphaComponent(0.7)
        tintProgress(progressInk)
    }
    private func chrome(_ on: Bool, _ d: Double = 0.45) { for v in [brand, sensorL, hintBar] as [NSView] { fade(v, on ? 1 : 0, d) } }
    private func showLabels(_ on: Bool) { for v in [name, meta] as [NSView] { fade(v, on && chip != nil ? 1 : 0, 0.3) } }
    private func note(_ s: String, sub subText: String = "", for secs: Double = 3) {
        say(s, gray: false, sub: subText); fade(arrow, 0); msgUntil = Date().addingTimeInterval(secs)
        announce(subText.isEmpty ? s : s + ". " + subText.replacingOccurrences(of: "\n", with: " "))
    }
    /// VoiceOver says it (once: a repeat of the last thing said is skipped, so hints that come and go don't chatter).
    private var lastAnnounced = ""
    private func announce(_ s: String) {
        guard s != lastAnnounced else { return }
        lastAnnounced = s
        NSAccessibility.post(element: win, notification: .announcementRequested,
                             userInfo: [.announcement: s, .priority: NSAccessibilityPriorityLevel.high.rawValue])
    }

    private func placeProgress(underSub: Bool) { progWrap.setFrameOrigin(NSPoint(x: W / 2 - PW / 2, y: underSub ? promptY - 150 : promptY - 40)) }
    private func tintProgress(_ c: NSColor) {
        progLabel.textColor = c; fill.backgroundColor = c.cgColor; track.backgroundColor = c.withAlphaComponent(0.25).cgColor
    }
    private func progress(_ f: Double, _ text: String) {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        fill.frame = CGRect(x: 0, y: 0, width: PW * max(0, min(1, f)), height: 4)
        CATransaction.commit()
        if progLabel.stringValue != text { progLabel.stringValue = text }
    }

    /// A small pill for short messages, tinted faintly with its own text color so it sits lightly on the color under it.
    private func flash(_ text: String, on under: CTV3? = nil, sound: String = "pop") {
        let c = under ?? chip ?? (1, 1, 1), k = CTColor.ns(CTColor.smallInk(c))
        let t = NSMutableAttributedString()
        if let check = NSImage(systemSymbolName: "checkmark", accessibilityDescription: nil)?
            .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 11, weight: .bold).applying(.init(paletteColors: [k]))) {
            let a = NSTextAttachment(); a.image = check
            a.bounds = NSRect(x: 0, y: -1, width: check.size.width, height: check.size.height)
            t.append(NSAttributedString(attachment: a)); t.append(NSAttributedString(string: "  "))
        }
        let center = NSMutableParagraphStyle(); center.alignment = .center
        t.append(NSAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: 14, weight: .medium), .foregroundColor: k]))
        t.addAttribute(.paragraphStyle, value: center, range: NSRange(location: 0, length: t.length))
        copied.attributedStringValue = t
        let tw = ceil(t.size().width) + 34
        pill.frame = NSRect(x: W / 2 - tw / 2, y: deck.isHidden ? promptY + 96 : 150, width: tw, height: 30); copied.frame = NSRect(x: 0, y: 6, width: tw, height: 18)
        pill.layer?.backgroundColor = CTColor.ns(CTColor.ink(c), CTColor.isLight(c) ? 0.08 : 0.18).cgColor
        pill.layer?.borderColor = CTColor.ns(CTColor.ink(c), CTColor.isLight(c) ? 0.14 : 0.24).cgColor; pill.layer?.borderWidth = 1
        root.addSubview(pill, positioned: .above, relativeTo: nil)
        fade(pill, 1, 0.25); sfx.play(sound)
        flashID += 1; let id = flashID
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            if let self, id == self.flashID { self.fade(self.pill, 0, 0.2) }    // leaves faster than it came
        }
    }
    private func copy(_ c: CTV3) {
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(CTColor.formats[fmt](c), forType: .string)
    }
    /// The color's value, large: hex, rgb or oklch (C switches); the longer ones are set a little smaller.
    private func setValue(_ c: CTV3) {
        let v = CTColor.formats[fmt](c)
        name.attributedStringValue = NSAttributedString(string: v, attributes: [
            .font: NSFont.systemFont(ofSize: fmt == 0 ? 56 : 40, weight: .semibold), .kern: fmt == 0 ? -1.0 : -0.5,
            .foregroundColor: name.textColor ?? .black])
    }
    private func showChip(_ c: CTV3) {
        let k = CTColor.ink(c), inkC = CTColor.ns(k)
        let p = store.add(c, screen: newScreen, light: lastBounce)
        meta.stringValue = p.caption
        name.textColor = inkC
        setValue(c)
        meta.textColor = CTColor.ns(CTColor.smallInk(c)); paintChrome()
        copy(c)
        for v in [name, meta] as [NSView] { fade(v, 1, 0.5) }; chrome(true, 0.5)
        flash("Copied " + CTColor.formats[fmt](c))
        name.setAccessibilityLabel("Color \(CTColor.hex(c)), copied")
        announce("\(CTColor.formats[fmt](c)), copied")
    }

    // MARK: the sequence

    private func backToWatching(cool: Double) {
        state = .watching; near = 0; bg = chip ?? (1, 1, 1); recent = []; measureNow = false
        cooldownUntil = Date().addingTimeInterval(cool)
        chrome(true); showLabels(true); fade(progWrap, 0, 0.25); hintNow = ""; paintChrome(); sfx.stopRise()
        resetProbe(Date().addingTimeInterval(cool + 0.3))
    }
    private func startScan() {
        state = .scan; t0 = Date(); samples = [[], [], []]; lastStep = -1
        for v in [sub, arrow, pill, name, meta, sensorL, brand, hintBar] as [NSView] { v.alphaValue = 0 }
        scanWord("Lighting it", onBlack: false); announce("Measuring. The screen blinks once.")
        // Light the object with everything the screen can give: it asks for more than any screen can show, so the light
        // is about the same whatever the brightness setting (above half).
        edr = max(1, Double(screen.maximumExtendedDynamicRangeColorComponentValue)); scanPeak = 16
        setting = CTBrightness.setting(displayID) ?? -1
        tintProgress(NSColor(white: 0.5, alpha: 1))       // reads on both the white and the black
    }
    private func finishScan() {
        let wasHover = hoverScan; hoverScan = false
        guard samples.allSatisfy({ $0.count >= 4 }) else {
            log("scan: too few readings \(samples.map(\.count)), trying again")
            backToWatching(cool: 0.6); sfx.play("fail"); note("Trying again", sub: "Keep holding it still.")
            return
        }
        let w1 = CTColor.mean(samples[0]), b = CTColor.mean(samples[1]), w2 = CTColor.mean(samples[2])
        let w = ((w1.0 + w2.0) / 2, (w1.1 + w2.1) / 2, (w1.2 + w2.2) / 2)
        let dMean = (max(w.0 - b.0, 0), max(w.1 - b.1, 0), max(w.2 - b.2, 0))
        let drift = abs(w1.1 - w2.1) / max(w.1 - b.1, 1e-6)          // the object moved if the two whites disagree
        // Only closer or a little away (the same color, brighter or darker) counts as steady: the closer reading is kept.
        // In a lit room, a black reading far below the room's means something is laid right on the sensor, shutting the
        // room out. Then even a weak bounce is that thing's color (a dark cloth, or a thick one pressed flat), not the
        // room: on an M5 Pro a dark cloth laid on it read black 1 to 8 against a room of 248 and bounced back 2 to 12% of
        // white, which the 7% line threw away as "nothing came back".
        // Sealed (black next to nothing): a dark cloth laid flat read 4 to 5 against a white of 674, steadily blue.
        let covered = lit() && b.1 < room * 0.3, sealed = lit() && b.1 < room * 0.02
        let floor = covered || sealed ? 0.002 : 0.07   // something on the sensor: any light that comes back is its color
        let settled = CTColor.settle(w1: w1, b: b, w2: w2, ref: ref, floor: floor), moved = settled.moved
        let d = moved ? dMean : settled.bounce
        // A screen (a phone, a tablet) makes its own light. With the Mac dark the sensor still sees it, and it's colored
        // the way no room lamp is, or far brighter than the room. Its glass mirrors the Mac's light away, so little
        // bounces back. On an M5 Pro a phone showing pink left 83 to 205 with the Mac dark and bounced back 8 to 15% of
        // white, while things held up left 8 to 35 and bounced back 30 to 70%. So for a screen the color is the light
        // it made, not the light that bounced off it.
        // Room lamps sit about 0.003 off the line of white lights; pink on a phone 0.02 to 0.07, blue 0.1. The light must
        // also differ from the room's own (learned with nothing close), so an odd lamp alone never reads as a screen.
        let offWhite = CTColor.offWhite(b) ?? 0, notRoom = CTColor.uvDistance(b, roomXYZ) ?? 0
        let glowing = b.1 > max(6, room * 0.35) && ((offWhite > 0.012 && notRoom > 0.012) || b.1 > max(room * 2.2, room + 40))
        let fromScreen = glowing && d.1 < ref.1 * 0.25 && !settingWhite
        func scanLog(_ result: String) {
            log(String(format: "scan: brightness %.0f%%, headroom %.2f, room %.1f (X %.1f Z %.1f), white Y %.1f / %.1f, black X %.1f Y %.1f Z %.1f (off white %.3f, from room %.3f), bounced X %.1f Y %.1f Z %.1f, drift %.0f%%, found by %@ → %@",
                       setting * 100, edr, room, roomXYZ.0, roomXYZ.2, w1.1, w2.1, b.0, b.1, b.2, offWhite, notRoom, d.0, d.1, d.2, drift * 100,
                       byKey ? "space" : "\(lockKind)", result))
        }
        if fromScreen {
            fails = 0; newScreen = true; newC = CTColor.screenRGB(b)
            scanLog(CTColor.hex(newC) + " from a screen")
            gotIt(b); return
        }
        // In a lit room, a black reading still near the room's level means nothing covered the sensor, so a weak bounce
        // is the screen's own light coming back off the room (and whoever sits there), not off something held up. On an
        // M5 Pro, an empty scan at 80% brightness read room 179, black 141 and a bounce of 7.3% of white, just over the
        // 7% line; things held up bounced back 40 to 70%.
        let uncovered = lit() && b.1 > room * 0.7 && d.1 < ref.1 * 0.12   // 12%: a hand a little away still counts
        if d.1 < ref.1 * floor || uncovered {
            scanLog(uncovered ? "nothing came back (sensor uncovered)" : "nothing came back")
            room = -1                      // nothing was there after all, so learn the room again from the lit page
            if wasHover { hoverQuietUntil = Date().addingTimeInterval(5) }   // and don't measure a hover again for a while
            if lockKind == .probe && !byKey { probeCalibrated = true; probeDeltas = [probeLast * 1.2] }   // this is what an empty probe looks like
            backToWatching(cool: 1.2); sfx.play("fail")
            if setting >= 0 && setting < 0.45 {
                note("Turn the brightness up", sub: "At this brightness the screen is too dim to light it. Above about half works best."); return
            }
            note("Nothing came back", sub: "Hold it a little nearer the camera, where it glows. Very dark things can't be read."); return
        }
        if moved {
            scanLog("moved")
            fails += 1
            if fails < 2 {
                // try again straight away, with no error: whatever is held up is still there
                backToWatching(cool: 0.2); measureNow = true
                return
            }
            // moved again: take the reading anyway (the average of the two whites) rather than give an error
        }
        fails = 0
        if settingWhite {
            scanLog("white set")
            ref = d; UserDefaults.standard.set([d.0, d.1, d.2], forKey: Self.whiteKey); settingWhite = false
            backToWatching(cool: 0.5); sfx.play("done"); haptic(.generic)
            armed = false; liftHintAt = Date().addingTimeInterval(3.5)
            note("White is set", sub: "Every color is now measured against it. Hold up anything."); return
        }
        newScreen = false; newC = CTColor.rgb(d, ref: ref)
        scanLog(CTColor.hex(newC) + " from an object")
        gotIt(d)
    }
    /// The color is in: say so and pour it. `light` is what the sensor read for it (shown in How it works).
    private func gotIt(_ light: CTV3) {
        progress(1, ""); fade(progWrap, 0, 0.9); scanWord("Got it", onBlack: false); sfx.play("done"); haptic(.generic)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in if let self, self.state == .pour { self.fade(self.prompt, 0, 0.7) } }
        lastBounce = light; state = .pour; t0 = Date(); bg = (1, 1, 1); chip = nil
        armed = false; awayFrames = 0; liftHintAt = Date().addingTimeInterval(POUR + 3)
    }
    private func haptic(_ p: NSHapticFeedbackManager.FeedbackPattern) { NSHapticFeedbackManager.defaultPerformer.perform(p, performanceTime: .now) }

    // the probe (lit rooms only)
    private func probing() -> Bool { state == .watching && lit() && !overlayOpen() && !dimBlocked }
    private func probeLevel(_ now: Date) -> Double {               // 0 to 1: how bright the probe has made the glow
        guard probing() else { return 0 }
        let x = now.timeIntervalSince(probeAt)
        guard x >= 0, x <= PROBE else { return 0 }
        let s = sin(.pi * x / PROBE); return s * s
    }
    private func inProbe(_ now: Date) -> Bool { let x = now.timeIntervalSince(probeAt); return x >= -0.02 && x < PROBE + 0.3 }
    private func resetProbe(_ at: Date) { probeAt = at; probePre = []; probeTop = []; hits = 0; nopes = 0; lastProbe = nil; probeSaysThere = false }
    /// Called every frame while probing; returns whether something is there when a probe ends.
    private func probe(_ now: Date, _ y: Double) -> Bool? {
        let x = now.timeIntervalSince(probeAt)
        if x >= -0.2 && x < 0 { probePre.append(y) }
        else if x >= 0.22 && x < 0.4 { probeTop.append(y) }
        else if x >= PROBE + 0.1 {
            probeAt = now.addingTimeInterval(0.6)
            defer { probePre = []; probeTop = [] }
            guard probePre.count >= 6, probeTop.count >= 6 else { return nil }
            let b = probePre.reduce(0, +) / Double(probePre.count), t = probeTop.reduce(0, +) / Double(probeTop.count)
            let d = max(0, t - b)
            probeBase = b; probeLast = d; probeDeltas = Array((probeDeltas + [d]).suffix(8))
            let pool = (probeDeltas + (probeCalibrated ? [] : [0.1 * b])).sorted()
            let empty = pool.count >= 3 ? pool[1] : pool[0]
            probeStrong = d > empty * 3 + max(6, 0.15 * b)
            return d > empty * 2 + max(4, 0.12 * b)
        }
        return nil
    }
    private func ease(_ x: Double) -> Double { let c = max(0, min(1, x)); return c * c * (3 - 2 * c) }

    private func tick() {
        guard !closed else { return }
        let now = Date(), t = now.timeIntervalSince(started), e = now.timeIntervalSince(t0)
        if let r = sensor.read() { live = r }
        else if now > nextFind { nextFind = now.addingTimeInterval(2); sensor.find(wait: false) }   // lost (after sleep): find it again
        if now.timeIntervalSince(lastBrightCheck) > 0.25 {
            lastBrightCheck = now; brightNow = CTBrightness.setting(displayID) ?? -1
            // auto-brightness dims the screen while something covers the sensor (or brightens it, which leaves less room
            // for the flash): put the held level back once it has really moved, not on every small step
            if brightNow >= 0 && abs(brightNow - holdBright) > 0.06 && win.isKeyWindow && CTBrightness.setSetting(displayID, holdBright) { brightNow = holdBright }
        }
        // A sensor that still reads no color after 4 seconds of a lit white page only measures brightness (a MacBook
        // without True Tone). With the brightness very low it may just be too dark, so that waits for the brightness.
        if live.0 + live.1 + live.2 > 0 {
            sawColor = true
            if noColorShown { noColorShown = false; sayIdle() }
        } else if !sawColor && t > 4 && !(brightNow >= 0 && brightNow < 0.45) {
            if !noColorShown {
                noColorShown = true
                say("This Mac's light sensor can't see color", sub: "It needs a MacBook with True Tone: a MacBook Pro from 2018 on,\nor a MacBook Air from 2019 on. Press esc to close.")
            }
            return
        }
        let v = live, mov = motion.moving(now), calm = reduceMotion
        // The glow breathes in size, not brightness, because the sensor compares readings and needs a steady light
        // (and holds still with Reduce Motion on). It's fainter over a color, and brightens briefly for each probe.
        let pulse = calm ? 0 : sin(t * .pi * 2 / 4.2)
        let baseI = (chip == nil ? 1.4 : 0.5) + probeLevel(now) * (chip == nil ? 2.4 : 1.2)
        let baseR = chip == nil ? 92.0 + 10 * pulse : 70.0 + 7 * pulse
        var haloI = baseI, haloR = baseR, swellI = 0.0, swellR = baseR, breath = 0.0, scan = false, pourR = 0.0, rimI = 0.0, pourMix = 1.0
        if let m = msgUntil, now > m, state == .watching {
            msgUntil = nil
            if settingWhite { sayWhite() } else if !armed { fade(prompt, 0); fade(sub, 0) } else { sayIdle() }
        }
        switch state {
        case .watching, .hold:
            if overlayOpen() { prox = 0; break }
            // in the background, under another window, the screen saver or a sleeping display: nothing is lit to measure
            if !win.isKeyWindow || !win.occlusionState.contains(.visible) {
                if state == .hold { backToWatching(cool: 1) }
                prox *= 0.9; near = 0; measureNow = false; break
            }
            // Too dim to light anything: say so, with a meter that fills as the brightness goes up (blocks below 45%,
            // clears at 50%, so it can't flicker at the line). At 22%, a red hat read 30 times dimmer than at 100%.
            if brightNow >= 0 && (brightNow < 0.45 || (dimBlocked && brightNow < 0.5)) {
                if !dimBlocked {
                    dimBlocked = true; hintNow = "dim"; msgUntil = nil
                    if state == .hold { state = .watching; sfx.stopRise() }
                    showLabels(false); fade(arrow, 0); placeProgress(underSub: true); tintProgress(progressInk); fade(progWrap, 1, 0.2)
                    say("Turn the brightness up", sub: "It needs the screen at least halfway up to light what you hold. Press the brightness key a few times.")
                }
                progress(brightNow / 0.5, String(format: "Brightness %.0f%%  ·  needs 50%%", brightNow * 100))
                prox *= 0.9; near = 0; measureNow = false
                break
            }
            if dimBlocked {
                dimBlocked = false; hintNow = ""; fade(progWrap, 0, 0.3); flash("Bright enough", sound: "lock")
                room = -1; cooldownUntil = now.addingTimeInterval(0.8); showLabels(true); resetProbe(now.addingTimeInterval(1.1))
                if armed { sayIdle() } else { fade(prompt, 0); fade(sub, 0) }
                break
            }
            recent.append(v.1); if recent.count > 30 { recent.removeFirst() }     // the last half second
            // being carried or tilted: pause, then learn the room again where it was set down
            if mov {
                if !wasMoving {
                    wasMoving = true
                    if state == .hold { state = .watching; showLabels(true); fade(progWrap, 0, 0.25); sfx.stopRise() }
                    say("Set the Mac down to measure", gray: true); fade(arrow, 0); msgUntil = nil
                }
                near = 0; measureNow = false; prox *= 0.9; room = -1; cooldownUntil = now.addingTimeInterval(0.8)
                resetProbe(now.addingTimeInterval(1.1))
                break
            }
            if wasMoving { wasMoving = false; hintNow = "moved"; msgUntil = now.addingTimeInterval(0.01) }
            if now < cooldownUntil { prox *= 0.9; break }
            if room < 0 { learnRoom(v) }
            var probeLock = false
            if probing() {
                if let there = probe(now, v.1) {
                    hits = there ? hits + 1 : 0; nopes = there ? 0 : nopes + 1; lastProbe = there
                    probeSaysThere = hits >= 2 || (there && probeStrong)
                    // The level says something is there (or covering), but two probes in a row find nothing: the room's
                    // own light changed (a lamp, a cloud), so take the new level as the room.
                    if !there && nopes >= 2 && ((v.1 < coverLine() && !armed) || v.1 > presentLine()) {
                        learnRoom(v); if !armed { armed = true; fails = 0 }
                    }
                    probeLock = there && probeStrong && armed && now.timeIntervalSince(lastCancel) > 0.6    // a clear answer: measure now
                }
                // the probe's answer holds only while the reading stays near where it was when the probe ran
                if probeSaysThere && abs(v.1 - probeBase) > 0.35 * probeBase + 3 { probeSaysThere = false; hits = 0 }
            } else if state == .watching {
                if probeAt < now.addingTimeInterval(0.3) { probeAt = now.addingTimeInterval(0.3) }
                probePre = []; probeTop = []; probeSaysThere = false; hits = 0
            }
            // while a probe brightens the glow, its light reaches the sensor too, so the level means nothing until it's over
            let quiet = !(probing() && inProbe(now))
            if !quiet && !recent.isEmpty { recent.removeLast() }
            let low = v.1 < coverLine()
            // A screen held up shows itself by its color: in a lit room its light can come out about even with the room's,
            // and its glass bounces the glow away, so neither the level nor the probe sees it. Its light is colored and the
            // room's isn't, so a reading whose color moves well away from the room's is something there. (A colored page
            // behind it barely tints a lit room's reading; in a dim room the level sees a screen anyway.)
            let tintGap = lit() && v.1 > 3 ? (CTColor.uvDistance(v, roomXYZ) ?? 0) : 0
            let tinted = quiet && tintGap > 0.025, tintedLoose = tintGap > 0.016     // a gap between the two, so it can't flicker
            let present = v.1 > presentLine() || low || probeSaysThere || tinted, away = v.1 < awayLine() && !low && !tintedLoose
            if quiet && state == .watching {
                if v.1 < room && !low && !lit() { follow(0.15, v) }   // darker: follow quickly (dim rooms)
                else if away { follow(0.02, v) }                      // follows the room while nothing is close
                else if !present { follow(0.002, v) }                 // and, slowly, a room that got brighter
            }
            let lo = recent.min() ?? 0, hi = recent.max() ?? 0, steady = recent.count >= 20 && hi - lo < max(0.4 * hi, 1.5)
            if quiet { awayFrames = away ? awayFrames + 1 : 0 }
            // taken away for 0.3 s (and, in a lit room, the last probe agrees): ready to measure the next thing
            if !armed && awayFrames > 18 && (!lit() || lastProbe == false) {
                armed = true; fails = 0
                if msgUntil == nil { hintNow = ""; if settingWhite { sayWhite() } else { sayIdle() } }
            }
            // So it never gets stuck waiting: if something still seems to be there 5 s after the hint, unchanged, and no
            // probe agrees, the room level is wrong, so learn it again and get ready.
            if !armed && present && steady && now > liftHintAt.addingTimeInterval(5) && !probeSaysThere {
                room = v.1; roomXYZ = v; armed = true; fails = 0; liftHintAt = .distantFuture
                if msgUntil == nil { hintNow = ""; sayIdle() }
            }
            // how close it is, which sets how far the glow reaches down the screen; a margin above the room keeps small
            // changes from moving it
            var target = min(1, max(0, (v.1 - room - max(room * 0.2, 3)) / max(room * 0.6, 6)))
            if lit() { target = max(target, min(1, max(0, (room * 0.8 - v.1) / (room * 0.35)))) }
            if tinted { target = max(target, 0.5) }
            if !armed { target = 0 }
            if quiet { prox += (target - prox) * 0.12 }
            if state == .watching {
                if quiet { near = armed && present && steady ? near + 1 : 0 } else if probeSaysThere && armed { near += 1 }
                // Held near the glass but not on it: after a second there, measure anyway, as space does. Touching the
                // glass gives the truest shade; a little away it reads a little darker, but nobody has to shove it in.
                // Only when the level rose (something near is lit by the glow), never when it fell (a shadow, someone
                // leaning in), and not again for a while after one of these found nothing.
                let rising = v.1 > room + max(room * 0.2, 3)
                if quiet && armed && !present && rising && target > 0.25 && steady && now > hoverQuietUntil && now.timeIntervalSince(lastCancel) > 0.6 {
                    if hoverSince == nil { hoverSince = now }
                    if let h = hoverSince, now.timeIntervalSince(h) > 1.0 { measureNow = true; hoverSince = nil; hoverScan = true }
                } else if quiet { hoverSince = nil }
                if probeLock || (near > 12 && now.timeIntervalSince(lastCancel) > 0.6) || measureNow {
                    lockKind = probeLock ? .probe : v.1 > presentLine() ? .rise : low ? .cover : tinted ? .tint : .probe; byKey = measureNow && !probeLock
                    state = .hold; t0 = now; msgUntil = nil; showLabels(false); hintNow = ""
                    placeProgress(underSub: false); tintProgress(progressInk); progress(0, ""); fade(progWrap, 1, 0.2); fade(sub, 0)
                    say(settingWhite ? "Hold the white thing still" : "Hold still", gray: true); fade(arrow, 0)
                    sfx.play("lock"); sfx.rise(); haptic(.alignment)
                }
            } else if !measureNow && ((lockKind == .rise && v.1 < room + 0.8 * (presentLine() - room)) || (lockKind == .cover && v.1 > room * 0.8) || (lockKind == .tint && !tintedLoose)) {
                // pulled away before the scan started (when a probe found it, the level can't tell it's gone; the scan will)
                state = .watching; near = 0; lastCancel = now; showLabels(true); fade(progWrap, 0, 0.25); sfx.stopRise()
                if settingWhite { sayWhite() } else if chip == nil { sayIdle() } else { say("Hold up the next thing", gray: true) }
            } else if e > HOLD { measureNow = false; startScan() }
            else { progress(e / TOTAL, "") }
            // hints while you hold something up, shown only when it's ready to measure and nothing else is on screen
            var hint = ""
            if state == .watching && msgUntil == nil {
                if !armed { hint = present && now > liftHintAt ? "lift" : "" }
                else { hint = present ? (steady ? "" : "still") : (target > 0.25 ? "closer" : "") }
            }
            if hint != hintNow {
                hintNow = hint
                switch hint {
                case "closer": say("A little closer", sub: "Hold it over the camera, where it glows. It measures after a moment."); fade(arrow, 1)
                case "still": say("Hold it still", gray: true); fade(arrow, 0)
                case "lift": say("Take it away to measure the next thing", gray: true); fade(arrow, 0)
                default:
                    if state == .watching {
                        if !armed { fade(prompt, 0); fade(sub, 0) }
                        else if settingWhite { sayWhite() } else { sayIdle() }
                    }
                }
            }
            swellI = prox * 3.6; swellR = baseR + prox * 230
            if state == .hold { haloI += 1.2 * min(1, e / HOLD); haloR += 40 * min(1, e / HOLD) }   // the glow builds just before the scan
        case .scan:
            scan = true; haloI = 0
            var acc0 = 0.0, step = 0
            while step < STEPS.count && e >= acc0 + STEPS[step] { acc0 += STEPS[step]; step += 1 }
            if step >= STEPS.count { finishScan(); break }
            let x = e - acc0
            if step != lastStep {
                lastStep = step
                if step == 1 { haptic(.levelChange); sfx.play("blink"); scanWord("Reading the room", onBlack: true); track.backgroundColor = NSColor(white: 0.42, alpha: 0.3).cgColor }
                else if step == 2 { sfx.play("tick"); scanWord("Reading its color", onBlack: false); track.backgroundColor = NSColor(white: 0.45, alpha: 0.25).cgColor }
            }
            let page = 1 / scanPeak
            switch step {
            case 0: breath = page + (1 - page) * ease(x / 0.3)       // from page white up to full HDR white
            case 1: breath = 1 - ease(x / RAMP)                      // the blink
            default: breath = ease(x / RAMP)
            }
            if x > STEPS[step] - TAIL { samples[step].append(v) }
            progress((HOLD + e) / TOTAL, "")
            // As the answer comes in, the progress line takes on the color (at first with no room light taken out, then
            // against the black reading). The pour finishes it.
            if !samples[0].isEmpty {
                let w = CTColor.mean(samples[0] + samples[2]), b = samples[1].isEmpty ? (0.0, 0.0, 0.0) : CTColor.mean(samples[1])
                let est = (max(0, w.0 - b.0), max(0, w.1 - b.1), max(0, w.2 - b.2))
                if est.1 > ref.1 * 0.07 {
                    CATransaction.begin(); CATransaction.setAnimationDuration(0.35); fill.backgroundColor = CTColor.ns(CTColor.rgb(est, ref: ref)).cgColor; CATransaction.commit()
                }
            }
        case .pour:
            let q = ease(e / POUR), maxR = hypot(Double(W) / 2, Double(H)) * 1.12
            if calm { pourR = maxR; pourMix = q; rimI = 0 }          // Reduce Motion: the color fades in where it is
            else { pourR = maxR * (q * 0.97 + 0.03); rimI = 2.6 * pow(1 - q, 1.5) }
            haloI = (1 - q) * 3; haloR = 160
            if e > POUR {
                chip = newC; bg = newC; showChip(newC); fade(prompt, 0); fade(sub, 0)
                state = .watching; near = 0; prox = 0; recent = []; hintNow = ""; resetProbe(now.addingTimeInterval(0.6))
            }
        }
        let s = Double(light.window?.backingScaleFactor ?? 2)
        var f = CTLightFrame()
        f.swellI = swellI; f.swellR = swellR * s; f.t = t; f.haloI = haloI; f.haloR = haloR * s; f.breath = breath; f.scan = scan
        f.pourR = pourR * s; f.rimI = rimI; f.cx = Double(W) * s / 2; f.rimW = 16 * s; f.peak = scanPeak
        f.bg = CTColor.linV(bg); f.pour = CTColor.linV(newC); f.pourMix = pourMix
        f.mark = CTColor.linV(chip.map { CTColor.ink($0) } ?? (0.07, 0.07, 0.07)); f.markA = state == .hold ? 1 : prox
        if win.occlusionState.contains(.visible) { light.render(f) }
        if now.timeIntervalSince(lastSensorText) > 0.12 {
            lastSensorText = now
            sensorL.stringValue = String(format: "sensor  X %5.1f  Y %5.1f  Z %5.1f   camera off", live.0, live.1, live.2)
            if !how.isHidden { how.update(live) }
        }
    }

    // MARK: keys

    private func key(_ e: NSEvent) {
        let k = e.charactersIgnoringModifiers?.lowercased() ?? ""
        // with Command held, only the usual Mac shortcuts: Command-Q and Command-W close, Command-C copies
        if e.modifierFlags.contains(.command) {
            if k == "q" || k == "w" { close() } else if k == "c" { copyNow() }
            return
        }
        switch k {
        case "\u{1b}": escape()
        case "?", "/", "h": toggleHow()
        case "q": close()
        case "d": sfx.play("tick"); toggleDeck()
        case "c": cycleFormat()
        case "\r": deckCopy()
        case "m": toggleSound()
        case "w": if e.modifierFlags.contains(.shift) { resetWhite() } else { setWhite() }
        case " ":   // measure now; the scan itself shows whether anything is there
            guard !overlayOpen(), !noColorShown, !dimBlocked, state == .watching || state == .hold else { break }
            measureNow = true
        default:
            if e.keyCode == 51 || e.keyCode == 117 { deleteFromDeck() }
            if e.keyCode == 123, !deck.isHidden { deck.sel = max(0, deck.sel - 1); deck.needsDisplay = true }
            if e.keyCode == 124, !deck.isHidden, !picks.isEmpty { deck.sel = min(deck.shown.count - 1, deck.sel + 1); deck.needsDisplay = true }
        }
    }
    private func escape() {
        if !how.isHidden { toggleHow() } else if !deck.isHidden { toggleDeck() } else if settingWhite { cancelWhite() } else { close() }
    }

    private func toggleDeck() {
        guard state == .watching || state == .hold else { return }
        if state == .hold { backToWatching(cool: 0.5) }
        if !how.isHidden { how.isHidden = true }
        deck.sel = max(0, deck.shown.count - 1); deck.isHidden.toggle(); deck.needsDisplay = true
        root.addSubview(hintBar, positioned: .above, relativeTo: deck)
        paintHints(hintInk()); layoutHints()
        if deck.isHidden { cooldownUntil = Date().addingTimeInterval(0.6) }
    }
    private func deckPick() -> CTPick? {
        let shown = deck.shown
        guard !shown.isEmpty else { return nil }
        return shown[min(deck.sel, shown.count - 1)]
    }
    private func cycleFormat() {
        guard state == .watching else { return }
        fmt = (fmt + 1) % CTColor.formats.count
        let target: CTV3? = deck.isHidden ? chip : deckPick()?.c
        if let c = target {
            if deck.isHidden { setValue(c) }
            copy(c)
            flash("Copied " + CTColor.formats[fmt](c), on: deck.isHidden ? nil : (1, 1, 1))
        }
        deck.needsDisplay = true
    }
    private func deckCopy() {
        guard !deck.isHidden, let p = deckPick() else { return }
        copy(p.c); flash("Copied " + CTColor.formats[fmt](p.c), on: (1, 1, 1))
    }
    /// Command-C: copy what's shown, in the current format, without switching formats.
    private func copyNow() {
        if !deck.isHidden { deckCopy(); return }
        guard state == .watching, let c = chip else { return }
        copy(c); flash("Copied " + CTColor.formats[fmt](c))
    }
    private func deleteFromDeck() {
        guard !deck.isHidden, let p = deckPick() else { return }
        store.remove(p); announce("Removed \(CTColor.hex(p.c))")
        deck.sel = max(0, min(deck.sel, deck.shown.count - 1)); deck.needsDisplay = true; sfx.play("tick")
    }
    private func toggleHow() {
        guard state == .watching || state == .hold else { return }
        if state == .hold { backToWatching(cool: 0.5) }
        if !deck.isHidden { deck.isHidden = true }
        if how.isHidden { how.refresh(last: picks.last?.c, bounce: picks.last?.light); how.update(live) }
        how.isHidden.toggle(); sfx.play("tick")
        paintHints(hintInk()); layoutHints()
        if how.isHidden { cooldownUntil = Date().addingTimeInterval(0.6) }
    }
    private func cancelWhite() {
        guard settingWhite else { return }
        if state == .hold { backToWatching(cool: 0.5) }
        settingWhite = false; msgUntil = nil; showLabels(true); sayIdle(); sfx.play("tick")
    }
    /// Shift-W: back to the white it shipped with.
    private func resetWhite() {
        guard state == .watching, !overlayOpen() else { return }
        UserDefaults.standard.removeObject(forKey: Self.whiteKey); ref = CTColor.factoryWhite; settingWhite = false
        sfx.play("tick"); note("Standard white", sub: "Your own white is forgotten. Press W to measure it again.")
    }
    private func setWhite() {
        if settingWhite { cancelWhite(); return }
        guard state == .watching || state == .hold, !overlayOpen(), !noColorShown else { return }
        if state == .hold { backToWatching(cool: 0.5) }
        sfx.play("tick"); settingWhite = true; showLabels(false); msgUntil = nil; fade(arrow, 1)
        sayWhite()
    }
    private func toggleSound() {
        sfx.on.toggle(); if !sfx.on { sfx.stopRise() } else { sfx.play("tick") }
        if let i = hintButtons.firstIndex(where: { $0.1 == "M" }) { hintButtons[i].2 = sfx.on ? "Sound on" : "Sound off" }
        paintHints(hintInk()); layoutHints()
    }

    // MARK: the scan log, for checking readings (~/Library/Logs/ColorTouch.log)

    private func log(_ s: String) {
        let df = ISO8601DateFormatter()
        let line = df.string(from: Date()) + "  " + s + "\n"
        print(line, terminator: "")
        guard let url = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first?.appendingPathComponent("Logs/ColorTouch.log"),
              let data = line.data(using: .utf8) else { return }
        if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(data); try? h.close() }
        else { try? data.write(to: url) }
    }
    private static func machine() -> String {
        var size = 0; sysctlbyname("hw.model", nil, &size, nil, 0)
        var b = [CChar](repeating: 0, count: max(size, 1)); sysctlbyname("hw.model", &b, &size, nil, 0)
        return String(cString: b)
    }
}
